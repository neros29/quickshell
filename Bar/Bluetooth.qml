import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth

Text {
    function get_total(){
        let total = 0
        for (let i of Bluetooth.defaultAdapter.devices.values){
            if (i.connected){
                total += 1;
            }    
        }
        console.log(total)
        return total
    }
    text: " " + get_total()
    MouseArea {
        anchors.fill: parent
        onClicked: Quickshell.execDetached(["blueberry"])
    }
}
