import QtQuick
import Quickshell
import Quickshell.Io
import "../Data/"

FocusScope {
    id: root
    anchors.centerIn: parent
    required property string screen
    property bool active: Data.get(screen, "WallpaperPicker")
    property string wallPath: "$HOME/Wallpapers/"
    property int windowHeight: 450
    height: active ? windowHeight : 0
    width: Math.min(1000, height * 2)

    Behavior on height {
        NumberAnimation {
            duration: 300
            easing.type: Easing.OutBack
            easing.overshoot: 3.5
        }
    }

    ListModel {
        id: imageModel
    }
    // onActiveChanged: {
    //     folderProc.running = true
    // }
    Process {
        id: folderProc
        property var path: root.wallPath
        property var script_path: "$HOME/.alice/bin/sort_by_color"
        command: ["sh", "-s", "-c", script_path + " " + path]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                for (let i = imageModel.count - 1; i >= 0; i--) {
                    imageModel.remove(i);
                }
                let lines = text.trim().split("\n");
                for (let i = 0; i < lines.length; i++) {
                    if (lines[i].trim() !== "") {
                        imageModel.append({
                            "path": lines[i].trim()
                        });
                    }
                }
            }
        }
    }

    PathView {
        id: view
        focus: parent.active
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) {
                Data.removeWithCaller(screen, "WndowTint");
                event.accepted = true;
            }
        }
        // --- BIND VISIBILITY TO THE PROPERTY ---
        // visible: root.active
        // enabled: root.active
        anchors.fill: parent
        model: imageModel
        dragMargin: 10
        pathItemCount: Math.min(11, imageModel.count)

        path: Path {
            startX: 0
            startY: root.height / 2
            PathAttribute {
                name: "scale"
                value: 0.5
            }
            PathAttribute {
                name: "opacity"
                value: 255
            }
            PathAttribute {
                name: "z"
                value: 0
            }
            PathCurve {
                x: root.width / 2
                y: root.height / 2
            }
            PathAttribute {
                name: "scale"
                value: 1.2
            }
            PathAttribute {
                name: "opacity"
                value: 255
            }
            PathAttribute {
                name: "z"
                value: 10
            }
            PathCurve {
                x: root.width
                y: root.height / 2
            }
            PathAttribute {
                name: "scale"
                value: 0.5
            }
            PathAttribute {
                name: "opacity"
                value: 255
            }
            PathAttribute {
                name: "z"
                value: 0
            }
        }

        delegate: Item {
            height: root.height
            width: height * 1.778
            scale: PathView.scale
            opacity: PathView.opacity
            z: PathView.z

            Rectangle {
                anchors.fill: parent
                color: "#22ffffff"
                border.color: "white"
                border.width: 2
                radius: 15
                clip: true

                Image {
                    antialiasing: true
                    anchors.centerIn: parent
                    height: parent.height
                    width: parent.width
                    source: model.path
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            Quickshell.execDetached(["/home/neros/.alice/bin/bg-next", model.path]);
                            Data.removeWithCaller(screen, "WindowTint");
                        }
                    }
                }
            }
        }
        highlightRangeMode: PathView.Center
    }
    //
    // HoverHandler {
    //     id: walhover
    //     onHoveredChanged: {
    //         Data.walShown = hovered
    //     }
    // }
}
