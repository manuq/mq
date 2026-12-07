#!/usr/bin/bash
# Make the game launchers that the Steam Flatpak creates usable from the host.
# Steam writes them inside its sandbox, with Exec=steam, which does not exist
# outside of it. Copy them to ~/.local/share/applications launching through
# the Flatpak instead, along with their icons. Safe to run again: launchers
# and icons of games that are no longer installed are removed.
#
# The apps in the allowlist below are launched directly instead, without
# starting Steam. Only add native Linux apps that were checked to run with
# Steam closed: no cloud saves, achievements or updates while running this way.
set -euo pipefail

steam_app=com.valvesoftware.Steam
src="$HOME/.var/app/$steam_app/.local/share"
dest="$HOME/.local/share"
common="$src/Steam/steamapps/common"
exec_prefix="Exec=flatpak run $steam_app steam://rungameid/"
# Marks the launchers written by this script, to remove them when the app is
# no longer installed.
marker=X-Steam-Desktop-Files=true

# Steam app ID -> executable, relative to steamapps/common.
declare -A run_without_steam=(
    # Aseprite ships a steam_appid.txt, so it doesn't relaunch itself through
    # Steam when started directly.
    [431730]="Aseprite/aseprite"
)

# Quote a path for an Exec key, as the Desktop Entry Specification says.
quote_exec() {
    local escaped=$1
    escaped=${escaped//\\/\\\\}
    escaped=${escaped//\"/\\\"}
    escaped=${escaped//\`/\\\`}
    escaped=${escaped//\$/\\\$}
    printf '"%s"' "$escaped"
}

mkdir -p "$dest/applications"

shopt -s nullglob

for file in "$src"/applications/*.desktop; do
    name=$(basename "$file")
    if ! grep -q '^Exec=steam steam://rungameid/' "$file"; then
        echo "skip    $name (not a Steam game launcher)"
        continue
    fi
    app_id=$(sed -n 's|^Exec=steam steam://rungameid/\([0-9]*\).*|\1|p' "$file")
    executable=${run_without_steam[$app_id]:-}
    if [[ -n $executable ]]; then
        executable="$common/$executable"
        if [[ ! -x $executable ]]; then
            echo "skip    $name (no executable $executable)"
            continue
        fi
        # Path= because games often expect to start in their own folder.
        # Passed in the environment, because awk -v would process the backslashes.
        grep -v '^Path=' "$file" |
            EXEC_LINE="Exec=$(quote_exec "$executable")" PATH_LINE="Path=$(dirname "$executable")" \
                awk '/^Exec=/ { print ENVIRON["EXEC_LINE"]; print ENVIRON["PATH_LINE"]; next } { print }' \
                >"$dest/applications/$name"
        how="without Steam"
    else
        sed "s|^Exec=steam steam://rungameid/|$exec_prefix|" "$file" >"$dest/applications/$name"
        how="through Steam"
    fi
    echo "$marker" >>"$dest/applications/$name"
    echo "copied  $name ($how)"
done

# Only launchers written by this script are considered for removal.
for file in "$dest"/applications/*.desktop; do
    name=$(basename "$file")
    # The Exec check is for launchers written before the marker existed.
    if grep -qx -e "$marker" -e "^$exec_prefix.*" "$file" && [[ ! -e "$src/applications/$name" ]]; then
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
