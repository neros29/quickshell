import QtQuick
import QtQuick.Shapes
import QtQuick.Layouts
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell
import Quickshell.Io
import "../Bar/"
import "../Data/"
import "../WallpaperPicker/"
import "../Notifications/"
import "../AppLauncher/"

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
                property string screen_name: screenScope.modelData.name
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.layer: WlrLayer.Top

                property bool windowTintActive: Data.get(screen_name, "WindowTint")
                color: windowTintActive ? "#81000000" : "transparent"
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
                    Region {
                        item: appLauncher
                    }
                }
                HyprlandFocusGrab {
                    id: grab
                    active: main.windowTintActive
                    windows: [main]
                }
                MouseArea {
                    id: mouseArea
                    height: parent.height
                    width: parent.width
                    y: main.windowTintActive ? 0 : -height
                    onClicked: {
                        Data.removeWithCaller(main.screen_name, "WindowTint");
                    }
                }
                Bar {
                    id: bar
                    z: 1000
                    screen: screenScope.modelData.name
                }
                WallpaperPicker {
                    id: wallpaperPicker
                    z: 1
                    screen: screenScope.modelData.name
                }
                Notifications {
                    id: notification
                    screen: screenScope.modelData.name
                    top_cords: bar.y + bar.height
                    z: 1
                }
                AppLauncher {
                    id: appLauncher
                    screen: screenScope.modelData.name
                    z: 1
                }
            }
        }
    }
}
