# 06 · Pods: Containers That Share a Network

A **pod** is a group of containers that share the same network namespace, the same idea as a Kubernetes pod. Inside a pod, containers talk to each other on `localhost`, and ports are published once, on the pod.

```
podman pod create --name app -p 8083:8080
podman run -d --pod app --name app-web ubi10/httpd-24
podman run --rm --pod app ubi10/ubi-minimal curl -s http://localhost:8080/
```

![A pod with two containers](../images/06-pod.png)

- The second container (`ubi-minimal`) reached Apache at **`localhost:8080`**, with no extra network setup, because they share a network namespace.
- `podman pod ps` shows **2 containers** for `app`: `app-web` and the **infra** container. The infra container is a tiny placeholder that holds the namespace open even when the app containers restart.
- `-p` goes on `pod create`, not on the individual containers.

## Pods vs user-defined networks

| Need | Use |
|---|---|
| Tightly coupled containers (app + sidecar) | A pod |
| Separate services that need to find each other by name | `podman network create labnet` + `--network labnet`. Containers resolve each other by container name |
| Moving to Kubernetes later | Pods. `podman kube generate app > app.yaml` exports one, and `podman kube play app.yaml` runs it |

## Commands

| Task | Command |
|---|---|
| Create / list / inspect | `podman pod create`, `podman pod ps`, `podman pod inspect app` |
| Containers with their pod | `podman ps --pod` |
| Stop / remove the whole pod | `podman pod stop app`, `podman pod rm -f app` |
