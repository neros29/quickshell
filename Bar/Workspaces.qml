import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Item {
    id: root
    property var colDefault: "#cccccc"
    property var colActive: "#ffffff"
    property var colMuted: "#888888"
    property var fontFam
    property var fontSize

    // Track the active workspace index (0-based)
    property int activeIndex: {
        var id = Hyprland.focusedWorkspace?.id ?? 1
        return id - 1  // our model is [1..10], index 0-9
    }

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    // The sliding active-workspace icon, rendered on top of everything
    Text {
        id: indicator
        z: 10
        text: "󱓻"
        color: root.colActive
        font { family: root.fontFam; pixelSize: root.fontSize; bold: true }

        // Vertically center with the row
        anchors.verticalCenter: parent.verticalCenter

        // Animated x position — slides smoothly to target
        x: {
            // Find the delegate item at activeIndex and get its x
            var target = repeater.itemAt(root.activeIndex)
            if (!target) return 0
            return target.x + (target.width - width) / 2
        }

        Behavior on x {
            SmoothedAnimation {
                duration: 100
                velocity: -1   // disable velocity cap, use duration only
                easing.type: Easing.InOutCubic
            }
        }
    }

    Row {
        id: row
        spacing: 12

        Repeater {
            id: repeater
            model: [1, 2, 3, 4, 5, 6, 7, 8, 9, 0]

            Item {
                property var ws: Hyprland.workspaces.values.find(w => w.id === index + 1)
                property bool isActive: root.activeIndex === index

                implicitWidth: label.implicitWidth
                implicitHeight: label.implicitHeight

                Text {
                    id: label
                    // When active, show a transparent placeholder so space is reserved
                    // but the visible icon comes from the floating indicator above
                    text: modelData
                    opacity: isActive ? 1 : 1
                    color: ws ? root.colDefault : root.colMuted
                    font { 
                        family: root.fontFam
                        pixelSize: root.fontSize;
                        bold: true 
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: Hyprland.dispatch("workspace " + (index + 1))
                }
            }
        }
    }
}
