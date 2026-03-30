import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth

Text {
    text: "" 
    MouseArea {
        anchors.fill: parent
        onClicked: Quickshell.execDetached(["blueberry"])
    }
}
