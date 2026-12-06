# right-tray-cli

Terminal control for the right-tray size and spacing patch.

- Executable: `right-tray`
- Symlinked as: `~/.local/bin/omarchy-right-tray`
- Writes: `~/.config/omarchy/shell.json` → `bar.rightIconScale`,
  `bar.rightSpacing`

## Usage

```bash
omarchy-right-tray size 1.5      # all right-tray icons grow/shrink
omarchy-right-tray space 6       # actual gap between icons, evenly
omarchy-right-tray 1.5 6         # both
omarchy-right-tray --show
omarchy-right-tray --reset
```

- `size` is a multiplier of the stock 12px icon target.
- `space` is the actual gap in pixels: `0` touches, `6` is 6px.
- Both apply to every widget in the right section, including ones added later.
- Every write backs up `shell.json` next to it and hot-reloads the shell.

Requires the `sine.bar` patch from `right-tray-scale-bar-engine` to be active;
without it the keys are stored but the stock bar ignores them.
