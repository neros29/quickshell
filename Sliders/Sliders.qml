import QtQuick
import QtQuick.Shapes
import QtQuick.Layouts
import Quickshell.Wayland
import Quickshell
import Quickshell.Io

Item {
    id: root
    anchors.right: parent.right
    implicitHeight: barHidden ? 2 : barHeight
    property bool barHidden: true

    Rectangle {
        id: rect
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        color: colBg
        border.color: colShadow
        border.width: 2
        implicitWidth: root.barHeight
        // radius: root.barRadius
        x: root.barHidden ? -root.barHeight : 0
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
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5

            // LEFT
            //
            Rectangle {
                Layout.alignment: Qt.AlignVCenter
                color: root.colLeftPillBg
                border.color: root.colPillBorder
                border.width: root.pillBorder
                radius: root.pillRadius
                implicitHeight: root.barHeight - 10  // a little shorter than the bar
                implicitWidth: leftRow.implicitWidth + 20
                Row {
                    id: leftRow
                    anchors.centerIn: parent
                    spacing: 12

                    // Hostname
                    Hostname {
                        font.pixelSize: root.fontSize
                        font.bold: true
                        font.family: root.fontFam
                        color: root.colPurple
                    }

                    // Divider
                    Rectangle {
                        width: 1
                        height: 14
                        color: Qt.rgba(1, 1, 1, 0.1)
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    // Clock
                    Clock {
                        font.pixelSize: root.fontSize
                        font.bold: true
                        font.family: root.fontFam
                        color: root.colAccent
                    }
                }
            }
            Item { Layout.fillWidth: true }

            // CENTER — Workspaces pill
            Rectangle {
                anchors.centerIn: parent
                Layout.alignment: Qt.AlignVCenter
                color: root.colCenterPillBg
                border.color: root.colPillBorder
                border.width: 1
                radius: root.pillRadius
                implicitHeight: root.barHeight - 10  // a little shorter than the bar
                implicitWidth: centerRow.implicitWidth + 20

                Row {
                    id: centerRow
                    anchors.centerIn: parent
                    spacing: 12
                    Workspaces {
                        fontFam: root.fontFam
                        fontSize: root.fontSize
                        colDefault : root.colPurple
                        colActive: "#ffffff"
                        colMuted: root.colMuted
                    }
                }
            }

            Item { Layout.fillWidth: true }

            // RIGHT — Wifi + Battery pill
            Rectangle {
                Layout.alignment: Qt.AlignVCenter
                color: root.colRightPillBg
                border.color: root.colPillBorder
                border.width: root.pillBorder
                radius: root.pillRadius
                implicitHeight: root.barHeight - 10
                implicitWidth: rightRow.implicitWidth + 20

                Row {
                    id: rightRow
                    anchors.centerIn: parent
                    spacing: 12
                    Bluetooth {
                        font.pixelSize: root.fontSize
                        font.bold: true
                        font.family: root.fontFam
                        color: root.colAccent
                    }
                    Wifi {
                        font.pixelSize: root.fontSize
                        font.bold: true
                        font.family: root.fontFam
                        color: root.colAccent
                    }
                    Battery {
                        font.pixelSize: root.fontSize
                        font.bold: true
                        font.family: root.fontFam
                        color: root.colAccent
                    }
                }
            }
        }
    }

    Rectangle {
        id: peekStrip
        x: 0
        y: 0
        anchors.left: parent.left
        anchors.right: parent.right
        implicitHeight: root.barHidden ? root.screenBorderWidth: 0  // just 2 pixels ta
        color: Qt.rgba(0, 0, 0, 0)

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
