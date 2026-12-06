# omarchy-topbar

Custom top-bar pieces for this machine. Sources live here; the shell runs
copies under `~/.config/omarchy/plugins/`.

**Start here → [COMMANDS.md](COMMANDS.md).** It lists every tweak command and
the value it is set to right now. After editing any source file here, run
`./install.sh` once.

## Folder map

```
omarchy-topbar/
├── README.md                     this file: what's here, install, undo
├── COMMANDS.md                   every tweak command, one page
├── AGENTS.md                     agent-oriented index and rules
├── catalog.json                  machine-readable plugin index
├── install.sh                    install / refresh everything
├── uninstall.sh                  revert everything
├── backups/                      shell.json snapshots
├── bin/
│   ├── omarchy-right-tray        CLI: right-tray size and gap
│   └── README.md                 CLI usage
└── plugins/
    ├── keyboard-layout/          sine.keyboard-layout
    ├── logo/                     sine.omarchy-logo
    ├── right-tray/               sine.bar (patched bar engine)
    └── workspaces/               sine.workspaces
```

Each `plugins/<name>/` folder is one installed widget or bar clone. The
installed id is the `sine.*` name used in `omarchy bar set` commands; source
folders are deliberately short and human.

## Install / refresh

```bash
cd ~/Projects/program/omarchy-topbar
./install.sh
```

It copies the sources, patches the bar copy, writes defaults only when missing,
and restarts the shell once so new QML is compiled. Re-run it after an Omarchy
update to refresh the bar copy.

## What each piece is

| Source | Installed id | What it does | Tweak with |
|---|---|---|---|
| `plugins/logo` | `sine.omarchy-logo` | App-menu logo, replaces the stock menu button. | `omarchy bar set sine.omarchy-logo logoSize 15` |
| `plugins/workspaces` | `sine.workspaces` | Workspace slots and layout glyphs (left). | `omarchy bar set sine.workspaces glyphSize 12` |
| `plugins/right-tray` | `sine.bar` | Bar engine patch: one size and one real gap for the whole right section. | `omarchy-right-tray 1.3 14` |
| `bin/omarchy-right-tray` | — | CLI behind those two right-tray numbers. | `omarchy-right-tray --show` |
| `plugins/keyboard-layout` | `sine.keyboard-layout` | Input-method label (`EN`/`あ`) with dropdown; Alt+I and Alt+U. | `omarchy bar set sine.keyboard-layout labelGap 1.5` |

## Cheat sheet

```bash
omarchy bar get sine.keyboard-layout labelGap    # read one value
omarchy-right-tray --show                        # read right-tray values
jq '.bar.layout[]?[]?' ~/.config/omarchy/shell.json   # everything
```

Full list of knobs and current values: [COMMANDS.md](COMMANDS.md). Widget
internals: `plugins/keyboard-layout/README.md` and the other per-folder READMEs.

## Caveats

- `sine.bar` is a fork. Omarchy's bar-engine updates stay out until
  `./install.sh` is re-run; the patch script fails loudly if upstream moved the
  code it edits.
- Right-tray scaling applies to horizontal (top/bottom) bars; a vertical bar
  keeps the stock right section.
- `plugins/workspaces` is a snapshot clone of `omarchy.workspaces`.

## Undo

```bash
./uninstall.sh
```

Switches back to `omarchy.bar`, removes the cloned bar, workspace, and
keyboard widgets, puts `omarchy.menu` and `omarchy.keyboard-layout` back, and
deletes the two right-tray keys.
