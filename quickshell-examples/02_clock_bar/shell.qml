// =============================================================================
// EXAMPLE 2: Clock Bar — Process, Timer, Multi-Monitor, Row Layout
// =============================================================================
//
// WHAT YOU'LL LEARN:
//   - Variants: spawn one bar per monitor automatically
//   - Process + StdioCollector: run shell commands and read their output
//   - Timer: repeat something on an interval (every second here)
//   - Row + spacing: horizontal layout for bar sections
//   - Property definitions on PanelWindow for shared values (theme)
//   - Separating logic into named properties
//
// CONCEPTS:
//   Quickshell has NO built-in clock — you run `date` via Process and read
//   stdout. This is the idiomatic way to get any external data.
//
// DEPENDENCIES:
//   coreutils (date command — already on every Arch system)
// =============================================================================

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io     // <-- Needed for Process and StdioCollector

// Scope is a "container" that lets you share data between multiple PanelWindows.
// We use it here so the clock Process lives at this level and feeds all monitors.
Scope {
    id: root

    // --- THEME PROPERTIES ---
    // Define colors/fonts once here; reference them everywhere as root.colBg, etc.
    // This is the idiomatic Quickshell pattern for theming without a separate file.
    property color  colBg:     "#1e1e2e"
    property color  colFg:     "#cdd6f4"
    property color  colMuted:  "#6c7086"
    property color  colAccent: "#89b4fa"   // Catppuccin blue
    property string fontFam:   "monospace"
    property int    fontSize:  13

    // --- SHARED STATE ---
    // This string will be updated every second and all bars will react
    // automatically because of QML's reactive property binding system.
    property string currentTime: "loading..."
    property string currentDate: "..."

    // =========================================================================
    // VARIANTS: Create one PanelWindow per connected monitor.
    // Without Variants you'd only get a bar on one screen.
    // model: Quickshell.screens gives you the list of active screens.
    // =========================================================================
    Variants {
        model: Quickshell.screens

        PanelWindow {
            // modelData is the screen object for this instance
            property var modelData
            screen: modelData

            anchors { top: true; left: true; right: true }
            implicitHeight: 36
            color: root.colBg

            // --- ROW LAYOUT ---
            // Row lays out children left-to-right with spacing between them.
            Row {
                anchors {
                    left:           parent.left
                    verticalCenter: parent.verticalCenter
                    leftMargin:     16
                }
                spacing: 20

                // Date label (muted color, less prominent)
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text:            root.currentDate
                    color:           root.colMuted
                    font.pixelSize:  root.fontSize
                    font.family:     root.fontFam
                }

                // Time label (accent color, more prominent)
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text:            root.currentTime
                    color:           root.colAccent
                    font.pixelSize:  root.fontSize + 2  // slightly bigger
                    font.family:     root.fontFam
                    font.bold:       true
                }
            }

            // Screen name on the right (useful to tell monitors apart)
            Text {
                anchors {
                    right:          parent.right
                    verticalCenter: parent.verticalCenter
                    rightMargin:    16
                }
                text:           modelData.name   // e.g. "DP-1", "HDMI-A-1"
                color:          root.colMuted
                font.pixelSize: root.fontSize - 1
                font.family:    root.fontFam
            }
        }
    }

    // =========================================================================
    // PROCESS: Run an external command and capture its output.
    // The command is a list of strings — first element is the binary,
    // the rest are arguments. No shell expansion happens here.
    // =========================================================================

    // Process to get time (HH:MM:SS format)
    Process {
        id: timeProc
        command: ["date", "+%H:%M:%S"]
        // stdout is a StdioCollector that buffers all output until the
        // process exits, then fires onStreamFinished.
        stdout: StdioCollector {
            onStreamFinished: root.currentTime = this.text.trim()
        }
    }

    // Process to get date (e.g. "Mon 28 Mar")
    Process {
        id: dateProc
        command: ["date", "+%a %d %b"]
        stdout: StdioCollector {
            onStreamFinished: root.currentDate = this.text.trim()
        }
    }

    // =========================================================================
    // TIMER: Repeat something every N milliseconds.
    // Setting running: true and repeat: true makes it loop forever.
    // onTriggered fires on each tick.
    // =========================================================================
    Timer {
        interval: 1000     // every 1 second
        running:  true
        repeat:   true
        onTriggered: {
            // Re-run both processes by setting running: true
            // (Process auto-resets when running goes false→true)
            timeProc.running = true
            dateProc.running = true
        }
    }

    // Fire once on startup so the bar isn't empty for the first second
    Component.onCompleted: {
        timeProc.running = true
        dateProc.running = true
    }
}
