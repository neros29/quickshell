import QtQuick
import QtQuick.Layouts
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
    property int showDuration: 126   // ms for the reveal animation
    property int hideDuration: 126   // ms for the hide animation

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
                }
                implicitHeight: root.barHeight

                // --- THE HIDE MECHANIC ---
                // We slide the bar off-screen by setting a negative top margin.
                // margin.top = 0           → fully visible at top edge
                // margin.top = -barHeight  → fully hidden above the screen
                //
                // The Behavior block makes any change to margins.top animated
                // with a NumberAnimation. This is the core of the smooth slide.
                //
                margins.top: barHidden ? -root.barHeight : 0

                Behavior on margins.top {
                    NumberAnimation {
                        duration: barHidden ? root.hideDuration : root.showDuration // S-curves need more time to show off the "slow" parts
                        easing.type: barHidden ? Easing.Bezier : Easing.OutBack
                        easing.overshoot: 3.5
                        easing.bezierCurve: [0.7, 0, 0.3, 1, 1, 1]  // THE RETURN (Extreme S-Curve)
                    }
                }

                // --- EXCLUSION MODE ---
                // When hidden, stop reserving space so windows use full screen.
                // ExclusionMode.Auto  → reserve space (default, windows won't overlap)
                // ExclusionMode.Ignore → don't reserve (windows use full screen)
                // exclusionMode: barHidden ? ExclusionMode.Ignore : ExclusionMode.Auto
                
                exclusionMode: ExclusionMode.Ignore

                // --- HIDE STATE ---
                // barHidden drives the margin animation above
                property bool barHidden: true

                color: "transparent"

                // --- HOVER DETECTION on the bar itself ---
                // When the mouse enters the bar, cancel any pending hide.
                // When it leaves, start the hide timer.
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

                // Delayed hide timer — fires after hideDelay ms
                Timer {
                    id: hideTimer
                    interval: root.hideDelay
                    repeat: false
                    onTriggered: barWindow.barHidden = true
                }
                // =====================================================================
                // BAR CONTENT
                // =====================================================================
                Rectangle {
                    anchors.fill: parent
                    color: colBg
                    border.color: colShadow
                    border.width: 2
                    radius: root.barRadius

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12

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
                                    fontFam: root.FontFam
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
            }
            // ==================================================================
            // THE PEEK STRIP — the magic that makes auto-hide work!
            // ==================================================================
            //
            // Problem: once the bar slides off-screen (margin.top = -38),
            // there's nothing left at the top edge to hover over and bring it back.
            //
            // Solution: a second PanelWindow, just 2px tall, always at y=0.
            // It's transparent and non-interactive, EXCEPT for a HoverHandler.
            // When the mouse touches the top 2px of the screen, it shows the bar.
            //
            // This is the standard pattern for auto-hide bars on Wayland.
            // ==================================================================
            PanelWindow {
                id: peekStrip
                screen: parent.modelData
                anchors {
                    top: true
                    left: true
                    right: true
                }
                implicitHeight: 2      // just 2 pixels tall
                color: "transparent"   // completely invisible

                // Don't reserve space — windows go under this
                exclusionMode: ExclusionMode.Ignore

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
        }
    }
}
