# AGENTS.md

## Project
**Show Desktop Bar** (`org.dzo.showdesktopbar`) is a KDE Plasma 6 panel widget (QML, Qt 6 / Plasma 6 API) that shows as a thin strip; clicking it toggles Show Desktop. See `README.md` for design and scope.

## Layout
- `metadata.json`: KPackage/KPlugin metadata (Id `org.dzo.showdesktopbar`, Plasma API 6.0).
- `contents/ui/main.qml`: the widget (full representation shown inline is the bar; no popup).
- `install.sh`: install/upgrade/uninstall with `kpackagetool6 -t Plasma/Applet`; optional add-to-panel via `org.kde.plasmashell evaluateScript`.

## Rules
- User-level install only (`~/.local/share/plasma/plasmoids`); never `sudo`, never write under `/usr`.
- The bar's length along the panel is fixed and small (default 5 px) and its cross-axis fills the panel; pick the axis from `Plasmoid.formFactor`, not from a hard-coded orientation.
- Toggle Show Desktop through KWin's global shortcut (`kglobalaccel` component `kwin`, "Show Desktop"); do not minimize windows one by one.
- Verify behaviour with `busctl --user get-property org.kde.KWin /KWin org.kde.KWin showingDesktop`, not by assumption.
- Panel changes beyond adding this one widget need the owner's OK. Commit messages: one line, no attribution trailer. Do not push or create a GitHub remote without asking.
