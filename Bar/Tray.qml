import QtQuick
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import "../Theme/"

Item {
    id: root
    implicitWidth: row.width + tray.width
    implicitHeight: tray.height

    property bool expanded: false
    // The sliding active-workspace icon, rendered on top of everything
    //
    Text {
        id: tray
        z: 10
        text: ""
        color: Theme.colText2
        font {
            family: Theme.font
            pixelSize: Theme.fontSize
            bold: true
        }

        x: {
            // Find the delegate item at activeIndex and get its x
            return 0;
        }

        Behavior on x {
            SmoothedAnimation {
                duration: 100
                velocity: -1   // disable velocity cap, use duration only
                easing.type: Easing.InOutCubic
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.expanded = root.expanded ? false : true
        }
    }

    Row {
        id: row
        HoverHandler {
            id: barHover
            onHoveredChanged: {
                if (barHover.hovered) {
                    hideTimer.stop();
                    root.expanded = true;
                } else {
                    hideTimer.restart();
                }
            }
        }

        Timer {
            id: hideTimer
            interval: 0
            repeat: false
            onTriggered: root.expanded = false
        }
        spacing: 12
        x: 12
        height: root.implicitHeight
        width: root.expanded ? implicitWidth : 0
        clip: true

        Repeater {
            id: repeater
            model: SystemTray.items.values

            Item {
                property bool isActive: root.activeIndex === index
                width: iconSize
                height: iconSize
                readonly property real iconSize: tray.implicitHeight

                Image {
                    id: label

                    anchors.centerIn: parent
                    width: parent.width
                    height: parent.height
                    source: {
                        return modelData.icon;
                    }
                    asynchronous: false
                    mipmap: true
                    MouseArea {
                        anchors.fill: parent
                        onClicked: modelData.activate()
                    }
                }
            }
        }
    }
}
