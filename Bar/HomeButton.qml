import QtQuick
import "../Data/"


Image {
    height: parent.height
    width: height
    source: "../assets/arch.png"
    fillMode: Image.PreserveAspectCrop
    asynchronous: true
    MouseArea {
        anchors.fill: parent
        onClicked: {
            Data.wallShown = Data.wallShown ? false : true
        }
    }
}
