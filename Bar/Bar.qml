import QtQuick
import QtQuick.Shapes
import QtQuick.Layouts
import Quickshell.Wayland
import Quickshell
import Quickshell.Io
import "../Data/"
import "../Theme/"
import "../Components/"

Item {
    id: root
    anchors.left: parent.left
    anchors.right: parent.right
    implicitHeight: barHidden ? 2 : barHeight
    required property string screen
    // -------------------------------------------------------------------------
    // AUTO-HIDE CONFIG — tweak these to your preference
    // -------------------------------------------------------------------------
    property int barHeight: 38  // visible height of the bar
    property int hideDelay: 0   // ms to wait before hiding after mouse leaves
    property int showDuration: 250   // ms for the reveal animation
    property int hideDuration: 250   // ms for the hide animation
    property bool barHidden: true

    Rectangle {
        id: rect
        anchors.left: parent.left
        anchors.right: parent.right
        color: Theme.colBg
        implicitHeight: root.barHeight
        y: root.barHidden ? -root.barHeight : 0

        Behavior on y {
            NumberAnimation {
                duration: root.barHidden ? root.hideDuration : root.showDuration // S-curves need more time to show off the "slow" parts
                easing.type: root.barHidden ? Easing.Bezier : Easing.OutBack
                easing.overshoot: 3.5
                easing.bezierCurve: [0.7, 0, 0.3, 1, 1, 1]  // THE RETURN (Extreme S-Curve)
            }
        }
        HoverHandler {
            id: barHover
            onHoveredChanged: {
                if (barHover.hovered) {
                    // Mouse entered the bar — cancel hide
                    hideTimer.stop();
                    root.barHidden = false;
                } else {
                    // Mouse left the bar — start the delayed hide
                    hideTimer.restart();
                }
            }
        }

        Timer {
            id: hideTimer
            interval: root.hideDelay
            repeat: false
            onTriggered: root.barHidden = true
        }

        Item {
            anchors.fill: parent
            implicitHeight: left.implicitHeight
            anchors.leftMargin: 5
            anchors.rightMargin: 5

            // LEFT
            //
            Pill {
                id: left
                anchors.left: parent.left
                implicitHeight: rect.implicitHeight - 10
                Hostname {}
                Divider {}
                Clock {}
            }

            // Center
            Pill {
                anchors.centerIn: parent
                implicitHeight: rect.implicitHeight - 10
                HomeButton {
                    screen: root.screen
                    height: parent.height
                }
                Workspaces {}
            }

            //RIGHT
            Pill {
                anchors.right: parent.right
                implicitHeight: rect.implicitHeight - 10
                Bluetooth {}
                Wifi {}
                Battery {
                    id: battery
                }
            }
        }
    }
    Rectangle {
        id: peekStrip
        anchors.left: parent.left
        anchors.right: parent.right
        implicitHeight: root.barHidden ? 1 : 0
        color: "transparent"

        // Hover detection: when mouse enters the top edge, reveal the bar
        HoverHandler {
            id: peekHover
            onHoveredChanged: {
                if (peekHover.hovered) {
                    hideTimer.stop();
                    root.barHidden = false;
                }
            }
        }
    }
}
