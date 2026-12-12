#!/bin/sh
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
app_dir=$(dirname "$script_dir")
release_dir=$app_dir/release64
image=ghcr.io/sebastientrottiercegep/fritzing-wslg-builder:latest

mkdir -p "$release_dir"

if [ "${1:-}" = "--build-image" ]; then
    docker build \
        --file "$script_dir/Dockerfile.wslg" \
        --tag "$image" \
        "$app_dir"
elif [ "$#" -eq 0 ]; then
    docker pull "$image"
else
    echo "Usage: $0 [--build-image]" >&2
    exit 2
fi

docker run --rm \
    --user "$(id -u):$(id -g)" \
    --volume "$app_dir:/workspace/fritzing-app" \
    --workdir /workspace/fritzing-app \
    "$image" \
    sh -c '
        set -e
        qmake -o /workspace/fritzing-app/release64/Makefile phoenix.pro CONFIG+=release \
            DESTDIR=/workspace/fritzing-app/release64 \
            OBJECTS_DIR=/workspace/fritzing-app/release64/obj \
            MOC_DIR=/workspace/fritzing-app/release64/moc \
            RCC_DIR=/workspace/fritzing-app/release64/rcc \
            UI_DIR=/workspace/fritzing-app/release64/ui
        make -C /workspace/fritzing-app/release64 -f Makefile.Release -j"$(nproc)"
    '
