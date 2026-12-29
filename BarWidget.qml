import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// A package icon on the bar. Click it to see, add and remove watched folders.
BarWidget {
  id: root
  moduleName: "io.github.lavart.drop-install"

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  readonly property string script: decodeURIComponent(Qt.resolvedUrl("bin/drop-install").toString().replace(/^file:\/\//, ""))
  property var folders: []
  property string errorKey: ""
  property bool popupOpen: false
  readonly property bool opened: popupOpen

  function open() { errorKey = ""; popupOpen = true; reload() }
  function close() { popupOpen = false }
  function reload() { lister.running = true }

  function change(verb, folder) {
    if (changer.running) return
    errorKey = ""
    changer.command = ["bash", root.script, verb, folder]
    changer.running = true
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Process {
    id: lister
    command: ["bash", root.script, "folders"]
    stdout: StdioCollector {
      onStreamFinished: root.folders = text.split("\n").filter(function(l) { return l !== "" })
    }
  }

  Process {
    id: changer
    stderr: StdioCollector { id: changeError }
    onExited: function(code) {
      var key = changeError.text.trim()
      if (code === 0) field.text = ""
      else root.errorKey = ["not-a-folder", "unreadable", "duplicate"].indexOf(key) >= 0 ? key : "failed"
      root.reload()
    }
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰏔"
    tooltipText: root.popupOpen ? "" : strings.t("tooltip")
    onPressed: function() { root.popupOpen ? root.close() : root.open() }
  }

  KeyboardPanel {
    id: panel
    anchorItem: button
    owner: root
    bar: root.bar
    open: root.popupOpen
    focusTarget: field
    contentWidth: panel.fittedContentWidth(Style.space(340))
    contentHeight: panel.fittedContentHeight(column.implicitHeight)

    Column {
      id: column
      width: parent.width
      spacing: Style.space(8)
      Keys.onEscapePressed: root.close()

      PlainText {
        text: strings.t("title")
        color: Commons.Color.popups.text
        font.family: Style.font.family
        font.pixelSize: Style.font.subtitle
        font.bold: true
      }

      PlainText {
        visible: root.folders.length === 0
        width: parent.width
        wrapMode: Text.WordWrap
        text: strings.t("empty")
        color: Commons.Color.popups.text
        font.family: Style.font.family
        font.pixelSize: Style.font.body
      }

      Repeater {
        model: root.folders
        Item {
          required property string modelData
          width: column.width
          height: remove.implicitHeight

          PlainText {
            anchors.left: parent.left
            anchors.right: remove.left
            anchors.rightMargin: Style.space(8)
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideMiddle
            text: parent.modelData
            color: Commons.Color.popups.text
            font.family: Style.font.family
            font.pixelSize: Style.font.body
          }

          Button {
            id: remove
            anchors.right: parent.right
            foreground: Commons.Color.popups.text
            focusable: true
            text: strings.t("remove")
            onClicked: root.change("remove", parent.modelData)
          }
        }
      }

      TextField {
        id: field
        width: parent.width
        foreground: Commons.Color.popups.text
        placeholderText: strings.t("placeholder")
        onTextChanged: root.errorKey = ""
        onAccepted: if (text.trim() !== "") root.change("add", text.trim())
      }

      PlainText {
        visible: root.errorKey !== ""
        width: parent.width
        wrapMode: Text.WordWrap
        text: root.errorKey === "" ? "" : strings.t("error." + root.errorKey)
        color: Commons.Color.urgent
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
      }
    }
  }
}
