#!/bin/sh
# Install iCheck for the current user (no sudo needed).
#   ./install.sh            install / update
#   ./install.sh --remove   uninstall (your saved days are kept)
set -eu

SRC=$(cd "$(dirname "$0")" && pwd)
BINDIR="$HOME/.local/bin"
APPS="$HOME/.local/share/applications"
ICONS="$HOME/.local/share/icons/hicolor/scalable/apps"
DATA="$HOME/.local/share/icheck"
TRAY_ICONS="$DATA/icons"
AUTOSTART="$HOME/.config/autostart"
ID=io.github.imjaa.iCheck

# earlier names of this app (Daily Plan / Gocalche)
OLD_ID=io.github.imjaa.DailyPlan
OLD_DATA="$HOME/.local/share/daily-plan"

stop_running() {
    for name in icheck daily-plan; do
        for pid in $(pgrep -f "^/usr/bin/python3 $BINDIR/$name" || true); do
            kill "$pid" 2>/dev/null || true
        done
    done
}

remove_old_names() {
    rm -f "$BINDIR/daily-plan" "$APPS/$OLD_ID.desktop" "$AUTOSTART/$OLD_ID.desktop" \
          "$ICONS/$OLD_ID.svg" "$HOME/.local/share/icons/hicolor/512x512/apps/$OLD_ID.png"
    rm -rf "$OLD_DATA/icons"
    # move saved days and settings over to the new folder
    if [ -d "$OLD_DATA" ]; then
        mkdir -p "$DATA"
        for f in "$OLD_DATA"/*.json; do
            [ -e "$f" ] || continue
            [ -e "$DATA/$(basename "$f")" ] || mv "$f" "$DATA/"
        done
        rmdir "$OLD_DATA" 2>/dev/null || true
    fi
}

if [ "${1:-}" = "--remove" ]; then
    stop_running
    remove_old_names
    rm -f "$BINDIR/icheck" "$APPS/$ID.desktop" "$AUTOSTART/$ID.desktop" "$ICONS/$ID.svg"
    rm -rf "$TRAY_ICONS"
    echo "Removed. Saved days are still in ~/.local/share/icheck/"
    exit 0
fi

stop_running
remove_old_names

mkdir -p "$BINDIR" "$APPS" "$ICONS" "$TRAY_ICONS" "$AUTOSTART"
install -m 755 "$SRC/icheck" "$BINDIR/icheck"
sed "s|@BINDIR@|$BINDIR|" "$SRC/data/$ID.desktop" > "$APPS/$ID.desktop"
sed "s|@BINDIR@|$BINDIR|" "$SRC/data/autostart/$ID.desktop" > "$AUTOSTART/$ID.desktop"
install -m 644 "$SRC/data/icons/$ID.svg" "$ICONS/$ID.svg"
install -m 644 "$SRC/data/icons/icheck-tray.svg" "$TRAY_ICONS/icheck-tray.svg"
# bump folder times so gnome-shell notices the new icon without a re-login
touch "$HOME/.local/share/icons/hicolor" "$HOME/.local/share/icons/hicolor/scalable" "$ICONS"
update-desktop-database "$APPS" 2>/dev/null || true

# start the background copy so the top-bar icon runs the new version
sleep 0.5
setsid -f "$BINDIR/icheck" --background >/dev/null 2>&1 || true
echo "Installed. Open \"iCheck\" from the app grid or the top-bar icon."
