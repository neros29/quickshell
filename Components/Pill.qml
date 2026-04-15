import QtQuick
import QtQuick.Layouts
import "../Theme/"

Rectangle {
    id: pillRoot
    
    // Properties to match your theme
    
    // Allows you to put items directly inside the Pill in your main file
    default property alias content: internalRow.data

    Layout.alignment: Qt.AlignVCenter
    color: Theme.colBgMuted
    border.color: Theme.colBorder
    border.width: 1
    radius: Theme.pillRadius
    
    implicitWidth: internalRow.implicitWidth + 20

    Row {
        id: internalRow
        anchors.centerIn: parent
        spacing: 12
    }
}
