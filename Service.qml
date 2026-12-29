import QtQuick
import Quickshell.Io

// Keeps the folder watcher running for as long as the plugin is enabled.
// One instance per shell, so a package is offered once however many monitors
// (and so bar widgets) there are.
Item {
  id: root

  property var shell: null
  property var manifest: null

  readonly property string script: decodeURIComponent(Qt.resolvedUrl("bin/drop-install").toString().replace(/^file:\/\//, ""))

  Process {
    id: watcher
    command: ["bash", root.script, "watch"]
    running: true
    onExited: restart.start()
  }

  Timer {
    id: restart
    interval: 5000
    onTriggered: watcher.running = true
  }
}
