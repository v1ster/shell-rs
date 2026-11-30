#!/usr/bin/env bash
# Package a built `shellrs` binary into a .deb package.
#
#   packaging/linux/deb.sh <binary> <version> <out-dir>
#
set -euo pipefail

binary=$1
version=$2
out=$3

here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
arch=$(dpkg --print-architecture)

if [ ! -f "$binary" ]; then
    echo "error: binary $binary not found" >&2
    exit 1
fi

icon="$root/assets/logo/shellrs.png"
if [ ! -f "$icon" ]; then
    echo "error: $icon is missing" >&2
    exit 1
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

pkgdir="$work/shellrs_${version}_${arch}"
mkdir -p \
    "$pkgdir/DEBIAN" \
    "$pkgdir/usr/bin" \
    "$pkgdir/usr/share/applications" \
    "$pkgdir/usr/share/pixmaps"

cp "$binary" "$pkgdir/usr/bin/shellrs"
chmod 755 "$pkgdir/usr/bin/shellrs"
cp "$here/shellrs.desktop" "$pkgdir/usr/share/applications/shellrs.desktop"
cp "$icon" "$pkgdir/usr/share/pixmaps/shellrs.png"

cat > "$pkgdir/DEBIAN/control" <<CONTROL
Package: shellrs
Version: $version
Section: net
Priority: optional
Architecture: $arch
Maintainer: ShellRS <https://github.com/since2006/shell-rs>
Homepage: https://github.com/since2006/shell-rs
Depends: libc6, libfreetype6, libxcb1, libxkbcommon0, libxkbcommon-x11-0
Description: SSH client and host manager: terminal, SFTP, port forwarding
CONTROL

mkdir -p "$out"
target="$out/ShellRS-${version}-linux-${arch}.deb"
dpkg-deb --build --root-owner-group "$pkgdir" "$target"
echo "$target"
