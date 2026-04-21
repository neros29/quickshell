import QtQuick
import Quickshell
import Quickshell.Io
import "../Theme/"

Text {
    id: root

    anchors.verticalCenter: parent.verticalCenter
    color: Theme.colText2
    font.pixelSize: Theme.fontSize
    font.bold: true
    font.family: Theme.font
    text: "missing"
    Process {
        id: hostname
        command: ["hostname"]
        stdout: StdioCollector {
            onStreamFinished: root.text = this.text || "missing"
        }
        running: true
    }
}
