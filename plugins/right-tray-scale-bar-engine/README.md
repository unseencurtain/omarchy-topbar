# right-tray-scale-bar-engine

A user copy of Omarchy's bar with one patch: the right section gets a shared
size and spacing, applied to every widget in that section.

- Kind: `bar`
- Installed id: `sine.bar`
- Installed at: `~/.config/omarchy/plugins/sine.bar/`
- Source of truth: this folder + `patch-bar.py`
- Patch: `python3 patch-bar.py ~/.config/omarchy/plugins/sine.bar/Bar.qml`

## How it works

The stock bar has one icon target for every icon on every section and no
per-section hook. Each status icon is its own widget, so per-widget settings
cannot cover widgets added later.

This patch changes the right section's host sizing and slot length instead:

- the widget's built-in icon-slot padding (icon-slot minus icon-size) is
  removed from right-section widgets,
- the widget is scaled by `rightIconScale`,
- `rightSpacing` is added once as the actual gap, so `0` means touching,
- hidden right-section widgets take zero length and leave no gap,
- the widget's hit area shrinks with its slot, so tightened icons do not
  overlap or steal clicks.

Only horizontal (top/bottom) bars are patched. A vertical bar keeps the stock
right section.

## Settings

Stored in `~/.config/omarchy/shell.json`:

```json
"bar": {
  "rightIconScale": "1.5",
  "rightSpacing": "6"
}
```

Use `plugins/right-tray-cli/right-tray` to set them; it validates and backs up
the config.

## Refresh after an Omarchy update

The bar copy does not follow Omarchy's bar-engine updates by itself. Re-run the
top-level `install.sh`: it copies the installed `Bar.qml` again and reapplies
`patch-bar.py`. The patch fails loudly if upstream moved the lines it edits.

## Caveats

- The bar is a fork; changes to Omarchy's own bar engine stay out until the
  copy is refreshed.
- Dragging a widget inside the right section still uses the bar's drag code;
  the visual slot is tight, so drag geometry may look slightly compressed.
