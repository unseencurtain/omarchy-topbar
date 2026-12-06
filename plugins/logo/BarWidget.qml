import QtQuick
import qs.Ui

// A larger Omarchy launcher logo. The stock omarchy.menu bar widget draws the
// same glyph, but the bar fits every icon to Style.bar.iconSize; this draws it
// at its own size and still opens the real menu.
BarWidget {
  id: root
  moduleName: "sine.omarchy-logo"

  // Size in px. Tune with:
  //   omarchy bar set sine.omarchy-logo logoSize 22
  readonly property real logoSize: Number(setting("logoSize", 20))

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: ""
    hasVisualContent: true
    fixedWidth: root.logoSize + 10
    fontSize: root.logoSize

    onPressed: function(mouseButton) {
      if (!root.bar) return
      if (mouseButton === Qt.RightButton) {
        root.bar.run("xdg-terminal-exec")
      } else if (!root.bar.shell || typeof root.bar.shell.toggle !== "function"
        || !root.bar.shell.toggle("omarchy.menu", JSON.stringify({ menu: "root" }))) {
        root.bar.run("omarchy-shell shell toggle omarchy.menu '{\"menu\":\"root\"}'")
      }
    }

    // Drawn directly instead of through WidgetButton's icon path so it can be
    // larger than Style.bar.iconSize without changing every other icon.
    OpticalGlyph {
      anchors.centerIn: parent
      width: root.logoSize
      height: root.logoSize
      text: "\ue900"
      fontFamily: "omarchy"
      fontSize: Math.round(root.logoSize * 1.6)
      paintedSize: root.logoSize
      color: button.foreground
      scale: button.pressScale
    }
  }
}
