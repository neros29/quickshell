import QtQuick
import Quickshell
import Quickshell.Bluetooth
import "../Theme/"

Text {
    color: Theme.colText1
    font.family: Theme.font
    font.pixelSize: Theme.fontSize
    text: " " + get_total()
    function get_total() {
        let total = 0;
        let devices = Bluetooth.defaultAdapter;
        if (!devices) {
            return 0;
        }
        for (let i of devices.devices.values) {
            if (i.connected) {
                total += 1;
            }
        }
        return total;
    }
    MouseArea {
        anchors.fill: parent
        onClicked: Quickshell.execDetached(["blueberry"])
    }
}
