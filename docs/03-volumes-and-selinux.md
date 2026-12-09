# 03 · Volumes and SELinux: the `:Z` Story

This is where people coming from Docker on Ubuntu get stuck on RHEL. The mount works, the file permissions are fine, and the container still can't read the files.

## The failure

Serve a directory from my home folder:

```
mkdir ~/site && echo '<h1>served from the host</h1>' > ~/site/index.html
podman run -d --name site -p 8081:8080 -v ~/site:/var/www/html ubi10/httpd-24
```

![403 because of the SELinux label](../images/03-volume-denied.png)

**HTTP 403.** The reason is in `ls -Z`: the directory is labelled `user_home_t`. Containers run as the SELinux type `container_t`, and policy doesn't let `container_t` read users' home files. That's on purpose: a compromised container shouldn't be able to read your SSH keys.

## The fix

```
podman run -d --name site -p 8081:8080 -v ~/site:/var/www/html:Z ubi10/httpd-24
```

![:Z relabels the directory](../images/03-volume-z.png)

`:Z` tells Podman to relabel the directory as `container_file_t` **with a category pair unique to this container** (`s0:c184,c366` here). Now the page is served.

| Option | Label | Use when |
|---|---|---|
| `:Z` (capital) | Private to this one container | Only one container uses the data (most cases) |
| `:z` (lower) | Shared by all containers | Several containers need the same directory |
| none | Unchanged | Named volumes, which Podman labels itself |

> **Never** use `:Z` on system directories like `/home`, `/etc` or `/usr`. Podman will relabel them recursively and break the host. Only use it on directories that exist for the container.

## Named volumes

```
podman volume create webdata
podman run -d -v webdata:/var/www/html:Z ubi10/httpd-24
podman volume inspect webdata --format '{{.Mountpoint}}'
```

Podman manages the location and the labels. For data you don't need to edit by hand on the host, this is the cleaner option.

## Rootless and file ownership

Inside the container the web server runs as UID 1001. On the host, that maps to a UID in my subordinate range, not to `ahmed`. If the container needs to **write** to a bind mount, fix the ownership from the container's point of view:

```
podman unshare chown -R 1001:0 ~/site
```

`podman unshare` runs the command inside the same user namespace the container uses.
