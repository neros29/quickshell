// =============================================================================
// EXAMPLE 4: System Stats Bar — Process, SplitParser, Multiple Commands
// =============================================================================
//
// WHAT YOU'LL LEARN:
//   - SplitParser: parse Process output line-by-line
//   - Running multiple shell commands for different stats
//   - Workspaces + system info combined in one bar
//   - ProgressBar-style rectangles for CPU/RAM visual indicators
//   - String manipulation in QML/JavaScript
//   - Conditional icon display (nerd font icons)
//
// DEPENDENCIES (all standard on Arch):
//   - procps-ng (for free command — RAM)
//   - coreutils (for date)
//   - pamixer (for volume — install with: paru -S pamixer)
//   - OR replace pamixer with: pactl, wpctl (pipewire), amixer
//
// NERD FONT ICONS:
//   These require a Nerd Font to be installed and set as font.family.
//   Get one from: https://www.nerdfonts.com/
//   Or remove the icon properties to use text labels instead.
// =============================================================================

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Hyprland

Scope {
    id: root

    // -------------------------------------------------------------------------
    // THEME
    // -------------------------------------------------------------------------
    property color  colBg:      "#1e1e2e"
    property color  colFg:      "#cdd6f4"
    property color  colMuted:   "#6c7086"
    property color  colBlue:    "#89b4fa"
    property color  colGreen:   "#a6e3a1"
    property color  colYellow:  "#f9e2af"
    property color  colRed:     "#f38ba8"
    property color  colPurple:  "#cba6f7"
    property string fontFam:    "JetBrainsMono Nerd Font"  // or any Nerd Font
    property int    barHeight:  38

    // -------------------------------------------------------------------------
    // SYSTEM STATE — updated by Processes below
    // -------------------------------------------------------------------------
    property int    cpuPercent:  0
    property int    ramPercent:  0
    property int    volume:      50
    property bool   muted:       false

    // -------------------------------------------------------------------------
    // BARS (one per monitor)
    // -------------------------------------------------------------------------
    Variants {
        model: Quickshell.screens

        PanelWindow {
            property var modelData
            screen: modelData

            anchors { top: true; left: true; right: true }
            implicitHeight: root.barHeight

            // Use transparent here and put background on a Rectangle
            // so we can add a bottom border line effect
            color: "transparent"

            // Background rectangle (lets us add a subtle border)
            Rectangle {
                anchors.fill: parent
                color: root.colBg

                // Subtle bottom border line
                Rectangle {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                    height: 1
                    color:  Qt.rgba(1, 1, 1, 0.06)
                }
            }

            RowLayout {
                anchors.fill:        parent
                anchors.leftMargin:  10
                anchors.rightMargin: 10

                // =============================================================
                // LEFT: Workspaces
                // =============================================================
                Row {
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 4

                    Repeater {
                        model: Hyprland.workspaces

                        Rectangle {
                            required property var modelData
                            property bool isActive: modelData.id === Hyprland.focusedWorkspace?.id

                            width: 24; height: 24; radius: 4
                            color: isActive ? root.colPurple : Qt.rgba(1, 1, 1, 0.08)
                            Behavior on color { ColorAnimation { duration: 120 } }

                            Text {
                                anchors.centerIn: parent
                                text:  parent.modelData.id
                                color: parent.isActive ? "#1e1e2e" : root.colMuted
                                font.pixelSize: 11
                                font.family:    root.fontFam
                            }

                            TapHandler {
                                onTapped: Hyprland.dispatch("workspace " + parent.modelData.id)
                            }
                        }
                    }
                }

                Item { Layout.fillWidth: true }

                // =============================================================
                // CENTER: Active window title
                // =============================================================
                Text {
                    Layout.alignment: Qt.AlignVCenter
                    text:  Hyprland.focusedClient?.title ?? ""
                    color: root.colMuted
                    font.pixelSize: 12
                    font.family:    root.fontFam
                    elide:          Text.ElideRight
                    maximumLineCount: 1
                    Layout.maximumWidth: 400
                }

                Item { Layout.fillWidth: true }

                // =============================================================
                // RIGHT: System stats
                // =============================================================
                Row {
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 14

                    // --- VOLUME ---
                    Row {
                        spacing: 5
                        anchors.verticalCenter: parent.verticalCenter

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            // Nerd Font icons: 󰕾 (high), 󰖀 (low), 󰝟 (muted)
                            // Remove font.family and use text "VOL" if no Nerd Font
                            text:  root.muted ? "󰝟" : (root.volume > 50 ? "󰕾" : "󰖀")
                            color: root.muted ? root.colRed : root.colBlue
                            font.pixelSize: 14
                            font.family:    root.fontFam

                            // Clicking the icon toggles mute
                            TapHandler {
                                onTapped: {
                                    // Toggle mute with pamixer
                                    toggleMuteProc.running = true
                                }
                            }
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text:  root.muted ? "muted" : (root.volume + "%")
                            color: root.muted ? root.colRed : root.colFg
                            font.pixelSize: 12
                            font.family:    root.fontFam
                            width: 36   // fixed width prevents layout shifting
                        }
                    }

                    // Divider
                    Rectangle { width: 1; height: 16; color: Qt.rgba(1,1,1,0.12); anchors.verticalCenter: parent.verticalCenter }

                    // --- CPU ---
                    Row {
                        spacing: 5
                        anchors.verticalCenter: parent.verticalCenter

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text:  "󰻠"   // CPU icon (Nerd Font) — or use "CPU"
                            color: root.cpuPercent > 80 ? root.colRed
                                 : root.cpuPercent > 50 ? root.colYellow
                                 : root.colGreen
                            font.pixelSize: 13
                            font.family:    root.fontFam
                        }

                        // Mini bar graph for CPU
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width:  50
                            height: 6
                            radius: 3
                            color:  Qt.rgba(1, 1, 1, 0.1)

                            Rectangle {
                                width: Math.max(4, parent.width * (root.cpuPercent / 100))
                                height: parent.height
                                radius: parent.radius
                                color:  root.cpuPercent > 80 ? root.colRed
                                      : root.cpuPercent > 50 ? root.colYellow
                                      : root.colGreen
                                Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
                            }
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text:  root.cpuPercent + "%"
                            color: root.colFg
                            font.pixelSize: 12
                            font.family:    root.fontFam
                            width: 32
                        }
                    }

                    // Divider
                    Rectangle { width: 1; height: 16; color: Qt.rgba(1,1,1,0.12); anchors.verticalCenter: parent.verticalCenter }

                    // --- RAM ---
                    Row {
                        spacing: 5
                        anchors.verticalCenter: parent.verticalCenter

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text:  "󰍛"   // RAM icon (Nerd Font) — or use "RAM"
                            color: root.ramPercent > 80 ? root.colRed
                                 : root.ramPercent > 60 ? root.colYellow
                                 : root.colBlue
                            font.pixelSize: 13
                            font.family:    root.fontFam
                        }

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 50; height: 6; radius: 3
                            color: Qt.rgba(1, 1, 1, 0.1)

                            Rectangle {
                                width: Math.max(4, parent.width * (root.ramPercent / 100))
                                height: parent.height; radius: parent.radius
                                color: root.ramPercent > 80 ? root.colRed
                                     : root.ramPercent > 60 ? root.colYellow
                                     : root.colBlue
                                Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
                            }
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text:  root.ramPercent + "%"
                            color: root.colFg
                            font.pixelSize: 12
                            font.family:    root.fontFam
                            width: 32
                        }
                    }

                    // Divider
                    Rectangle { width: 1; height: 16; color: Qt.rgba(1,1,1,0.12); anchors.verticalCenter: parent.verticalCenter }

                    // --- CLOCK ---
                    Text {
                        id: clock
                        anchors.verticalCenter: parent.verticalCenter
                        color:          root.colPurple
                        font.pixelSize: 13
                        font.family:    root.fontFam
                        font.bold:      true
                        text:           Qt.formatTime(new Date(), "hh:mm")

                        Timer {
                            interval: 30000
                            running:  true
                            repeat:   true
                            onTriggered: clock.text = Qt.formatTime(new Date(), "hh:mm")
                        }
                    }
                }
            }
        }
    }

    // =========================================================================
    // PROCESSES: Fetch system data
    // =========================================================================

    // --- VOLUME via pamixer ---
    // If you use PipeWire/wpctl instead:
    //   command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
    //   parse: "Volume: 0.85" → multiply by 100
    Process {
        id: volumeProc
        command: ["pamixer", "--get-volume"]
        stdout: StdioCollector {
            onStreamFinished: root.volume = parseInt(this.text.trim()) || 0
        }
    }

    Process {
        id: mutedProc
        command: ["pamixer", "--get-mute"]
        stdout: StdioCollector {
            onStreamFinished: root.muted = (this.text.trim() === "true")
        }
    }

    // Toggle mute (not polled — only runs when icon is clicked)
    Process {
        id: toggleMuteProc
        command: ["pamixer", "--toggle-mute"]
        onRunningChanged: {
            if (!running) {
                // After toggling, re-query the state
                mutedProc.running = true
                volumeProc.running = true
            }
        }
    }

    // --- CPU via /proc/stat ---
    // We read /proc/stat twice with a short delay and compute the difference.
    // This is a simplified version — a dedicated script is more accurate.
    // Alternative: use `top -bn1` or `mpstat 1 1` for a single-shot reading.
    Process {
        id: cpuProc
        // awk reads /proc/stat and computes CPU usage as a percentage
        command: ["bash", "-c",
            "awk '/^cpu /{idle=$5+$6; total=0; for(i=2;i<=NF;i++) total+=$i; " +
            "print int((total-idle)*100/total)}' /proc/stat"
        ]
        stdout: StdioCollector {
            onStreamFinished: root.cpuPercent = parseInt(this.text.trim()) || 0
        }
    }

    // --- RAM via free ---
    Process {
        id: ramProc
        // `free` outputs memory in kilobytes; awk computes used/total percentage
        command: ["bash", "-c",
            "free | awk '/^Mem:/{print int($3/$2*100)}'"
        ]
        stdout: StdioCollector {
            onStreamFinished: root.ramPercent = parseInt(this.text.trim()) || 0
        }
    }

    // =========================================================================
    // TIMER: Poll all stats every 3 seconds
    // =========================================================================
    Timer {
        interval: 3000
        running:  true
        repeat:   true
        onTriggered: {
            cpuProc.running    = true
            ramProc.running    = true
            volumeProc.running = true
            mutedProc.running  = true
        }
    }

    Component.onCompleted: {
        cpuProc.running    = true
        ramProc.running    = true
        volumeProc.running = true
        mutedProc.running  = true
    }
}
