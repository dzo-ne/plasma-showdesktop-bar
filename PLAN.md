# Plan: Show Desktop Bar

## Goal
A thin strip widget at the end of the panel that toggles Show Desktop on click (second click restores windows), with a hover highlight. Like the Windows taskbar's far-end sliver.

## Decisions (owner approved the defaults)
- **Size:** 5 px along the panel, full panel thickness across; a subtle 1 px separator on the side facing the clock.
- **Click:** toggle Show Desktop (reversible), not "minimize everything".
- **Hover:** highlight only, no desktop peek.
- **Id:** `org.dzo.showdesktopbar` (not under `org.kde.*`, to avoid clashing with KDE widgets).
- **Mechanism:** run the KWin global shortcut "Show Desktop" over D-Bus from QML (`Plasma5Support.DataSource`, `executable` engine):
  `busctl --user call org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component invokeShortcut s "Show Desktop"`.
  Read state with the KWin property `showingDesktop` (`/KWin`, interface `org.kde.KWin`; read-only, emits change).

## Environment (checked 2026-12-17)
Plasma 6.8.4, Wayland, panel on the left edge (location=left, thickness 46, length ~518), widgets top to bottom: kickoff, pager, icontasks, systemtray, digitalclock. `kpackagetool6` and `org.kde.plasma.plasma5support` are installed. The built-in showdesktop/minimizeall widgets are compiled in (no QML to copy).

## Steps
1. **Spike (no files):** confirm the exact shortcut name and that `invokeShortcut` toggles Show Desktop; watch `showingDesktop` flip with `busctl --user get-property ...`. If the name differs, record it here.
2. **Scaffold:** `metadata.json` (KPlugin Id/Name/Icon `user-desktop`/Category "Windows and Tasks", `X-Plasma-API-Minimum-Version` 6.0, vertical + horizontal form factors) and `contents/ui/main.qml`.
3. **Widget:** inline full representation = the bar (a compact representation did not render in the panel). Length: `Layout.minimumHeight/preferredHeight/maximumHeight` (vertical panel) or the width equivalents (horizontal), 5 px; cross axis fills. `MouseArea` with `hoverEnabled`; hover/pressed colours from the theme (`Kirigami.Theme`); tooltip "Show Desktop"; click runs the toggle command.
4. **`install.sh`:** `kpackagetool6 -t Plasma/Applet` install/upgrade/uninstall; separate `--add-to-panel` that uses `org.kde.plasmashell evaluateScript` (`panels()[0].addWidget("org.dzo.showdesktopbar")`) and does nothing if already added.
5. **Test:** install, add to the panel (ends up after the clock), click it: windows hide, `showingDesktop` is `true`; click again: windows return, `false`. Check the strip is 5 px, the hover highlight appears, and a Plasma restart keeps it. Owner confirms how it looks.
6. **Docs:** fill README (install/uninstall), update AGENTS.md if the layout changed, then record the change in the owner's private admin changelog.

## Acceptance
- Strip visible at the panel end, 5 px along the panel, full width across.
- Click toggles Show Desktop both ways; verified through `showingDesktop`.
- Survives `kquitapp6 plasmashell && kstart plasmashell`.
- Removal is clean (`install.sh --uninstall`, widget removed from the panel).

## Risks
- A custom widget can break on a Plasma update; the plan keeps it to one small QML file so repairs are cheap.
- Panel scripting API quirks: select the `General` config group before reading/writing widget config; always check `widgets()` order after adding.
- Behaviour on a horizontal panel is untested unless the owner changes their panel; the axis logic is written for both.

## Out of scope
Peek-on-hover, minimize-all variant, multi-monitor panels, publishing to the KDE Store, and creating a GitHub remote (ask first).
