#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-v6-backup-$(date +%Y%m%d-%H%M%S)"

echo "Dotfiles v6 installer"
echo "This installer backs up existing configurations before replacing them."
echo

if ! command -v pacman >/dev/null 2>&1; then
    echo "This installer currently supports Arch-based distributions only."
    exit 1
fi

read -r -p "Install listed packages with pacman? [y/N] " answer
if [[ "$answer" =~ ^[Yy]$ ]]; then
    sudo pacman -S --needed $(grep -Ev '^[[:space:]]*(#|$)' "$REPO_DIR/packages.txt")
fi

mkdir -p "$BACKUP"

while IFS= read -r -d '' source; do
    relative="${source#"$REPO_DIR/"}"
    target="$HOME/$relative"

    mkdir -p "$(dirname "$target")"

    if [[ -e "$target" || -L "$target" ]]; then
        mkdir -p "$BACKUP/$(dirname "$relative")"
        mv "$target" "$BACKUP/$relative"
    fi

    cp -a "$source" "$target"
    echo "Installed: $relative"
done < <(find "$REPO_DIR/.config" "$REPO_DIR/.local" -mindepth 1 -maxdepth 1 -print0 2>/dev/null)

echo
echo "Configuration installed."
echo "Previous files backed up at: $BACKUP"
echo "Review your monitor and hardware settings before restarting Hyprland."
