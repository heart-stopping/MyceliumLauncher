#!/usr/bin/env bash
# Re-exports the patch series from the applied upstream tree.
#
# Usage:
#   - edit files in upstream/, commit them (git -C upstream commit -am ...)
#   - ./refresh.sh              -> regenerates patches/ from UPSTREAM_COMMIT..HEAD
#
# To move to a new upstream base:
#   - set UPSTREAM_COMMIT in upstream.properties
#   - ./apply.sh                (will fail if patches no longer apply cleanly)
#   - fix conflicts inside upstream/, `git -C upstream am --continue`
#   - ./refresh.sh
set -euo pipefail
cd "$(dirname "$0")"
source upstream.properties

# -o is resolved relative to upstream/, hence ../patches; export to a temp dir
# first so patches/ ends up mirroring the series exactly (no stale leftovers)
tmp=$(mktemp -d)
git -C upstream format-patch --binary -o "$tmp" "$UPSTREAM_COMMIT..HEAD"
rm -rf patches
mkdir patches
mv "$tmp"/*.patch patches/
rmdir "$tmp"
