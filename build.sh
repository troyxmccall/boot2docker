#!/bin/bash
# build.sh [--hardened]: build both ISOs, then install one of them in the default machine

case "$#:$1" in
    0:) iso=boot2docker.iso ;;
    1:--hardened) iso=boot2docker-hardened.iso ;;
    *)
        echo >&2 "Usage: $0 [--hardened]"
        exit 2
        ;;
esac

docker buildx build --builder local-buildkit --load -t boot2docker .
if [ $? -ne 0 ]; then
    echo "Docker build failed. Stopping the script."
    exit 1
fi

for i in boot2docker.iso boot2docker-hardened.iso; do
    docker run --rm boot2docker cat "/tmp/$i" > "$i" || exit 1
done
# stop our machine
docker-machine stop default
# copy our new iso
cp "$iso" ~/.docker/machine/machines/default/boot2docker.iso
# start back up
docker-machine start default
