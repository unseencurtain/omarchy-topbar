# keyboard-layout-bar-widget

Customisable input-method label and dropdown for the right tray.

Installed id: `sine.keyboard-layout`
Built from: `omarchy.keyboard-layout` (clone snapshot)
Entry: `KeyboardLayout.qml`

The stock widget only cycles on click. This copy keeps the shell's
`InputMethodState` reader (so Super+I and the label share one source of truth)
and adds:

- a dropdown listing English, Japanese, Chinese, and Korean;
- per-widget sizing, weight, tracking, vertical offset, and padding;
- Alt+I to toggle English ↔ the last CJK method;
- Alt+U to toggle Hiragana ↔ Katakana while Japanese (mozc) is active;
- a generated fcitx5 popup theme that follows the active Omarchy theme.

## Settings

All values live in this widget's `shell.json` entry and are live:

```bash
omarchy bar set sine.keyboard-layout labelSize 11
omarchy bar set sine.keyboard-layout labelWeight 600
omarchy bar set sine.keyboard-layout labelTracking -0.4
omarchy bar set sine.keyboard-layout labelYOffset 0.5
omarchy bar set sine.keyboard-layout labelPad 2
omarchy bar set sine.keyboard-layout labelGap 1
omarchy bar set sine.keyboard-layout labelScaleX 0.9
omarchy bar set sine.keyboard-layout labelUpper false
```

| Key | Default | Meaning |
|---|---|---|
| `labelSize` | `Style.font.caption` (10) | Font px before the bar's `rightIconScale`. |
| `labelWeight` | `400` | 100–900. `labelBold: true` also works as a shortcut for 700. |
| `labelTracking` | `-0.4` | Letter spacing in px; negative tightens wide capitals. |
| `labelYOffset` | `0` | Vertical nudge; fractional values work (`0.5`). |
| `labelPad` | `2` | Extra px on the label's left before scaling. The base margin already matches the icon canvas the patched `sine.bar` trims. |
| `labelGap` | `1` | Extra px on the label's right — the gap to the next right-tray widget. Independent of `labelPad`, so only that side moves. |
| `labelScaleX` | `0.9` | Horizontal glyph scale, `1` = natural. Condenses wide capitals like `N` without changing height. |
| `labelUpper` | `true` | `EN` vs `en` for the keyboard layout label. |

The patched `sine.bar` removes `Style.bar.iconSlot - Style.bar.iconSize` from
each right-section widget. A text widget has to reserve that same canvas, which
is why `labelMargin` is part of the width calculation. Without it, `EN` sits
closer to its neighbour than the icon widgets do.

Text is anchored by its left edge, so `labelRightMargin` (`labelBase +
labelGap`) is exactly the distance to the next widget. Changing `labelGap`
therefore moves only the label's right side, which is the knob for `EN` ↔
superwhisper spacing.

## Shortcuts

In `~/.config/hypr/bindings.lua`:

```lua
o.bind("ALT + I", "Input method: English / last CJK", "omarchy-shell sine.keyboard-layout toggleLast")
o.bind("ALT + U", "Input method: Hiragana / Katakana", "omarchy-shell sine.keyboard-layout toggleKana")
```

Click the label for the dropdown; middle-click cycles all methods.

```bash
omarchy-shell sine.keyboard-layout toggle
omarchy-shell sine.keyboard-layout toggleLast
omarchy-shell sine.keyboard-layout toggleKana
omarchy-shell sine.keyboard-layout debug
```

## Dependencies

```bash
sudo pacman -S --needed fcitx5 fcitx5-mozc fcitx5-chinese-addons fcitx5-hangul wtype
```

`~/.config/fcitx5/profile` must list the four methods in one group:

```
keyboard-us, mozc, pinyin, hangul
```

The state files used by the toggles:

- `~/.local/state/sine.keyboard-layout/lastcjk` — last CJK method, for Alt+I.
- `~/.local/state/sine.keyboard-layout/katakana` — Hiragana/Katakana label.

Alt+U sends mozc's Hiragana/Katakana key with `wtype`; it only acts while
mozc is the current method.

## fcitx5 popup theme

`fcitx-theme-gen.sh` writes `~/.local/share/fcitx5/themes/active/theme.conf`
from the active Omarchy `colors.toml` and restarts fcitx5 so the change
applies. `classicui.conf` selects `Theme=active`.

`install.sh` installs both and registers the generator as a theme-set hook:

```bash
omarchy hook install theme-set <this-dir>/fcitx-theme-gen.sh
```

## Refresh

This is a clone snapshot. After an Omarchy update:

```bash
cd ~/Projects/program/omarchy-topbar
./install.sh
```

Re-run `install.sh` after editing this folder. It copies the QML into
`~/.config/omarchy/plugins/sine.keyboard-layout` and restarts the shell once.
