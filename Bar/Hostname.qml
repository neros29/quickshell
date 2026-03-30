import QtQuick
import Quickshell
import Quickshell.Io

Text {
    id: root
    text: "missing"
    Process {
        id: hostname
        command: ["hostname"]
        stdout: StdioCollector {
            onStreamFinished: root.text = this.text || "missing"
        }
        running: true;
    }
}
