# boot2docker with Linux 7.3 and cgroup v2

This is one version of [my boot2docker fork](https://github.com/troyxmccall/boot2docker#readme). **Start with the
[main README](https://github.com/troyxmccall/boot2docker#readme)**: it compares the versions and covers installing, sharing files
and the other forks I use.

| | |
|---|---|
| Kernel | 7.3 |
| cgroups | v2 only |
| Parallels Tools | 19.0.0 |
| Parallels shared folders | no, use [NFS](https://github.com/troyxmccall/boot2docker#share-files-with-the-vm) |
| Download | the newest `v<docker>-linux-7.3.x` on the [releases page](https://github.com/troyxmccall/boot2docker/releases) |

## Should you use it?

Use it to try the latest kernel. 7.3 isn't a long-term kernel, so kernel.org stops updating
it soon after 7.4 is out, and this branch ends then. For something that lasts longer, use
[`master`](https://github.com/troyxmccall/boot2docker) or [`kernel-6.18-cgroup2`](https://github.com/troyxmccall/boot2docker/tree/kernel-6.18-cgroup2).

Parallels shared folders don't work here. The module they need doesn't build on kernels
newer than 6.1, so `docker-machine` prints "Shared folder ... is unavailable" when it
starts. Share files over [NFS](https://github.com/troyxmccall/boot2docker#share-files-with-the-vm), or use [`master`](https://github.com/troyxmccall/boot2docker).

## cgroup v2

cgroups are how Linux limits what containers can use. Most current images work with v2.
These may not:

- images with an old systemd (before about v247)
- old Java versions
- anything that reads v1 paths, such as `/sys/fs/cgroup/memory/memory.limit_in_bytes`

Update those images, or use [`master`](https://github.com/troyxmccall/boot2docker) or [`kernel-6.18`](https://github.com/troyxmccall/boot2docker/tree/kernel-6.18). To
check what you have, run `docker info | grep -i cgroup`.

## Build it yourself

```bash
git switch kernel-7.3
bash build.sh
```

This installs the ISO in your `default` machine and **restarts it**. Set up the builder
first, as described in the [main README](https://github.com/troyxmccall/boot2docker#build-your-own-iso).

`update.sh` keeps this branch on 7.3. To follow another kernel series, change `kernelBase`
in that file.
