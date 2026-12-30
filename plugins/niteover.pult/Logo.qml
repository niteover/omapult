import QtQuick
import qs.Commons

// Логотип. torn = выбран: картинка рвётся на полосы, как на зажёванной кассете.
Item {
  id: root
  property string source: ""
  property bool torn: false
  property color ghost: "#ff7a3d"
  // полосы: верх, высота (доли), сдвиг (доли ширины)
  readonly property var bands: [[0, .36, 0], [.36, .12, .10], [.48, .22, -.045], [.70, .10, -.13], [.80, .20, .03]]
  property real kick: 1
  readonly property real pull: torn ? kick : 0

  onTornChanged: if (torn) jerk.restart()
  SequentialAnimation {
    id: jerk
    PropertyAction { target: root; property: "kick"; value: 2.4 }
    PauseAnimation { duration: Style.duration(50) }
    PropertyAction { target: root; property: "kick"; value: -1.3 }
    PauseAnimation { duration: Style.duration(50) }
    PropertyAction { target: root; property: "kick"; value: 0 }
  }

  Image {
    anchors.fill: parent
    visible: !root.torn
    source: root.source
    sourceSize: Qt.size(128, 128)
    asynchronous: false
  }
  Repeater {
    model: root.torn ? root.bands : []
    Item {
      required property var modelData
      x: modelData[2] * root.pull * root.width
      y: Math.round(modelData[0] * root.height)
      width: root.width
      height: Math.round((modelData[0] + modelData[1]) * root.height) - y - 1
      clip: true
      Image {
        y: -parent.y
        width: root.width; height: root.height
        source: root.source
        sourceSize: Qt.size(128, 128)
      }
    }
  }
}
