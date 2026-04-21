import QtQuick
import Quickshell
import "../Theme/"

Text {
    property bool type: false

    anchors.verticalCenter: parent.verticalCenter
    color: Theme.colText1
    font.pixelSize: Theme.fontSize
    font.bold: true
    font.family: Theme.font
    text: type ? Qt.formatDateTime(clock.date, "MM/dd/yyyy h:mmap") : Qt.formatDateTime(clock.date, "dddd h:mmap")
    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }
    MouseArea {
        anchors.fill: parent
        onClicked: parent.type = parent.type ? false : true
    }
}
