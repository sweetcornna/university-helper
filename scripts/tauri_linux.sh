#!/usr/bin/env bash
# tauri-action runs this from frontend before it collects the release assets.
set -euo pipefail

tauri=./node_modules/.bin/tauri
"$tauri" "$@"

# Tauri derives Package from productName. Keep 学道 in the desktop entry and
# resource paths, and give only the Debian package an ASCII identifier.
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
for deb in src-tauri/target/*/release/bundle/deb/*_"$VERSION"_*.deb; do
  root="$tmp/${deb##*/}"
  dpkg-deb --raw-extract "$deb" "$root"
  sed -i 's/^Package: .*/Package: xuedao/' "$root/DEBIAN/control"
  dpkg-deb --root-owner-group -Zgzip -z6 --build "$root" "$deb"
  if [[ -f "$deb.sig" ]]; then
    "$tauri" signer sign --app-version "$VERSION" "$deb"
  fi
done
