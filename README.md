# boot2docker with Linux 6.18

This is one version of [my boot2docker fork](https://github.com/troyxmccall/boot2docker#readme). **Start with the
[main README](https://github.com/troyxmccall/boot2docker#readme)**: it compares the versions and covers installing, sharing files
and the other forks I use.

| | |
|---|---|
| Kernel | 6.18 LTS |
| cgroups | v1 |
| Parallels Tools | 19.0.0 |
| Parallels shared folders | no, use [NFS](https://github.com/troyxmccall/boot2docker#share-files-with-the-vm) |
| Download | the newest `v<docker>-linux-6.18.x` on the [releases page](https://github.com/troyxmccall/boot2docker/releases) |

## Should you use it?

Use it if you want a newer long-term kernel but still run containers that need cgroup v1.
If yours all work with cgroup v2, use
[`kernel-6.18-cgroup2`](https://github.com/troyxmccall/boot2docker/tree/kernel-6.18-cgroup2).

Parallels shared folders don't work here. The module they need doesn't build on kernels
newer than 6.1, so `docker-machine` prints "Shared folder ... is unavailable" when it
starts. Share files over [NFS](https://github.com/troyxmccall/boot2docker#share-files-with-the-vm), or use [`master`](https://github.com/troyxmccall/boot2docker).

## Build it yourself

```bash
git switch kernel-6.18
bash build.sh
```

This installs the ISO in your `default` machine and **restarts it**. Set up the builder
first, as described in the [main README](https://github.com/troyxmccall/boot2docker#build-your-own-iso).

`update.sh` keeps this branch on 6.18. To follow another kernel series, change `kernelBase`
in that file.
