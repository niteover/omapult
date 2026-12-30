import QtQuick
import qs.Commons

// Плашка, на которую можно встать стрелками и нажать.
Rectangle {
  id: root
  property var deck: null
  property bool usable: true
  property int order: 0
  property var act: null
  readonly property bool sel: deck !== null && deck.current === root
  readonly property bool lit: deck !== null && deck.stage > order
  signal hit()

  radius: 16
  clip: true
  opacity: lit ? 1 : 0
  Behavior on opacity { enabled: root.lit; NumberAnimation { duration: Style.duration(160); easing.type: Easing.OutCubic } }
  Behavior on color { ColorAnimation { duration: Style.duration(90) } }
  function press() { hit() }
  Component.onCompleted: if (deck) deck.spots.push(root)

  MouseArea {
    anchors.fill: parent
    enabled: root.usable
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onPositionChanged: if (root.deck.current !== root) root.deck.current = root
    onClicked: root.press()
  }
}
