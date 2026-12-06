# Commands

Every knob on one page. All `omarchy bar set` / `omarchy-right-tray` changes
apply live — no shell restart. After editing a source file in this folder, run
`./install.sh` once. Back to the overview: [README.md](README.md).

Read one value:

```bash
omarchy bar get sine.keyboard-layout labelGap
```

Dump every custom widget's live settings:

```bash
jq '.bar.layout[]?[]? | select(.id | test("^sine\\.|^superwhisper"))' ~/.config/omarchy/shell.json
```

## Input-method label — `sine.keyboard-layout`

| Key | Now | What it changes |
|---|---|---|
| `labelSize` | `11` | Font px before the bar's 1.3× right-tray scale. |
| `labelWeight` | `600` | 100–900. `400` normal, `600` semibold. |
| `labelTracking` | `-0.4` | Letter spacing in px; negative tightens. |
| `labelYOffset` | `0.5` | Up/down nudge; fractional works. |
| `labelPad` | `2` | Space on the **left**, toward the rest of the bar. |
| `labelGap` | `1.5` | Space on the **right**, between `EN` and superwhisper. |
| `labelScaleX` | `0.9` | Horizontal glyph squeeze, `1` = natural width. |
| `labelUpper` | `true` | `EN` vs `en`. |

```bash
omarchy bar set sine.keyboard-layout labelSize 11
omarchy bar set sine.keyboard-layout labelWeight 600
omarchy bar set sine.keyboard-layout labelTracking -0.4
omarchy bar set sine.keyboard-layout labelYOffset 0.5
omarchy bar set sine.keyboard-layout labelPad 2
omarchy bar set sine.keyboard-layout labelGap 1.5
omarchy bar set sine.keyboard-layout labelScaleX 0.9
omarchy bar set sine.keyboard-layout labelUpper false
```

Reset one key to its QML default by removing it from `shell.json` (restart the
shell after), or just set the default value above.

## Logo — `sine.omarchy-logo`

```bash
omarchy bar set sine.omarchy-logo logoSize 15
```

`logoSize` is the glyph size in px; it is independent of the bar's icon size.

## Workspaces — `sine.workspaces`

```bash
omarchy bar set sine.workspaces glyphSize 12
omarchy bar set sine.workspaces numberSize 16
omarchy bar set sine.workspaces slotWidth 23
omarchy bar set sine.workspaces gap 1
```

| Key | Now | What it changes |
|---|---|---|
| `glyphSize` | `12` | Focused workspace's layout glyph. |
| `numberSize` | `16` | Workspace numbers. |
| `slotWidth` | `23` | Width of one workspace slot. |
| `gap` | `1` | Gap between slots. |

## Right tray — `sine.bar`

These two apply to **every** right-tray widget, not just the label:

```bash
omarchy-right-tray size 1.3     # rightIconScale
omarchy-right-tray space 14     # rightSpacing
omarchy-right-tray 1.3 14       # both at once
omarchy-right-tray --show       # print current values
omarchy-right-tray --reset      # back to defaults
```

| Key | Now | What it changes |
|---|---|---|
| `rightIconScale` | `1.3` | Size of every right-section widget. |
| `rightSpacing` | `14` | Real gap between right-section widgets. |

## Bars, not widgets

```bash
omarchy bar position top
omarchy bar background glassy
```

## Shortcuts

`~/.config/hypr/bindings.lua`, lines 19–20:

```lua
o.bind("ALT + I", "Input method: English / last CJK", "omarchy-shell sine.keyboard-layout toggleLast")
o.bind("ALT + U", "Input method: Hiragana / Katakana", "omarchy-shell sine.keyboard-layout toggleKana")
```
