import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.UPower
import Quickshell.Wayland
import Quickshell.Widgets
import qs.Commons
import qs.Ui
import "words.js" as W

Item {
  id: root
  property var shell: null
  property var manifest: null
  property bool opened: false

  readonly property color void_: "#0d0d10"
  readonly property color plate: "#1c1c22"
  readonly property color bone: "#f1ece0"
  readonly property color orange: "#ff7a3d"
  readonly property color cobalt: "#4a64f5"
  readonly property color red: "#ee4558"
  readonly property color amber: "#f7b74f"
  readonly property color mint: "#a9d8c2"
  readonly property color quiet: "#acb6c0"
  readonly property color track: "#36383f"
  readonly property string big: "Dela Gothic One"
  readonly property string home: Quickshell.env("HOME")
  readonly property string share: decodeURIComponent(Qt.resolvedUrl("icons").toString().replace("file://", ""))
  FontLoader { source: Qt.resolvedUrl("fonts/Pult-Regular.ttf") }
  FontLoader { source: Qt.resolvedUrl("fonts/Pult-Bold.ttf") }
  FontLoader { source: Qt.resolvedUrl("fonts/DelaGothicOne-Regular.ttf") }


  // ---- вызов
  function open(payload) {
    root.stage = 0; root.opened = true; root.dropQuestion()
    root.refresh()
    rise.restart()
    Qt.callLater(function() { if (root.opened) { keys.forceActiveFocus(); if (!root.current) root.current = firstApp } })
  }
  function close() { root.opened = false; root.dropQuestion() }
  function dismiss() {
    root.opened = false; root.dropQuestion()
    if (root.shell && typeof root.shell.hide === "function") root.shell.hide("niteover.omapult")
  }
  function toggle() { if (root.opened) dismiss(); else open("{}") }
  function run(cmd) { root.dismiss(); Quickshell.execDetached(cmd) }

  // ---- появление: корпус мягко подрастает, плашки проявляются волной
  property int stage: 0
  property real rising: 1
  ParallelAnimation {
    id: rise
    NumberAnimation { target: root; property: "rising"; from: 0; to: 1; duration: Style.duration(240); easing.type: Easing.OutQuint }
    NumberAnimation { target: root; property: "stage"; from: 0; to: 30; duration: Style.duration(180) }
  }

  // ---- погода: место уходит чужому сервису, поэтому сначала спрашиваем
  property bool asking: false
  function dropQuestion() { if (root.asking) { root.asking = false; root.current = clock } }
  readonly property string statusTool: Qt.resolvedUrl("bin/status").toString().replace("file://", "")
  function weather(on) {
    root.asking = false; root.current = clock
    var next = Object.assign({}, root.status, { weatherChoice: on ? "on" : "off" })
    if (!on) delete next.weather
    root.status = next
    weatherSet.exec([root.statusTool, "weather", on ? "on" : "off"])
  }
  Process { id: weatherSet; onExited: statusFile.reload() }

  // ---- выбор стрелками: ближайшая плашка в ту сторону
  property var spots: []
  property var current: null
  property Item firstApp: null
  function go(dx, dy) {
    var from = current || firstApp
    if (!from) return
    var a = from.mapToItem(deckBox, from.width / 2, from.height / 2), best = null, score = 1e9
    for (var i = 0; i < spots.length; i++) {
      var s = spots[i]
      if (!s || s === from || !s.usable || !s.visible) continue
      var hw = s.width / 2, hh = s.height / 2, p = s.mapToItem(deckBox, hw, hh)
      var along = dx ? (p.x - a.x) * dx : (p.y - a.y) * dy
      var gap = dx ? Math.max(0, Math.abs(p.y - a.y) - hh) : Math.max(0, Math.abs(p.x - a.x) - hw)
      if (along < 8) continue
      var v = along + gap * 3
      if (v < score) { score = v; best = s }
    }
    if (best) current = best
  }

  // ---- данные
  property var status: ({})
  property var claude: ({})
  property var codex: ({})
  property var agents: []
  property var unread: 0
  readonly property int waiting: agents.filter(function(a) { return a.state === "wait" }).length
  readonly property bool online: (status.link || "ok") !== "nonet"
  readonly property bool linked: status.link === "ok"
  readonly property bool linkKnown: linked || status.link === "nonet" || status.link === "noserver"
  readonly property var player: {
    var l = Mpris.players.values
    for (var i = 0; i < l.length; i++) if (l[i].isPlaying) return l[i]
    return l.length ? l[0] : null
  }
  property date now: new Date()

  function parse(t, d) {
    try {
      var value = JSON.parse(t)
      return value !== null && typeof value === "object" && Array.isArray(value) === Array.isArray(d) ? value : d
    } catch (e) { return d }
  }
  function limits(d) {
    // не Array.isArray: из modelData список приходит не как массив JS
    var l = d.limits && d.limits.length > 0 && typeof d.limits !== "string" ? d.limits : [], a = l[0] || {}, b = l[1] || {}
    var f = function(x) { return x.resetsAt && new Date(x.resetsAt) < root.now ? 0 : Math.max(0, Math.min(1, Number(x.percent) || 0)) }
    var age = root.now - new Date(d.limitsFetchedAt || d.updatedAt || 0)
    return { known: l.length > 0, five: f(a), week: f(b), top: Math.max(f(a), f(b)), stale: d.limitsStale === true || age > 1800000 }
  }
  function heat(v, calm) { return v >= .9 ? red : v >= .7 ? amber : calm }
  function refresh() { root.now = new Date(); stat.running = true; claudeFile.reload(); codexFile.reload(); inbox.reload(); if (!agentList.running) agentList.running = true }

  Timer { interval: 1000; repeat: true; running: root.opened; onTriggered: root.now = new Date() }
  Timer { interval: 5000; repeat: true; running: root.opened; onTriggered: if (!agentList.running) agentList.running = true }
  Timer { interval: 60000; repeat: true; running: true; onTriggered: stat.running = true }
  Process { id: stat; running: true; command: ["timeout", "-k", "2s", "25s", Qt.resolvedUrl("bin/status").toString().replace("file://", "")]; onExited: statusFile.reload() }
  FileView { id: statusFile; path: root.home + "/.local/state/omapult/status.json"; watchChanges: true; printErrors: false; onFileChanged: reload(); onLoadFailed: root.status = ({}); onLoaded: root.status = root.parse(text(), {}) }
  FileView { id: claudeFile; path: root.home + "/.local/state/omarchy/agents/usage/claude.json"; printErrors: false; onLoaded: root.claude = root.parse(text(), {}) }
  FileView { id: codexFile; path: root.home + "/.local/state/omarchy/agents/usage/codex.json"; printErrors: false; onLoaded: root.codex = root.parse(text(), {}) }
  FileView {
    id: inbox; path: root.home + "/.local/state/omarchy/omabrow/inbox.json"; printErrors: false
    onLoaded: root.unread = root.parse(text(), []).filter(function(n) { return n && /telegram/i.test(String(n.app) + n.desktopEntry) }).length
  }
  Process {
    id: agentList
    command: ["bash", Qt.resolvedUrl("agents-list.sh").toString().replace("file://", "")]
    stdout: StdioCollector {
      onStreamFinished: {
        var next = root.parse(text, []).filter(function(row) { return row && typeof row === "object" })
        if (JSON.stringify(root.agents) !== JSON.stringify(next)) root.agents = next
      }
    }
  }

  // ---- «Назад к делу»: помним рабочее окно, из которого ушли в переписку или музыку
  property var trail: []
  readonly property var side: /telegram|whatsapp|discord|messages|cliamp|music|helium-launcher/i
  Connections {
    target: Hyprland
    function onActiveToplevelChanged() {
      var t = Hyprland.activeToplevel
      if (!t || !t.wayland) return
      if (root.side.test(String(t.wayland.appId))) return
      var a = "0x" + t.address, l = root.trail.filter(function(x) { return x !== a })
      l.unshift(a); root.trail = l.slice(0, 8)
    }
  }
  function back() {
    var t = Hyprland.activeToplevel, here = t ? "0x" + t.address : ""
    var alive = Hyprland.toplevels.values.map(function(w) { return "0x" + w.address })
    for (var i = 0; i < root.trail.length; i++) {
      var a = root.trail[i]
      if (a === here || alive.indexOf(a) < 0) continue
      Hyprland.dispatch("hl.dsp.focus({ window = \"address:" + a + "\" })")
      return "ok"
    }
    return "none"
  }
  function jump(agent) {
    root.dismiss()
    if (/^0x[0-9a-f]+$/.test(agent.window || "")) Hyprland.dispatch("hl.dsp.focus({ window = \"address:" + agent.window + "\" })")
  }
  IpcHandler {
    target: "omapult"
    function toggle(): void { root.toggle() }
    function open(): void { root.open("{}") }
    function close(): void { root.dismiss() }
    function back(): string { return root.back() }
    function weather(choice: string): string { if (choice !== "on" && choice !== "off") return "on | off"; root.weather(choice === "on"); return "ok" }
    function key(name: string): void { keys.act(name) }
    function state(): string { return JSON.stringify({ opened: root.opened, current: root.current ? root.current.objectName : "", link: root.status.link, agents: root.agents.length, waiting: root.waiting, spots: root.spots.length }) }
  }

  component Big: Text {
    textFormat: Text.PlainText
    font.family: root.big
    color: root.void_
    renderType: Text.NativeRendering
  }

  // Свой набор: ~/.config/omapult/apps.json, такой же список. Имена n: файлы из icons/marks.
  property var ownApps: []
  FileView { path: root.home + "/.config/omapult/apps.json"; watchChanges: true; printErrors: false; onFileChanged: reload(); onLoadFailed: root.ownApps = []; onLoaded: root.ownApps = root.parse(text(), []).filter(function(a) { return a && a.n && a.c && a.r }).slice(0, 12) }
  readonly property var apps: ownApps.length ? ownApps : [
    { n: "foot", c: "#f1ece0", r: ["omarchy-launch-terminal"] },
    { n: "helium", c: "#7d92ff", r: ["omarchy-launch-or-focus", "helium", "helium-browser"] },
    { n: "telegram", c: "#5cc4e8", r: ["omarchy-launch-or-focus", "org.telegram.desktop", "gtk-launch org.telegram.desktop"] },
    { n: "obsidian", c: "#b79bea", r: ["omarchy-launch-or-focus", "obsidian", "gtk-launch obsidian"] },
    { n: "claude", c: "#ff7a3d", r: ["omarchy-launch-terminal", "bash", "-ic", "claude; exec bash"] },
    { n: "codex", c: "#a9d8c2", r: ["omarchy-launch-terminal", "bash", "-ic", "codex; exec bash"] },
    { n: "folio", c: "#f7b74f", r: ["omarchy-launch-files"] },
    { n: "ytmusic", c: "#ff9fb0", r: ["omarchy-launch-or-focus-tui", "cliamp --provider ytmusic"] },
    { n: "youtube", c: "#ee4558", r: ["omarchy-launch-or-focus-webapp", "YouTube", "https://youtube.com/"] },
    { n: "omasnap", c: "#ff9fb0", r: ["sh", "-c", "sleep .25; omarchy capture screenshot"] },
    { n: "bitwarden", c: "#5cc4e8", r: ["omarchy-launch-or-focus", "bitwarden", "gtk-launch bitwarden"] },
    { n: "power", c: "#ee4558", r: ["omarchy-menu", "summon", "system"] }
  ]

  OverlayWindow {
    id: win
    shown: root.opened
    WlrLayershell.namespace: "niteover-omapult"

    Rectangle { anchors.fill: parent; color: "#000000"; opacity: .55 }
    MouseArea { anchors.fill: parent; onClicked: root.dismiss() }

    Item {
      id: keys
      anchors.fill: parent
      focus: true
      function act(n) {
        if (n === "left") root.go(-1, 0); else if (n === "right") root.go(1, 0)
        else if (n === "up") root.go(0, -1); else if (n === "down") root.go(0, 1)
        else if (n === "enter") { if (root.current && root.current.visible && root.current.usable) root.current.press() }
        else if (n === "space") { if (root.player) root.player.togglePlaying() }
        else if (n === "esc") root.dismiss()
      }
      Keys.onPressed: function(e) {
        var m = {}; m[Qt.Key_Left] = "left"; m[Qt.Key_Right] = "right"; m[Qt.Key_Up] = "up"; m[Qt.Key_Down] = "down"
        m[Qt.Key_Return] = "enter"; m[Qt.Key_Enter] = "enter"; m[Qt.Key_Space] = "space"; m[Qt.Key_Escape] = "esc"
        if (e.key === Qt.Key_Tab) { root.go(1, 0); e.accepted = true; return }
        // Удержанный Enter не должен сам ответить на вопрос.
        if (e.isAutoRepeat && (m[e.key] === "enter" || m[e.key] === "space")) { e.accepted = true; return }
        if (m[e.key]) { act(m[e.key]); e.accepted = true }
      }
    }

    // корпус
    Rectangle {
      id: deckBox
      width: 1006; height: 678
      anchors.centerIn: parent
      anchors.verticalCenterOffset: 12
      radius: 34
      color: root.void_
      readonly property real fit: Math.max(0, Math.min(1, (win.width - 40) / width, (win.height - 60) / height))
      transform: Scale { origin.x: 503; origin.y: 339; xScale: deckBox.fit * (.95 + .05 * root.rising); yScale: xScale }
      opacity: Math.min(1, root.rising * 1.6)
      MouseArea { anchors.fill: parent }

      // колено рамки
      Item {
        x: 40; y: 22; width: 270; height: 62; clip: true
        Rectangle { width: 300; height: 90; radius: 18; color: "transparent"; border.width: 4; border.color: root.orange }
      }
      // верх рамки = заряд
      Row {
        id: cells
        x: 318; y: 20; spacing: 4
        readonly property var bat: UPower.displayDevice
        readonly property real level: bat && bat.ready ? bat.percentage : 0
        readonly property bool plugged: !UPower.onBattery
        Repeater {
          model: 20
          Rectangle {
            required property int index
            width: 27; height: 8; radius: 2
            color: cells.plugged ? root.mint : cells.level <= .1 ? root.red : cells.level <= .25 ? root.amber : root.bone
            opacity: root.stage > 6 && index < Math.max(1, Math.round(cells.level * 20)) ? 1 : .14
          }
        }
      }
      Big { x: 944; y: 13; width: 48; horizontalAlignment: Text.AlignRight; text: Math.round(cells.level * 100) + "%"; font.pixelSize: 16; color: root.bone }

      // бок рамки = столы: где что открыто
      Repeater {
        model: 5
        Spot {
          id: ws
          required property int index
          deck: root; order: 6 + index
          objectName: "desk" + (index + 1)
          readonly property int wsId: { var m = Hyprland.focusedMonitor; var a = m && m.activeWorkspace ? m.activeWorkspace.id : 1; return Math.floor((Math.max(1, a) - 1) / 10) * 10 + index + 1 }
          readonly property var space: { var v = Hyprland.workspaces.values; for (var i = 0; i < v.length; i++) if (v[i].id === wsId) return v[i]; return null }
          readonly property bool here: { var m = Hyprland.focusedMonitor; return !!(m && m.activeWorkspace && m.activeWorkspace.id === wsId) }
          readonly property var app: space && space.toplevels.values.length ? space.toplevels.values[0] : null
          readonly property var mark: app && app.wayland ? icons.look(app.wayland.appId, app.title, app.address) : null
          x: 14; y: 92 + index * 115; width: 56; height: index === 4 ? 112 : 109
          radius: 12; bottomLeftRadius: index === 4 ? 20 : 12
          color: sel ? root.cobalt : app ? "#2b2b34" : root.plate
          Rectangle { visible: ws.here; x: 0; anchors.verticalCenter: parent.verticalCenter; width: 4; height: 40; radius: 2; color: root.orange }
          Image { anchors.centerIn: parent; width: 32; height: 32; sourceSize: Qt.size(96, 96); source: ws.mark ? "file://" + ws.mark : ""; visible: !!ws.mark }
          Big { anchors.centerIn: parent; visible: !ws.mark; text: ws.index + 1; color: root.bone; opacity: ws.app || ws.here ? 1 : .55; font.pixelSize: 20 }
          onHit: { root.dismiss(); Hyprland.dispatch("hl.dsp.focus({ workspace = \"" + wsId + "\" })") }
        }
      }

      // лицо и агенты
      ClippingRectangle {
        x: 80; y: 52; width: 226; height: 612; radius: 18; color: "#15356b"
        opacity: root.stage > 5 ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Style.duration(160); easing.type: Easing.OutCubic } }
        Image {
          width: 226; height: 612
          fillMode: Image.PreserveAspectCrop
          horizontalAlignment: Image.AlignLeft
          source: Qt.resolvedUrl("face.jpg"); asynchronous: true
        }
        Column {
          anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 10 }
          spacing: 6
          Repeater {
            model: root.agents.slice(0, 4)
            Spot {
              id: ag
              required property var modelData
              required property int index
              deck: root; order: 12 + index
              objectName: "agent"
              width: parent.width; height: 48; radius: 12
              readonly property bool waits: modelData.state === "wait"
              readonly property bool busy: modelData.state !== "idle"
              color: sel ? root.cobalt : waits ? root.orange : root.void_
              Component.onDestruction: { var me = ag; root.spots = root.spots.filter(function(s) { return s !== me }); if (root.current === me) root.current = root.firstApp }
              Image { x: 8; anchors.verticalCenter: parent.verticalCenter; width: 32; height: 32; sourceSize: Qt.size(96, 96); source: "file://" + root.share + "/logos/" + (ag.modelData.kind || "claude") + ".svg" }
              Text {
                x: 50; width: parent.width - (ag.busy ? 88 : 60); anchors.verticalCenter: parent.verticalCenter
                text: ag.modelData.name || "~"; textFormat: Text.PlainText; elide: Text.ElideRight
                wrapMode: Text.Wrap; maximumLineCount: 2; lineHeight: .95
                font.family: "Pult"; font.bold: true; font.pixelSize: 13
                color: ag.waits && !ag.sel ? root.void_ : root.bone
              }
              Row {
                visible: ag.busy
                anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                spacing: 3
                Repeater { model: 3; Rectangle { required property int index; width: 5; height: ag.waits ? 18 : 6; radius: 2; color: ag.waits && !ag.sel ? root.void_ : root.bone; opacity: ag.waits || root.now.getSeconds() % 3 === index ? 1 : .3 } }
              }
              onHit: root.jump(modelData)
            }
          }
        }
      }

      // часы: крупные цифры, как на плакатах; 104 = предел: самое широкое время (04:44, 00:40) занимает 392 из 396
      Spot {
        id: clock
        deck: root; order: 8; objectName: "clock"
        x: 316; y: 52; width: 436; height: 236; radius: 18
        color: sel ? root.cobalt : root.plate
        Big { visible: !root.asking; x: 18; y: 15; text: ("0" + root.now.getHours()).slice(-2) + ":" + ("0" + root.now.getMinutes()).slice(-2); font.pixelSize: 104; font.letterSpacing: -4; color: root.bone }
        Text { visible: !root.asking; x: 22; anchors.bottom: parent.bottom; anchors.bottomMargin: 18; text: W.date(root.now, "day"); textFormat: Text.PlainText; font.family: "Pult"; font.pixelSize: 22; color: root.bone }
        Row {
          anchors { right: parent.right; bottom: parent.bottom; rightMargin: 22; bottomMargin: 18 }
          spacing: 10; visible: !!root.status.weather && !root.asking
          Text { text: icons.weather(root.status.weather); font.family: "Pult"; font.pixelSize: 28; color: root.bone; anchors.verticalCenter: parent.verticalCenter }
          Text { text: root.status.weather ? (root.status.weather.t > 0 ? "" : root.status.weather.t < 0 ? "−" : "") + Math.abs(root.status.weather.t) + "°" : ""; font.family: "Pult"; font.pixelSize: 22; color: root.bone; anchors.verticalCenter: parent.verticalCenter }
        }
        onHit: { if (root.asking) { root.dropQuestion(); return } root.dismiss(); Quickshell.execDetached(["omarchy-shell", "omarchy.clock", "open"]) }
      }

      // погода: кнопка, пока не ответили, и сам вопрос на месте часов
      component Pill: Spot {
        property alias label: words.text
        deck: root; usable: visible
        width: words.implicitWidth + 32; height: 42; radius: 12
        color: sel ? root.cobalt : "#33333d"
        Text { id: words; anchors.centerIn: parent; textFormat: Text.PlainText; font.family: "Pult"; font.bold: true; font.pixelSize: 15; color: root.bone }
      }
      Pill {
        objectName: "weather"; order: 9
        visible: root.status.weatherChoice === "ask" && !root.asking
        x: 752 - 16 - width; y: 288 - 14 - height
        label: W.t("weatherShow")
        onHit: { root.asking = true; root.current = weatherYes }
      }
      Column {
        visible: root.asking
        x: 338; y: 72; width: 392; spacing: 10
        Text { width: parent.width; text: W.t("weatherAsk"); textFormat: Text.PlainText; wrapMode: Text.Wrap; font.family: "Pult"; font.bold: true; font.pixelSize: 24; color: root.bone }
        Text { width: parent.width; text: W.t("weatherWhy"); textFormat: Text.PlainText; wrapMode: Text.Wrap; font.family: "Pult"; font.pixelSize: 16; lineHeight: 1.1; color: root.bone }
      }
      Pill { id: weatherYes; objectName: "weather-yes"; order: 9; visible: root.asking; x: 338; y: 288 - 18 - height; label: W.t("weatherYes"); onHit: root.weather(true) }
      Pill { objectName: "weather-no"; order: 9; visible: root.asking; x: weatherYes.x + weatherYes.width + 10; y: weatherYes.y; label: W.t("no"); onHit: root.weather(false) }

      // лимиты: шкала и число про одно и то же, сколько израсходовано
      Repeater {
        model: [{ n: "claude", d: root.claude, c: root.orange, bar: root.amber }, { n: "codex", d: root.codex, c: root.mint, bar: root.mint }]
        Spot {
          id: lim
          required property var modelData
          required property int index
          readonly property var v: root.limits(modelData.d)
          deck: root; order: 10 + index; objectName: "limit-" + modelData.n
          x: 762; y: 52 + index * 123; width: 230; height: 113; radius: 18
          color: sel ? root.cobalt : root.plate
          Rectangle {
            x: 12; y: 14; width: 36; height: 36; radius: 9; color: lim.modelData.c
            Image { anchors.centerIn: parent; width: 26; height: 26; sourceSize: Qt.size(96, 96); source: "file://" + root.share + "/marks/" + lim.modelData.n + ".svg" }
          }
          // чей это лимит, если аккаунтов несколько
          Text {
            readonly property var many: lim.modelData.d && lim.modelData.d.accounts && lim.modelData.d.accounts.length > 1 ? lim.modelData.d.accounts : null
            x: 4; y: 54; width: 52; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
            text: { if (many) for (var i = 0; i < many.length; i++) if (many[i].active) return String(many[i].label || ""); return "" }
            textFormat: Text.PlainText; font.family: "Pult"; font.pixelSize: 13; color: lim.sel ? root.bone : root.quiet
          }
          Column {
            x: 58; y: 8; width: 160; spacing: 6
            opacity: lim.v.stale || !lim.v.known ? .4 : 1
            Repeater {
              model: [{ t: W.t("h5"), x: lim.v.five, s: 22 }, { t: W.t("d7"), x: lim.v.week, s: 16 }]
              Item {
                id: part
                required property var modelData
                width: 160; height: modelData.s + 22
                Text { anchors.baseline: num.baseline; text: part.modelData.t; font.family: "Pult"; font.pixelSize: 13; color: lim.sel ? root.bone : root.quiet }
                Text { id: num; anchors.right: parent.right; text: lim.v.known ? Math.round(part.modelData.x * 100) + "%" : "?"; textFormat: Text.PlainText; font.family: "Pult"; font.bold: true; font.pixelSize: part.modelData.s; color: root.bone }
                Bars { y: num.height + 2; width: parent.width; height: 8; value: part.modelData.x; ink: lim.sel ? root.bone : root.heat(part.modelData.x, lim.modelData.bar); rest: lim.sel ? "#7e92f8" : root.track }
              }
            }
          }
          onHit: { root.dismiss(); Quickshell.execDetached(["omarchy-shell", "omapult-limits", "toggle"]) }
        }
      }

      // музыка
      Spot {
        id: mus
        deck: root; order: 13; objectName: "music"
        x: 316; y: 298; width: 436; height: 178; radius: 18
        readonly property bool on: root.player !== null
        color: sel ? root.cobalt : root.plate
        Item {
          id: disc
          x: 272; y: -10; width: 198; height: 198
          property int turn: 0
          Timer { interval: 83; repeat: true; running: root.opened && mus.on && root.player.isPlaying; onTriggered: disc.turn = (disc.turn + 1) % 24 }
          rotation: turn * 15
          Repeater {
            model: 9
            Rectangle { required property int index; anchors.centerIn: parent; width: 198 - index * 13; height: width; radius: width / 2; color: index % 2 ? "#1d1d23" : root.void_ }
          }
          Rectangle { x: 97; y: 6; width: 4; height: 40; color: root.bone; opacity: .8 }
          Rectangle {
            anchors.centerIn: parent; width: 76; height: 76; radius: 38; color: mus.on ? root.orange : root.amber; clip: true
            Rectangle { anchors.centerIn: parent; width: 10; height: 10; radius: 5; color: root.void_ }
          }
        }
        Big { x: 20; y: 16; width: 250; text: mus.on ? (root.player.trackTitle || root.player.identity) : W.t("silence"); height: 82; font.pixelSize: text.length > 22 ? 20 : 34; maximumLineCount: text.length > 22 ? 3 : 2; wrapMode: Text.Wrap; elide: Text.ElideRight; color: root.bone }
        Text { x: 21; y: 104; width: 240; visible: mus.on; text: mus.on ? String(root.player.trackArtist || "") : ""; textFormat: Text.PlainText; elide: Text.ElideRight; font.family: "Pult"; font.bold: true; font.pixelSize: 15; color: mus.sel ? root.bone : root.quiet }
        Bars { x: 20; width: 236; height: 10; anchors.bottom: parent.bottom; anchors.bottomMargin: 22; count: 20; visible: mus.on && root.player.lengthSupported && root.player.length > 0 && root.player.length < 2592000; ink: mus.sel ? root.bone : root.orange; rest: mus.sel ? "#7e92f8" : root.track; value: { root.now; return mus.on && root.player.length > 0 ? root.player.position / root.player.length : 0 } }
        onHit: { if (mus.on) root.player.togglePlaying(); else root.run(["omarchy-launch-or-focus-tui", "cliamp --provider ytmusic"]) }
      }

      // связь
      Spot {
        id: net
        deck: root; order: 14; objectName: "network"
        x: 762; y: 298; width: 230; height: 178; radius: 18
        color: sel ? root.cobalt : root.linkKnown && !root.linked ? root.red : root.plate
        Globe { anchors.centerIn: parent; anchors.verticalCenterOffset: root.linkKnown && !root.linked ? -14 : 0; width: root.linkKnown && !root.linked ? 118 : 154; height: width; alive: root.linked; running: root.opened; ink: net.sel ? root.bone : root.linked ? root.mint : root.linkKnown ? root.void_ : root.bone }
        Text { visible: root.linkKnown && !root.linked; anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; anchors.bottomMargin: 10; text: W.t("noNet"); font.family: "Pult"; font.bold: true; font.pixelSize: 16; color: net.sel ? root.bone : root.void_ }
        onHit: { root.dismiss(); Quickshell.execDetached(["omarchy-shell", "omarchy.network", "open"]) }
      }

      // программы
      Repeater {
        model: root.apps
        Spot {
          id: app
          required property var modelData
          required property int index
          deck: root; order: 15 + (index % 6); objectName: modelData.n
          readonly property int badge: modelData.n === "claude" ? root.waiting : modelData.n === "telegram" ? root.unread : 0
          x: 316 + (index % 6) * 114.4; y: 486 + Math.floor(index / 6) * 94; width: 104.4; height: 84
          color: sel ? root.cobalt : root.plate
          Component.onCompleted: if (index === 0) root.firstApp = app
          Rectangle {
            visible: app.modelData.n !== "power"
            anchors.centerIn: parent; width: 52; height: 52; radius: 13; color: app.modelData.c
            Logo { anchors.centerIn: parent; width: 38; height: 38; source: "file://" + root.share + "/marks/" + app.modelData.n + ".svg"; torn: app.sel }
          }
          Logo { visible: app.modelData.n === "power"; anchors.centerIn: parent; width: 46; height: 46; source: Qt.resolvedUrl("power.svg"); torn: visible && app.sel }
          Rectangle {
            visible: app.badge > 0
            anchors { right: parent.right; top: parent.top; margins: 6 }
            border.width: 2; border.color: "#2b2b34"
            width: Math.max(26, num.implicitWidth + 12); height: 26; radius: 13; color: root.void_
            Big { id: num; anchors.centerIn: parent; text: app.badge; font.pixelSize: 14; color: root.amber }
          }
          onHit: {
            if (modelData.n === "claude" && root.waiting > 0) { root.jump(root.agents[0]); return }
            root.run(modelData.r)
          }
        }
      }
    }
  }

  Icons { id: icons }
}
