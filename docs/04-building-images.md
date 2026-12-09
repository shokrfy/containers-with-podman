# 04 · Building Images with a Containerfile

`Containerfile` is the same format as a `Dockerfile` (Podman reads either name). The example builds a tiny image on top of `ubi-minimal` that prints what a process can see from inside a container.

Files: [`files/sysinfo/Containerfile`](../files/sysinfo/Containerfile) · [`files/sysinfo/sysinfo.sh`](../files/sysinfo/sysinfo.sh)

![Building and running sysinfo](../images/04-build.png)

The output is a small lesson on its own:

- **image OS** is RHEL 10.3, from the UBI base, whatever the host runs.
- **hostname** is `demo`, because I passed `--hostname demo`. Containers get their own UTS namespace.
- **user** is uid 1001, from the `USER 1001` line.
- **kernel** is the *host's* kernel. Containers share it, and that's the key difference from a VM.
- **processes**: only 4 are visible. The container has its own PID namespace.

## Containerfile instructions I actually use

| Instruction | Purpose |
|---|---|
| `FROM` | Base image. Pin a tag or digest for reproducible builds |
| `RUN` | Run a command at build time (`microdnf install -y … && microdnf clean all`) |
| `COPY` | Copy files from the build context |
| `ENV` | Environment variables |
| `EXPOSE` | Document the port (it doesn't publish anything) |
| `USER` | Drop root. Do it before `CMD` |
| `CMD` / `ENTRYPOINT` | What runs when the container starts |
| `LABEL` | Metadata (`org.opencontainers.image.*`) |

## Build and share

```
podman build -t sysinfo:1.0 .
podman run --rm sysinfo:1.0
podman tag sysinfo:1.0 quay.io/<user>/sysinfo:1.0
podman push quay.io/<user>/sysinfo:1.0
```

Tips:

- Put the lines that change least (packages) **before** the ones that change often (your code), so the layer cache gets reused.
- Clean the package cache in the same `RUN` that installs the packages, or the space stays in a lower layer.
- `podman image history sysinfo:1.0` shows what each layer added.
