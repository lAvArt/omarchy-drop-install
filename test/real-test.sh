#!/bin/bash
# Run on Omarchy: builds a harmless test .deb and drops it into Downloads.
# The installer should open by itself.
set -euo pipefail
t=$(mktemp -d)
mkdir -p "$t/data/usr/bin" "$t/control"
printf '#!/bin/sh\necho "drop-install works"\n' >"$t/data/usr/bin/dropinstall-hello"
chmod 755 "$t/data/usr/bin/dropinstall-hello"
printf 'Package: dropinstall-hello\nVersion: 1.0\nArchitecture: all\nMaintainer: test <t@example.com>\nDescription: test\n' >"$t/control/control"
printf '2.0\n' >"$t/debian-binary"
bsdtar -C "$t/data" --uid 0 --gid 0 -czf "$t/data.tar.gz" .
bsdtar -C "$t/control" --uid 0 --gid 0 -czf "$t/control.tar.gz" .
(cd "$t" && ar rc hello.deb debian-binary control.tar.gz data.tar.gz)
dir="${1:-$HOME/Downloads}"
mv "$t/hello.deb" "$dir/dropinstall-hello_1.0_all.deb"
rm -rf "$t"
echo "Placed in $dir. After installing, run: dropinstall-hello"
echo "Remove with: sudo pacman -Rns dropinstall-hello-local"
