# omarchy-topbar

All custom top-bar pieces in one place. Sources live here; the shell runs
copies under `~/.config/omarchy/plugins/`.

Every tweak command on one page: [TUNING.md](TUNING.md).

```
omarchy-topbar/
├── AGENTS.md                          agent-oriented index and rules
├── catalog.json                       machine-readable plugin index
├── install.sh                         install / refresh everything
├── uninstall.sh                       revert everything
├── backups/                           shell.json snapshots
└── plugins/
    ├── logo-launcher-bar-widget/      sine.omarchy-logo
    ├── workspaces-glyph-bar-widget/   sine.workspaces
    ├── right-tray-scale-bar-engine/   sine.bar
    ├── right-tray-cli/                omarchy-right-tray
    └── keyboard-layout-bar-widget/    sine.keyboard-layout
```

## Install / refresh

```bash
cd ~/Projects/program/omarchy-topbar
./install.sh
```

It copies the plugins, patches the bar copy, writes defaults only when missing,
and restarts the shell once so new QML is compiled. Re-run it after an Omarchy
update to refresh the bar copy.

## What each piece does

| Piece | Installed id | Setting |
|---|---|---|
| Logo launcher widget | `sine.omarchy-logo` | `omarchy bar set sine.omarchy-logo logoSize 20` |
| Workspace glyph widget | `sine.workspaces` | `omarchy bar set sine.workspaces glyphSize 16` |
| Right-tray bar engine | `sine.bar` | `omarchy-right-tray size 1.5`, `omarchy-right-tray space 6` |
| Right-tray CLI | — | writes `bar.rightIconScale` / `bar.rightSpacing` |
| Input-method label + dropdown | `sine.keyboard-layout` | `omarchy bar set sine.keyboard-layout labelSize 11` |

Right tray:


omarchy-right-tray 1.5 6      # every right icon, one size, one even gap
omarchy-right-tray space 0    # icons touch
omarchy-right-tray --show
omarchy-right-tray --reset


The right section removes the stock icon-slot padding, so `space` is the real
gap; hidden widgets take no room. It applies to widgets added later too.

## Input-method label

`sine.keyboard-layout` replaces the stock keyboard-layout widget with a
clickable label and a method dropdown. The label is text, so it sets its own
size, weight, letter spacing, vertical offset, and padding instead of relying
on the icon slot:

```bash
omarchy bar set sine.keyboard-layout labelSize 11
omarchy bar set sine.keyboard-layout labelWeight 600
omarchy bar set sine.keyboard-layout labelTracking -0.4
omarchy bar set sine.keyboard-layout labelYOffset 0.5
omarchy bar set sine.keyboard-layout labelPad 2
omarchy bar set sine.keyboard-layout labelGap 1
omarchy bar set sine.keyboard-layout labelScaleX 0.9
```

The space around `EN` has two independent knobs: `labelPad` (left, toward
the rest of the bar) and `labelGap` (right, the gap to superwhisper). Both
accept fractional values and `0`. `labelScaleX` condenses the glyphs
horizontally without changing their height; `1` is natural width and `0.9`
trims the bar font's wide capital N.

Shortcuts live in `~/.config/hypr/bindings.lua`:

- `Alt+I` — English ↔ the last CJK method.
- `Alt+U` — Hiragana ↔ Katakana while Japanese (mozc) is active.

Click the label for the dropdown; middle-click cycles all methods.

Its `labelMargin` includes the `iconSlot - iconSize` trim that `sine.bar`
applies, so the gap around `EN` matches the icons. With the stock bar, lower
`labelPad` to `0`.

The widget also installs `fcitx-theme-gen.sh` as a `theme-set` hook, which
regenerates the fcitx5 popup theme from the active Omarchy palette.

## Caveats

- The bar copy (`sine.bar`) is a fork. Omarchy's own bar-engine updates stay
  out until `./install.sh` is re-run; the patch script fails loudly if upstream
  moved the code it edits.
- The right-tray scaling is for horizontal (top/bottom) bars. A vertical bar
  keeps the stock right section.
- The workspaces widget is a snapshot clone of `omarchy.workspaces`.

## Undo

```bash
./uninstall.sh
```

Switches back to `omarchy.bar`, removes the bar and workspace copies, removes
the logo widget, puts `omarchy.menu` back, and deletes the two right-tray keys.
