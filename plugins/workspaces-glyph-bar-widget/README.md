# workspaces-glyph-bar-widget

A copy of Omarchy's workspace switcher with its own glyph and number sizes.

- Kind: `bar-widget`
- Installed id: `sine.workspaces`
- Installed at: `~/.config/omarchy/plugins/sine.workspaces/`
- Cloned from: `omarchy.workspaces`
- Entry: `Workspaces.qml`

## How it works

The stock widget draws the focused workspace's layout glyph through
`WidgetButton`, which fits it to `Style.bar.iconSize`. This copy leaves the
text empty for that slot and draws the glyph with `OpticalGlyph` at
`glyphSize`. The other workspaces keep using the normal number renderer at
`numberSize`. `slotWidth` and `gap` control the room per workspace and the
space between them.

This affects the left section only. The right tray is handled by
`right-tray-scale-bar-engine`.

## Settings

```bash
omarchy bar set sine.workspaces glyphSize 16     # focused layout glyph (stock 12)
omarchy bar set sine.workspaces numberSize 16    # workspace numbers
omarchy bar set sine.workspaces slotWidth 23     # room per workspace
omarchy bar set sine.workspaces gap 1            # space between slots
```

Hot-reloads.

## Caveat

The clone is a snapshot of the widget. Re-run the top-level `install.sh` to
refresh the copy from this folder; it will not receive Omarchy changes by
itself.
