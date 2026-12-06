# AGENTS: omarchy-topbar

Source of truth for every custom top-bar piece on this machine.

## Rules

- Edit files in `plugins/<name>/`, never the installed copies under
  `~/.config/omarchy/plugins/`.
- Apply changes with `./install.sh` (it copies sources, patches the bar copy,
  and restarts the shell once).
- Back up `~/.config/omarchy/shell.json` before changing bar config; the CLI
  already does this per write.
- After editing a widget, check it:
  `omarchy plugin validate ~/.config/omarchy/plugins/<id>` and
  `omarchy agent look plugin ~/.config/omarchy/plugins/<id>`.

## Index

| Source folder | Installed id | Kind | Installed path | What / how |
|---|---|---|---|---|
| `plugins/logo-launcher-bar-widget` | `sine.omarchy-logo` | bar-widget | `~/.config/omarchy/plugins/sine.omarchy-logo` | Draws glyph U+E900 with `OpticalGlyph` at `logoSize` (independent of `[bar] icon-size`) and toggles `omarchy.menu`. Replaces the stock menu button in the left layout; menu plugin stays enabled. |
| `plugins/workspaces-glyph-bar-widget` | `sine.workspaces` | bar-widget | `~/.config/omarchy/plugins/sine.workspaces` | Clone of `omarchy.workspaces`. Focused workspace's layout glyph is drawn with `OpticalGlyph` at `glyphSize`; numbers use `numberSize`; `slotWidth`/`gap` space the slots. Left section only. |
| `plugins/right-tray-scale-bar-engine` | `sine.bar` | bar | `~/.config/omarchy/plugins/sine.bar` | Clone of `omarchy.bar` patched by `patch-bar.py`. Right section: removes icon-slot padding, scales hosts by `rightIconScale`, real gap `rightSpacing`; hidden widgets take no room; hit areas shrink with slots. Horizontal bars only. |
| `plugins/right-tray-cli` | — | CLI | `~/.local/bin/omarchy-right-tray` (symlink) | Sets `bar.rightIconScale` / `bar.rightSpacing` in `~/.config/omarchy/shell.json`, validates, backs up, reloads config. |
| `plugins/keyboard-layout-bar-widget` | `sine.keyboard-layout` | bar-widget | `~/.config/omarchy/plugins/sine.keyboard-layout` | Clone of `omarchy.keyboard-layout` with a dropdown, per-widget label size/weight/tracking/offset/padding, Alt+I English ↔ last CJK, Alt+U Hiragana ↔ Katakana. Right section, first slot. Installs the fcitx5 popup theme generator as a `theme-set` hook. |

Machine-readable version: `catalog.json`.

## Commands

```bash
# logo
omarchy bar set sine.omarchy-logo logoSize 20

# workspace glyph (left section)
omarchy bar set sine.workspaces glyphSize 16
omarchy bar set sine.workspaces numberSize 16
omarchy bar set sine.workspaces slotWidth 23
omarchy bar set sine.workspaces gap 1

# keyboard layout label (right section, first slot)
omarchy bar set sine.keyboard-layout labelSize 11
omarchy bar set sine.keyboard-layout labelWeight 600
omarchy bar set sine.keyboard-layout labelTracking -0.4
omarchy bar set sine.keyboard-layout labelYOffset 0.5
omarchy bar set sine.keyboard-layout labelPad 2
omarchy bar set sine.keyboard-layout labelGap 1
omarchy bar set sine.keyboard-layout labelScaleX 0.9

# right section, all widgets at once
omarchy-right-tray size 1.5
omarchy-right-tray space 6
omarchy-right-tray 1.5 6
omarchy-right-tray --show
omarchy-right-tray --reset
```

## Layout expectations

- Left: `sine.omarchy-logo`, `sine.workspaces` (then anything the user adds).
- Right: `sine.keyboard-layout` first, then stock widgets such as
  `superwhisper.panel`, `omarchy.camera`, `omarchy.bluetooth`,
  `omarchy.mv7plus`, `omarchy.audio`, `omarchy.network`, `omarchy.monitor`,
  `omarchy.power`.
- `omarchy.menu` is not on the bar while the logo widget replaces it.
- The right-tray scaling is done by `sine.bar`, not by per-widget settings.

## Caveats

- `sine.bar` is a fork: re-run `./install.sh` after an Omarchy update to
  re-copy `Bar.qml` and reapply the patch. `patch-bar.py` fails loudly if the
  upstream anchors changed.
- The workspace widget is a clone snapshot; refresh it from this folder.
- `omarchy bar reset` / `omarchy bar defaults` can drop the custom bar id and
  layout entries; re-run `./install.sh` to restore them.
- Do not set `[bar] icon-size` for this feature; that changes every icon on
  every section.
- `sine.keyboard-layout` assumes the patched `sine.bar`: its `labelMargin`
  compensates for the `iconSlot - iconSize` trim so the text gap matches the
  icons. With the stock bar, lower `labelPad`.
- The keyboard widget writes state to `~/.local/state/sine.keyboard-layout/`;
  `lastcjk` drives Alt+I and `katakana` drives the あ/ア label.

## Undo

`./uninstall.sh` reverts the bar, workspace widget, logo widget, menu button,
and right-tray keys.
