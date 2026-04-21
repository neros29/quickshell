import QtQuick
import QtQuick.Shapes
import QtQuick.Layouts
import Quickshell.Wayland
import Quickshell
import Quickshell.Io
import "../Bar/"
import "../Data/"
import "../WallpaperPicker/"
import "../Notifications/"

Scope {
    id: root
    property int border_size: 5
    Variants {
        model: Quickshell.screens
        Scope {
            id: screenScope
            required property ShellScreen modelData
            PanelWindow {
                id: main
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.layer: WlrLayer.Top
                color: Data.windowTint != "False" & screenScope.modelData.name == Data.windowTint ? "#81000000" : "transparent"
                screen: screenScope.modelData
                anchors {
                    top: true
                    left: true
                    right: true
                    bottom: true
                }
                mask: Region {
                    Region {
                        item: bar
                    }
                    Region {
                        item: wallpaperPicker
                    }
                    Region {
                        item: mouseArea
                    }
                    Region {
                        item: notification
                    }
                }
                MouseArea {
                    id: mouseArea
                    height: parent.height
                    width: parent.width
                    y: Data.windowTint != "False" & screenScope.modelData.name == Data.windowTint ? 0 : -height
                    onClicked: {
                        Data.wallShown = Data.wallShown != "False" ? "False" : screen.modelData.name;
                        console.log(Data.wallShown);
                    }
                }
                Bar {
                    id: bar
                    z: 1
                    screen: screenScope.modelData.name
                }
                WallpaperPicker {
                    id: wallpaperPicker
                    z: 1
                    active: Data.wallShown
                    screen: screenScope.modelData.name
                }
                Notifications {
                    id: notification
                    screen: screenScope.modelData.name
                    z: 1
                }
            }
        }
    }
}
