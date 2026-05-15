import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Io
import "../Data/"
import "../Theme/"

Item {
    id: root
    anchors.centerIn: parent
    required property string screen
    property bool active: Data.get(screen, "WallpaperPicker")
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
        property var script_path: "$HOME/.alice/bin/get-wallpaper"
        command: ["sh", "-s", "-c", script_path]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                for (let i = imageModel.count - 1; i >= 0; i--) {
                    imageModel.remove(i);
                }
                let lines = text.trim().split("\n");
                lines = lines.sort();
                for (let i = 0; i < lines.length; i++) {
                    if (lines[i].trim() !== "") {
                        imageModel.append({
                            "path": lines[i].trim().replace("/thumb/", "/"),
                            "thumb": lines[i].trim()
                        });
                    }
                }
            }
        }
    }

    PathView {
        id: view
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

            ClippingRectangle {
                id: clipedrect
                anchors.fill: parent
                color: Theme.colBg
                border.width: 2
                border.color: Theme.colText1
                radius: 15
                clip: true

                Image {
                    antialiasing: true
                    anchors.centerIn: parent
                    height: parent.height
                    width: parent.width
                    source: {
                        model.thumb;
                    }
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            console.log(model.thumb, model.path);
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
