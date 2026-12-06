#!/bin/bash
# Install or refresh every custom top-bar plugin from this folder.
#
# Sources live here; the shell runs copies under ~/.config/omarchy/plugins.
# Edit here, then run this script. Safe to re-run.
#
# Pieces:
#   plugins/logo-launcher-bar-widget       bar-widget  sine.omarchy-logo
#   plugins/workspaces-glyph-bar-widget    bar-widget  sine.workspaces
#   plugins/right-tray-scale-bar-engine    bar         sine.bar
#   plugins/right-tray-cli                 CLI         omarchy-right-tray
#   plugins/keyboard-layout-bar-widget     bar-widget  sine.keyboard-layout
#
# One shell restart at the end compiles fresh plugin and bar code; after that
# all settings hot-reload. Set OMARCHY_TOPBAR_NO_RESTART=1 to skip it.

set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/shell.json"
PLUGINS="$HOME/.config/omarchy/plugins"
PLUGIN_SRC="$DIR/plugins"
PREFIX="$(id -un)"
LOGO_ID="sine.omarchy-logo"

command -v jq >/dev/null || { echo "install: jq is required" >&2; exit 1; }
[[ -f $CONFIG ]] || { echo "install: $CONFIG not found" >&2; exit 1; }

backup_config() {
  mkdir -p "$DIR/backups"
  cp "$CONFIG" "$DIR/backups/shell.json.$(date +%Y%m%d-%H%M%S)"
}

clone_id() {
  omarchy plugin list --json 2>/dev/null |
    jq -r --arg src "$1" '.[] | select(.clonedFrom == $src) | .id' | head -1
}

ensure_clone() {
  local src="$1" known="$2" id
  id="$(clone_id "$src")"
  if [[ -z $id ]]; then
    omarchy plugin clone "$src" >/dev/null
    id="$(clone_id "$src")"
  fi
  [[ -n $id ]] || id="$known"
  printf '%s\n' "$id"
}

on_bar() {
  jq -e --arg id "$1" \
    '[.bar.layout[]? | .[]? | select(.id == $id)] | length > 0' "$CONFIG" >/dev/null 2>&1
}

# Any per-widget icon clones from the old approach would scale twice now that
# the bar itself scales the whole right section.
for icon in camera bluetooth audio network monitor power; do
  old="$(clone_id "omarchy.$icon")"
  [[ -z $old ]] || omarchy plugin remove "$old" --yes >/dev/null 2>&1 || true
done

backup_config

# --- logo launcher widget --------------------------------------------------
mkdir -p "$PLUGINS/$LOGO_ID"
cp "$PLUGIN_SRC/logo-launcher-bar-widget/manifest.json" "$PLUGINS/$LOGO_ID/manifest.json"
cp "$PLUGIN_SRC/logo-launcher-bar-widget/BarWidget.qml" "$PLUGINS/$LOGO_ID/BarWidget.qml"
omarchy-shell shell rescanPlugins >/dev/null 2>&1 || true

on_bar "$LOGO_ID" || omarchy bar put "$LOGO_ID" --section left --index 0 >/dev/null

# The logo replaces the stock menu button on the bar; the menu plugin itself
# stays enabled.
if jq -e '[.bar.layout[]?[]? | select(.id == "omarchy.menu")] | length > 0' "$CONFIG" >/dev/null; then
  tmp="$(mktemp)"
  jq '(.bar.layout[]? |= map(select(.id != "omarchy.menu")))' "$CONFIG" > "$tmp"
  jq -e . "$tmp" >/dev/null && mv "$tmp" "$CONFIG"
fi

if ! jq -e --arg id "$LOGO_ID" \
    '[.bar.layout[]?[]? | select(.id == $id and has("logoSize"))] | length > 0' "$CONFIG" >/dev/null; then
  omarchy bar set "$LOGO_ID" logoSize 16 >/dev/null
fi

# --- workspace glyph widget ------------------------------------------------
ws_id="$(ensure_clone omarchy.workspaces "$PREFIX.workspaces")"
mkdir -p "$PLUGINS/$ws_id"
cp "$PLUGIN_SRC/workspaces-glyph-bar-widget/Workspaces.qml" "$PLUGINS/$ws_id/Workspaces.qml"

if ! on_bar "$ws_id"; then
  omarchy bar put "$ws_id" --after "$LOGO_ID" >/dev/null 2>&1 ||
    omarchy bar put "$ws_id" --section left >/dev/null
fi

# --- keyboard layout / input-method widget --------------------------------
kbd_id="$(ensure_clone omarchy.keyboard-layout "$PREFIX.keyboard-layout")"
kbd_dir="$PLUGINS/$kbd_id"
mkdir -p "$kbd_dir"
cp "$PLUGIN_SRC/keyboard-layout-bar-widget/KeyboardLayout.qml" "$kbd_dir/KeyboardLayout.qml"

if ! on_bar "$kbd_id"; then
  omarchy bar put "$kbd_id" --section right --index 0 >/dev/null
fi
# The clone replaces the stock widget on the bar; leave only one registered.
omarchy plugin disable omarchy.keyboard-layout >/dev/null 2>&1 || true

# Defaults only on first install; re-runs keep the user's values.
for setting in "labelSize:11" "labelWeight:600" "labelTracking:-0.4" \
               "labelYOffset:0.5" "labelPad:2" "labelGap:1" "labelScaleX:0.9"; do
  key="${setting%%:*}"
  value="${setting#*:}"
  if ! jq -e --arg id "$kbd_id" --arg k "$key" \
      '[.bar.layout[]?[]? | select(.id == $id and has($k))] | length > 0' "$CONFIG" >/dev/null; then
    omarchy bar set "$kbd_id" "$key" "$value" >/dev/null
  fi
done

# fcitx5 popup theme follows the active Omarchy theme through a theme-set hook.
fcitx_conf="${XDG_CONFIG_HOME:-$HOME/.config}/fcitx5/conf/classicui.conf"
if [[ ! -f $fcitx_conf ]] || ! grep -q '^Theme=active$' "$fcitx_conf"; then
  [[ ! -f $fcitx_conf ]] || cp "$fcitx_conf" "$DIR/backups/classicui.conf.$(date +%Y%m%d-%H%M%S)"
  mkdir -p "$(dirname "$fcitx_conf")"
  cp "$PLUGIN_SRC/keyboard-layout-bar-widget/classicui.conf" "$fcitx_conf"
fi
chmod +x "$PLUGIN_SRC/keyboard-layout-bar-widget/fcitx-theme-gen.sh"
omarchy hook install theme-set "$PLUGIN_SRC/keyboard-layout-bar-widget/fcitx-theme-gen.sh" >/dev/null 2>&1 || true
"$PLUGIN_SRC/keyboard-layout-bar-widget/fcitx-theme-gen.sh" >/dev/null 2>&1 || true

# --- right-tray bar engine -------------------------------------------------
bar_id="$(ensure_clone omarchy.bar "$PREFIX.bar")"
bar_dir="$PLUGINS/$bar_id"
mkdir -p "$bar_dir"
cp /usr/share/omarchy/shell/plugins/bar/Bar.qml "$bar_dir/Bar.qml"
cp /usr/share/omarchy/shell/plugins/bar/BarModel.js "$bar_dir/BarModel.js"
python3 "$PLUGIN_SRC/right-tray-scale-bar-engine/patch-bar.py" "$bar_dir/Bar.qml"
omarchy bar use "$bar_id" >/dev/null

if ! jq -e '.bar.rightIconScale' "$CONFIG" >/dev/null; then
  "$PLUGIN_SRC/right-tray-cli/right-tray" 1.25 2 >/dev/null
fi

# --- CLI on PATH ------------------------------------------------------------
mkdir -p "$HOME/.local/bin"
ln -sf "$PLUGIN_SRC/right-tray-cli/right-tray" "$HOME/.local/bin/omarchy-right-tray"

if [[ ${OMARCHY_TOPBAR_NO_RESTART:-0} != 1 ]]; then
  omarchy-restart-shell >/dev/null 2>&1 || true
fi

cat <<EOF
Installed custom top-bar pieces:
  logo       $LOGO_ID        omarchy bar set $LOGO_ID logoSize 16
  workspaces $ws_id  omarchy bar set $ws_id glyphSize 16
  keyboard   $kbd_id  omarchy bar set $kbd_id labelGap 1
  right tray $bar_id          omarchy-right-tray 1.5 6

Sources: $DIR
EOF
