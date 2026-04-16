import QtQuick
import "../Data/"

Rectangle{
    color: "transparent"
    width: image.width + 5
    height: image.height + 5
    property string screen
    Image {
        id: image
        height: parent.height
        width: height
        source: "../assets/arch.png"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
    MouseArea {
        anchors.fill: parent
        onClicked: {
            Data.wallShown = Data.wallShown != "False" ? "False" : screen
            console.log(Data.wallShown)
        }
    }
}
