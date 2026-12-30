import QtQuick

// Каркасный шар связи: крутится, пока сеть жива; замирает и краснеет, когда её нет.
Canvas {
  id: root
  property bool alive: true
  property bool running: false
  property color ink: "#a9d8c2"
  property int frame: 0
  onInkChanged: requestPaint()
  Timer {
    interval: 83; repeat: true
    running: root.running && root.alive
    onTriggered: { root.frame++; root.requestPaint() }
  }
  onPaint: {
    var c = getContext("2d"); c.reset()
    var R = Math.min(width, height) / 2 - 2, cx = width / 2, cy = height / 2
    var off = frame * .045, T = .45, q = Math.PI / 180, ct = Math.cos(T), st = Math.sin(T)
    c.strokeStyle = ink; c.lineWidth = 1.1; c.beginPath()
    function line(n, f) {
      var pen = false
      for (var k = 0; k <= n; k++) {
        var p = f(k), a = p[0], b = p[1] + off
        var x = Math.cos(a) * Math.sin(b), y0 = Math.sin(a), z0 = Math.cos(a) * Math.cos(b)
        var y = y0 * ct - z0 * st, z = y0 * st + z0 * ct
        if (z > -.02) { if (pen) c.lineTo(cx + x * R, cy - y * R); else c.moveTo(cx + x * R, cy - y * R); pen = true }
        else pen = false
      }
    }
    for (var i = -60; i <= 60; i += 20) line(48, function(k) { return [i * q, k * 7.5 * q] })
    for (var j = 0; j < 360; j += 20) line(24, function(k) { return [(k * 7.5 - 90) * q, j * q] })
    c.moveTo(cx + R, cy); c.arc(cx, cy, R, 0, Math.PI * 2); c.stroke()
  }
}
