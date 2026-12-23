#!/usr/bin/env bash
# Applies the patches (if not already done) and builds Prism Launcher.
# Assumes Prism's build dependencies are installed on the host (Qt 6.8+,
# CMake, Ninja, extra-cmake-modules, cmark, tomlplusplus, libarchive,
# libqrencode, zlib, etc.).
set -euo pipefail
cd "$(dirname "$0")"

./apply.sh

version_tag="${MYCELIUM_VERSION:-$(git describe --tags --exact-match 2>/dev/null || true)}"
cmake -S upstream -B upstream/build -G Ninja \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_INSTALL_PREFIX="$PWD/out" \
	-DLauncher_QT_VERSION_MAJOR=6 \
	-DLauncher_VERSION_TAG="$version_tag"
cmake --build upstream/build --parallel
cmake --install upstream/build
echo
ls -la out/bin/
