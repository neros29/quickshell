import QtQuick
import QtQuick.Shapes
import QtQuick.Layouts
import Quickshell.Wayland
import Quickshell
import Quickshell.Io
import "../Bar/"
import "../Data/"

Scope {
    id: root
    Variants {
        model: Quickshell.screens
        PanelWindow {
            property var modelData
            id: main
            screen: modelData
            anchors {
                top: true
                left: true
                right: true
                bottom: true
            }
            mask: Region {
                Region {item: bar}
                Region {item: peekStrip}
            }
            color: "transparent"
            Bar{
                id: bar

            }
            Rectangle {
                id: peekStrip
                x: 0
                y: 0
                anchors.left: parent.left
                anchors.right: parent.right
                implicitHeight: Data.barHidden ? 2 : 0  // just 2 pixels ta
                color: Qt.rgba(0, 0, 0, 0)

                // Hover detection: when mouse enters the top edge, reveal the bar
                HoverHandler {
                    id: peekHover
                    onHoveredChanged: {
                        if (peekHover.hovered) {
                            hideTimer.stop();
                            Data.barHidden = false;
                            console.log("barHidden = " + Data.barHidden)
                        }
                    }
                }
            }
        }
    }
}
