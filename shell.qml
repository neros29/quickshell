import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.UPower
import "Bar"

Scope {

    Bar {
        property color colBg: "#1a1a26"
        property color colShadow: "#131326"
        property color colFg: "#dfdfe9"
        property color colMuted: "#725280"
        property color colAccent: "#89b4fa"
        property color colPurple: "#f4a4fb"
        property color colGreen: "#a6e3a1"
        property string fontFam: "mono"
        property int fontSize: 13

        // Submodel pill colours — slightly lighter than the bar background
        property color colRightPillBg: "#24243a"         // a touch brighter than colBg
        property color colCenterPillBg: "#24243a"         // a touch brighter than colBg
        property color colLeftPillBg: "#24243a"         // a touch brighter than colBg
        property color colPillBorder: "#2e2e4a"     // subtle border, same hue family
        property int pillRadius: 12
        property int pillBorder: 1

        // -------------------------------------------------------------------------
        // AUTO-HIDE CONFIG — tweak these to your preference
        // -------------------------------------------------------------------------
        property int barHeight: 38  // visible height of the bar
        property int barRadius: 8
        property int hideDelay: 0   // ms to wait before hiding after mouse leaves
        property int showDuration: 126   // ms for the reveal animation
        property int hideDuration: 126   // ms for the hide animation
    } 
}
