// =============================================================================
// EXAMPLE 5: Auto-Hiding Bar — The Windows Taskbar Behavior
// =============================================================================
//
// WHAT YOU'LL LEARN:
//   - margins on PanelWindow: how to slide the bar off-screen
//   - Behavior { NumberAnimation }: smooth animated transitions on any property
//   - HoverHandler at the window level for enter/leave detection
//   - A "peek strip" — an invisible 2px trigger zone at the top edge
//   - ExclusionMode: stop reserving space when hidden so windows fill screen
//   - Easing curves: OutBack, OutCubic, InCubic for different feels
//   - Timer-based hide delay (don't hide immediately when mouse leaves)
//
// HOW IT WORKS:
//   - Bar lives at the top edge
//   - When hidden: margins.top is set to -(barHeight), sliding it fully off-screen
//   - A 2px invisible "trigger strip" stays at y=0 always
//   - Hovering the strip reveals the bar by setting margin back to 0
//   - A short timer prevents the bar from hiding while you're briefly moving away
//
// NOTE ON ExclusionMode:
//   When the bar is hidden, we switch to ExclusionMode.Ignore so windows
//   can use the full screen. When visible, we use ExclusionMode.Auto (default)
//   so windows respect the bar's space.
// =============================================================================

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.UPower

Scope {
    id: root

    // -------------------------------------------------------------------------
    // THEME
    // -------------------------------------------------------------------------
    property color colBg: "#1a1a26"
    property color colFg: "#dfdfe9"
    property color colMuted: "#725280"
    property color colAccent: "#89b4fa"
    property color colPurple: "#f4a4fb"
    property color colGreen: "#a6e3a1"
    property string fontFam: "monospace"

    // -------------------------------------------------------------------------
    // AUTO-HIDE CONFIG — tweak these to your preference
    // -------------------------------------------------------------------------
    property int barHeight: 30   // visible height of the bar
    property int hideDelay: 300   // ms to wait before hiding after mouse leaves
    property int showDuration: 220   // ms for the reveal animation
    property int hideDuration: 5   // ms for the hide animation

    // -------------------------------------------------------------------------
    // SHARED STATE
    // -------------------------------------------------------------------------
    property string currentTime: Qt.formatTime(new Date(), "hh:mm ap")
    property string hostname: ""
    property int cpuPercent: 0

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
                margins.top: barHidden ? -root.barHeight : 0

                Behavior on margins.top {
                    NumberAnimation {
                        // Duration depends on direction for a natural feel
                        duration: barHidden ? root.hideDuration : root.showDuration
                        // OutBack: overshoots slightly on reveal (springy feel)
                        // OutCubic: smooth deceleration — try both!
                        easing.type: barHidden ? Easing.InCubic : Easing.OutBack
                        easing.overshoot: 1.2   // only applies to OutBack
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

                color: root.colBg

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
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12

                    // LEFT: Clock & Hostname
                    Row {
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 12

                        // Hostname
                        //
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.hostname
                            color: root.colPurple
                            font.pixelSize: 13
                            font.family: root.fontFam
                            font.bold: true
                        }

                        // Divider
                        Rectangle {
                            width: 1
                            height: 14
                            color: Qt.rgba(1, 1, 1, 0.1)
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.currentTime
                            color: root.colAccent
                            font.pixelSize: 13
                            font.family: root.fontFam
                            font.bold: true
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    // CENTER: Windows
                    Row {
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 10
                        anchors.centerIn: parent
                        Repeater {
                            model: [1, 2, 3, 4, 5, 6, 7, 8, 9, 0]
                            Text {
                                property var ws: Hyprland.workspaces.values.find(w => w.id === index + 1)
                                property bool isActive: Hyprland.focusedWorkspace?.id === (index + 1)
                                text: isActive ? "󱓻" : modelData 
                                color: isActive ? Qt.rgba(255, 255, 255) : (ws ? root.colPurple : root.colMuted)
                                font { family: root.fontFam; pixelSize: 13; bold: true }
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: Hyprland.dispatch("workspace " + (index + 1))
                                }
                            }
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    // RIGHT: CPU mini-bar + clock
                    Row {
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 12

                        // CPU%
                        Row {
                            spacing: 4
                            anchors.verticalCenter: parent.verticalCenter

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "CPU"
                                color: root.colMuted
                                font.pixelSize: 10
                                font.family: root.fontFam
                            }

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 40
                                height: 5
                                radius: 3
                                color: Qt.rgba(1, 1, 1, 0.1)

                                Rectangle {
                                    width: Math.max(3, parent.width * (root.cpuPercent / 100))
                                    height: parent.height
                                    radius: parent.radius
                                    color: root.cpuPercent > 80 ? "#f38ba8" : root.colAccent
                                    Behavior on width {
                                        NumberAnimation {
                                            duration: 300
                                        }
                                    }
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

    // =========================================================================
    // PROCESSES
    // =========================================================================

    Process {
        id: cpuProc
        command: ["bash", "-c", "awk '/^cpu /{idle=$5+$6; total=0; for(i=2;i<=NF;i++) total+=$i; " + "print int((total-idle)*100/total)}' /proc/stat"]
        stdout: StdioCollector {
            onStreamFinished: root.cpuPercent = parseInt(this.text.trim()) || 0
        }
    }
    Process {
        id: hostname
        command: ["bash", "-c", "hostname"]
        stdout: StdioCollector {
            onStreamFinished: root.hostname = parseInt(this.text.trim()) || "Alice"
        }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        onTriggered: {
            cpuProc.running = true
        }
    }
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.currentTime = Qt.formatDateTime(new Date(), "dddd hh:mm ap")


    }

    Component.onCompleted: {
        cpuProc.running = true;
        hostname.running = true;
        root.currentTime = Qt.formatDateTime(new Date(), "dddd hh:mm ap")
    }
}
