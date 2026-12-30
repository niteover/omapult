import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui
import "words.js" as W

// Лимиты: логотип, верхняя шкала 5 часов, нижняя неделя. Щелчок открывает
// окошко со шкалами и сменой аккаунта Кодекса.
// Метка у Клода: сколько сессий закончили и ждут человека.
BarWidget {
  id: root
  moduleName: "niteover.omapult"
  implicitWidth: row.implicitWidth + 22   // воздух справа, чтобы не липли к значкам
  implicitHeight: barSize
  readonly property string home: Quickshell.env("HOME")
  readonly property string marks: Qt.resolvedUrl("icons/marks/").toString()
  FontLoader { source: Qt.resolvedUrl("fonts/Pult-Regular.ttf") }
  FontLoader { source: Qt.resolvedUrl("fonts/Pult-Bold.ttf") }
  FontLoader { source: Qt.resolvedUrl("fonts/DelaGothicOne-Regular.ttf") }
  property var claude: ({})
  property var codex: ({})
  property var chats: ({})   // кто → { open, wait, work }: сколько чатов открыто, ждут ответа, работают
  property date now: new Date()
  function parse(t, d) {
    try {
      var value = JSON.parse(t)
      return value !== null && typeof value === "object" && Array.isArray(value) === Array.isArray(d) ? value : d
    } catch (e) { return d }
  }
  function limits(d) {
    var l = d.limits && d.limits.length > 0 && typeof d.limits !== "string" ? d.limits : [], a = l[0] || {}, b = l[1] || {}
    var f = function(x) { return x.resetsAt && new Date(x.resetsAt) < root.now ? 0 : Math.max(0, Math.min(1, Number(x.percent) || 0)) }
    return { known: l.length > 0, five: f(a), week: f(b), top: Math.max(f(a), f(b)), stale: d.limitsStale === true || root.now - new Date(d.limitsFetchedAt || d.updatedAt || 0) > 1800000 }
  }
  Timer { interval: 60000; repeat: true; running: true; onTriggered: root.now = new Date() }
  Timer { interval: 5000; repeat: true; running: true; triggeredOnStart: true; onTriggered: if (!count.running) count.running = true }
  FileView { path: root.home + "/.local/state/omarchy/agents/usage/claude.json"; watchChanges: true; printErrors: false; onFileChanged: reload(); onLoaded: { root.claude = root.parse(text(), {}); root.now = new Date() } }
  FileView { path: root.home + "/.local/state/omarchy/agents/usage/codex.json"; watchChanges: true; printErrors: false; onFileChanged: reload(); onLoaded: { root.codex = root.parse(text(), {}); root.now = new Date() } }
  // Хук Клода отмечается здесь при каждой смене «работает / ждёт»: не ждём опроса.
  FileView { path: root.home + "/.local/state/omapult/agents/changed"; watchChanges: true; printErrors: false; onFileChanged: { reload(); if (!count.running) count.running = true } }
  Process {
    id: count
    command: ["bash", Qt.resolvedUrl("chats.sh").toString().replace("file://", "")]
    stdout: StdioCollector {
      onStreamFinished: {
        var next = {}
        text.trim().split("\n").forEach(function(l) { var w = l.split(" "); if (w.length === 4) next[w[0]] = { open: parseInt(w[1]) || 0, wait: parseInt(w[2]) || 0, work: parseInt(w[3]) || 0 } })
        if (JSON.stringify(next) !== JSON.stringify(root.chats)) root.chats = next
      }
    }
  }
  // Аккаунты Кодекса: выбранный, пока Omarchy не переписала файл, помним сами.
  property string picked: ""
  function accounts(d) { return d.accounts && d.accounts.length > 1 && typeof d.accounts !== "string" ? d.accounts : [] }
  function isActive(a) { return picked !== "" ? a.id === picked : a.active === true }
  readonly property var codexNow: {
    var a = accounts(codex).filter(function(x) { return x.id === root.picked })[0]
    return a ? { limits: a.limits, limitsStale: a.stale, limitsFetchedAt: a.fetchedAt } : codex
  }
  function use(a) {
    if (isActive(a) || change.running) return
    picked = a.id
    change.command = ["omarchy-agent-account-use", "codex", String(a.id)]
    change.running = true
  }
  Process { id: change; onExited: function(code) { if (code !== 0) root.picked = ""; else forget.restart() } }
  Timer { id: forget; interval: 20000; onTriggered: root.picked = "" }
  property bool popupOpen: false
  function close() { popupOpen = false }
  function toggle() { popupOpen = !popupOpen }
  function timeLeft(d, i) {
    var l = (d.limits || [])[i], ms = l && l.resetsAt ? new Date(l.resetsAt) - root.now : 0
    if (!(ms > 0)) return ""
    var m = Math.ceil(ms / 60000), h = Math.floor(m / 60), day = Math.floor(h / 24)
    return day > 0 ? W.f("dayHour", day, h % 24) : h > 0 ? W.f("hourM", h, m % 60) : W.f("m", m)
  }
  onPopupOpenChanged: if (popupOpen) now = new Date()
  IpcHandler { target: "omapult-limits"; function toggle(): void { root.toggle() } function close(): void { root.close() } }

  PopupCard {
    id: popup
    anchorItem: root; bar: root.bar; owner: root; open: root.popupOpen
    padding: 8
    contentWidth: popup.fittedContentWidth(412)
    contentHeight: popup.fittedContentHeight(tiles.implicitHeight)
    // Длина полосы и число про одно и то же: сколько израсходовано.
    Column {
      id: tiles
      width: parent.width; spacing: 8
      Repeater {
        model: [{ n: "claude", d: root.claude, c: "#ff7a3d", bar: "#f7b74f" }, { n: "codex", d: root.codexNow, c: "#a9d8c2", bar: "#a9d8c2" }]
        Rectangle {
          id: tile
          required property var modelData
          required property int index
          readonly property var v: root.limits(modelData.d)
          width: tiles.width; height: body.implicitHeight + 24; radius: 12
          color: "#1c1c22"
          Column {
            id: body
            x: 14; y: 12; width: parent.width - 28; spacing: 8
            Item {
              width: parent.width; height: 36
              Rectangle {
                width: 36; height: 36; radius: 9; color: tile.modelData.c
                Image { anchors.centerIn: parent; width: 26; height: 26; sourceSize: Qt.size(96, 96); source: root.marks + tile.modelData.n + ".svg" }
              }
              Text { visible: tile.index === 0; anchors { right: parent.right; rightMargin: 86; verticalCenter: parent.verticalCenter } text: W.t("used"); font.family: "Pult"; font.pixelSize: 13; color: "#acb6c0"; textFormat: Text.PlainText }
              Text { visible: tile.index === 0; anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: W.t("reset"); font.family: "Pult"; font.pixelSize: 13; color: "#acb6c0"; textFormat: Text.PlainText }
              // Смена аккаунта: у каждого видно, сколько он израсходовал за 5 часов.
              Rectangle {
                visible: tile.index === 1 && root.accounts(root.codex).length > 1
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                width: picks.implicitWidth + 6; height: 32; radius: 10; color: "#0d0d10"
                Row {
                  id: picks
                  anchors.centerIn: parent; spacing: 2
                  Repeater {
                    model: tile.index === 1 ? root.accounts(root.codex) : []
                    Rectangle {
                      id: pick
                      required property var modelData
                      readonly property bool on: root.isActive(modelData)
                      readonly property real used: root.limits(modelData).five
                      width: words.implicitWidth + 20; height: 26; radius: 8
                      color: on ? "#4a64f5" : over.containsMouse ? "#2b2b34" : "transparent"
                      Row {
                        id: words
                        anchors.centerIn: parent; spacing: 6
                        Text { text: String(pick.modelData.label || pick.modelData.id); font.family: "Pult"; font.pixelSize: 13; color: pick.on ? "#f1ece0" : "#acb6c0"; textFormat: Text.PlainText }
                        Text { text: Math.round(pick.used * 100) + "%"; font.family: "Pult"; font.bold: true; font.pixelSize: 13; color: pick.on ? "#f1ece0" : pick.used >= .9 ? "#ee4558" : pick.used >= .7 ? "#f7b74f" : "#f1ece0"; textFormat: Text.PlainText }
                      }
                      MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.use(pick.modelData) }
                    }
                  }
                }
              }
            }
            Repeater {
              model: [{ t: W.t("hours5"), x: tile.v.five }, { t: W.t("weekFull"), x: tile.v.week }]
              Item {
                id: part
                required property var modelData
                required property int index
                width: body.width; height: 24
                opacity: tile.v.known && !tile.v.stale ? 1 : .4
                Text { anchors.verticalCenter: parent.verticalCenter; text: part.modelData.t; font.family: "Pult"; font.pixelSize: 14; color: "#acb6c0"; textFormat: Text.PlainText }
                Bars { x: 72; anchors.verticalCenter: parent.verticalCenter; width: 150; height: 8; count: 10; value: part.modelData.x; ink: part.modelData.x >= .9 ? "#ee4558" : part.modelData.x >= .7 ? "#f7b74f" : tile.modelData.bar }
                Text { anchors { right: parent.right; rightMargin: 86; verticalCenter: parent.verticalCenter } text: tile.v.known ? Math.round(part.modelData.x * 100) + "%" : "?"; font.family: "Pult"; font.bold: true; font.pixelSize: 20; color: "#f1ece0"; textFormat: Text.PlainText }
                Text { anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: root.timeLeft(tile.modelData.d, part.index); font.family: "Pult"; font.pixelSize: 14; color: "#acb6c0"; textFormat: Text.PlainText }
              }
            }
          }
        }
      }
    }
  }

  Row {
    id: row
    anchors.verticalCenter: parent.verticalCenter; spacing: 4
    Repeater {
      model: [{ n: "claude", d: root.claude, c: "#ff7a3d" }, { n: "codex", d: root.codexNow, c: "#a9d8c2" }]
      Rectangle {
        id: cell
        required property var modelData
        required property int index
        readonly property var v: root.limits(modelData.d)
        readonly property var chat: root.chats[modelData.n] || { open: 0, wait: 0, work: 0 }
        function ink(x) { return x >= .9 ? "#ee4558" : x >= .7 ? "#f7b74f" : "#f1ece0" }
        width: body.implicitWidth + 12; height: 28; radius: 8
        color: hover.containsMouse ? "#4a64f5" : "#0d0d10"
        Row {
          id: body
          z: 1   // цифра ловит нажатие раньше, чем вся плашка
          anchors.centerIn: parent; spacing: 6
          Mark { anchors.verticalCenter: parent.verticalCenter; tint: cell.modelData.c; flip: cell.modelData.n === "codex"; busy: cell.chat.work > 0; source: root.marks + cell.modelData.n + ".svg" }
          Rectangle {
            visible: cell.chat.open > 0; anchors.verticalCenter: parent.verticalCenter
            width: Math.max(18, n.implicitWidth + 10); height: 18; radius: 5; color: go.containsMouse ? "#f1ece0" : cell.chat.wait > 0 ? "#ff7a3d" : "#2b2b34"
            Text { id: n; anchors.centerIn: parent; text: cell.chat.open; font.family: "Dela Gothic One"; font.pixelSize: 11; color: go.containsMouse || cell.chat.wait > 0 ? "#0d0d10" : "#f1ece0" }
            // Нажатие переносит в чат, который ждёт ответа.
            MouseArea {
              id: go
              anchors { fill: parent; topMargin: -5; bottomMargin: -5; leftMargin: -3; rightMargin: -3 }
              hoverEnabled: true; cursorShape: Qt.PointingHandCursor
              onClicked: { root.close(); Quickshell.execDetached(["bash", Qt.resolvedUrl("jump.sh").toString().replace("file://", ""), cell.modelData.n]) }
            }
          }
          // Шкалы на панели появляются, когда лимит почти кончился.
          Column {
            visible: cell.v.known && cell.v.top >= .9
            anchors.verticalCenter: parent.verticalCenter; spacing: 3; opacity: cell.v.stale || !cell.v.known ? .4 : 1
            Bars { width: 42; height: 7; count: 6; value: cell.v.five; ink: cell.ink(cell.v.five) }
            Bars { width: 42; height: 4; count: 6; value: cell.v.week; ink: cell.ink(cell.v.week) }
          }
        }
        MouseArea {
          id: hover
          anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
          acceptedButtons: Qt.LeftButton | Qt.RightButton
          onClicked: root.toggle()
        }
      }
    }
  }
}
