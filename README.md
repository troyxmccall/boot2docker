> **This is an optional branch with a 6.18 kernel and cgroup v2 only.** The main version is
> [`master`](https://github.com/troyxmccall/boot2docker/tree/master), which stays on 6.1.
> See the [`master` README](https://github.com/troyxmccall/boot2docker/blob/master/README.md)
> for the full setup.
>
> **Source only: we don't release an ISO from this branch.** It uses Parallels Tools from
> Parallels Desktop 26.5, and the license doesn't let us pass those on. If you have a
> Parallels Desktop license, check its terms before building, and don't publish the result.
> For a ready-made ISO, use a release from [`kernel-6.18-cgroup2`](https://github.com/troyxmccall/boot2docker/tree/kernel-6.18-cgroup2).

### cgroup v2

`/sys/fs/cgroup` is a single cgroup v2 mount, and the v1 cpuset and memory controllers
are not built into the kernel. `docker info` should report `Cgroup Version: 2`. Images
that ship an old systemd (before v247 or so), old JVMs, or anything that reads
v1 paths such as `/sys/fs/cgroup/memory/memory.limit_in_bytes` need updating, or should
stay on `master`.

### Parallels Tools

This branch uses the Linux tools from Parallels Desktop 26.5, taken from the public
Desktop download, instead of the old Boot2Docker archive (19.0.0). They need no kernel
modules, so they don't tie us to a kernel version. We only run them on Parallels 26.

`prltoolsd` mounts the VM's shared folders under `/mnt/psf/<name>`. New Parallels
VMs also share iCloud, Dropbox and mounted volumes by default, with write access. Turn
that off unless you want containers to be able to reach them:

```bash
prlctl set <vm> --shared-cloud off --smart-mount off
```

Folders whose Mac group isn't `staff` (`wheel`, for example) may be read-only in the VM,
because Parallels doesn't pass their group through. `chgrp staff` fixes that.

`docker-machine` itself still looks for the old `prl_fs` module, so it skips mounting
shares at their Mac paths. Use NFS if you need `docker run -v "$HOME/..."` to work.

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

Linux follows the 6.18 longterm series. The updater doesn't touch the Parallels version or
checksum; change both in the Dockerfile when you update Parallels Desktop.
