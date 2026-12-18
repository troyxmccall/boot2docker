> **This is an experimental branch: Linux 7.3 with cgroup v2 only.** The main version is
> [`master`](https://github.com/troyxmccall/boot2docker/tree/master), which stays on 6.1.
> Parallels shared folders don't work here, so only use this branch if you share files
> over NFS. See the [`master` README](https://github.com/troyxmccall/boot2docker/blob/master/README.md)
> for the full setup.

### cgroup v2

`/sys/fs/cgroup` is a single cgroup v2 mount, and the v1 cpuset and memory controllers
are not built into the kernel. `docker info` should report `Cgroup Version: 2`. Images
that ship an old systemd (before v247 or so), old JVMs, or anything that reads
v1 paths such as `/sys/fs/cgroup/memory/memory.limit_in_bytes` need updating, or should
stay on `master` or `kernel-6.18`.

### Kernel support

7.3 is a regular stable series, not a longterm one, so kernel.org stops updating it
soon after 7.4 is out. To follow a newer series, change `kernelBase` in `update.sh`.

assuming your docker-machine name is `default` and you want to upgrade to `Docker version 24.0.7, build afdd53b`


```bash
sh build.sh
```

The build script uses the `local-buildkit` builder. Configure it to use Google
Public DNS for build steps (use the Docker context connected to your build daemon):

```bash
docker buildx create --name local-buildkit --node local-buildkit0 --driver docker-container --buildkitd-config ./buildkitd.toml local-buildkit-context
```


or grab the pre-built v24.0.7 iso here: https://github.com/troyxmccall/boot2docker/releases/download/v24.0.7/boot2docker.iso

----

on macOS I typically run something like:

```bash
docker-machine create --driver=parallels --parallels-disk-size 40000 --parallels-cpu-count -1 --parallels-memory 16384 --parallels-boot2docker-url https://github.com/troyxmccall/boot2docker/releases/download/v24.0.7/boot2docker.iso default
```

----

### updating deps (in the Dockerfile)

To update Docker within the major version configured in `update.sh`, without
waiting for the kernel or guest-tools download servers:

```bash
docker run -it --rm --dns 8.8.8.8 --dns 8.8.4.4 -v "$(pwd)":/workdir debian:trixie bash -c "apt-get update && apt-get install -y ca-certificates wget jq git && cd /workdir && bash update.sh --docker-only"
```

To update all dependencies:

```bash
docker run -it --rm --dns 8.8.8.8 --dns 8.8.4.4 -v "$(pwd)":/workdir debian:trixie bash -c "apt-get update && apt-get install -y ca-certificates wget jq git && cd /workdir && bash update.sh"
```

These containers use Google Public DNS (`8.8.8.8` and `8.8.4.4`) for lookups.

The updater writes the Dockerfile after dependency lookups finish.
VirtualBox metadata and Guest Additions downloads fall back to Oracle's download
server if `download.virtualbox.org` is unavailable. If the updater cannot fetch
valid VirtualBox metadata, it warns and keeps the existing VirtualBox version
and checksum while updating the other dependencies. Other lookup failures abort
the update without writing the Dockerfile.
Download errors are printed with the failing command. Updating the Dockerfile
does not change the running VM; `bash build.sh` builds the ISO and restarts
the `default` machine with it.

Linux follows the 7.3 stable series. The updater leaves the pinned Parallels
Boot2Docker tools (`19.0.0-54570`) unchanged; newer Parallels Desktop releases may
not publish a Boot2Docker tools archive.

> **Breaking change (Linux 6.1 → 7.3):** Parallels shared folders (`prl_fs`) no
> longer work. Parallels' module does not support kernels newer than 6.1, so
> `docker-machine` skips mounting them, and bind mounts that rely on them will not
> see your host files. Use NFS to share host folders instead, or stay on a release
> with a 6.1 kernel.
