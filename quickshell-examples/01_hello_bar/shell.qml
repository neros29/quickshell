// =============================================================================
// EXAMPLE 1: Hello World Bar — The Most Basic Starting Point
// =============================================================================
//
// WHAT YOU'LL LEARN:
//   - The required imports for any Quickshell bar
//   - PanelWindow: the core type that docks to screen edges
//   - anchors: how to pin a bar to top/bottom/left/right
//   - implicitHeight: how tall your bar is
//   - Basic text and color properties
//
// HOW TO RUN:
//   mkdir -p ~/.config/quickshell/01_hello_bar
//   cp shell.qml ~/.config/quickshell/01_hello_bar/
//   quickshell -c 01_hello_bar
//
// Then add to ~/.config/hypr/hyprland.conf:
//   exec-once = quickshell -c 01_hello_bar
// =============================================================================

import QtQuick           // Core QML types: Rectangle, Text, Row, Timer, etc.
import Quickshell        // PanelWindow, Scope, Variants, ShellRoot, etc.
import Quickshell.Wayland // Required for PanelWindow on Wayland/Hyprland

// PanelWindow is the foundation of every bar in Quickshell.
// Unlike a normal window, it "docks" to screen edges and reserves space —
// other windows will not overlap it.
PanelWindow {
    // --- ANCHORS ---
    // Anchors pin the bar to screen edges.
    // Setting top + left + right makes it span the full width at the top.
    // Try: anchors.bottom: true  (for a bottom bar like a taskbar)
    anchors {
        top:   true
        left:  true
        right: true
    }

    // --- SIZE ---
    // implicitHeight sets how tall the bar is in pixels.
    // Width is determined by the left+right anchors (full screen width).
    implicitHeight: 36

    // --- BACKGROUND COLOR ---
    // Standard CSS hex colors work here.
    // Try: "transparent" and put color on a Rectangle child instead (see FAQ).
    color: "#1e1e2e"  // Catppuccin Mocha base

    // --- CONTENT ---
    // Everything inside PanelWindow is laid out like a normal QML Item.
    // anchors.centerIn: parent centers this Text in the whole bar.
    Text {
        anchors.centerIn: parent
        text:  "Hello, Quickshell! 🚀"
        color: "#cdd6f4"          // Catppuccin Mocha text
        font.pixelSize: 14
        font.family:    "monospace"
    }
}
