# AGENTS.md

## Project
**Show Desktop Bar** (`org.dzo.showdesktopbar`) is a KDE Plasma 6 panel widget (QML, Qt 6 / Plasma 6 API) that shows as a thin strip; clicking it toggles Show Desktop or, if set, minimizes all windows. See `README.md` for design and scope.

## Layout
- `metadata.json`: KPackage/KPlugin metadata (Id `org.dzo.showdesktopbar`, Plasma API 6.0).
- `contents/ui/main.qml`: the widget (full representation shown inline is the bar; no popup).
- `contents/ui/MinimizeAll.qml`: minimize/restore logic on `org.kde.taskmanager`; loaded only when the `minimizeAll` setting is on.
- `contents/config/main.xml`, `contents/config/config.qml`, `contents/ui/ConfigGeneral.qml`: the setting and its page.
- `install.sh`: install/upgrade/uninstall with `kpackagetool6 -t Plasma/Applet`; optional add-to-panel via `org.kde.plasmashell evaluateScript`.

## Rules
- User-level install only (`~/.local/share/plasma/plasmoids`); never `sudo`, never write under `/usr`.
- The bar's length along the panel is fixed and small (default 5 px) and its cross-axis fills the panel; pick the axis from `Plasmoid.formFactor`, not from a hard-coded orientation.
- In Show Desktop mode (the default), toggle through KWin's global shortcut (`kglobalaccel` component `kwin`, "Show Desktop"); do not minimize windows one by one.
- Minimize-all mode must not depend on KWin's `minimizeall` script (disabled by default) or change KWin settings.
- Verify Show Desktop mode with `busctl --user get-property org.kde.KWin /KWin org.kde.KWin showingDesktop`, not by assumption. That property does not change in minimize-all mode; check the windows' minimized state there.
- Panel changes beyond adding this one widget need the owner's OK. Commit messages: one line, no attribution trailer. Do not push or create a GitHub remote without asking.
