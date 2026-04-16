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
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.layer: WlrLayer.Top
                id: main
                color: Data.windowTint ? "#81000000" :  "transparent"
                screen: screenScope.modelData
                anchors {
                    top: true
                    left: true
                    right: true
                    bottom: true
                }
                mask: Region {
                    Region {item: bar}
                    Region {item: wallpaperPicker}
                    Region {item: mouseArea}
                    Region {item: notificaatoin}

                }
                MouseArea {
                    id: mouseArea
                    height: parent.height
                    width: parent.width
                    y: Data.windowTint ? 0 : -height
                    onClicked:{
                        Data.wallShown = Data.wallShown ? false : true
                    }
                }
                Bar{
                    z: 1
                    id: bar
                }
                WallpaperPicker{
                    z: 1
                    active: Data.wallShown
                    id: wallpaperPicker
                }
                Notifications{
                    z: 1
                    id: notificaatoin
                }
            }
        }
    }
}
