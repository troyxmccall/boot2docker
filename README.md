# boot2docker with Linux 7.3 and cgroup v2

This is one version of [my boot2docker fork](https://github.com/troyxmccall/boot2docker#readme). **Start with the
[main README](https://github.com/troyxmccall/boot2docker#readme)**: it compares the versions and covers installing, sharing files
and the other forks I use.

| | |
|---|---|
| Kernel | 7.3 |
| cgroups | v2 only |
| Parallels Tools | 26.5.0 |
| Parallels shared folders | yes, under `/mnt/psf` |
| Download | the newest `v<docker>-linux-7.3.x` on the [releases page](https://github.com/troyxmccall/boot2docker/releases) |

## Should you use it?

Use it to try the latest kernel. 7.3 isn't a long-term kernel, so kernel.org stops updating
it soon after 7.4 is out, and this branch ends then. For something that lasts longer, use
[`master`](https://github.com/troyxmccall/boot2docker) or [`kernel-6.18-cgroup2`](https://github.com/troyxmccall/boot2docker/tree/kernel-6.18-cgroup2).

## cgroup v2

cgroups are how Linux limits what containers can use. Most current images work with v2.
These may not:

- images with an old systemd (before about v247)
- old Java versions
- anything that reads v1 paths, such as `/sys/fs/cgroup/memory/memory.limit_in_bytes`

Update those images, or use [`master`](https://github.com/troyxmccall/boot2docker) or [`kernel-6.18`](https://github.com/troyxmccall/boot2docker/tree/kernel-6.18). To
check what you have, run `docker info | grep -i cgroup`.

## Parallels Tools

This ISO has the unmodified Linux tools from Parallels Desktop 26.5. They don't need kernel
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

## Docker security defaults

The ISO's `/etc/docker/daemon.json` ([`files/daemon.json`](files/daemon.json)) sets:

| Setting | Effect |
|---|---|
| `icc: false` | containers on the default `bridge` can't reach each other. Compose and other user-defined networks still work |
| `no-new-privileges: true` | `sudo`, `su` and other setuid programs can't gain root inside a container |
| `live-restore: true` | containers keep running while `dockerd` restarts. It doesn't work with Swarm |
| `userland-proxy: false` | published ports use iptables only, without a `docker-proxy` process each |
| `log-opts` | at most 3 log files of 10 MB per container |

`no-new-privileges` and the log limits only apply to new containers, so recreate existing
ones to pick them up.

`userns-remap` is off, because it breaks common setups: existing images, containers and
volumes disappear from view, containers can't use `/var/run/docker.sock` (Traefik,
Portainer) or write to NFS folders owned by your Mac user, and `--privileged` containers
such as BuildKit need `--userns=host`. To turn it on for a new machine, add
`EXTRA_ARGS="$EXTRA_ARGS --userns-remap=default"` to the end of
`/var/lib/boot2docker/profile` and restart Docker.

Remote access follows [Docker's guide](https://docs.docker.com/engine/security/protect-access/):
port 2376 only accepts clients with a certificate from the machine's CA, and private keys
in the VM are readable by root only. Don't set `DOCKER_TLS=no`, which opens port 2375 to
anyone who can reach the VM. Anyone with `key.pem` has root on the VM, so guard it.

## Shutdown

Powering off or rebooting the VM stops containers properly first (`/etc/init.d/docker
shutdown`, run from `/etc/inittab`), so databases can close cleanly. Containers get their
normal stop timeout, which is 10 seconds unless you set `stop_grace_period` in Compose or
`--stop-timeout`, up to 100 seconds in total because Parallels cuts the power after 120.
Restart policies still apply at the next boot.

## Hyper-V Dynamic Memory

On Hyper-V, the VM can give unused memory back to Windows and take more when it needs it.
I can't test this myself, because I don't have a Hyper-V host.

## Build it yourself

```bash
git switch kernel-7.3
bash build.sh
```

This installs the ISO in your `default` machine and **restarts it**. Set up the builder
first, as described in the [main README](https://github.com/troyxmccall/boot2docker#build-your-own-iso).

`update.sh` keeps this branch on 7.3. To follow another kernel series, change `kernelBase`
in that file. It never changes the Parallels version. Change that and its checksum in the
Dockerfile.
