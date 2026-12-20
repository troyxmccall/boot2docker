# FAQ

For installing, updating and sharing files, see the [README](https://github.com/troyxmccall/boot2docker#readme).

## How do I get into the VM?

```bash
docker-machine ssh default
```

To become root in there, run `sudo -s`.

## What's kept when the VM restarts?

Only these two folders, which are on the VM's disk:

- `/var/lib/docker`: your images, containers and volumes
- `/var/lib/boot2docker`: settings, certificates and startup scripts

Everything else is loaded fresh from the ISO at every boot, so edits to files such as
`/etc/docker/daemon.json` are lost.

## How do I change Docker's settings for good?

Add them to `/var/lib/boot2docker/profile`. For example, to use another DNS server for
containers:

```bash
EXTRA_ARGS="$EXTRA_ARGS --dns 192.168.1.2"
```

Then restart Docker with `sudo /etc/init.d/docker restart`. A setting that's already in
`/etc/docker/daemon.json` can't also go here: Docker won't start if it finds it in both.
That mostly matters for the [hardened ISO](https://github.com/troyxmccall/boot2docker#normal-or-hardened), which
sets several. To undo one of those, use the normal ISO and add the others here.

## How do I run something at every boot?

Put it in one of these scripts in `/var/lib/boot2docker`:

| Script | Runs |
|---|---|
| `bootsync.sh` | before Docker starts. The boot waits for it to finish |
| `bootlocal.sh` | at the end of the boot |

[docker-machine-nfs](https://github.com/troyxmccall/docker-machine-nfs) writes its own
`bootlocal.sh` and replaces yours each time you run it.

## Docker says my client is too old or too new

The Docker command on your Mac and the one in the VM are too far apart. Update both: the
Mac with `brew upgrade docker`, and the VM with a
[newer ISO](https://github.com/troyxmccall/boot2docker#update-an-existing-machine). To compare them, run `docker version`.

## SSH complains about the host key

The VM has a new key, usually because you recreated it. Remove the old one with the address
from `docker-machine ip default`:

```bash
ssh-keygen -R "$(docker-machine ip default)"
```

## Which disk does it use?

It looks for a partition labelled `boot2docker-data`. If there isn't one, it sets up the
first empty, unpartitioned disk it finds.

## What is it based on?

[Tiny Core Linux](http://tinycorelinux.net), a very small Linux that runs from memory.
