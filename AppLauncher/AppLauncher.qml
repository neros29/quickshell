import QtQuick
import QtQuick.Controls
import QtQuick.Layouts // Required for easy positioning
import "../Data/"
import "../Theme/"

Item {
    id: root
    property bool active: Data.get(screen, "AppLauncher")
    required property string screen
    property int windowHeight: 450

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
        border.color: Theme.colText1 // Optional: a subtle border
        border.width: 1
        radius: 8
        // ColumnLayout stacks items vertically (Search Bar on top, List on bottom)
        ColumnLayout {
            visible: active
            anchors.fill: parent
            anchors.margins: 10
            spacing: 10

            // --- SEARCH BAR SECTION ---
            TextField {
                id: searchBar
                visible: active
                Layout.fillWidth: true
                placeholderText: "Search apps..."

                // Styling the input

                font.family: Theme.font
                font.pixelSize: Theme.fontSize
                color: Theme.colText1
                placeholderTextColor: Theme.colText1Muted
                padding: 10

                // Make it look like a search bar
                background: Rectangle {
                    color: "transparent"
                    border.color: searchBar.activeFocus ? Theme.colText1 : Qt.rgba(1, 1, 1, 0.1)
                    border.width: 2
                    radius: 5
                }

                // This is where you will eventually connect your IPC logic
                onTextChanged: {
                    console.log("Searching for: " + text);
                    // Here you will trigger your backend/IPC call
                }
            }

            // --- RESULTS SECTION ---
            // ListView is the best way to handle "rows of text"
            ListView {
                id: appList
                Layout.fillWidth: true
                Layout.fillHeight: true // Takes up all remaining space

                clip: true // Prevents text from overlapping the search bar
                spacing: 5

                // DUMMY DATA: Replace this with your IPC data later
                model: ListModel {
                    ListElement {
                        name: "Web Browser"
                        icon: "🌐"
                    }
                    ListElement {
                        name: "Terminal"
                        icon: "🐚"
                    }
                    ListElement {
                        name: "File Manager"
                        icon: "📁"
                    }
                    ListElement {
                        name: "Text Editor"
                        icon: "📝"
                    }
                    ListElement {
                        name: "System Settings"
                        icon: "⚙️"
                    }
                }

                // This defines how each "Row" looks
                delegate: ItemDelegate {
                    width: appList.width
                    height: 40

                    contentItem: RowLayout {
                        spacing: 15
                        Text {
                            text: model.icon
                            font.pixelSize: 20
                        }
                        Text {
                            text: model.name
                            font.family: Theme.font
                            font.pixelSize: Theme.fontSize
                            color: Theme.colText1
                            verticalAlignment: Text.AlignVCenter
                        }
                    }

                    background: Rectangle {
                        color: highlighted ? Qt.rgba(1, 1, 1, 0.1) : "transparent"
                    }

                    onClicked: {
                        console.log("Launching: " + model.name);
                    }
                }

                // Add a scrollbar if the list is long
                ScrollBar.vertical: ScrollBar {
                    policy: ScrollBar.AsNeeded
                }
            }
        }
    }
}
