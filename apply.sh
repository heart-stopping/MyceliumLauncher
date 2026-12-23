#!/usr/bin/env bash
# Clones upstream at the pinned commit and applies the patch series.
# Idempotent: always resets upstream/ to the pin, then re-applies.
set -euo pipefail
cd "$(dirname "$0")"
source upstream.properties

if [ ! -d upstream/.git ]; then
	git clone "$UPSTREAM_REPO" upstream
elif ! git -C upstream cat-file -e "$UPSTREAM_COMMIT^{commit}" 2>/dev/null || \
	{ [ -n "${UPSTREAM_TAG:-}" ] && ! git -C upstream rev-parse --verify --quiet "refs/tags/$UPSTREAM_TAG^{commit}" >/dev/null; }; then
	git -C upstream fetch origin --tags --quiet
fi

# local identity fallback so `git am` can commit
git -C upstream config user.name >/dev/null 2>&1 || git -C upstream config user.name "atcraft"
git -C upstream config user.email >/dev/null 2>&1 || git -C upstream config user.email "contributors@atcraft.org"

if [ -n "${UPSTREAM_TAG:-}" ]; then
	tag_commit=$(git -C upstream rev-parse --verify --quiet "refs/tags/$UPSTREAM_TAG^{commit}" || true)
	if [ "$tag_commit" != "$UPSTREAM_COMMIT" ]; then
		echo "error: upstream tag $UPSTREAM_TAG does not resolve to pinned commit $UPSTREAM_COMMIT" >&2
		exit 1
	fi
fi

git -C upstream reset --hard -q "$UPSTREAM_COMMIT"
git -C upstream checkout -q --detach "$UPSTREAM_COMMIT"
if compgen -G "patches/*.patch" >/dev/null; then
	( cd upstream && git am --3way --keep-cr --quiet ../patches/*.patch )
fi
git -C upstream submodule update --init --recursive --quiet
echo "Patches applied; upstream is at:"
git -C upstream log --oneline -2
