# Show Desktop Bar for KDE Plasma 6

A thin strip at the end of a Plasma panel. Click it to toggle Show Desktop, and click again to bring the windows back. It can minimize all windows instead (see [Settings](#settings)). It highlights on hover. Similar in spirit to the sliver at the end of the Windows taskbar, but without peek.

**Status:** working. Click toggles Show Desktop (verified with injected pointer clicks).

## Install
```bash
./install.sh                 # install or upgrade for the current user (~/.local/share/plasma/plasmoids)
./install.sh --add-to-panel  # append the bar to the first panel (no-op if already there)
./install.sh --uninstall     # remove the package (remove the widget from the panel first)
```
No `sudo` needed. Plasma caches the widget's QML: after editing `main.qml`, restart plasmashell
(`kquitapp6 plasmashell && kstart plasmashell`) to see the change, removing and re-adding the widget is not enough.

## Settings
Right-click the bar and open its settings to choose the **Click action**. The widget's keyboard shortcut does the same as a click.
- **Show Desktop** (default): hides the windows temporarily.
- **Minimize all windows**: minimizes the windows on the current virtual desktop and activity, on all screens. With nothing left open,
  the next click restores the windows the bar minimized. Windows opened in between are minimized and restored with the others.

## How it works
The bar is 5 px along the panel (axis chosen from `Plasmoid.formFactor`) and fills the panel across, inside Plasma's default widget margin. By default a click runs KWin's
"Show Desktop" global shortcut over D-Bus, so a second click restores the windows. Check the state with:
```bash
busctl --user get-property org.kde.KWin /KWin org.kde.KWin showingDesktop
```
*Minimize all windows* uses Plasma's task manager module (`org.kde.taskmanager`), so it does not need KWin's *MinimizeAll* script,
which is disabled by default. The bar forgets which windows it minimized when plasmashell restarts; they stay in the taskbar.

## Design
- Click toggles Show Desktop by default; minimizing all windows is a setting. Hover shows a highlight only; there is no peek at the desktop.
- 5 px along the panel, full panel thickness across (minus Plasma's default margin), a faint resting fill and a 1 px separator on the side facing the previous widget.
- The widget shows its full representation inline. A compact representation did not render in the panel.
- Not in scope: peek on hover, multi-monitor panels, publishing to the KDE Store.
- Risk: a Plasma update could break a custom widget; it is one small QML file so repairs are cheap. Horizontal panels are untested (the axis logic covers both).

## Why
Plasma's built-in *Show Desktop* and *Minimize All Windows* widgets are compiled into Plasma and always as thick as the panel, so they cannot be a thin bar. This is a small custom widget instead.

## Known limitation
On the author's setup pointer input did not reach the bottom ~12 px of the screen along the panel, so a bar placed at the very end of the panel only responded on its top rows. Put a spacer after the bar if that happens to you.

## Target
Plasma 6.8 on Fedora KDE 45 (Wayland). Panel on the left edge, 46 px thick; the bar sits after the clock at the panel's end.

License: GPL-3.0-or-later.
