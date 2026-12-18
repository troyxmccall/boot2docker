# boot2docker with Linux 6.18 and cgroup v2

This is one version of [my boot2docker fork](https://github.com/troyxmccall/boot2docker#readme). **Start with the
[main README](https://github.com/troyxmccall/boot2docker#readme)**: it compares the versions and covers installing, sharing files
and the other forks I use.

| | |
|---|---|
| Kernel | 6.18 LTS |
| cgroups | v2 only |
| Parallels Tools | 26.5.0 |
| Parallels shared folders | yes, under `/mnt/psf` |
| Download | none, this branch is source only |

I don't release an ISO from
this branch. For one you can download, see [`kernel-6.18-cgroup2`](https://github.com/troyxmccall/boot2docker/tree/kernel-6.18-cgroup2).

## Should you use it?

Use it if you want a newer long-term kernel and cgroup v2. If some of your containers need
cgroup v1, use [`kernel-6.18`](https://github.com/troyxmccall/boot2docker/tree/kernel-6.18).

## cgroup v2

cgroups are how Linux limits what containers can use. Most current images work with v2.
These may not:

- images with an old systemd (before about v247)
- old Java versions
- anything that reads v1 paths, such as `/sys/fs/cgroup/memory/memory.limit_in_bytes`

Update those images, or use [`master`](https://github.com/troyxmccall/boot2docker) or [`kernel-6.18`](https://github.com/troyxmccall/boot2docker/tree/kernel-6.18). To
check what you have, run `docker info | grep -i cgroup`.

## Parallels Tools

This branch has the unmodified Linux tools from Parallels Desktop 26.5. They don't need kernel
modules, so they work with any kernel here. I've only tested them on Parallels Desktop 26.5.

Folders you share in the VM's settings show up under `/mnt/psf/<name>`, not at their Mac
paths. `docker-machine` doesn't know about that and still prints "Shared folder ... is
unavailable". For `docker run -v "$HOME/..."` to work, use
[NFS](https://github.com/troyxmccall/boot2docker#share-files-with-the-vm).

New Parallels VMs also share iCloud, Dropbox and connected drives, and containers could
write to them. To turn that off:

```bash
prlctl set <vm> --shared-cloud off --smart-mount off
```

If a shared folder is read-only in the VM, check its group on the Mac. Folders that don't
belong to `staff` can be read-only, and `chgrp staff <folder>` fixes that.

## Build it yourself

```bash
git switch kernel-6.18-cgroup2-parallels26
bash build.sh
```

This installs the ISO in your `default` machine and **restarts it**. Set up the builder
first, as described in the [main README](https://github.com/troyxmccall/boot2docker#build-your-own-iso).

`update.sh` keeps this branch on 6.18. To follow another kernel series, change `kernelBase`
in that file. It never changes the Parallels version. Change that and its checksum in the
Dockerfile.
