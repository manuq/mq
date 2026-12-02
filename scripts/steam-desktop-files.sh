#!/usr/bin/bash
# Make the game launchers that the Steam Flatpak creates usable from the host.
# Steam writes them inside its sandbox, with Exec=steam, which does not exist
# outside of it. Copy them to ~/.local/share/applications launching through
# the Flatpak instead, along with their icons. Safe to run again: launchers
# and icons of games that are no longer installed are removed.
set -euo pipefail

steam_app=com.valvesoftware.Steam
src="$HOME/.var/app/$steam_app/.local/share"
dest="$HOME/.local/share"
exec_prefix="Exec=flatpak run $steam_app steam://rungameid/"

mkdir -p "$dest/applications"

shopt -s nullglob

for file in "$src"/applications/*.desktop; do
    name=$(basename "$file")
    if ! grep -q '^Exec=steam steam://rungameid/' "$file"; then
        echo "skip    $name (not a Steam game launcher)"
        continue
    fi
    sed "s|^Exec=steam steam://rungameid/|$exec_prefix|" "$file" >"$dest/applications/$name"
    echo "copied  $name"
done

# Only launchers written by this script are considered for removal.
for file in "$dest"/applications/*.desktop; do
    name=$(basename "$file")
    if grep -q "^$exec_prefix" "$file" && [[ ! -e "$src/applications/$name" ]]; then
        rm "$file"
        echo "removed $name"
    fi
done

for icon in "$src"/icons/hicolor/*/apps/steam_icon_*.png; do
    relative=${icon#"$src/"}
    mkdir -p "$dest/$(dirname "$relative")"
    cp -u "$icon" "$dest/$relative"
done

# The host has no Steam of its own, so every Steam icon here was copied.
removed_icons=0
for icon in "$dest"/icons/hicolor/*/apps/steam_icon_*.png; do
    relative=${icon#"$dest/"}
    if [[ ! -e "$src/$relative" ]]; then
        rm "$icon"
        removed_icons=$((removed_icons + 1))
    fi
done
if ((removed_icons)); then
    echo "removed $removed_icons icons"
fi

if command -v gtk-update-icon-cache >/dev/null; then
    gtk-update-icon-cache -q -f -t "$dest/icons/hicolor" || true
fi
if command -v update-desktop-database >/dev/null; then
    update-desktop-database -q "$dest/applications" || true
fi
