#!/usr/bin/env bash
# Prepare the ONIO Tizen 4/5 package and matching library for a GitHub Release.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APPINFO="$ROOT/deploy/app/appinfo.json"
TIZEN_CONFIG="$ROOT/tools/tizen-config.xml"
VERSION="$(sed -n 's/^[[:space:]]*"version":[[:space:]]*"\([^"]*\)".*/\1/p' "$APPINFO" | head -1)"
CONFIG_VERSION="$(sed -n 's/.*version="\([0-9.]*\)".*/\1/p' "$TIZEN_CONFIG" | head -1)"

if [[ -z "$VERSION" || "$VERSION" != "$CONFIG_VERSION" ]]; then
  echo "Version mismatch: appinfo=$VERSION tizen-config=$CONFIG_VERSION" >&2
  exit 1
fi

TPK="$ROOT/build/tpk/ONIO-$VERSION-NuvioTpk40.tpk"
SO="$ROOT/build/tpk/libnuvio-tpk40.so"
OUT="$ROOT/build/onio-release"

[[ -s "$TPK" ]] || { echo "Missing TPK40 package: $TPK" >&2; exit 1; }
[[ -s "$SO" ]] || { echo "Missing TPK40 native library: $SO" >&2; exit 1; }

mkdir -p "$OUT"
cp "$TPK" "$OUT/ONIO-$VERSION-NuvioTpk40.tpk"
cp "$SO" "$OUT/ONIO-$VERSION-tpk40-arm.so"
(
  cd "$OUT"
  sha256sum "ONIO-$VERSION-NuvioTpk40.tpk" "ONIO-$VERSION-tpk40-arm.so" > SHA256SUMS
)

echo "Prepared ONIO release assets:"
ls -lh "$OUT/ONIO-$VERSION-NuvioTpk40.tpk" "$OUT/ONIO-$VERSION-tpk40-arm.so" "$OUT/SHA256SUMS"
echo "Upload both binaries to the GitHub Release for tag v$VERSION."
echo "GitHub's Release API must expose a SHA-256 digest for the .so asset."
