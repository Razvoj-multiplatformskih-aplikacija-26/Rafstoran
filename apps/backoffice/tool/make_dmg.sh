#!/bin/sh
set -eu
cd "$(dirname "$0")/.." || exit 1
app='build/macos/Build/Products/Release/Rafstoran Backoffice.app'
[ -d "$app" ] || { echo 'Build first: flutter build macos --release' >&2; exit 1; }
version=$(sed -n 's/^version: *\([0-9][0-9.]*\).*/\1/p' pubspec.yaml)
staging=build/macos/dmg
dmg="build/macos/rafstoran-backoffice-$version.dmg"
rm -rf "$staging" "$dmg"
mkdir -p "$staging"
ditto "$app" "$staging/Rafstoran Backoffice.app"
ln -s /Applications "$staging/Applications"
codesign --verify --deep --strict "$staging/Rafstoran Backoffice.app"
hdiutil create -volname 'Rafstoran Backoffice' -srcfolder "$staging" -fs HFS+ -format UDZO "$dmg" >/dev/null
hdiutil verify "$dmg" >/dev/null 2>&1
rm -rf "$staging"
echo "$dmg"
