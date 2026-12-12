#!/bin/sh
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
app_dir=$(dirname "$script_dir")
release_dir=$app_dir/release64

mkdir -p "$release_dir"

docker build \
    --file "$script_dir/Dockerfile.wslg" \
    --tag fritzing/wslg-builder \
    "$app_dir"

docker run --rm \
    --user "$(id -u):$(id -g)" \
    --volume "$app_dir:/workspace/fritzing-app" \
    --workdir /workspace/fritzing-app \
    fritzing/wslg-builder \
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
