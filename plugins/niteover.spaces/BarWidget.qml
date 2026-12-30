import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.Commons
import qs.Ui

// Столы логотипами того, что на них открыто. Одна сетка: значок 22, шаг 30. Текущий отмечен чертой снизу, пустой стол точкой.
BarWidget {
  id: root
  moduleName: "niteover.spaces"
  implicitWidth: row.implicitWidth + 8
  implicitHeight: barSize

  readonly property var monitor: { var w = root.QsWindow.window, s = w ? w.screen : null; return s ? Hyprland.monitorFor(s) : Hyprland.focusedMonitor }
  readonly property int active: monitor && monitor.activeWorkspace ? monitor.activeWorkspace.id : 1
  readonly property int base: Math.floor((Math.max(1, active) - 1) / 10) * 10
  readonly property var ids: {
    var out = [1, 2, 3, 4, 5].map(function(n) { return base + n }), v = Hyprland.workspaces.values
    for (var i = 0; i < v.length; i++) if (v[i].id > base + 5 && v[i].id <= base + 10) out.push(v[i].id)
    return out.sort(function(a, b) { return a - b })
  }
  function space(id) { var v = Hyprland.workspaces.values; for (var i = 0; i < v.length; i++) if (v[i].id === id) return v[i]; return null }
  function go(id) { Hyprland.dispatch("hl.dsp.focus({ workspace = \"" + id + "\" })") }

  Icons { id: icons }
  Row {
    id: row
    x: 4; anchors.verticalCenter: parent.verticalCenter; spacing: 0
    Repeater {
      model: root.ids
      Rectangle {
        id: cell
        required property int modelData
        readonly property var sp: root.space(modelData)
        readonly property var apps: {
          var o = [], l = sp ? sp.toplevels.values : []
          for (var i = 0; i < l.length; i++) { if (!l[i].wayland) continue; var p = icons.look(l[i].wayland.appId, l[i].title, l[i].address); if (p && o.indexOf(p) < 0) o.push(p) }
          return o.slice(0, 3)
        }
        readonly property bool here: modelData === root.active
        readonly property bool alarm: !!sp && sp.urgent
        readonly property bool empty: apps.length === 0
        readonly property color mark: alarm ? "#ee4558" : "#ff7a3d"
        height: root.barSize; color: "transparent"
        width: apps.length ? inner.implicitWidth + 8 : 30
        Row {
          id: inner
          anchors.centerIn: parent; spacing: 4
          Repeater { model: cell.apps; Image { required property string modelData; width: 22; height: 22; sourceSize: Qt.size(88, 88); source: "file://" + modelData; opacity: cell.here || cell.alarm || hover.containsMouse ? 1 : .62 } }
        }
        Rectangle { anchors.centerIn: parent; visible: cell.empty; width: 6; height: 6; radius: 2; color: cell.here ? cell.mark : root.bar ? root.bar.barForeground : Color.foreground; opacity: cell.here || hover.containsMouse ? 1 : .5 }
        Rectangle { visible: cell.here || cell.alarm; anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; width: 14; height: 3; radius: 1.5; color: cell.mark }
        MouseArea { id: hover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.go(cell.modelData) }
      }
    }
  }
}
