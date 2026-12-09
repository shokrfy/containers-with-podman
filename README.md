<p align="center">
  <img src="assets/banner.svg" alt="Containers with Podman" width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Podman-6.1-892CA0?style=flat-square&logo=podman&logoColor=white" alt="Podman 6.1">
  <img src="https://img.shields.io/badge/RHEL-10.3-EE0000?style=flat-square&logo=redhat&logoColor=white" alt="RHEL 10.3">
  <img src="https://img.shields.io/badge/mode-rootless-2ea44f?style=flat-square" alt="Rootless">
  <img src="https://img.shields.io/github/last-commit/shokrfy/containers-with-podman?style=flat-square&color=blue" alt="Last commit">
</p>

My notes on running containers the RHEL way: **rootless, without a daemon, with SELinux enforcing and systemd in charge.** Everything was run as a normal user (`ahmed`) on a RHEL 10.3 lab VM, and the screenshots are the real output.

If you've used Docker, you already know about 80% of the commands. These notes focus on the other 20%: user namespaces, `:Z` volume labels, Quadlet and linger. That's where things break on RHEL.

---

## Chapters

| # | Chapter | Key takeaway |
|---|---|---|
| 01 | [Rootless Podman and images](docs/01-rootless-podman-and-images.md) | What rootless means (`subuid`), UBI images, inspecting before pulling |
| 02 | [Running and managing containers](docs/02-running-containers.md) | `run`, `ps`, `logs`, `exec`, `top`, why rootless can't use port 80 |
| 03 | [Volumes and SELinux: `:Z`](docs/03-volumes-and-selinux.md) | The 403 every RHEL beginner hits, and the one-letter fix |
| 04 | [Building images](docs/04-building-images.md) | A Containerfile on `ubi-minimal`, and what a container can see |
| 05 | [Services with Quadlet](docs/05-systemd-quadlet.md) | A `.container` file → a real systemd service, plus linger |
| 06 | [Pods](docs/06-pods.md) | Shared network namespace, the infra container, `kube generate` |
| 07 | [Troubleshooting and cleanup](docs/07-troubleshooting.md) | A checklist in the order I actually use it |

## The 30-second version

<p align="center">
  <img src="images/03-volume-denied.png" alt="Bind mount without :Z gives 403" width="49%">
  <img src="images/03-volume-z.png" alt="With :Z the page is served" width="49%">
</p>

Same container, same files. On the left, Apache gets 403 because `~/site` is labelled `user_home_t`. On the right, `:Z` relabels it `container_file_t` with a private MCS category, and the page loads. [Full explanation →](docs/03-volumes-and-selinux.md)

## Files

| File | What it is |
|---|---|
| [`files/sysinfo/Containerfile`](files/sysinfo/Containerfile) | Minimal image built on UBI, running as a non-root user |
| [`files/sysinfo/sysinfo.sh`](files/sysinfo/sysinfo.sh) | Prints what a process inside a container can see |
| [`files/quadlet/web.container`](files/quadlet/web.container) | Rootless Apache as a systemd service |

## Lab

RHEL 10.3 on VMware Workstation · Podman 6.1.4 · cgroups v2 · SELinux enforcing · images from `registry.access.redhat.com`, no registry login needed.

## Related

- [rhcsa-ex200-guide](https://github.com/shokrfy/rhcsa-ex200-guide): SELinux contexts, firewalld and systemd in depth
- [linux-administration-handbook](https://github.com/shokrfy/linux-administration-handbook): Linux fundamentals

---

<sub>By <a href="https://github.com/shokrfy">Ahmed Hossam Al-Shokrfy</a> · RHCSA · Network &amp; Systems Administrator. Corrections welcome through issues.</sub>
