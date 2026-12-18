# boot2docker

A maintained fork of [boot2docker](https://github.com/boot2docker/boot2docker), which
was retired upstream. It's a small Tiny Core Linux ISO that runs Docker in a VM. I run
it with `docker-machine` and Parallels Desktop on an Intel Mac.

## What I run, ship and can't ship

| | Kernel | cgroups | Parallels Tools | Where to get it |
|---|---|---|---|---|
| **What I run** | 7.3 | v2 | 26.5.0 | build it yourself from [`kernel-7.3-parallels26`](https://github.com/troyxmccall/boot2docker/tree/kernel-7.3-parallels26) |
| **What I ship** | 6.1, 6.18 or 7.3 | v1 or v2 | 19.0.0 | [releases page](https://github.com/troyxmccall/boot2docker/releases) |
| **What I can't ship** | any | any | 26.x | nowhere as an ISO, only as source |

So the ISO on my own machine isn't one you can download. The closest release is
`v<docker>-linux-7.3.x`.

## What I run

My `default` machine runs an ISO I built from
[`kernel-7.3-parallels26`](https://github.com/troyxmccall/boot2docker/tree/kernel-7.3-parallels26):

- Linux 7.3.9 with cgroup v2 only, and Docker 29.10.2
- Parallels Tools 26.5.0, which match my Parallels Desktop and need no kernel modules
- [Docker security defaults](https://github.com/troyxmccall/boot2docker/tree/kernel-7.3-parallels26#docker-security-defaults),
  such as `no-new-privileges` and log size limits
- a [shutdown](https://github.com/troyxmccall/boot2docker/tree/kernel-7.3-parallels26#shutdown) that gives
  containers time to stop, so databases close cleanly

The security defaults and the shutdown change aren't in the released ISOs yet. Nothing
about them depends on Parallels, so that's only because I haven't released them.

I share files over [NFS](#sharing-files-over-nfs), not Parallels shared folders. The rest
of my hardware and settings are under [My setup](#my-setup).

## ISOs I ship

Each branch has its own ISO on the [releases page](https://github.com/troyxmccall/boot2docker/releases).
They all contain the same Docker version and differ in kernel and cgroup version.

| Branch | Kernel | cgroups | Parallels shared folders | Release tag | Use it for |
|---|---|---|---|---|---|
| `master` | 6.1 LTS | v1 | yes | `v<docker>-linux-6.1.x` | everything, this is the default |
| [`kernel-6.18`](https://github.com/troyxmccall/boot2docker/tree/kernel-6.18) | 6.18 LTS | v1 | **no** | `v<docker>-linux-6.18.x` | a newer kernel, with older containers |
| [`kernel-6.18-cgroup2`](https://github.com/troyxmccall/boot2docker/tree/kernel-6.18-cgroup2) | 6.18 LTS | v2 | **no** | `v<docker>-linux-6.18.x-cgroup2` | a newer kernel and cgroup v2 |
| [`kernel-7.3`](https://github.com/troyxmccall/boot2docker/tree/kernel-7.3) | 7.3 stable | v2 | **no** | `v<docker>-linux-7.3.x` | trying the latest kernel |

A daily job picks up new kernel and Docker versions on every branch, and a new ISO is
released when the build passes. 7.3 isn't a longterm kernel, so that branch only lasts
until kernel.org drops 7.3, soon after 7.4 is out.

All of them include Parallels Tools `19.0.0-54570`, the last version Parallels published
for Boot2Docker. Parallels Desktop lists these tools as outdated, which is expected.

## ISOs I can't ship

**I can't release an ISO with current Parallels Tools (26.x).** Parallels no longer
publishes a Boot2Docker version of the tools. The current ones only come inside Parallels
Desktop, and its license doesn't let me pass them on to other people. That also rules out
attaching them to a release or a CI build.

This matters because the 26.x tools don't need kernel modules, so shared folders work on
6.18 and 7.3 with them. I've tested that, but only in my own builds. Without them:

- on 6.18 and 7.3, share files over [NFS](#sharing-files-over-nfs)
- if you need Parallels shared folders, use the 6.1 ISO from `master`

The source for those builds is public, without ISOs:

- [`kernel-7.3-parallels26`](https://github.com/troyxmccall/boot2docker/tree/kernel-7.3-parallels26), which also has Docker security defaults and a clean container shutdown
- [`kernel-6.18-cgroup2-parallels26`](https://github.com/troyxmccall/boot2docker/tree/kernel-6.18-cgroup2-parallels26)

The Dockerfiles there download the tools from Parallels; the tools aren't in this repo. CI
doesn't build these branches, and the daily updates skip them.

If you have a Parallels Desktop license, check its terms before building an ISO with your
own copy of the tools, and don't publish the result. Please don't open pull requests that
add these tools to a release.

## Choosing a branch

`master` stays on 6.1 because the last Boot2Docker tools Parallels published
(`19.0.0-54570`) don't build on newer kernels. kernel.org plans to support 6.1 until
December 2027.

To build another branch's ISO instead, for example 6.18:

```bash
git switch kernel-6.18
bash build.sh
```

Only do this if you share files over NFS (see below). To go back, switch to `master` and
build again.

## Build and install

`build.sh` builds the ISO, copies it into the `default` machine and restarts it, so any
running containers will stop.

```bash
bash build.sh
```

It uses a builder called `local-buildkit`, set up to use Google Public DNS. Create it
once, from a Docker context named `local-buildkit-context` that points at your Docker
daemon:

```bash
docker buildx create --name local-buildkit --node local-buildkit0 --driver docker-container --buildkitd-config ./buildkitd.toml local-buildkit-context
```

Or download an ISO from the [releases page](https://github.com/troyxmccall/boot2docker/releases).

## My setup

This is what I build and run on. Other versions may work, but I don't test them.

### Host

| | |
|---|---|
| Mac | Mac Pro 5,1, Xeon W3690 (6 cores, 12 threads), 48 GB RAM |
| macOS | Sequoia 15.8.4 |
| Docker CLI / Buildx / Compose | 29.10.2 / 0.39.1 / 5.8.1, from Homebrew |
| docker-machine | 0.16.2-gitlab.72, from Homebrew ([GitLab's fork](https://gitlab.com/gitlab-org/ci-cd/docker-machine)) |
| Parallels driver | 2.0.1, built from [my fork](https://github.com/troyxmccall/docker-machine-parallels) |
| docker-machine-nfs | run from a checkout of [my fork](https://github.com/troyxmccall/docker-machine-nfs) |

The ISO is x86_64 only, and the Parallels driver doesn't support Apple Silicon.

### Parallels

| | |
|---|---|
| Parallels Desktop | 26.5.0 (57613). The driver needs the Pro or Business edition |
| Hypervisor | Apple |
| VM | all CPUs, 16 GB RAM, 120 GB disk, legacy BIOS, headless |
| Network | Shared, virtio. The Mac is `10.211.55.2`, the VM is `10.211.55.3` |
| Time sync | on, with time zone sync off |
| Guest tools | 26.5.0-57613, from [my own build](#what-i-run). The released ISOs have 19.0.0-54570 |

I also forward ports from the Mac to the VM in the Parallels Shared network settings.
`localhost:5555` goes to Docker's port 2376, so this works from the Mac:

```bash
eval "$(docker-machine env default)"     # sets the TLS certificates
export DOCKER_HOST=tcp://localhost:5555
```

### Parallels driver

I use my own build of `docker-machine-driver-parallels`. It behaves the same as
upstream 2.0.1, but is built with a current Go and newer dependencies. Install it as
`/usr/local/bin/docker-machine-driver-parallels`, and check that Homebrew's
`docker-machine-parallels` hasn't replaced it:

```bash
go version -m /usr/local/bin/docker-machine-driver-parallels | head -3
```

Mine shows a recent Go version and a `v2.0.0-2024...` module version.

> **Don't delete your `default` machine on Parallels 26.** Parallels 26.5 doesn't
> accept the `boot2docker` VM type that the driver asks for, so `docker-machine create` fails with
> `exit status 255`. Existing machines still start, stop and take new ISOs.

On a Parallels version that still has that VM type, create the machine with:

```bash
docker-machine create --driver=parallels \
  --parallels-cpu-count -1 \
  --parallels-memory 16384 \
  --parallels-disk-size 120000 \
  --parallels-boot2docker-url https://github.com/troyxmccall/boot2docker/releases/download/v29.9.2/boot2docker.iso \
  default
```

## Sharing files over NFS

I share folders with NFS rather than Parallels shared folders. It doesn't depend on the
Parallels kernel modules, so it works on every branch.

The Mac is the NFS server and the VM mounts the folders at the same paths, so
`docker run -v "$HOME/projects/foo:/app"` works as you'd expect. Set it up with:

```bash
docker-machine start default
~/projects/docker-machine-nfs/docker-machine-nfs.sh default \
  --shared-folder="$HOME/projects" \
  --keepalive-seconds=240 \
  --force
```

It asks for your password, then:

1. adds the folders to `/etc/exports` on the Mac and restarts `nfsd`
2. writes `/var/lib/boot2docker/bootlocal.sh` in the VM, which mounts them on every boot
3. restarts the VM and checks the mounts

Use my fork, not Homebrew's `docker-machine-nfs`. Mine adds the keepalive, which stops
mounts going stale when idle on Sequoia.

What ends up configured:

| | |
|---|---|
| `/etc/exports` | `"/System/Volumes/Data$HOME/projects" 10.211.55.3 -alldirs -mapall=<your uid>:<your gid>` |
| `/etc/nfs.conf` | `nfs.server.mount.require_resv_port = 0`. The script doesn't set this for Parallels |
| Mount options | `noacl,async,nolock,tcp,nfsvers=3` |

Check that it worked:

```bash
docker-machine ssh default 'uname -r; mount | grep nfs'
```

### If something breaks

- **Mounts are missing.** The export only allows the VM's IP. If that changed, run the
  script again with `--force`.
- **Mounts go stale.** Give `nfsd` Full Disk Access in System Settings > Privacy &
  Security, then run `sudo nfsd restart`.
- **Your own `bootlocal.sh` changes disappeared.** The script overwrites that file.
- **Composer says "Could not delete ...".** BusyBox `rm`, which Alpine images use, skips
  files when deleting over NFS. Run `apk add --no-cache coreutils` in the container first,
  or delete `vendor` on the Mac. On 6.18
  even folders with about 20 files can trigger it.

## Updating dependencies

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

The updater stays on the 6.1 kernel series and leaves the Parallels tools version alone.
