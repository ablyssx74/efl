#!/bin/sh
# Builds efl-vitruvian_<version>_amd64.deb from what vitruvian/build.sh installed into DESTDIR.
#   vitruvian/package.sh DESTDIR [OUTDIR]
set -e
ver=1.28.99-6
P=usr/lib/efl-vitruvian
out=${2:-.}
root=$(mktemp -d); chmod 755 "$root"
mkdir -p "$root/DEBIAN" "$root/$P" "$root/usr/share/doc/efl-vitruvian"
cp -a "$1/$P"/lib "$1/$P"/share "$1/$P"/bin "$root/$P"/
[ ! -d "$1/$P/etc" ] || cp -a "$1/$P/etc" "$root/$P"/
# the settings program is found by name (Terminology's "Launch elementary_config" button looks in PATH), and the
# widget showcase can be started by name in Terminal
mkdir -p "$root/system/bin"
for p in elementary_config elementary_test; do ln -s "/$P/bin/$p" "$root/system/bin/$p"; done
# development files are left out
rm -rf "$root/$P/lib/pkgconfig" "$root/$P/lib/cmake" "$root/$P/share/eolian" "$root/$P/share/gdb"
find "$root/$P" -type f | while read -r f; do strip --strip-unneeded "$f" 2>/dev/null || true; done
cp "$(dirname "$0")"/../COPYING "$root/usr/share/doc/efl-vitruvian/"
cp "$(dirname "$0")"/../licenses/COPYING.* "$root/usr/share/doc/efl-vitruvian/" 2>/dev/null || true
cat > "$root/DEBIAN/control" <<EOC
Package: efl-vitruvian
Version: $ver
Architecture: amd64
Maintainer: ablyssx74 <noreply@users.noreply.github.com>
Depends: vos (>= 0.7.0+git250), vos (<< 0.8~), libluajit-5.1-2
Section: libs
Priority: optional
Description: The Enlightenment libraries (EFL), in the Vitruvian port
 What Terminology is built on, drawn in native windows. It lives in /usr/lib/efl-vitruvian, beside any Debian EFL.
EOC
dpkg-deb --root-owner-group -Zxz --build "$root" "$out/efl-vitruvian_${ver}_amd64.deb"
rm -rf "$root"
