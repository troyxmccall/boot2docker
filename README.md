# boot2docker

A small Linux ISO that runs Docker in a virtual machine, kept up to date.

The [original boot2docker](https://github.com/boot2docker/boot2docker) was retired in 2020
with Docker 19.03. This is my fork of it, with current Docker and Linux versions. I use it
every day on an Intel Mac with Parallels Desktop and `docker-machine`.

**[Download an ISO](https://github.com/troyxmccall/boot2docker/releases)** ·
[Pick a version](#isos-i-ship) ·
[Install it](#install) ·
[What I run](#what-i-run) ·
[What I don't ship](#isos-i-dont-ship)

## The forks I use

Three of the tools I rely on are no longer updated, so I keep my own forks. They're made
to work together.

| My fork | Forked from | What it does | Why I forked it |
|---|---|---|---|
| **[boot2docker](https://github.com/troyxmccall/boot2docker)** (this repo) | [boot2docker/boot2docker](https://github.com/boot2docker/boot2docker) | the ISO the VM boots from | the original stopped at Docker 19.03 |
| **[docker-machine-parallels](https://github.com/troyxmccall/docker-machine-parallels)** | [Parallels/docker-machine-parallels](https://github.com/Parallels/docker-machine-parallels) | lets `docker-machine` control Parallels | the original can't create VMs on Parallels Desktop 26 |
| **[docker-machine-nfs](https://github.com/troyxmccall/docker-machine-nfs)** | [adlogix/docker-machine-nfs](https://github.com/adlogix/docker-machine-nfs) | shares Mac folders with the VM | the original's mounts go stale on recent macOS |

`docker-machine` itself comes from
[GitLab's fork](https://gitlab.com/gitlab-org/ci-cd/docker-machine), because
[Docker's original](https://github.com/docker/machine) is archived too.

Homebrew installs the original Parallels driver and NFS script, not my forks. Each fork's
README explains how to install it and remove the Homebrew copy.

## ISOs I ship

If you're not sure, use `master`. All four have the same Docker version. They differ in
Linux kernel and in cgroups, the kernel feature Docker uses to limit containers.

| Branch | Kernel | cgroups | Parallels shared folders | Choose it if |
|---|---|---|---|---|
| **`master`** | 6.1 LTS | v1 | yes | you want the safe default |
| [`kernel-6.18`](https://github.com/troyxmccall/boot2docker/tree/kernel-6.18) | 6.18 LTS | v1 | no, use NFS | you want a newer kernel but run older containers |
| [`kernel-6.18-cgroup2`](https://github.com/troyxmccall/boot2docker/tree/kernel-6.18-cgroup2) | 6.18 LTS | v2 | no, use NFS | you want a newer kernel and cgroup v2 |
| [`kernel-7.3`](https://github.com/troyxmccall/boot2docker/tree/kernel-7.3) | 7.3 | v2 | no, use NFS | you want to try the latest kernel |

Releases are named after what's inside: `v29.10.2-linux-6.1.195` has Docker 29.10.2 and
Linux 6.1.195. Names ending in `-cgroup2` come from the `kernel-6.18-cgroup2` branch.

New Docker and kernel versions are checked for daily, and an ISO is released when its
build passes. `kernel-7.3` is temporary: 7.3 isn't a long-term kernel, so that branch ends
when kernel.org stops updating it.

## ISOs I don't ship

**I don't release ISOs with current Parallels Tools (26.x) yet.** Parallels stopped
publishing a boot2docker version of its tools after 19.0.0, so that's what my ISOs have.
Parallels Desktop lists it as outdated, which is expected.

The difference matters for shared folders. The 19.0.0 tools need kernel modules that don't
build on kernels newer than 6.1, and the 26.x tools don't need any.

You can see how I build with the 26.x tools in these branches. They have no ISO to
download, and the Dockerfiles fetch the tools from Parallels:

- [`kernel-7.3-parallels26`](https://github.com/troyxmccall/boot2docker/tree/kernel-7.3-parallels26), the one I run
- [`kernel-6.18-cgroup2-parallels26`](https://github.com/troyxmccall/boot2docker/tree/kernel-6.18-cgroup2-parallels26)

This page used to say the Parallels license doesn't allow sharing the newer tools. That was
wrong: [it allows](https://www.parallels.com/about/legal/eula/) distributing Parallels Tools
for use in Parallels virtual machines.

## What I run

My own machine runs an ISO that isn't on the releases page. I built it from
[`kernel-7.3-parallels26`](https://github.com/troyxmccall/boot2docker/tree/kernel-7.3-parallels26).
The closest one you can download is the `kernel-7.3` release.

| | What I run | `kernel-7.3` release |
|---|---|---|
| Kernel and cgroups | 7.3.9, v2 | the same |
| Docker | 29.10.2 | the same |
| Parallels Tools | 26.5.0 | 19.0.0 |
| [Safer Docker defaults](https://github.com/troyxmccall/boot2docker/tree/kernel-7.3-parallels26#docker-security-defaults) | yes | not yet |
| [Databases shut down cleanly with the VM](https://github.com/troyxmccall/boot2docker/tree/kernel-7.3-parallels26#shutdown) | yes | not yet |

I share files over [NFS](#share-files-with-the-vm), not Parallels shared folders.

<details>
<summary>My hardware, versions and VM settings</summary>

This is all I test on. Other setups may work.

| | |
|---|---|
| Mac | Mac Pro 5,1, Xeon W3690 (6 cores, 12 threads), 48 GB RAM |
| macOS | Sequoia 15.8.4 |
| Parallels Desktop | 26.5.0 (57613), Apple hypervisor |
| Docker CLI / Buildx / Compose | 29.10.2 / 0.39.1 / 5.8.1, from Homebrew |
| docker-machine | 0.16.2-gitlab.72, from Homebrew |
| VM | all CPUs, 16 GB RAM, 120 GB disk, legacy BIOS, headless |
| Network | Shared, virtio. The Mac is `10.211.55.2`, the VM is `10.211.55.3` |
| Time sync | on, with time zone sync off |

I also forward `localhost:5555` on the Mac to Docker's port 2376 in the VM, in the Parallels
Shared network settings. To use Docker that way:

```bash
eval "$(docker-machine env default)"     # sets the TLS certificates
export DOCKER_HOST=tcp://localhost:5555
```

</details>

## Install

You need:

- an **Intel** Mac. The ISO is x86_64 only, so Apple Silicon won't work
- Parallels Desktop **Pro or Business**
- `docker-machine` from GitLab's fork (`brew install docker-machine`)
- [my Parallels driver](https://github.com/troyxmccall/docker-machine-parallels#installation)

### Create a new machine

This uses the latest `master` ISO. For another version, use its link from the
[releases page](https://github.com/troyxmccall/boot2docker/releases).

```bash
docker-machine create --driver=parallels \
  --parallels-cpu-count -1 \
  --parallels-memory 16384 \
  --parallels-disk-size 120000 \
  --parallels-boot2docker-url https://github.com/troyxmccall/boot2docker/releases/latest/download/boot2docker.iso \
  default
```

If this fails with `exit status 255` on Parallels 26, you have the original driver rather
than my fork.

### Update an existing machine

Your containers, images and volumes are on a separate disk, so they survive this. Running
containers stop, so stop any databases with `docker stop` first.

Download an ISO from the [releases page](https://github.com/troyxmccall/boot2docker/releases),
then swap it in:

```bash
docker-machine stop default
cd ~/.docker/machine/machines/default
cp boot2docker.iso boot2docker.iso.bak
cp ~/Downloads/boot2docker.iso boot2docker.iso
docker-machine start default
```

To go back, do the same with `boot2docker.iso.bak`.

## Share files with the VM

I use NFS, which works with every ISO here. Your Mac folders show up in the VM at the same
paths, so `docker run -v "$HOME/projects/foo:/app"` works as you'd expect.

Get [my docker-machine-nfs fork](https://github.com/troyxmccall/docker-machine-nfs#install),
then run:

```bash
docker-machine start default
docker-machine-nfs default --shared-folder="$HOME/projects" --force
```

It asks for your password, sets up the share on the Mac, restarts the VM and checks that
it worked. The folders are mounted again each time the VM starts. To check it yourself:

```bash
docker-machine ssh default 'mount | grep nfs'
```

<details>
<summary>What it changes</summary>

| | |
|---|---|
| `/etc/exports` on the Mac | `"/System/Volumes/Data$HOME/projects" 10.211.55.3 -alldirs -mapall=<your uid>:<your gid>` |
| `/var/lib/boot2docker/bootlocal.sh` in the VM | mounts the folders at every boot. It's overwritten each time you run the script |
| Mount options | `noacl,async,nolock,tcp,nfsvers=3` |

I also have `nfs.server.mount.require_resv_port = 0` in `/etc/nfs.conf`. The script doesn't
set that for Parallels.

</details>

### If something breaks

| Problem | Fix |
|---|---|
| The folders are missing | The VM's IP address may have changed. Run the script again with `--force` |
| The folders stop responding | Give `nfsd` Full Disk Access in System Settings > Privacy & Security, then run `sudo nfsd restart` |
| My changes to `bootlocal.sh` are gone | The script overwrites that file. Add them again after running it |
| Composer says "Could not delete ..." | Alpine's `rm` skips files over NFS. Run `apk add --no-cache coreutils` in the container, or delete `vendor` on the Mac |

## Build your own ISO

You only need this if you want to change something. `build.sh` builds the ISO, installs it
in your `default` machine and **restarts that machine**, so running containers will stop.

It needs a builder called `local-buildkit`, which uses Google's DNS servers. Create it once,
from a Docker context named `local-buildkit-context` that points at your Docker:

```bash
docker buildx create --name local-buildkit --node local-buildkit0 --driver docker-container --buildkitd-config ./buildkitd.toml local-buildkit-context
```

Then build:

```bash
bash build.sh
```

To build another version, switch branch first, for example `git switch kernel-6.18`.

### Update the versions

`update.sh` looks up new versions and writes them to the Dockerfile. It doesn't build
anything or touch your VM. To update everything:

```bash
docker run -it --rm --dns 8.8.8.8 --dns 8.8.4.4 -v "$(pwd)":/workdir debian:trixie bash -c "apt-get update && apt-get install -y ca-certificates wget jq git && cd /workdir && bash update.sh"
```

Add `--docker-only` after `update.sh` to update only Docker, or `--kernel-docker` for
Docker and the kernel.

<details>
<summary>What it will and won't update</summary>

- Docker stays within the major version set in `update.sh`.
- The kernel stays on 6.1, because the Parallels 19.0.0 modules don't build on newer ones.
  kernel.org plans to support 6.1 until December 2027.
- Parallels Tools never change.
- If VirtualBox's download site is down, it tries Oracle's other server, then keeps the
  current VirtualBox version.
- If any other lookup fails, it stops and leaves the Dockerfile as it was.

</details>
