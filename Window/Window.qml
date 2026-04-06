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
            }
            color: "transparent"
            Bar{
                id: bar
            }

        // Rectangle {
        //     id: myTestShapeContainer
        //     anchors.fill: parent
        //     z: 0
        //     color: "transparent"
        //
        //     Shape {
        //         anchors.fill: parent
        //
        //         ShapePath {
        //             // 1. Remove the standard stroke to avoid "half-outside" lines
        //             strokeWidth: 0
        //             strokeColor: "transparent"
        //
        //             // 2. The fillColor now acts as the border color
        //             fillColor: root.colAccent 
        //             fillRule: ShapePath.OddEvenFill
        //
        //             // --- OUTER BOUNDARY ---
        //             // Hugs the absolute edge of the screen
        //             startX: 0; startY: 0
        //             PathLine { x: barWindow.width; y: 0 }
        //             PathLine { x: barWindow.width; y: barWindow.height }
        //             PathLine { x: 0; y: barWindow.height }
        //             PathLine { x: 0; y: 0 }
        //
        //             // --- INNER BOUNDARY (The Hole) ---
        //             // Offset by exactly your variable
        //             PathMove { x: root.screenBorderWidth; y: root.screenBorderWidth } 
        //             PathLine { x: barWindow.width - root.screenBorderWidth; y: root.screenBorderWidth }
        //             PathLine { x: barWindow.width - root.screenBorderWidth; y: barWindow.height - root.screenBorderWidth }
        //             PathLine { x: root.screenBorderWidth; y: barWindow.height - root.screenBorderWidth }
        //             PathLine { x: root.screenBorderWidth; y: root.screenBorderWidth }
        //         }
        //     }
        // }
        }
    }
}
