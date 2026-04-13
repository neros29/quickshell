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
            // PanelWindow {
            //     id: exclutions
            //     property var modelData
            //     exclusionMode: ExclusionMode.Normal
            //     // color: "transparent"
            //     screen: screenScope.modelData
            //     implicitWidth: 50
            //     anchors {
            //         top:true
            //         right: true
            //         bottom: true
            //     }
            //
            // }
            PanelWindow {
                property var modelData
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
                    // anchors.centerIn: parent
                    height: parent.height
                    width: parent.width
                    y: Data.windowTint ? 0 : -height
                    onClicked:{
                        Data.wallShown = Data.wallShown ? false : true
                        console.log(Data.wallShown)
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
                //             id: myPath
                //             property int size: root.border_size
                //             property int radius: 20 // Controls the "curviness" of the inner corners
                //
                //             strokeWidth: 0
                //             strokeColor: "transparent"
                //             fillColor: Data.colBg
                //             fillRule: ShapePath.OddEvenFill
                //
                //             // --- OUTER BOUNDARY ---
                //             // Remains sharp to hug the screen edges
                //             startX: 0; startY: 0
                //             PathLine { x: main.width; y: 0 }
                //             PathLine { x: main.width; y: main.height }
                //             PathLine { x: 0; y: main.height }
                //             PathLine { x: 0; y: 0 }
                //
                //             // --- INNER BOUNDARY (The Rounded Hole) ---
                //             // We start at the end of the top-left arc to begin the top straight line
                //             PathMove { 
                //                 x: myPath.size + myPath.radius
                //                 y: myPath.size 
                //             }
                //
                //             // Top edge -> Top-right corner
                //             PathLine { x: main.width - myPath.size - myPath.radius; y: myPath.size }
                //             PathArc { 
                //                 x: main.width - myPath.size; y: myPath.size + myPath.radius
                //                 radiusX: myPath.radius; radiusY: myPath.radius 
                //             }
                //
                //             // Right edge -> Bottom-right corner
                //             PathLine { x: main.width - myPath.size; y: main.height - myPath.size - myPath.radius }
                //             PathArc { 
                //                 x: main.width - myPath.size - myPath.radius; y: main.height - myPath.size
                //                 radiusX: myPath.radius; radiusY: myPath.radius 
                //             }
                //
                //             // Bottom edge -> Bottom-left corner
                //             PathLine { x: myPath.size + myPath.radius; y: main.height - myPath.size }
                //             PathArc { 
                //                 x: myPath.size; y: main.height - myPath.size - myPath.radius
                //                 radiusX: myPath.radius; radiusY: myPath.radius 
                //             }
                //
                //             // Left edge -> Top-left corner (Closing the loop)
                //             PathLine { x: myPath.size; y: myPath.size + myPath.radius }
                //             PathArc { 
                //                 x: myPath.size + myPath.radius; y: myPath.size
                //                 radiusX: myPath.radius; radiusY: myPath.radius 
                //             }
                //         }
                //     }
                // }
            }
        }
    }
}
