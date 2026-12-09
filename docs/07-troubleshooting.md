# 07 · Troubleshooting and Housekeeping

![inspect, port, events, system df](../images/07-troubleshoot.png)

## Where I look, in order

1. **Is it running?** `podman ps -a`. Check the exit code in `STATUS`: `Exited (0)` means it finished, anything else means it crashed.
2. **What did it say?** `podman logs <name>`. Most images log to stdout.
3. **How is it configured?** `podman inspect <name> --format '{{.State.Status}} {{.State.ExitCode}} {{.Config.Cmd}}'`
4. **Ports:** `podman port -a`. Is the host port actually mapped where you think?
5. **What happened, and when?** `podman events --since 10m --stream=false` shows create, start, died and remove events.
6. **SELinux?** If a mount gives "permission denied", run `ausearch -m AVC -ts recent` and see [chapter 03](03-volumes-and-selinux.md).
7. **As a service?** `journalctl --user -u web` (or without `--user` for system Quadlets).

## Common problems

| Symptom | Likely cause | Fix |
|---|---|---|
| `permission denied` on a bind mount | SELinux label | `:Z` / `:z` on the volume |
| Can't bind port 80 rootless | Unprivileged port limit | Use 8080+, or a system Quadlet |
| Service gone after reboot | No linger | `loginctl enable-linger <user>` |
| `short-name resolution` prompt | Unqualified image name | Use the full registry path |
| Container files owned by odd UIDs | User namespace mapping | `podman unshare chown …` |
| Disk filling up | Old images and stopped containers | `podman system df`, then prune |

## Cleaning up

![Removing the pod and pruning images](../images/07-cleanup.png)

```
podman pod rm -f app          # pod plus its containers
podman container prune        # all stopped containers
podman image prune            # dangling images (add -a for all unused)
podman system prune           # everything unused, ask first
podman system reset           # nuke all rootless storage (last resort)
```
