#!/usr/bin/env python3
"""Add right-section size and spacing to an Omarchy Bar.qml copy.

Usage: patch-bar.py <path-to-Bar.qml>

Only touches the right section, and only horizontal bars. Idempotent: running
it on an already patched file does nothing. Fails loudly if the upstream
anchors move, rather than silently producing a half-patched bar.

The right section's widgets are tightened to the scaled icon plus the
requested gap, so `rightSpacing` is the actual gap between icons: 0 means
touching, N means N px. Their hit areas shrink with the slot, so neighbouring
icons do not overlap.
"""

import sys

path = sys.argv[1]
text = open(path, encoding="utf-8").read()

if "rightIconScale" in text:
    print("already patched")
    sys.exit(0)


def replace_once(old, new, label):
    global text
    if text.count(old) != 1:
        sys.exit(f"patch-bar: expected one {label}, found {text.count(old)}")
    text = text.replace(old, new, 1)


replace_once(
    "  property var layoutConfig: fallbackBarConfig.layout\n",
    """  property var layoutConfig: fallbackBarConfig.layout

  // Right-section icon size and spacing, from shell.json's bar subtree.
  // 1 and 0 are stock; both apply to every widget in the right section,
  // including ones added later.
  readonly property real rightIconScale: {
    var v = Number(barConfig ? barConfig.rightIconScale : 0)
    return isFinite(v) && v > 0 ? v : 1
  }
  readonly property real rightSpacing: {
    var v = Number(barConfig ? barConfig.rightSpacing : 0)
    return isFinite(v) && v >= 0 ? v : 0
  }
""",
    "layoutConfig line",
)

replace_once(
    """    readonly property real widgetWidth: activeItem && activeItem.visible ? (root.vertical ? root.barSize : activeItem.implicitWidth) : 0
    readonly property real widgetHeight: activeItem && activeItem.visible ? activeItem.implicitHeight : 0
""",
    """    readonly property bool rightRegion: !!owner && owner.region === "right" && !root.vertical
    // The bar's icon button leaves icon-slot minus icon-size as empty canvas.
    // Right-section widgets drop it and add the requested gap around the
    // scaled icon, so space 0 means touching and space N means an N-px gap.
    readonly property real rightBakedPadding: Style.bar.iconSlot - Style.bar.iconSize
    readonly property real rightTightWidth: Math.max(0, (activeItem ? activeItem.implicitWidth : 0) - rightBakedPadding) + root.rightSpacing / root.rightIconScale
    readonly property real rightTightHeight: Math.max(0, (activeItem ? activeItem.implicitHeight : 0) - rightBakedPadding) + root.rightSpacing / root.rightIconScale
    readonly property real widgetWidth: activeItem && activeItem.visible
      ? (root.vertical ? root.barSize : (rightRegion ? rightTightWidth : activeItem.implicitWidth)) : 0
    readonly property real widgetHeight: activeItem && activeItem.visible
      ? (root.vertical && rightRegion ? rightTightHeight : activeItem.implicitHeight) : 0
""",
    "WidgetHost widget size block",
)

replace_once(
    """    readonly property real alongLength: removalPending ? 0 : dragSource
      ? (root.barDragLengths[root.barDragHome] || 0)
      : (root.vertical ? widgetHeight : widgetWidth)
""",
    """    readonly property real alongLength: removalPending ? 0 : dragSource
      ? (root.barDragLengths[root.barDragHome] || 0)
      : (root.vertical ? widgetHeight : widgetWidth)
    // The right section is drawn larger without touching the shared
    // [bar] icon-size, and without any per-widget setting. Its host is
    // already tightened to the scaled icon plus the requested gap, so the
    // slot length is simply the scaled host.
    readonly property real regionScale: region === "right" && !root.vertical ? root.rightIconScale : 1
    readonly property real regionLength: region === "right" && !root.vertical && !dragSource && !removalPending
      ? widgetWidth * regionScale
      : alongLength
""",
    "alongLength block",
)

replace_once(
    """    implicitWidth: root.vertical ? widgetWidth : alongLength
    implicitHeight: root.vertical ? alongLength : widgetHeight
""",
    """    implicitWidth: root.vertical ? widgetWidth : regionLength
    implicitHeight: root.vertical ? regionLength : widgetHeight
""",
    "slot implicit sizes",
)

replace_once(
    """      width: root.vertical ? slot.widgetWidth : slot.alongLength
      height: root.vertical ? slot.alongLength : slot.widgetHeight
""",
    """      width: root.vertical ? slot.widgetWidth : slot.width
      height: root.vertical ? slot.height : slot.widgetHeight
""",
    "widgetArea sizes",
)

replace_once(
    """      Item {
        id: holder
        anchors.centerIn: parent
        width: slot.widgetWidth
        height: slot.widgetHeight
      }
""",
    """      Item {
        id: holder
        anchors.centerIn: parent
        width: slot.widgetWidth
        height: slot.widgetHeight
        scale: slot.regionScale
      }
""",
    "holder block",
)

open(path, "w", encoding="utf-8").write(text)
print(f"patched {path}")
