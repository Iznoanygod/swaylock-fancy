#!/usr/bin/env bash
# Build swaylock-effects with the swaylock-fancy patch, which lets the clock,
# date, status text and keyboard layout be drawn outside the ring (like
# betterlockscreen / i3lock-color) and the ring be positioned from the bottom
# edge of each output.
#
# The binary is installed to ~/.local/share/swaylock-fancy/swaylock, where
# swaylock-fancy picks it up automatically. Your distro's swaylock is untouched.
#
# Build dependencies:
#   Arch:   meson ninja pkgconf wayland wayland-protocols libxkbcommon cairo gdk-pixbuf2 pam
#   Fedora: meson ninja-build pkgconf wayland-devel wayland-protocols-devel
#           libxkbcommon-devel cairo-devel gdk-pixbuf2-devel pam-devel
#   Debian/Ubuntu: meson ninja-build pkg-config libwayland-dev wayland-protocols
#           libxkbcommon-dev libcairo2-dev libgdk-pixbuf-2.0-dev libpam0g-dev
set -euo pipefail

REPO="https://github.com/jirutka/swaylock-effects"
COMMIT="496059a8565c2d5eed672c2e5bc5e1edd14b3de8"   # v1.7.0.0 + fixes, Dec 2023
HERE="$(cd "$(dirname "$0")" && pwd)"
PATCH="$HERE/patches/swaylock-effects-text-pos.patch"
DEST="${XDG_DATA_HOME:-$HOME/.local/share}/swaylock-fancy"

for tool in git meson ninja pkg-config wayland-scanner; do
    command -v "$tool" >/dev/null || { echo "Missing build tool: $tool" >&2; exit 1; }
done

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

echo ":: Fetching swaylock-effects ($COMMIT)"
git -C "$work" init -q src
git -C "$work/src" fetch -q --depth 1 "$REPO" "$COMMIT"
git -C "$work/src" checkout -q FETCH_HEAD

echo ":: Applying patch"
git -C "$work/src" apply "$PATCH"

echo ":: Building"
meson setup "$work/build" "$work/src" --buildtype=release \
    -Dpam=enabled -Dgdk-pixbuf=enabled -Dman-pages=disabled \
    -Dzsh-completions=false -Dbash-completions=false -Dfish-completions=false >/dev/null
ninja -C "$work/build" >/dev/null

install -Dm755 "$work/build/swaylock" "$DEST/swaylock"
echo ":: Installed $DEST/swaylock"

if [[ ! -e /etc/pam.d/swaylock ]]; then
    echo
    echo "!! /etc/pam.d/swaylock is missing, so the patched swaylock can't check your password."
    echo "   Install your distro's swaylock package, or run:"
    echo "   sudo install -Dm644 /dev/stdin /etc/pam.d/swaylock <<< 'auth include login'"
fi
