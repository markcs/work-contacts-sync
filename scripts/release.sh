#!/usr/bin/env bash
# Build, sign, verify, tag and publish a release.
# Usage: scripts/release.sh v1.5 "Short release description"
set -euo pipefail

VERSION="${1:?usage: release.sh vX.Y \"message\"}"
MESSAGE="${2:?usage: release.sh vX.Y \"message\"}"
[[ "$VERSION" =~ ^v[0-9]+\.[0-9]+(\.[0-9]+)?$ ]] || { echo "Version must look like v1.5"; exit 1; }

cd "$(dirname "$0")/.."

# 1. Preconditions
[[ -z "$(git status --porcelain --untracked-files=no)" ]] || { echo "Working tree has uncommitted changes; commit first."; exit 1; }
git rev-parse "$VERSION" >/dev/null 2>&1 && { echo "Tag $VERSION already exists."; exit 1; }
gh auth status >/dev/null 2>&1 || { echo "Run 'gh auth login' first."; exit 1; }
[[ -f keystore.properties || -n "${KEYSTORE_FILE:-}" ]] || { echo "No signing config (keystore.properties / KEYSTORE_* env)."; exit 1; }

# 2. Build signed release
./gradlew assembleRelease
SRC=app/build/outputs/apk/release/app-release.apk
[[ -f "$SRC" ]] || { echo "Release APK not found (unsigned builds are named app-release-unsigned.apk)."; exit 1; }

# 3. Verify the signature
APKSIGNER=$(ls -d "${ANDROID_HOME:-$HOME/Android/Sdk}"/build-tools/*/apksigner | sort -V | tail -1)
"$APKSIGNER" verify --print-certs "$SRC"

# 4. Stage the artifact
mkdir -p dist
DEST="dist/work-contacts-sync-$VERSION.apk"
cp "$SRC" "$DEST"

# 5. Tag locally
git tag -a "$VERSION" -m "$VERSION — $MESSAGE"
echo "Created tag $VERSION at $(git rev-parse --short HEAD)"

# 6. Confirm before anything leaves the machine
read -r -p "Push branch + tag and create GitHub release $VERSION? [y/N] " ans
[[ "$ans" == "y" || "$ans" == "Y" ]] || { echo "Stopped. Tag is local only (git tag -d $VERSION to undo)."; exit 0; }

git push origin HEAD
git push origin "$VERSION"
gh release create "$VERSION" "$DEST" --title "$VERSION" --notes "$MESSAGE"
