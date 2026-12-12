# Build Fritzing in Docker on WSLg

This builds the Linux x86_64 application in a container on Windows 11 with
WSL2 and Docker Desktop's WSL integration enabled. WSLg is only needed to run
the graphical application; the build itself does not need a display. This
does not produce a Windows executable.

The image uses Ubuntu 24.04 and Qt 6.8.3. It builds QuaZip 1.4 against that Qt
version and uses Ubuntu's development packages for Boost, libgit2, ngspice,
polyclipping, and BZip2. It downloads the header-only svgpp 1.3.1 source.
These versions satisfy the current project configuration and its expected
dependency layout.

## Build

From a WSL2 terminal, clone both repositories next to each other:

```sh
git clone https://github.com/fritzing/fritzing-app.git
git clone https://github.com/fritzing/fritzing-parts.git
cd fritzing-app
sh docker/build-wslg.sh
```

The first build downloads the container image and Qt and may take a while.
The executable and build files are written to `./release64` inside the
`fritzing-app` checkout on the WSL filesystem. The source tree and generated
build files stay under `fritzing-app`.

## Run with WSLg

Run this from the `fritzing-app` directory in the same WSL2 terminal:

```sh
sh docker/run-wslg.sh
```

Fritzing creates `parts.db` in the parts checkout on first launch, so the
script mounts `fritzing-parts` as writable.

Keep the source and build directories on the WSL Linux filesystem rather than
under `/mnt/c` for better build performance. Rebuild the image after changing
the Qt or system dependency versions in `Dockerfile.wslg`.
