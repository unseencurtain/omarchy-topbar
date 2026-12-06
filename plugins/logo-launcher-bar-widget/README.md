# logo-launcher-bar-widget

A bar widget that draws the Omarchy logo glyph at its own size and opens the
real Omarchy menu.

- Kind: `bar-widget`
- Installed id: `sine.omarchy-logo`
- Installed at: `~/.config/omarchy/plugins/sine.omarchy-logo/`
- Entry: `BarWidget.qml`

## How it works

The stock `omarchy.menu` bar button is fitted to `Style.bar.iconSize` (12px) by
the shared bar renderer. This widget draws the same glyph (`U+E900`, font
`omarchy`) with `OpticalGlyph` at `logoSize`, so it can be larger without
touching every icon on the bar. Left click toggles `omarchy.menu`; right click
runs `xdg-terminal-exec`, same as the stock button.

It replaces the `omarchy.menu` entry in the bar layout; the menu plugin itself
stays enabled, so the keyboard shortcut still works.

## Setting

```bash
omarchy bar set sine.omarchy-logo logoSize 20     # stock default: 16
```

Hot-reloads. The bar is 26px tall, so values above ~24 crowd its edges unless
`[bar] size-horizontal` is raised in `~/.config/omarchy/shell.toml`.
