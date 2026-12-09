# 01 · Rootless Podman and Images

Podman runs containers **without a daemon** and, by default for normal users, **without root**. Each container is just a child process of the command that started it. That makes it fit naturally with systemd and with a locked-down RHEL host.

If you know Docker, most commands are the same (`alias docker=podman` mostly works). The differences show up around root, systemd and SELinux, and that's what most of this repo is about.

## What "rootless" actually means

![Rootless info and subordinate IDs](../images/01-rootless-info.png)

- `rootless: true`: everything runs as my user, `ahmed`.
- Images and containers live in `~/.local/share/containers/storage`, not under `/var/lib`.
- `/etc/subuid` and `/etc/subgid` give my user a range of 65,536 extra UIDs (starting at 524288). Inside the container, `root` (UID 0) maps to *my* UID on the host, and other UIDs map into that range. A container "root" that breaks out is still just `ahmed` on the host.

## Images: where they come from

Red Hat publishes **UBI** (Universal Base Images). They're free to use and redistribute, and they're built from RHEL packages:

| Image | Use |
|---|---|
| `ubi10/ubi` | Full base with `dnf` |
| `ubi10/ubi-minimal` | Small base with `microdnf`. What I build on |
| `ubi10/httpd-24`, `ubi10/nginx-*`, `ubi10/python-*` | Ready-made application images |

Use fully qualified names (`registry.access.redhat.com/ubi10/httpd-24`). Short names are resolved through `/etc/containers/registries.conf`, and that can be ambiguous.

## Look before you pull

`skopeo` inspects an image **in the registry** without downloading it. `podman image inspect` does the same for a local image:

![skopeo and podman image inspect](../images/01-inspect-image.png)

Two things I check on every new image:

- **`User`**: this one runs as `1001`, not root. That's good practice, and it also means it can't bind to ports below 1024.
- **`ExposedPorts`**: `8080` and `8443`, not 80 and 443, for the same reason.

## Commands

| Task | Command |
|---|---|
| Pull | `podman pull registry.access.redhat.com/ubi10/ubi-minimal` |
| List | `podman images` |
| Inspect remote | `skopeo inspect docker://<image>` |
| Inspect local | `podman image inspect <image>` |
| Remove | `podman rmi <image>` |
| Remove unused | `podman image prune` |
| Log in to a registry | `podman login registry.redhat.io` |
