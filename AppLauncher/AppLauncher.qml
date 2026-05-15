import QtQuick
import QtQuick.Controls
import Quickshell.Io
import Quickshell
import QtQuick.Layouts // Required for easy positioning
import "../Data/"
import "../Theme/"

Item {
    id: root
    property bool active: Data.get(screen, "AppLauncher")
    required property string screen
    property int windowHeight: 450
    property Socket activeClient: null

    height: windowHeight
    width: Math.min(1000, height * 2)
    x: (parent.width - width) / 2

    y: parent.height + height

    states: [
        State {
            name: "visible"
            when: root.active
            PropertyChanges {
                target: root
                y: (root.parent.height - root.height) / 2
            }
        }
    ]

    transitions: [
        Transition {
            from: "*"
            to: "visible"
            NumberAnimation {
                properties: "y"
                duration: 300
                easing.type: Easing.OutBack
                easing.overshoot: 1
            }
        },
        Transition {
            from: "visible"
            to: "*"
            NumberAnimation {
                properties: "y"
                duration: 300
                easing.type: Easing.OutBack
            }
        }
    ]
    Rectangle {
        id: mainContainer
        anchors.fill: parent
        color: Theme.colBg
        border.color: Theme.colText1
        border.width: 1
        radius: 8
        // ColumnLayout stacks items vertically (Search Bar on top, List on bottom)
        ColumnLayout {
            visible: active
            anchors.fill: parent
            anchors.margins: 10
            spacing: 7

            // --- SEARCH BAR SECTION ---
            Rectangle {
                width: root.width - 20
                height: 50 // Fixed height for stability
                color: "transparent"
                border.color: searchDisplay.activeFocus ? Theme.colText1 : Qt.rgba(1, 1, 1, 0.1)
                border.width: 2
                radius: 5

                // 1. This is the VISUAL layer (The "Renderer")
                // We use TextEdit because it supports HTML/StyledText
                Text {
                    id: searchDisplay
                    anchors.fill: parent
                    anchors.margins: 10
                    textFormat: Text.StyledText // CRITICAL: Allows HTML tags
                    font.pixelSize: Theme.mediumFontSize
                    font.family: Theme.mediumFont
                    color: Theme.colText1

                    // This makes the text "look" like it's part of the input
                    // but it's actually just displaying what Python sent.
                    text: "Search apps..."

                    // This allows you to track the width/size of the content
                    // effectively "knowing the length" of the text
                }

                // 2. This is the INPUT layer (The "Sensor")
                // This is invisible but sits on top to capture your typing
                TextInput {
                    id: invisibleInput
                    visible: false
                    anchors.fill: parent
                    anchors.margins: 10
                    font.pixelSize: Theme.mediumFontSize
                    font.family: Theme.mediumFont
                    color: "transparent" // We don't want to see this text, only the HTML above

                    onTextChanged: {
                        // Immediately tell Python what was typed
                        if (root.activeClient) {
                            // We send the raw string to Python
                            root.activeClient.write(text + "\n");
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: invisibleInput.forceActiveFocus()
                }
            }

            // --- RESULTS SECTION ---
            // ListView is the best way to handle "rows of text"
            ListView {
                id: appList
                Layout.fillWidth: true
                Layout.fillHeight: true // Takes up all remaining space

                clip: true // Prevents text from overlapping the search bar
                spacing: 0

                // DUMMY DATA: Replace this with your IPC data later
                model: ListModel {
                    ListElement {
                        name: "Web Browser"
                        icon: "🌐"
                        cmd: "notify-send 'Web Browser'"
                    }
                    ListElement {
                        name: "Terminal"
                        icon: "🐚"
                        cmd: "notify-send 'Terminal'"
                    }
                    ListElement {
                        name: "File Manager"
                        icon: "📁"
                        cmd: "notify-send 'File Manager'"
                    }
                    ListElement {
                        name: "Text Editor"
                        icon: "📝"
                        cmd: "notify-send 'Text Editor'"
                    }
                    ListElement {
                        name: "System Settings"
                        icon: "⚙️"
                        cmd: "notify-send 'System Settings'"
                    }
                }

                // This defines how each "Row" looks
                delegate: ItemDelegate {
                    id: delegate
                    width: appList.width
                    height: row_icon.height + 15
                    property bool selected: false
                    contentItem: RowLayout {
                        spacing: 15
                        Text {
                            id: row_icon
                            text: model.icon
                            font.pixelSize: Theme.bigFontSize
                            font.family: Theme.bigFont
                            color: Theme.colText1
                        }
                        Text {
                            text: model.name
                            font.pixelSize: Theme.mediumFontSize
                            font.family: Theme.mediumFont
                            color: selected ? Theme.colText1 : Theme.colText1Muted
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                    background: Rectangle {
                        color: "transparent"
                    }
                    HoverHandler {
                        id: hover
                        onHoveredChanged: {
                            if (hovered) {
                                delegate.selected = true;
                            } else {
                                delegate.selected = false;
                            }
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: Quickshell.execDetached(["/usr/bin/notify-send", model.name])
                    }
                }

                // Add a scrollbar if the list is long
                ScrollBar.vertical: ScrollBar {
                    policy: ScrollBar.AsNeeded
                }
            }
        }
    }
    SocketServer {
        id: socketServer
        active: true
        path: "/tmp/qs.sock"
        handler: Socket {
            id: socket
            onConnectedChanged: {
                if (connected) {
                    console.log("New connection!");
                    root.activeClient = socket;
                } else {
                    console.log("Connection dropped!");
                    root.activeClient = null;
                }
            }

            parser: SplitParser {
                splitMarker: "\n"
                onRead: {
                    console.log("data", data);
                    searchDisplay.text = data;
                }
            }
        }
    }
}
