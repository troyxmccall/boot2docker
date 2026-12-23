#!/bin/bash
# get-iso.sh: pick one of my released ISOs and install it in a docker-machine VM
set -euo pipefail

repo=troyxmccall/boot2docker
store="${MACHINE_STORAGE_PATH:-$HOME/.docker/machine}/machines"

usage() {
    cat <<USAGE
Usage: $0 [options] [release]

Shows my released ISOs, checks the one you pick, and installs it in a docker-machine VM.
Give a release, such as v29.10.2-linux-6.1.196-r2, to skip the menu.

  --hardened       with a release: take boot2docker-hardened.iso
  --all            show every release, not only the newest of each kernel
  --list           show the ISOs and exit
  --download-only  save the ISO in this folder and don't install it
  --machine NAME   the VM to install it in (default: default)
  --yes            don't ask before restarting the VM
USAGE
}
die() { echo >&2 "error: $*"; exit 1; }

machine=default all=false list=false download=false yes=false iso=boot2docker.iso want=
while [ $# -gt 0 ]; do
    case "$1" in
        --hardened) iso=boot2docker-hardened.iso ;;
        --all) all=true ;;
        --list) list=true ;;
        --download-only) download=true ;;
        --yes) yes=true ;;
        --machine) [ $# -gt 1 ] || die "--machine needs a name"; machine="$2"; shift ;;
        -h | --help) usage; exit ;;
        -*) usage >&2; exit 2 ;;
        *) [ -z "$want" ] || { usage >&2; exit 2; }; want="$1" ;;
    esac
    shift
done
[[ $machine =~ ^[A-Za-z0-9][A-Za-z0-9.-]*$ ]] || die "'$machine' isn't a valid machine name"
[ -n "$want" ] || [ "$iso" = boot2docker.iso ] || die "--hardened needs a release. Without one, pick it from the menu"
for cmd in curl jq shasum; do
    command -v "$cmd" >/dev/null || die "$cmd is not installed"
done

# one line per ISO: release, file, sha256, kernel, cgroups, settings, date, URL
# -q: ignore ~/.curlrc
releases="$(curl -q -fsSL --retry 3 "https://api.github.com/repos/$repo/releases?per_page=100")" ||
    die "couldn't get the list of releases from GitHub"
isos="$(jq -r --argjson all "$all" --arg want "$want" '
    [ .[] | select(.draft | not)
      | (.tag_name | capture("-linux-(?<v>[0-9.]+)(?<c>-cgroup2)?") // {v: "?", c: null}) as $k
      | . + { kernel: $k.v,
              cgroups: (if $k.v == "?" then "?" elif $k.c or ($k.v | split(".")[0] | tonumber) >= 7 then "v2" else "v1" end),
              line: (($k.v | split(".")[0:2] | join(".")) + ($k.c // "")) } ]
    | if $want != "" then map(select(.tag_name == $want))
      elif $all then sort_by(.published_at) | reverse
      else map(select(.prerelease == false and .kernel != "?"))
           | group_by(.line) | map(max_by(.published_at)) | sort_by(.kernel | split(".") | map(tonumber)) end
    | .[] | (any(.assets[]; .name == "boot2docker-hardened.iso")) as $pair
    | . as $r | .assets | sort_by(.name) | reverse | .[]
    | select(.name == "boot2docker.iso" or .name == "boot2docker-hardened.iso")
    | select((.digest // "") | startswith("sha256:"))
    | [ $r.tag_name, .name, (.digest | ltrimstr("sha256:")), $r.kernel, $r.cgroups,
        (if .name == "boot2docker-hardened.iso" then "hardened" elif $pair then "normal" else "see notes" end),
        $r.published_at[0:10], .browser_download_url ] | @tsv' <<<"$releases")" ||
    die "couldn't read the list of releases"
[ -n "$isos" ] || die "no ISO with a checksum found${want:+ for $want}"

dir="$store/$machine"
current=
[ ! -f "$dir/boot2docker.iso" ] || current="$(shasum -a 256 "$dir/boot2docker.iso" | cut -d' ' -f1)"

if [ -n "$want" ]; then
    pick="$(awk -F'\t' -v f="$iso" '$2 == f' <<<"$isos")"
    [ -n "$pick" ] || die "$want has no $iso"
else
    awk -F'\t' -v now="$current" -v m="$machine" '
        BEGIN { printf "%3s  %-9s %-8s %-10s %-11s %s\n", "", "Kernel", "cgroups", "Settings", "Released", "Release" }
        { printf "%3d  %-9s %-8s %-10s %-11s %s%s\n", NR, $4, $5, $6, $7, $1, ($3 == now ? "  <- in " m : "") }' <<<"$isos"
    if [ -n "$current" ] && ! cut -f3 <<<"$isos" | grep -qx "$current"; then
        echo
        echo "The ISO in '$machine' isn't in this list."
    fi
    ! $list || exit 0
    count="$(wc -l <<<"$isos" | tr -d ' ')"
    echo
    while :; do
        read -r -p "Which one? [1-$count, or q to quit] " n || { echo; exit 1; }
        case "$n" in q | Q) exit 0 ;; esac
        [[ $n =~ ^[1-9][0-9]{0,3}$ ]] && [ "$n" -le "$count" ] && break
        echo "Type a number from 1 to $count."
    done
    pick="$(sed -n "${n}p" <<<"$isos")"
fi
IFS=$'\t' read -r tag iso sha _ _ _ _ url <<<"$pick"

if $list; then
    cut -f1,2,4-7 <<<"$pick"
    exit 0
fi

if ! $download; then
    command -v docker-machine >/dev/null || die "docker-machine is not installed. Use --download-only to just get the ISO"
    if [ ! -f "$dir/boot2docker.iso" ]; then
        echo >&2 "There's no docker-machine VM called '$machine'. To create one with this ISO, add your usual options to:"
        echo >&2 "  docker-machine create --driver=parallels --parallels-boot2docker-url $url $machine"
        exit 1
    fi
    if [ "$sha" = "$current" ]; then
        echo "'$machine' already has $iso from $tag."
        exit 0
    fi
fi

# the download sits beside its destination, so the final move can't leave half an ISO
if $download; then
    out="$PWD/${iso%.iso}-$tag.iso"
    [ ! -e "$out" ] || die "$out already exists"
else
    out="$dir/boot2docker.iso"
fi
tmp="$(mktemp "$out.XXXXXX")"
trap 'rm -f "$tmp"' EXIT
echo "Downloading $iso from $tag"
curl -q -fL --retry 3 --progress-bar -o "$tmp" "$url" || die "the download failed"
[ "$(shasum -a 256 "$tmp" | cut -d' ' -f1)" = "$sha" ] || die "the ISO doesn't match its checksum, so I deleted it"
echo "Checksum OK"

if $download; then
    chmod 644 "$tmp"
    mv "$tmp" "$out"
    echo "Saved $out"
    exit 0
fi

state="$(docker-machine status "$machine")" || die "couldn't get the state of '$machine'"
case "$state" in
    Running)
        running="$(docker-machine ssh "$machine" docker ps -q </dev/null | wc -l | tr -d ' ')" || running='?'
        echo "'$machine' will restart, which stops its running containers ($running). Images and volumes are kept."
        ;;
    Stopped) echo "'$machine' is off, and stays off." ;;
    *) die "'$machine' is $state. Start or stop it first" ;;
esac
if ! $yes; then
    read -r -p "Install it in '$machine'? [y/N] " answer || answer=
    case "$answer" in y | Y | yes) ;; *) echo "Nothing changed."; exit 1 ;; esac
fi

[ "$state" = Stopped ] || docker-machine stop "$machine"
[ "$(docker-machine status "$machine")" = Stopped ] || die "'$machine' didn't stop, so I didn't change its ISO"
mv -f "$out" "$out.previous"
mv "$tmp" "$out"
undo="mv '$out.previous' '$out'"
[ "$state" = Stopped ] || undo="docker-machine stop $machine; $undo; docker-machine start $machine"
undo="To go back: $undo"
if [ "$state" = Running ] && ! docker-machine start "$machine"; then
    echo >&2 "$undo"
    die "'$machine' didn't start with the new ISO"
fi
echo "'$machine' now has $iso from $tag."
echo "$undo"
