#!/bin/sh
# Install Gocalche for the current user (no sudo needed).
#   ./install.sh            install / update
#   ./install.sh --remove   uninstall (your saved days are kept)
set -eu

SRC=$(cd "$(dirname "$0")" && pwd)
BINDIR="$HOME/.local/bin"
APPS="$HOME/.local/share/applications"
ICONS="$HOME/.local/share/icons/hicolor/scalable/apps"
TRAY_ICONS="$HOME/.local/share/daily-plan/icons"
AUTOSTART="$HOME/.config/autostart"
ID=io.github.imjaa.DailyPlan
OLD_ICON="$HOME/.local/share/icons/hicolor/512x512/apps/$ID.png"  # earlier version

stop_running() {
    for pid in $(pgrep -f "^/usr/bin/python3 $BINDIR/daily-plan" || true); do
        kill "$pid" 2>/dev/null || true
    done
}

if [ "${1:-}" = "--remove" ]; then
    stop_running
    rm -f "$BINDIR/daily-plan" "$APPS/$ID.desktop" "$AUTOSTART/$ID.desktop" "$ICONS/$ID.svg" "$OLD_ICON"
    rm -rf "$TRAY_ICONS"
    echo "Removed. Saved days are still in ~/.local/share/daily-plan/"
    exit 0
fi

mkdir -p "$BINDIR" "$APPS" "$ICONS" "$TRAY_ICONS" "$AUTOSTART"
install -m 755 "$SRC/daily-plan" "$BINDIR/daily-plan"
sed "s|@BINDIR@|$BINDIR|" "$SRC/data/$ID.desktop" > "$APPS/$ID.desktop"
sed "s|@BINDIR@|$BINDIR|" "$SRC/data/autostart/$ID.desktop" > "$AUTOSTART/$ID.desktop"
install -m 644 "$SRC/data/icons/$ID.svg" "$ICONS/$ID.svg"
rm -f "$OLD_ICON"
rm -f "$TRAY_ICONS/daily-plan-tray-symbolic.svg" "$TRAY_ICONS/hicolor/scalable/apps/daily-plan-tray-symbolic.svg"  # old icon
install -m 644 "$SRC/data/icons/gocalche-tray.svg" "$TRAY_ICONS/gocalche-tray.svg"
# bump folder times so gnome-shell notices the new icon without a re-login
touch "$HOME/.local/share/icons/hicolor" "$HOME/.local/share/icons/hicolor/scalable" "$ICONS"
gtk-update-icon-cache -q "$HOME/.local/share/icons/hicolor" 2>/dev/null || true
update-desktop-database "$APPS" 2>/dev/null || true

# restart the background copy so the top-bar icon runs the new version
stop_running
sleep 0.5
setsid -f "$BINDIR/daily-plan" --background >/dev/null 2>&1 || true
echo "Installed. Open \"Gocalche\" from the app grid or the top-bar icon."
