import QtQuick
import qs.Commons

// Логотип: плашка стоит, знак движется, пока помощник работает.
// Клод делает оборот, Кодекс переворачивается монеткой (его «>_» вверх ногами нелеп).
// Между оборотами передышка, начатый оборот всегда доводится до конца.
Rectangle {
  id: root
  property alias source: mark.source
  property color tint: "#ff7a3d"
  property bool flip: false
  property bool busy: false
  property real angle: 0
  width: 22; height: 22; radius: 5
  color: tint
  Image {
    id: mark
    // 44 из 64 точек: знак того же размера, что был в цельном логотипе.
    anchors.centerIn: parent; width: 22 * 44 / 64; height: width
    sourceSize: Qt.size(72, 72); smooth: true; mipmap: true
    transform: Rotation {
      origin.x: mark.width / 2; origin.y: mark.height / 2
      axis { x: 0; y: root.flip ? 1 : 0; z: root.flip ? 0 : 1 }
      angle: root.angle
    }
  }
  // Не NumberAnimation: та рисует всю панель на каждом кадре экрана, а здесь хватает 30 в секунду.
  readonly property bool wanted: visible && busy && Style.duration(1) > 0
  property double began: 0
  onVisibleChanged: if (!visible) { turn.stop(); rest.stop(); angle = 0 }
  onWantedChanged: if (wanted && !turn.running && !rest.running) start()
  Component.onCompleted: if (wanted && !turn.running) start()
  function start() { began = Date.now(); turn.start() }
  Timer {
    id: turn
    interval: 33; repeat: true
    onTriggered: {
      var t = (Date.now() - root.began) / 1300
      if (t >= 1 || t < 0) { stop(); root.angle = 0; if (root.wanted) rest.start(); return }
      root.angle = 360 * (t < .5 ? 4 * t * t * t : 1 - Math.pow(2 - 2 * t, 3) / 2)
    }
  }
  Timer { id: rest; interval: 1700; onTriggered: if (root.wanted) root.start() }
}
