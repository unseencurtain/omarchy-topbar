#!/bin/bash
# Remove the custom top-bar pieces and put Omarchy's bar, menu button, and
# stock workspaces widget back.

set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/shell.json"
PLUGINS="$HOME/.config/omarchy/plugins"
LOGO_ID="sine.omarchy-logo"

bar_id="$(omarchy plugin list --json 2>/dev/null |
  jq -r '.[] | select(.clonedFrom == "omarchy.bar") | .id' | head -1)"
ws_id="$(omarchy plugin list --json 2>/dev/null |
  jq -r '.[] | select(.clonedFrom == "omarchy.workspaces") | .id' | head -1)"
kbd_id="$(omarchy plugin list --json 2>/dev/null |
  jq -r '.[] | select(.clonedFrom == "omarchy.keyboard-layout") | .id' | head -1)"

omarchy bar use omarchy.bar >/dev/null 2>&1 || true
[[ -z $bar_id ]] || omarchy plugin remove "$bar_id" --yes >/dev/null 2>&1 || true
[[ -z $ws_id ]] || omarchy plugin remove "$ws_id" --yes >/dev/null 2>&1 || true

# Put the stock input-method widget back and drop the clone's state + hook.
if [[ -n $kbd_id && -f $CONFIG ]]; then
  tmp="$(mktemp)"
  jq --arg id "$kbd_id" '(.bar.layout[]? |= map(select(.id != $id)))' "$CONFIG" > "$tmp"
  jq -e . "$tmp" >/dev/null && mv "$tmp" "$CONFIG"
fi
[[ -z $kbd_id ]] || omarchy plugin remove "$kbd_id" --yes >/dev/null 2>&1 || true
omarchy plugin enable omarchy.keyboard-layout >/dev/null 2>&1 || true
omarchy bar put omarchy.keyboard-layout --section right --index 0 >/dev/null 2>&1 || true
rm -rf "$HOME/.local/state/sine.keyboard-layout"
rm -f "$HOME/.config/omarchy/hooks/theme-set.d/fcitx-theme-gen.sh"

# Put the stock menu button back where the logo was.
if [[ -f $CONFIG ]]; then
  tmp="$(mktemp)"
  jq '(.bar.layout[]? |= map(select(.id != "sine.omarchy-logo")))' "$CONFIG" > "$tmp"
  jq -e . "$tmp" >/dev/null && mv "$tmp" "$CONFIG"
fi
omarchy plugin remove "$LOGO_ID" --yes >/dev/null 2>&1 || true
omarchy bar put omarchy.menu --section left --index 0 >/dev/null 2>&1 || true

if [[ -f $CONFIG ]]; then
  tmp="$(mktemp)"
  jq 'del(.bar.rightIconScale, .bar.rightSpacing)' "$CONFIG" > "$tmp"
  jq -e . "$tmp" >/dev/null && mv "$tmp" "$CONFIG"
fi

rm -f "$HOME/.local/bin/omarchy-right-tray"
omarchy-restart-shell >/dev/null 2>&1 || true
echo "Custom top-bar pieces removed."
