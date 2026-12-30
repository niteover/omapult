import QtQuick

// Шкала сегментами.
Row {
  id: root
  property real value: 0
  property int count: 10
  property color ink: "#0d0d10"
  property color rest: "#36383f"
  spacing: 3
  Repeater {
    model: root.count
    Rectangle {
      required property int index
      width: (root.width - root.spacing * (root.count - 1)) / root.count
      height: root.height
      radius: 2
      color: index < Math.max(root.value > 0 ? 1 : 0, Math.round(root.value * root.count)) ? root.ink : root.rest
    }
  }
}
