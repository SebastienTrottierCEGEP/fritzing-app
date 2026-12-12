#!/bin/sh
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
app_dir=$(dirname "$script_dir")
release_dir=$app_dir/release64
parts_dir=$(dirname "$app_dir")/fritzing-parts
image=ghcr.io/sebastientrottiercegep/fritzing-wslg-builder:latest

if [ ! -x "$release_dir/Fritzing" ]; then
    echo "Fritzing executable not found at $release_dir/Fritzing; run docker/build-wslg.sh first." >&2
    exit 1
fi

if [ ! -d "$parts_dir" ]; then
    echo "Fritzing parts repository not found at $parts_dir; clone it beside fritzing-app." >&2
    exit 1
fi

docker run --rm -it \
    --user "$(id -u):$(id -g)" \
    --volume "$app_dir:/workspace/fritzing-app" \
    --volume "$parts_dir:/workspace/fritzing-parts" \
    --volume /tmp/.X11-unix:/tmp/.X11-unix \
    --env DISPLAY="${DISPLAY:-:0}" \
    --env QT_QPA_PLATFORM=xcb \
    --workdir /workspace/fritzing-app \
    "$image" \
    /workspace/fritzing-app/release64/Fritzing --parts /workspace/fritzing-parts
