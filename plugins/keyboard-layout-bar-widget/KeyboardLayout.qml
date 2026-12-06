import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.Ui
import qs.Commons
import "KeyboardLayoutModel.js" as KeyboardLayoutModel

BarWidget {
  id: root
  moduleName: "omarchy.keyboard-layout"

  // Per-widget label, set from the shell (values are written into this
  // widget's shell.json entry and survive updates of this clone):
  //   omarchy bar set sine.keyboard-layout labelSize 11
  //   omarchy bar set sine.keyboard-layout labelWeight 600
  //   omarchy bar set sine.keyboard-layout labelTracking -0.4
  //   omarchy bar set sine.keyboard-layout labelYOffset 0.5
  //   omarchy bar set sine.keyboard-layout labelPad 2
  //   omarchy bar set sine.keyboard-layout labelGap 1
  //   omarchy bar set sine.keyboard-layout labelScaleX 0.9
  //   omarchy bar set sine.keyboard-layout labelUpper false
  // labelSize is the font size before the bar's right-tray rightIconScale.
  readonly property real labelSize: {
    var v = Number(root.setting("labelSize", NaN))
    return isFinite(v) && v > 0 ? v : Style.font.caption
  }
  readonly property int labelWeight: {
    var w = root.setting("labelWeight", undefined)
    if (w !== undefined && w !== null && String(w) !== "") {
      var n = Number(w)
      if (isFinite(n)) return Math.max(100, Math.min(900, Math.round(n)))
    }
    var b = root.setting("labelBold", false)
    return (b === true || String(b) === "true") ? 700 : 400
  }
  readonly property bool labelUpper: {
    var u = root.setting("labelUpper", true)
    return u !== false && String(u) !== "false"
  }
  // Extra space between letters, in pixels. Negative tightens wide mono
  // capitals such as "EN"; the default trims a little of that width.
  readonly property real labelTracking: {
    var v = Number(root.setting("labelTracking", -0.4))
    return isFinite(v) ? v : -0.4
  }
  // Nudge the label up or down, in pixels. Text is centered by its line box,
  // which includes descender space and can sit a hair low; 0 matches the
  // surrounding icons.
  readonly property real labelYOffset: {
    var v = Number(root.setting("labelYOffset", 0))
    return isFinite(v) ? v : 0
  }
  // Space on the label's left, in px before the bar's rightIconScale.
  readonly property real labelPad: {
    var v = Number(root.setting("labelPad", 2))
    return isFinite(v) ? v : 2
  }
  // Horizontal squeeze for the label glyphs, 1 = natural width. The bar font
  // draws a wide capital N, so a slightly condensed label reads better next
  // to the icon set without changing its height or the gap to its neighbour.
  readonly property real labelScaleX: {
    var s = Number(root.setting("labelScaleX", 1))
    return isFinite(s) && s > 0 ? s : 1
  }
  // Space on the label's right — the gap to the next right-tray widget.
  // Independent of labelPad, so the visible gap to the neighbour can be
  // tuned without moving the label's other side.
  readonly property real labelGap: {
    var g = Number(root.setting("labelGap", 1))
    return isFinite(g) ? g : 1
  }
  // The patched sine.bar trims Style.bar.iconSlot - Style.bar.iconSize from
  // every right-section widget, assuming an icon's empty canvas. A text
  // widget must reserve the same canvas, or its gap comes out that much
  // narrower than its neighbours'. Half on each side.
  readonly property real labelBase: (Style.bar.iconSlot - Style.bar.iconSize) / 2
  readonly property real labelMargin: root.labelBase + root.labelPad
  readonly property real labelRightMargin: root.labelBase + root.labelGap

  // ---- Language switcher: dropdown, last-IM toggle, kana toggle --------
  // These mirror the unseencurtain.languages plugin, built on top of the
  // shell's own InputMethodState so the bar and Super+I share one reader.
  property string lastCjk: "mozc"
  property bool katakana: false
  property bool cursorActive: false
  property int cursorIndex: -1

  readonly property var languages: [
    { im: "keyboard-us", short: "EN", name: "English", detail: "US keyboard" },
    { im: "mozc", short: "あ", name: "Japanese", detail: "Hiragana" },
    { im: "pinyin", short: "中", name: "Chinese", detail: "Pinyin" },
    { im: "hangul", short: "한", name: "Korean", detail: "Hangul" }
  ]

  readonly property string currentIm: String(inputState.current || "")
  readonly property int activeIndex: {
    for (var i = 0; i < languages.length; i++)
      if (languages[i].im === root.currentIm) return i
    return 0
  }
  readonly property string barLabel: {
    if (root.currentIm === "mozc") return root.katakana ? "ア" : "あ"
    if (root.currentIm === "keyboard-us" || root.currentIm.indexOf("keyboard-") === 0)
      return root.labelUpper ? "EN" : "en"
    for (var i = 0; i < languages.length; i++)
      if (languages[i].im === root.currentIm) return languages[i].short
    var fallback = String(root.inputLabel || "")
    return root.labelUpper ? fallback.toUpperCase() : fallback
  }
  readonly property string stateDir: Quickshell.env("HOME") + "/.local/state/sine.keyboard-layout"

  function moveCursor(dy) {
    root.cursorActive = true
    if (root.cursorIndex < 0) root.cursorIndex = root.activeIndex
    else root.cursorIndex = Math.max(0, Math.min(root.languages.length - 1, root.cursorIndex + dy))
  }

  function switchTo(im) {
    if (!im || actionProc.running) return
    root.cursorActive = false
    root.cursorIndex = -1
    actionProc.command = ["sh", "-c", im === "keyboard-us"
      ? "fcitx5-remote -s keyboard-us && fcitx5-remote -c"
      : "fcitx5-remote -s " + im + " && fcitx5-remote -o"]
    actionProc.running = true
    panelRoot.close()
  }

  // Alt+I: from a keyboard layout go to the last CJK method, and from any
  // CJK method go back to English. That is the "EN <-> 日本語" toggle,
  // whatever CJK method was chosen last.
  function toggleLast() {
    var target = root.currentIm.indexOf("keyboard-") === 0 ? root.lastCjk : "keyboard-us"
    if (!root.currentIm || target === root.currentIm) return
    root.switchTo(target)
  }

  function debugState(): string {
    return "cur=" + root.currentIm + " last=" + root.lastCjk + " kana=" + root.katakana +
      " methods=" + ((root.inputState.methods || []).length) + " running=" + actionProc.running +
      " popup=" + panelRoot.opened +
      " rootW=" + root.implicitWidth + " btnW=" + button.implicitWidth +
      " txtW=" + labelMetrics.advanceWidth(root.barLabel) + " slot=" + Style.bar.iconSlot + "/" + Style.bar.iconSize
  }

  // Alt+U: Hiragana <-> Katakana while mozc is active. fcitx5 has no mode
  // API, so flip a state file and send mozc's direct mode-switch key with
  // wtype; every bar label reconciles from the file.
  function toggleKana() {
    if (root.currentIm !== "mozc") return
    root.katakana = !root.katakana
    kanaProc.command = ["sh", "-c",
      "f=\"" + root.stateDir + "/katakana\"; mkdir -p \"$(dirname \"$f\")\"; " +
      "if [ \"$(cat \"$f\" 2>/dev/null)\" = \"1\" ]; then " +
      "printf '0' > \"$f\"; wtype -k Hiragana; " +
      "else printf '1' > \"$f\"; wtype -k Katakana; fi"]
    kanaProc.running = true
  }

  function persistLastCjk() {
    lastCjkWrite.command = ["sh", "-c",
      "f=\"" + root.stateDir + "/lastcjk\"; mkdir -p \"$(dirname \"$f\")\"; printf '%s' '" + root.lastCjk + "' > \"$f\""]
    lastCjkWrite.running = true
  }

  onInputStateChanged: {
    var cur = String(root.inputState.current || "")
    if (cur === "" || cur.indexOf("keyboard-") === 0) return
    if (cur !== root.lastCjk) {
      root.lastCjk = cur
      root.persistLastCjk()
    }
  }


  property string layoutFull: ""
  // The keyboard the last reading spoke for, which is the one a click switches,
  // and separately the one activelayout named as being typed on. A reading
  // confirms the first is really there, so the click has a keyboard to reach
  // from the first reading onwards rather than only after a switch, and stops
  // naming one that has been unplugged.
  property string keyboardName: ""
  property string typedKeyboardName: ""
  // Whether the last reading left the seat's shape in doubt.
  property bool keyboardUnresolved: false
  // Nothing to read or switch on the single-layout install most people run, so
  // the widget ships on the bar and stays out of the way until there are two.
  // An older Hyprland that doesn't report the list keeps showing the label.
  property bool multipleLayouts: true
  // Where the reading sits in the layout list, how long that list is, and every
  // keyboard sharing it. A switch moves that set together, so it needs all three.
  property int layoutIndex: 0
  property int layoutCount: 0
  property var syncNames: []
  // Short language code per layout description ("English (US)": "en"), read from
  // xkb's own table rather than maintained by hand.
  property var layoutBriefs: ({})
  // The table is only needed once the widget shows a label, which a seat with
  // one layout and one input method never does, so it's read on first need.
  property bool layoutsRead: false
  property bool briefsRequested: false
  readonly property bool needsBriefs: layoutsRead && (multipleLayouts || multipleInputs)
  onNeedsBriefsChanged: loadBriefs()

  function loadBriefs() {
    if (!needsBriefs || briefsRequested) return
    briefsRequested = true
    briefsProc.running = true
  }
  readonly property string layoutLabel: KeyboardLayoutModel.shortLabel(layoutFull, layoutBriefs)
  readonly property var inputState: InputMethodState.state
  readonly property bool multipleInputs: (inputState.methods || []).length > 1
  readonly property string inputLabel: KeyboardLayoutModel.inputLabel(inputState, layoutLabel)

  // A query already in flight was started before this event, so it may read the
  // layout the switch replaced. Remember the request and re-run once it lands
  // rather than dropping it; nothing else would correct the label afterwards.
  property bool refreshPending: false

  function refresh() {
    if (queryProc.running) {
      refreshPending = true
      return
    }

    refreshPending = false
    queryProc.running = true
  }

  // Keyboards someone can actually type on, which is not everything Hyprland
  // calls a keyboard.
  function typedKeyboards(keyboards) {
    return keyboards.filter(k => KeyboardLayoutModel.isTypedKeyboard(k.name))
  }

  // The main flag names no keyboard for long: fcitx5 takes it with the virtual
  // keyboard it binds to inject, which leaves no typed keyboard holding it and
  // nothing to read at all, and once that unbinds it lands on whichever device
  // Hyprland saw last, a power button included. Go by layout progress instead,
  // and by the keyboard activelayout named.
  function selectKeyboard(typed) {
    return KeyboardLayoutModel.selectKeyboard(typed, root.typedKeyboardName)
  }

  // switchxkblayout is a hyprctl command rather than a dispatcher, so it has to
  // be run rather than sent over the dispatch socket.
  //
  // Move every keyboard holding the same layout list, rather than the single one
  // the last reading spoke for. Naming one device puts the whole switch behind
  // UNTYPED_KEYBOARDS recognising every non-keyboard by name, and that list
  // cannot keep up with what a seat carries: vendor hotkey blocks
  // (intel-hid-events, dell-wmi-hotkeys), HID consumer controls, and Bluetooth
  // AVRCP endpoints from a pair of headphones all arrive holding the seat's
  // layout list, and they sort ahead of the keyboard being typed on. The click
  // then advances a device nobody types on; that device is now the furthest
  // along, so it wins the next reading too, and the label describes it while the
  // real keyboard never moved.
  //
  // An absolute index rather than "next", because "next" advances each device
  // from wherever it already sits: a seat that has drifted apart stays drifted
  // and merely inverts. One index converges them in a single click, and a seat
  // in lockstep is what leaves the reading nothing to disagree about afterwards.
  //
  // Keyboards given their own kb_layout hold a different list and are left out:
  // an index into this list would not mean the same layout to them.
  function cycleLayout() {
    if (!root.bar || root.layoutCount < 2 || root.syncNames.length === 0) return
    const next = (root.layoutIndex + 1) % root.layoutCount
    root.bar.run(root.syncNames.map(name =>
      "hyprctl switchxkblayout -- " + Util.shellQuote(name) + " " + next).join("; "))
    refreshTimer.restart()
  }

  Component.onCompleted: {
    refresh()
    lastCjkRead.command = ["sh", "-c",
      "cat \"" + root.stateDir + "/lastcjk\" 2>/dev/null || printf 'mozc'"]
    lastCjkRead.running = true
  }

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      if (!event || !event.name) return
      var name = String(event.name)
      // The event names the keyboard that switched ahead of the layout it moved
      // to, and that is the keyboard being typed on whatever holds the main flag.
      if (name === "activelayout") {
        const named = KeyboardLayoutModel.eventKeyboardName(event)
        if (named) root.typedKeyboardName = named
      }

      // A reload that adds a layout to kb_layout decides whether the widget
      // shows at all, and leaves every keyboard on the layout it was already
      // reading, so it raises no activelayout to notice it by.
      if (name.indexOf("activelayout") !== -1 || name === "configreloaded") root.refresh()
    }
  }

  Process {
    id: queryProc
    command: ["hyprctl", "-j", "devices"]
    onRunningChanged: {
      if (running) {
        stallTimer.restart()
        return
      }

      stallTimer.stop()
      if (root.refreshPending) root.refresh()
    }
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        // A reading that failed leaves the seat in doubt, so the timer below
        // asks again: a device change is announced once, and nothing else
        // would bring the label back to it.
        let listed
        try {
          listed = JSON.parse(text || "{}").keyboards
        } catch (e) {
          root.keyboardUnresolved = true
          return
        }

        // A query the watchdog killed reports nothing at all, and an empty
        // string parses into the same shape a seat with no keyboards would.
        // Tell them apart by the list itself, so only a reading that reached
        // hyprctl gets to speak for the seat.
        if (!Array.isArray(listed)) {
          root.keyboardUnresolved = true
          return
        }

        const typed = root.typedKeyboards(listed)
        const kb = root.selectKeyboard(typed)
        if (!kb || !kb.active_keymap) {
          // Either the last keyboard has been unplugged, which the label has to
          // stop describing and the click has to stop naming, or keyboards are
          // there and none of them reports a keymap. Both leave the shape in
          // doubt, so keep asking rather than letting a count from before it
          // changed settle the poll.
          root.keyboardUnresolved = true
          if (typed.length === 0) {
            root.layoutFull = ""
            root.keyboardName = ""
          }
          return
        }

        root.keyboardUnresolved = false
        root.keyboardName = String(kb.name || "")
        root.multipleLayouts = kb.layout === undefined || String(kb.layout).indexOf(",") !== -1
        root.layoutsRead = true
        root.layoutIndex = kb.active_layout_index || 0
        root.layoutCount = kb.layout === undefined ? 0 : String(kb.layout).split(",").length
        // Buttons and virtual keyboards are included on purpose: they hold the
        // same list, and leaving them behind is what lets a reading drift onto
        // one of them later.
        root.syncNames = listed.filter(k => String(k.layout) === String(kb.layout))
                               .map(k => String(k.name || ""))
                               .filter(name => name !== "")
        root.layoutFull = kb.active_keymap
      }
    }
  }

  // The table only changes when xkb data is upgraded, so read it once, when
  // first needed, and leave it alone. The bar is built per monitor, so this
  // runs once per widget.
  // The exotic rulesets cover layouts like trans (IPA) that ship in the same xkb
  // package and set just as well, so load them or those labels lose their code.
  Process {
    id: briefsProc
    command: ["xkbcli", "list", "--load-exotic"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.layoutBriefs = KeyboardLayoutModel.layoutBriefs(text)
    }
  }

  Timer {
    id: refreshTimer
    interval: 600
    onTriggered: root.refresh()
  }

  // A query that never returns would freeze the label until the shell restarts,
  // since a Process that is already running can't be re-run. Give up on one that
  // overstays so the next refresh gets through, and ask again: the reading it
  // never delivered may have been the only one due on a settled seat, and
  // nothing else would come back for it.
  Timer {
    id: stallTimer
    interval: 5000
    onTriggered: {
      queryProc.running = false
      refreshTimer.restart()
    }
  }

  // Which keyboard on a crowded seat the label is describing changes when a
  // device arrives or leaves, which Hyprland raises no event for, so read the
  // seat again whenever /dev/input changes.
  Connections {
    target: InputDevices
    function onChanged() { root.refresh() }
  }

  // Ask again until a first reading lands, so a query that failed at login
  // still recovers, and while a reading has left the seat's shape in doubt. A
  // settled seat has neither, and is left alone rather than spawning hyprctl
  // forever for an answer only a device change can alter.
  Timer {
    interval: 10000
    running: !root.keyboardName || root.keyboardUnresolved || !InputDevices.healthy
    repeat: true
    onTriggered: root.refresh()
  }

  Process {
    id: actionProc
  }

  Process {
    id: kanaProc
  }

  Process {
    id: lastCjkRead
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var v = String(text || "").trim()
        if (v !== "" && v.indexOf("keyboard-") !== 0) root.lastCjk = v
      }
    }
  }

  Process {
    id: lastCjkWrite
  }

  FileView {
    path: root.stateDir + "/katakana"
    watchChanges: true
    printErrors: false
    onLoaded: root.katakana = String(text()).trim() === "1"
    onFileChanged: reload()
  }

  ShellIpc {
    target: "sine.keyboard-layout"

    function open(): void { panelRoot.open() }
    function close(): void { panelRoot.close() }
    function toggle(): void { panelRoot.toggle() }
    function toggleLast(): void { root.toggleLast() }
    function toggleKana(): void { root.toggleKana() }
    function debug(): string { return root.debugState() }
  }

  visible: inputLabel !== "" && KeyboardLayoutModel.showIndicator(layoutLabel, multipleLayouts, multipleInputs)
  // Match the icon widgets' reserved canvas so sine.bar's right-tray trim
  // leaves the same visible gap on both sides of the label. The text is
  // anchored by its left edge, so labelRightMargin is exactly the distance
  // from the label's ink to the next widget.
  implicitWidth: Math.ceil(labelMetrics.advanceWidth(root.barLabel) * root.labelScaleX
    + root.labelMargin + root.labelRightMargin)
  implicitHeight: button.implicitHeight

  FontMetrics {
    id: labelMetrics
    font.family: root.fontFamily
    font.pixelSize: root.labelSize
    font.weight: root.labelWeight
    font.letterSpacing: root.labelTracking
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.barLabel
    fontSize: root.labelSize
    horizontalMargin: root.labelMargin
    // The built-in label has no weight control, so draw the text ourselves
    // and leave the button to size and handle the click.
    labelVisible: false
    tooltipText: KeyboardLayoutModel.inputTooltip(root.inputState, root.layoutFull, root.multipleLayouts)
    onPressed: function(button) {
      if (button === Qt.LeftButton) panelRoot.toggle()
      else if (button === Qt.MiddleButton) InputMethodState.cycle()
      else if (root.multipleLayouts) root.cycleLayout()
    }

    Text {
      id: labelText
      anchors.left: parent.left
      anchors.leftMargin: root.labelMargin
      anchors.verticalCenter: parent.verticalCenter
      anchors.verticalCenterOffset: root.labelYOffset
      text: root.barLabel
      textFormat: Text.PlainText
      color: button.foreground
      font.family: root.fontFamily
      font.pixelSize: root.labelSize
      font.weight: root.labelWeight
      font.letterSpacing: root.labelTracking
      // Grayscale antialiasing: NativeRendering draws subpixel colour
      // fringes that look glitchy once the bar scales the label.
      renderType: Text.QtRendering
      transform: Scale {
        origin.x: 0
        origin.y: labelText.height / 2
        xScale: root.labelScaleX
      }
    }
  }

  // The dropdown lives in a Panel child so a bar widget can own a popup
  // without turning into a Panel itself.
  Panel {
    id: panelRoot
    bar: root.bar
    moduleName: root.moduleName
    manageIpc: false

    KeyboardPanel {
      id: popupPanel
      anchorItem: button
      owner: panelRoot
      bar: root.bar
      open: panelRoot.opened
      focusTarget: keyCatcher
      contentWidth: popupPanel.fittedContentWidth(Style.space(300))
      contentHeight: popupPanel.fittedContentHeight(column.implicitHeight)

      PanelKeyCatcher {
        id: keyCatcher
        anchors.fill: parent
        onCloseRequested: panelRoot.close()
        onTabRequested: function(direction) { if (root.bar) root.bar.switchPanelFrom(panelRoot, direction) }
        onMoveRequested: function(dx, dy) { if (dy !== 0) root.moveCursor(dy) }
        onActivateRequested: {
          if (root.cursorActive && root.cursorIndex >= 0) root.switchTo(root.languages[root.cursorIndex].im)
          else root.switchTo(root.languages[root.activeIndex].im)
        }

        Column {
          id: column
          width: parent.width
          spacing: Style.space(8)

          PanelSectionHeader {
            text: "INPUT METHOD"
            foreground: root.bar ? root.bar.foreground : Color.foreground
            fontFamily: root.fontFamily
          }

          Column {
            width: column.width
            spacing: Style.space(2)

            Repeater {
              model: root.languages

              delegate: CursorSurface {
                id: row
                required property int index
                required property var modelData
                readonly property bool isActive: modelData.im === root.currentIm

                width: parent.width
                height: Style.space(38)
                foreground: root.bar ? root.bar.foreground : Color.foreground
                hasCursor: root.cursorActive && root.cursorIndex === row.index
                current: isActive

                MouseArea {
                  anchors.fill: parent
                  hoverEnabled: true
                  cursorShape: Qt.PointingHandCursor
                  onClicked: root.switchTo(row.modelData.im)
                  onContainsMouseChanged: {
                    if (containsMouse) {
                      root.cursorActive = true
                      root.cursorIndex = row.index
                    }
                  }
                }

                Text {
                  id: shortLabel
                  anchors.left: parent.left
                  anchors.leftMargin: Style.space(10)
                  anchors.verticalCenter: parent.verticalCenter
                  width: Style.space(32)
                  text: row.modelData.im === "mozc"
                    ? (root.katakana ? "ア" : "あ") : row.modelData.short
                  color: row.isActive ? Color.accent : (root.bar ? root.bar.foreground : Color.foreground)
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.body
                  font.weight: 400
                  horizontalAlignment: Text.AlignHCenter
                }

                Column {
                  anchors.left: shortLabel.right
                  anchors.leftMargin: Style.space(10)
                  anchors.right: check.left
                  anchors.rightMargin: Style.space(8)
                  anchors.verticalCenter: parent.verticalCenter
                  spacing: 0

                  Text {
                    width: parent.width
                    text: row.modelData.name
                    color: root.bar ? root.bar.foreground : Color.foreground
                    font.family: root.fontFamily
                    font.pixelSize: Style.font.body
                    elide: Text.ElideRight
                  }

                  Text {
                    width: parent.width
                    text: row.modelData.im === "mozc"
                      ? (root.katakana ? "Katakana" : "Hiragana") : row.modelData.detail
                    color: root.bar ? Qt.darker(root.bar.foreground, 1.55) : Color.foreground
                    font.family: root.fontFamily
                    font.pixelSize: Style.font.caption
                    elide: Text.ElideRight
                  }
                }

                Text {
                  id: check
                  anchors.right: parent.right
                  anchors.rightMargin: Style.space(10)
                  anchors.verticalCenter: parent.verticalCenter
                  visible: row.isActive
                  text: "✓"
                  color: root.bar ? root.bar.foreground : Color.foreground
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.body
                }
              }
            }
          }
        }
      }
    }
  }
}
