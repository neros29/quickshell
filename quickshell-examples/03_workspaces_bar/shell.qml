// =============================================================================
// EXAMPLE 3: Hyprland Workspaces Bar — IPC, Repeater, MouseArea
// =============================================================================
//
// WHAT YOU'LL LEARN:
//   - Quickshell.Hyprland: the built-in Hyprland IPC integration
//   - Reading live workspace state (no polling needed!)
//   - Hyprland.dispatch(): send commands to the compositor
//   - Repeater: dynamically create items from a model (list)
//   - MouseArea + TapHandler: making things clickable
//   - Conditional colors/styles based on state
//   - Rectangle with radius for pill-shaped widgets
//
// DEPENDENCIES:
//   hyprland (obviously), quickshell with Hyprland support
//
// NOTE: Quickshell.Hyprland uses Hyprland's IPC socket directly.
//       It's reactive — workspace changes update the UI instantly,
//       no polling or shell scripts needed.
// =============================================================================

import QtQuick
import QtQuick.Layouts    // RowLayout, ColumnLayout, etc.
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland  // <-- The Hyprland IPC integration

Scope {
    id: root

    // Theme
    property color  colBg:       "#1e1e2e"
    property color  colFg:       "#cdd6f4"
    property color  colMuted:    "#6c7086"
    property color  colAccent:   "#89b4fa"
    property color  colActive:   "#cba6f7"   // purple for active workspace
    property color  colOccupied: "#a6e3a1"   // green for workspaces with windows
    property string fontFam:     "monospace"
    property int    barHeight:   40

    Variants {
        model: Quickshell.screens

        PanelWindow {
            property var modelData
            screen: modelData

            anchors { top: true; left: true; right: true }
            implicitHeight: root.barHeight
            color: root.colBg

            // RowLayout fills the bar and lets sections grow/shrink
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin:  8
                anchors.rightMargin: 8

                // =====================
                // LEFT: Workspace pills
                // =====================
                Row {
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 4

                    // Repeater creates one child item per element in the model.
                    // model: Hyprland.workspaces gives us the live workspace list.
                    // Hyprland.workspaces is sorted by id and updates automatically.
                    Repeater {
                        model: Hyprland.workspaces

                        // Each workspace gets a clickable pill button
                        Rectangle {
                            id: wsPill

                            // modelData is the HyprlandWorkspace object for this item
                            // It has: .id, .name, .windows (window count), .monitor
                            required property var modelData

                            // Is this the focused workspace?
                            property bool isActive:   modelData.id === Hyprland.focusedWorkspace?.id
                            // Does this workspace have any windows?
                            property bool isOccupied: modelData.windows > 0

                            width:  isActive ? 36 : 28   // active pill is slightly wider
                            height: 22
                            radius: height / 2            // fully rounded = pill shape

                            // Color logic:
                            // - active: accent color (purple)
                            // - occupied (has windows): green tint
                            // - empty: muted background
                            color: isActive   ? root.colActive
                                 : isOccupied ? Qt.rgba(0.65, 0.89, 0.63, 0.25)  // subtle green
                                 : Qt.rgba(1, 1, 1, 0.08)                          // subtle white

                            // Animate width/color changes smoothly
                            Behavior on width { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                            Behavior on color { ColorAnimation   { duration: 150 } }

                            Text {
                                anchors.centerIn: parent
                                text:            wsPill.modelData.id
                                color:           wsPill.isActive ? "#1e1e2e" : root.colFg
                                font.pixelSize:  11
                                font.bold:       wsPill.isActive
                                font.family:     root.fontFam
                            }

                            // TapHandler is the modern QML way to handle clicks.
                            // (MouseArea still works too but TapHandler composes better.)
                            TapHandler {
                                onTapped: {
                                    // Hyprland.dispatch() sends any hyprctl dispatcher command.
                                    // This is equivalent to: hyprctl dispatch workspace <id>
                                    Hyprland.dispatch("workspace " + wsPill.modelData.id)
                                }
                            }

                            // Hover effect
                            HoverHandler { id: wsHover }
                            opacity: wsHover.hovered ? 0.85 : 1.0
                            Behavior on opacity { NumberAnimation { duration: 100 } }
                        }
                    }
                }

                // Spacer: fills the space between left and right sections
                Item { Layout.fillWidth: true }

                // =================================
                // RIGHT: Active window title + clock
                // =================================
                Row {
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 16

                    // Active window title from Hyprland IPC
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        // Hyprland.focusedClient is the currently focused window.
                        // The ?. operator prevents a crash if no window is focused.
                        text:  Hyprland.focusedClient?.title ?? ""
                        color: root.colMuted
                        font.pixelSize: 12
                        font.family:    root.fontFam
                        // Truncate long titles
                        elide:     Text.ElideRight
                        maximumLineCount: 1
                        width:     Math.min(implicitWidth, 300)
                    }

                    // Vertical divider
                    Rectangle {
                        width:  1
                        height: 16
                        color:  Qt.rgba(1, 1, 1, 0.15)
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    // Clock (inline — no separate Process needed for a simple clock)
                    Text {
                        id: clockText
                        anchors.verticalCenter: parent.verticalCenter
                        color:          root.colAccent
                        font.pixelSize: 13
                        font.family:    root.fontFam
                        font.bold:      true

                        // Qt.formatTime is a built-in QML function — no Process needed
                        // for time if you're okay with the system locale format.
                        // For custom formats use a Process + date command instead.
                        text: Qt.formatTime(new Date(), "hh:mm")

                        Timer {
                            interval: 10000  // update every 10 seconds (enough for HH:MM)
                            running:  true
                            repeat:   true
                            onTriggered: clockText.text = Qt.formatTime(new Date(), "hh:mm")
                        }
                    }
                }
            }
        }
    }
}
