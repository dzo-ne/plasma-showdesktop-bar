#!/usr/bin/env bash
# Install/upgrade/uninstall the widget for the current user (never sudo).
set -euo pipefail
ID=org.dzo.showdesktopbar
DIR="$(cd "$(dirname "$0")" && pwd)"

installed() { kpackagetool6 -t Plasma/Applet --list 2>/dev/null | grep -q "$ID"; }

add_to_panel() {
    qdbus_script='
var p = panels()[0];
var found = false;
p.widgets().forEach(function (w) { if (w.type == "'"$ID"'") found = true; });
if (!found) { p.addWidget("'"$ID"'"); }
p.widgets().forEach(function (w) { print(w.type); });
print(found ? "already present" : "added");'
    busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "$qdbus_script"
}

case "${1:-}" in
    "" | --install) if installed; then kpackagetool6 -t Plasma/Applet --upgrade "$DIR"; else kpackagetool6 -t Plasma/Applet --install "$DIR"; fi ;;
    --uninstall) kpackagetool6 -t Plasma/Applet --remove "$ID" ;;
    --add-to-panel) add_to_panel ;;
    *) echo "usage: $0 [--install | --uninstall | --add-to-panel]" >&2; exit 2 ;;
esac
