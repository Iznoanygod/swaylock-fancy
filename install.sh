#!/usr/bin/env bash
# Install swaylock-fancy. Usage: ./install.sh [user|system]
set -euo pipefail
cd "$(dirname "$0")"

case "${1:-user}" in
    user)
        install -Dm755 swaylock-fancy "$HOME/.local/bin/swaylock-fancy"
        conf="${XDG_CONFIG_HOME:-$HOME/.config}/swaylock-fancy/swaylock-fancyrc"
        [[ -e "$conf" ]] || install -Dm644 examples/swaylock-fancyrc "$conf"
        echo "Installed to ~/.local/bin/swaylock-fancy (config: $conf)"
        ;;
    system)
        sudo install -Dm755 swaylock-fancy /usr/local/bin/swaylock-fancy
        sudo install -Dm644 examples/swaylock-fancyrc /usr/share/doc/swaylock-fancy/swaylock-fancyrc
        echo "Installed to /usr/local/bin/swaylock-fancy"
        ;;
    *)
        echo "Usage: $0 [user|system]" >&2
        exit 1
        ;;
esac
