import QtQuick
import QtQuick.Shapes
import QtQuick.Layouts
import Quickshell.Wayland
import Quickshell
import Quickshell.Io

Scope {
    id: root
    // -------------------------------------------------------------------------
    // THEME
    // -------------------------------------------------------------------------
    property color colBg: "#1a1a26"
    property color colShadow: "#131326"
    property color colFg: "#dfdfe9"
    property color colMuted: "#725280"
    property color colAccent: "#89b4fa"
    property color colPurple: "#f4a4fb"
    property color colGreen: "#a6e3a1"
    property string fontFam: "monospace"
    property int fontSize: 13

    // Submodel pill colours — slightly lighter than the bar background
    property color colRightPillBg: "#24243a"         // a touch brighter than colBg
    property color colCenterPillBg: "#24243a"         // a touch brighter than colBg
    property color colLeftPillBg: "#24243a"         // a touch brighter than colBg
    property color colPillBorder: "#2e2e4a"     // subtle border, same hue family
    property int pillRadius: 12
    property int pillBorder: 1

    // -------------------------------------------------------------------------
    // AUTO-HIDE CONFIG — tweak these to your preference
    // -------------------------------------------------------------------------
    property int barHeight: 38  // visible height of the bar
    property int barRadius: 8
    property int hideDelay: 0   // ms to wait before hiding after mouse leaves
    property int showDuration: 300   // ms for the reveal animation
    property int hideDuration: 300   // ms for the hide animation
    property int screenBorderWidth: 4

    // -------------------------------------------------------------------------
    // SHARED STATE
    // -------------------------------------------------------------------------

    Variants {
        model: Quickshell.screens

        // We use a Scope per-screen so each bar has independent hide state
        // (each monitor's bar hides/shows independently)
        Item {
            property var modelData

            // =====================================================================
            // THE MAIN BAR WINDOW
            // =====================================================================
            PanelWindow {
                id: barWindow
                screen: parent.modelData
                anchors {
                    top: true
                    left: true
                    right: true
                    bottom: true
                }

                WlrLayershell.keyboardFocus: KeyboardFocus.None
                exclusionMode: ExclusionMode.Ignore
                mask: Region {
                    // The first item
                    Region { item: rect }

                    // The second item
                    Region { item: peekStrip }
                }

                // --- HIDE STATE ---
                // barHidden drives the margin animation above
                property bool barHidden: true

                color: "transparent"

                Rectangle {
                    id: rect
                    anchors.left: parent.left
                    anchors.right: parent.right
                    color: colBg
                    border.color: colShadow
                    border.width: 2
                    implicitHeight: root.barHeight
                    // radius: root.barRadius
                    y: barWindow.barHidden ? -root.barHeight : 0
                    Behavior on y {
                        NumberAnimation {
                            duration: barWindow.barHidden ? root.hideDuration : root.showDuration // S-curves need more time to show off the "slow" parts
                            easing.type: barWindow.barHidden ? Easing.Bezier : Easing.OutBack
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
                                barWindow.barHidden = false;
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
                        onTriggered: barWindow.barHidden = true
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
                    implicitHeight: barWindow.barHidden ? root.screenBorderWidth: 0  // just 2 pixels ta
                    color: Qt.rgba(0, 0, 0, 0)

                    // Hover detection: when mouse enters the top edge, reveal the bar
                    HoverHandler {
                        id: peekHover
                        onHoveredChanged: {
                            if (peekHover.hovered) {
                                hideTimer.stop();
                                barWindow.barHidden = false;
                            }
                        }
                    }
                }

                // Rectangle {
                //     id: myTestShapeContainer
                //     anchors.fill: parent
                //     z: 0
                //     color: "transparent"
                //
                //     Shape {
                //         anchors.fill: parent
                //
                //         ShapePath {
                //             // 1. Remove the standard stroke to avoid "half-outside" lines
                //             strokeWidth: 0
                //             strokeColor: "transparent"
                //
                //             // 2. The fillColor now acts as the border color
                //             fillColor: root.colAccent 
                //             fillRule: ShapePath.OddEvenFill
                //
                //             // --- OUTER BOUNDARY ---
                //             // Hugs the absolute edge of the screen
                //             startX: 0; startY: 0
                //             PathLine { x: barWindow.width; y: 0 }
                //             PathLine { x: barWindow.width; y: barWindow.height }
                //             PathLine { x: 0; y: barWindow.height }
                //             PathLine { x: 0; y: 0 }
                //
                //             // --- INNER BOUNDARY (The Hole) ---
                //             // Offset by exactly your variable
                //             PathMove { x: root.screenBorderWidth; y: root.screenBorderWidth } 
                //             PathLine { x: barWindow.width - root.screenBorderWidth; y: root.screenBorderWidth }
                //             PathLine { x: barWindow.width - root.screenBorderWidth; y: barWindow.height - root.screenBorderWidth }
                //             PathLine { x: root.screenBorderWidth; y: barWindow.height - root.screenBorderWidth }
                //             PathLine { x: root.screenBorderWidth; y: root.screenBorderWidth }
                //         }
                //     }
                // }

            }
        }
    }
}
