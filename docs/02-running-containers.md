# 02 · Running and Managing Containers

## Start a web server

```
podman run -d --name web -p 8080:8080 ubi10/httpd-24
```

| Flag | Meaning |
|---|---|
| `-d` | Detached, runs in the background |
| `--name web` | A name you can use instead of the ID |
| `-p 8080:8080` | host port : container port |

![Running httpd and checking it](../images/02-run.png)

The title of the default Apache test page confirms the server inside the container is answering on the host's port 8080. (The test page itself returns status 403 on purpose, because there's no `index.html` yet. Don't let that confuse you when you check with `curl -w '%{http_code}'`.)

Rootless containers can't publish ports below 1024 by default. Use a high port, or put a reverse proxy or a firewall redirect in front.

## Look inside, then stop it

![exec, top, stop, rm](../images/02-exec-stop.png)

- `podman exec web cat /etc/redhat-release`: the container userspace is RHEL 10.3 (UBI).
- `podman exec web id`: the process runs as UID `1001`, as the image's `User` setting says.
- `podman top web`: processes **inside** the container, with PID 1 being `httpd`.

## Everyday commands

| Task | Command |
|---|---|
| Running containers | `podman ps` |
| All, including stopped | `podman ps -a` |
| Logs | `podman logs web`, `podman logs -f web` |
| Shell inside | `podman exec -it web /bin/bash` |
| Stop / start / restart | `podman stop web`, `podman start web`, `podman restart web` |
| Remove | `podman rm web` (`-f` to force a running one) |
| Throwaway container | `podman run --rm -it ubi10/ubi-minimal bash` |
| Environment variables | `podman run -e TZ=Asia/Riyadh …` |
| Restart policy | `--restart=on-failure`. For anything long-lived, use [Quadlet](05-systemd-quadlet.md) instead |
