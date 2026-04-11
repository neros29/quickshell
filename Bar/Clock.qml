import QtQuick
import Quickshell

Text {
    property bool type: false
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
