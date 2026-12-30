import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Окно → логотип, погода → значок.
QtObject {
  id: root
  readonly property string here: decodeURIComponent(Qt.resolvedUrl(".").toString().replace("file://", ""))
  property var map: ({})
  property FileView file: FileView {
    path: root.here + "icons/icons.json"
    printErrors: false; watchChanges: true
    onFileChanged: reload()
    onLoaded: { try { var m = JSON.parse(text()); for (var k in m) m[k] = root.here + "icons/" + m[k]; root.map = m } catch (e) { root.map = ({}) } }
  }
  // Адрес окна → "claude" | "codex" по запущенной в нём программе (agents.sh).
  property var agents: ({})
  property Process probe: Process {
    command: [Qt.resolvedUrl("agents.sh").toString().replace("file://", "")]
    stdout: StdioCollector {
      onStreamFinished: {
        var m = {}, l = text.trim().split("\n")
        for (var i = 0; i < l.length; i++) { var w = l[i].split(" "); if (w.length === 2) m[w[0]] = w[1] }
        if (JSON.stringify(m) !== JSON.stringify(root.agents)) root.agents = m
      }
    }
  }
  // Проверяем только когда окна меняются; крутилка в заголовке агента не в счёт.
  property Timer soon: Timer { interval: 700; running: true; onTriggered: root.probe.running = true }
  property Connections events: Connections {
    target: Hyprland
    function onRawEvent(e) {
      if (e.name === "openwindow" || e.name === "closewindow" || (e.name === "windowtitlev2" && !/^[^,]*,[^\x00-\u04ff] /.test(e.data))) { if (!root.soon.running) root.soon.start() }
    }
  }
  function look(cls, title, address) {
    var c = String(cls || "").toLowerCase(), t = String(title || "")
    var who = agents[String(address || "").replace(/^0x/, "")]
    if (who) return map[who]
    var term = /foot|alacritty|kitty|ghostty|wezterm|terminal|omarchy|claude|codex/.test(c)
    if (term && (/^[✳✶✻✽✢·◐◑◒◓⠂⠐⠁⠈] /.test(t) || /claude/i.test(t))) return map["claude"]
    if (term && /codex/i.test(t)) return map["codex"]
    if (/cliamp/i.test(c + t)) return map["cliamp"] || map["ytmusic"]
    var web = c.match(/^(?:chrome|helium|chromium)-+(.+?)(?:__|-default)/)
    if (web) {
      var W = { "claude.ai": "claude", "youtube": "youtube", "x.com": "x", "discord": "omarchy-discord", "whatsapp": "whatsapp", "music.apple": "apple-music", "twitch": "twitch" }
      for (var k in W) if (web[1].indexOf(k) >= 0) return map[W[k]]
    }
    return map[c] || map[c.split(".").pop()] || map["application-x-executable"] || ""
  }
  function weather(w) {
    if (!w) return ""
    var c = w.code, d = w.day
    if (c === 0) return d ? "󰖙" : "󰖔"
    if (c <= 2) return d ? "󰖕" : "󰼱"
    if (c === 3) return "󰖐"
    if (c <= 48) return "󰖑"
    if (c <= 57) return "󰖗"
    if (c <= 67) return "󰖖"
    if (c <= 77) return "󰖘"
    if (c <= 82) return "󰖖"
    if (c <= 86) return "󰖘"
    return "󰖓"
  }
}
