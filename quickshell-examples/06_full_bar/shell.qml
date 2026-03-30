// =============================================================================
// EXAMPLE 6: Full-Featured Bar — Singletons, Popups, IPC, Signals
// =============================================================================
//
// WHAT YOU'LL LEARN:
//   - pragma Singleton: a single shared instance accessible everywhere
//   - Quickshell IPC: expose functions callable from the command line
//   - FloatingWindow popup panels (e.g. a quick settings dropdown)
//   - Signals and signal handlers
//   - States and Transitions for complex animations
//   - Hyprland.onEvent: listen to raw Hyprland socket events
//   - Using Qt.resolvedUrl() for relative file paths
//
// FILE STRUCTURE for this example:
//   06_full_bar/
//     shell.qml        ← this file (entry point)
//     Theme.qml        ← singleton for colors/fonts
//     Clock.qml        ← clock service
//     QuickMenu.qml    ← floating popup window
//
// NOTE: This is a SINGLE-FILE version with all pieces inlined and clearly
// labeled, so you can see how they'd separate in a real multi-file setup.
// =============================================================================

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Hyprland

// ShellRoot is an alternative to Scope — use it as the top level of your shell
// when you want access to Quickshell.reload() and other shell-level utilities.
ShellRoot {
    id: shellRoot

    // =========================================================================
    // INLINED "THEME SINGLETON" — in a real project this would be Theme.qml
    // with `pragma Singleton` at the top. Singletons are accessible from any
    // QML file without importing them explicitly.
    // =========================================================================
    QtObject {
        id: theme

        // Colors (Catppuccin Mocha)
        readonly property color base:    "#1e1e2e"
        readonly property color mantle:  "#181825"
        readonly property color surface: "#313244"
        readonly property color text:    "#cdd6f4"
        readonly property color subtext: "#a6adc8"
        readonly property color muted:   "#6c7086"
        readonly property color blue:    "#89b4fa"
        readonly property color lavender:"#b4befe"
        readonly property color mauve:   "#cba6f7"
        readonly property color green:   "#a6e3a1"
        readonly property color yellow:  "#f9e2af"
        readonly property color red:     "#f38ba8"
        readonly property color peach:   "#fab387"

        // Font
        readonly property string fontFamily: "monospace"
        readonly property int    fontSizeS:  11
        readonly property int    fontSizeM:  13
        readonly property int    fontSizeL:  15

        // Layout
        readonly property int barHeight:  40
        readonly property int radius:     8
        readonly property int padding:    12
    }

    // =========================================================================
    // SIGNALS — custom events you can emit and handle
    // =========================================================================
    // A signal defined here can be connected to from anywhere in the shell.
    signal quickMenuToggled()
    signal barToggled()

    // =========================================================================
    // HYPRLAND EVENT LISTENER
    // Listen to raw Hyprland socket events. Useful for events the QML API
    // doesn't expose yet (e.g. layout changes, submap changes, etc.)
    // =========================================================================
    Connections {
        target: Hyprland

        // onEvent fires for every event on Hyprland's socket2.
        // event.name = the event type string, event.data = the payload
        function onEvent(event) {
            // Example: track submap (keybind mode) changes
            if (event.name === "submap") {
                shellRoot.currentSubmap = event.data
            }
            // Log all events to console for debugging:
            // console.log("HY EVENT:", event.name, event.data)
        }
    }

    property string currentSubmap: ""   // e.g. "resize", "passthrough", ""

    // =========================================================================
    // IPC HANDLER
    // Lets you call shell functions from the terminal:
    //   qs ipc call mybar toggle_menu
    //   qs ipc call mybar reload
    // =========================================================================
    IpcHandler {
        target: "mybar"

        // These functions become callable via: qs ipc call mybar <name>
        function toggle_menu(): void {
            shellRoot.quickMenuToggled()
        }

        function reload(): void {
            Quickshell.reload()   // Hot-reload the entire shell config
        }
    }

    // =========================================================================
    // SYSTEM STATE
    // =========================================================================
    property string currentTime: Qt.formatTime(new Date(), "hh:mm")
    property string currentDate: Qt.formatDate(new Date(), "ddd d MMM")
    property int    volume:      50
    property bool   muted:       false
    property int    cpuPercent:  0
    property int    ramPercent:  0

    // =========================================================================
    // THE POPUP QUICK-MENU WINDOW
    // A FloatingWindow that appears/disappears when you click an icon.
    // In a real setup this would be a separate QuickMenu.qml file.
    // =========================================================================
    FloatingWindow {
        id: quickMenu
        visible: false
        width:  280
        height: 200

        // Position: top-right corner with some padding
        // In a real setup you'd align to the button that opened it
        x: Qt.application.screens[0]?.width  - width  - 8 ?? 100
        y: theme.barHeight + 4

        // Semi-transparent dark background
        color: theme.mantle

        // Rounded corners (see FAQ.qml — use transparent window + inner Rectangle)
        // Actually FloatingWindow IS transparent, so we use a Rectangle child:
        Rectangle {
            anchors.fill: parent
            color:  theme.mantle
            radius: theme.radius
            border.color: Qt.rgba(1,1,1,0.08)
            border.width: 1

            Column {
                anchors {
                    fill:    parent
                    margins: 16
                }
                spacing: 12

                Text {
                    text:  "Quick Settings"
                    color: theme.text
                    font.pixelSize: theme.fontSizeL
                    font.family:    theme.fontFamily
                    font.bold:      true
                }

                // Volume slider area
                Row {
                    spacing: 8
                    width: parent.width

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text:  "Vol"
                        color: theme.muted
                        font.pixelSize: theme.fontSizeS
                        font.family:    theme.fontFamily
                        width: 24
                    }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width:  parent.width - 32
                        height: 6
                        radius: 3
                        color:  Qt.rgba(1,1,1,0.1)

                        Rectangle {
                            width: parent.width * (shellRoot.volume / 100)
                            height: parent.height; radius: parent.radius
                            color: theme.blue
                            Behavior on width { NumberAnimation { duration: 200 } }
                        }
                    }
                }

                Row {
                    spacing: 8
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text:  "CPU"
                        color: theme.muted
                        font.pixelSize: theme.fontSizeS
                        font.family:    theme.fontFamily
                        width: 24
                    }
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width:  parent.width - 32
                        height: 6; radius: 3
                        color:  Qt.rgba(1,1,1,0.1)
                        Rectangle {
                            width: parent.width * (shellRoot.cpuPercent / 100)
                            height: parent.height; radius: parent.radius
                            color: shellRoot.cpuPercent > 80 ? theme.red : theme.green
                            Behavior on width { NumberAnimation { duration: 200 } }
                        }
                    }
                }

                // Reload button
                Rectangle {
                    width: parent.width; height: 32; radius: 6
                    color: reloadHover.hovered ? Qt.rgba(1,1,1,0.12) : Qt.rgba(1,1,1,0.06)
                    Behavior on color { ColorAnimation { duration: 100 } }

                    HoverHandler { id: reloadHover }
                    TapHandler { onTapped: Quickshell.reload() }

                    Text {
                        anchors.centerIn: parent
                        text:  "⟳  Reload Shell"
                        color: theme.subtext
                        font.pixelSize: theme.fontSizeS
                        font.family:    theme.fontFamily
                    }
                }
            }
        }

        // Animate in/out with States and Transitions
        states: [
            State {
                name: "open"
                when: quickMenu.visible
                PropertyChanges { target: quickMenu; opacity: 1.0 }
            },
            State {
                name: "closed"
                when: !quickMenu.visible
                PropertyChanges { target: quickMenu; opacity: 0.0 }
            }
        ]

        transitions: [
            Transition {
                to: "open"
                NumberAnimation { property: "opacity"; duration: 180; easing.type: Easing.OutCubic }
            },
            Transition {
                to: "closed"
                NumberAnimation { property: "opacity"; duration: 150; easing.type: Easing.InCubic }
            }
        ]

        // Close when clicking outside
        // (In a real setup use Quickshell's HyprlandFocusGrab for this)
        MouseArea {
            anchors.fill: parent
            // Let clicks pass through to the content below
            propagateComposedEvents: true
            onPressed: (mouse) => { mouse.accepted = false }
        }
    }

    // Toggle the quick menu when the IPC signal fires
    Connections {
        target: shellRoot
        function onQuickMenuToggled() {
            quickMenu.visible = !quickMenu.visible
        }
    }

    // =========================================================================
    // THE BAR — with submap indicator and menu button
    // =========================================================================
    Variants {
        model: Quickshell.screens

        PanelWindow {
            property var modelData
            screen: modelData

            anchors { top: true; left: true; right: true }
            implicitHeight: theme.barHeight
            color: theme.base

            // Subtle bottom separator
            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: 1; color: Qt.rgba(1,1,1,0.05)
            }

            RowLayout {
                anchors.fill:        parent
                anchors.leftMargin:  theme.padding
                anchors.rightMargin: theme.padding

                // --- Workspaces ---
                Row {
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 3

                    Repeater {
                        model: Hyprland.workspaces
                        Rectangle {
                            required property var modelData
                            property bool active: modelData.id === Hyprland.focusedWorkspace?.id

                            width: 24; height: 24; radius: 5
                            color: active ? theme.mauve : Qt.rgba(1,1,1,0.07)
                            Behavior on color { ColorAnimation { duration: 120 } }

                            Text {
                                anchors.centerIn: parent
                                text:  parent.modelData.id
                                color: parent.active ? theme.base : theme.muted
                                font.pixelSize: 10
                                font.family:    theme.fontFamily
                            }
                            TapHandler { onTapped: Hyprland.dispatch("workspace " + parent.modelData.id) }
                        }
                    }
                }

                // Submap badge — only visible when a submap is active
                Rectangle {
                    visible: shellRoot.currentSubmap !== ""
                    height: 22; radius: 4
                    width: submapLabel.implicitWidth + 16
                    color: Qt.rgba(0.98, 0.89, 0.68, 0.2)  // yellow tint

                    Text {
                        id: submapLabel
                        anchors.centerIn: parent
                        text:  shellRoot.currentSubmap
                        color: theme.yellow
                        font.pixelSize: 10
                        font.family:    theme.fontFamily
                        font.bold:      true
                        font.capitalization: Font.AllUppercase
                    }
                }

                Item { Layout.fillWidth: true }

                // Window title
                Text {
                    Layout.alignment:   Qt.AlignVCenter
                    text:  Hyprland.focusedClient?.title ?? ""
                    color: theme.muted
                    font.pixelSize: theme.fontSizeS + 1
                    font.family:    theme.fontFamily
                    elide:          Text.ElideRight
                    Layout.maximumWidth: 400
                }

                Item { Layout.fillWidth: true }

                // --- Right section ---
                Row {
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 12

                    // Volume display
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text:  shellRoot.muted ? "muted" : (shellRoot.volume + "%")
                        color: shellRoot.muted ? theme.red : theme.subtext
                        font.pixelSize: theme.fontSizeS
                        font.family:    theme.fontFamily
                    }

                    // Date
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text:  shellRoot.currentDate
                        color: theme.muted
                        font.pixelSize: theme.fontSizeS
                        font.family:    theme.fontFamily
                    }

                    // Clock
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text:  shellRoot.currentTime
                        color: theme.blue
                        font.pixelSize: theme.fontSizeM
                        font.family:    theme.fontFamily
                        font.bold:      true
                    }

                    // Menu button — clicking opens the quick settings popup
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 28; height: 28; radius: 6
                        color: menuBtnHover.hovered
                               ? Qt.rgba(1,1,1,0.12)
                               : (quickMenu.visible ? Qt.rgba(0.7,0.6,1,0.2) : Qt.rgba(1,1,1,0.07))
                        Behavior on color { ColorAnimation { duration: 100 } }

                        HoverHandler { id: menuBtnHover }
                        TapHandler   { onTapped: shellRoot.quickMenuToggled() }

                        Text {
                            anchors.centerIn: parent
                            text:  "⋮"
                            color: theme.subtext
                            font.pixelSize: 16
                            font.family:    theme.fontFamily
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
        id: volProc
        command: ["pamixer", "--get-volume"]
        stdout: StdioCollector { onStreamFinished: shellRoot.volume = parseInt(this.text.trim()) || 0 }
    }
    Process {
        id: muteProc
        command: ["pamixer", "--get-mute"]
        stdout: StdioCollector { onStreamFinished: shellRoot.muted = this.text.trim() === "true" }
    }
    Process {
        id: cpuProc
        command: ["bash", "-c", "awk '/^cpu /{idle=$5+$6;total=0;for(i=2;i<=NF;i++)total+=$i;print int((total-idle)*100/total)}' /proc/stat"]
        stdout: StdioCollector { onStreamFinished: shellRoot.cpuPercent = parseInt(this.text.trim()) || 0 }
    }

    Timer {
        interval: 3000; running: true; repeat: true
        onTriggered: { volProc.running = true; muteProc.running = true; cpuProc.running = true }
    }

    Timer {
        interval: 30000; running: true; repeat: true
        onTriggered: {
            shellRoot.currentTime = Qt.formatTime(new Date(), "hh:mm")
            shellRoot.currentDate = Qt.formatDate(new Date(), "ddd d MMM")
        }
    }

    Component.onCompleted: {
        volProc.running  = true
        muteProc.running = true
        cpuProc.running  = true
        shellRoot.currentTime = Qt.formatTime(new Date(), "hh:mm")
        shellRoot.currentDate = Qt.formatDate(new Date(), "ddd d MMM")
    }
}
