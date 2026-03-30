import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Text {
    id: root

    // --- Configuration / Data ---
    readonly property var icons: ["", "", ""]

    // --- Logic ---
    function getBatteryIcon() {

        const percentText = (percentage * 100) + "%";
        // Pick the right list based on state
        let list = state ? " ": icons;
        // Clamp index between 0 and length-1
        let index = Math.floor(percentage * (list.length));
        return list[Math.max(0, Math.min(index, list.length - 1))] + " " + percentText;
    }

    // --- UI Properties ---
    // This binding updates automatically whenever percentage or state changes!
    text: {
        return getBatteryIcon();
    }
    // --- Interactions ---
    MouseArea {
        anchors.fill: parent
        onClicked: Quickshell.execDetached(["omarchy-menu", "power"])
    }
}
