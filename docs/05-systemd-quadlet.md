# 05 · Running Containers as Services with Quadlet

`podman run -d` is fine for testing, but nothing restarts the container if it dies or the machine reboots. On RHEL, that job belongs to **systemd**, and **Quadlet** is the way to connect the two.

> `podman generate systemd` still exists in older guides, but it's deprecated. Quadlet replaced it.

## The unit file

A Quadlet file looks like a systemd unit with a `[Container]` section. For a rootless service, it goes in `~/.config/containers/systemd/`.

[`files/quadlet/web.container`](../files/quadlet/web.container):

```ini
[Unit]
Description=Lab web server (rootless Podman)

[Container]
ContainerName=web-quadlet
Image=registry.access.redhat.com/ubi10/httpd-24
PublishPort=8082:8080
Volume=%h/site:/var/www/html:Z

[Service]
Restart=on-failure

[Install]
WantedBy=default.target
```

`%h` expands to the user's home directory. The volume reuses the `:Z` lesson from [chapter 03](03-volumes-and-selinux.md).

## Bring it up

```
systemctl --user daemon-reload      # Quadlet generates web.service from web.container
systemctl --user start web
systemctl --user status web
```

![Quadlet service running](../images/05-quadlet.png)

Note `Loaded: … web.container; generated`. There's no hand-written `.service` file. systemd built it from the Quadlet definition.

## Surviving logout and reboot: linger

User services normally stop when the user logs out. **Linger** keeps that user's systemd instance running from boot:

```
sudo loginctl enable-linger ahmed
loginctl show-user ahmed -p Linger     # Linger=yes
```

Without linger, the service starts fine while you're logged in, then quietly disappears after a reboot. This catches a lot of people in exams and in production.

## Root vs rootless Quadlet

| | Rootless | Root (system) |
|---|---|---|
| Files | `~/.config/containers/systemd/` | `/etc/containers/systemd/` |
| Commands | `systemctl --user …` | `systemctl …` |
| Privileged ports (< 1024) | No | Yes |
| Needs linger | Yes | No |

Other Quadlet types follow the same idea: `.volume`, `.network`, `.pod`, `.kube`, `.image`.

## Auto-updates

Add `AutoUpdate=registry` under `[Container]`, then enable the timer:

```
systemctl --user enable --now podman-auto-update.timer
```

Podman checks the registry for a newer image and restarts the service when there is one. It rolls back if the new container fails to start.
