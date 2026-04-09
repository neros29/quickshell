import QtQuick
import Quickshell
import Quickshell.Services.UPower

Text {
    id: root

    // --- Configuration / Data ---
    readonly property var chargingIcons: ["󰢜", "󰂆", "󰂇", "󰂈", "󰢝", "󰂉", "󰢞", "󰂊", "󰂋", "󰂅"]
    readonly property var normalIcons:   ["󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"]

    // --- Logic ---
    function sigmoidBatteryPerc(real, steepness = 5) {
        const x = (real / 100) * steepness - (steepness / 2);
        const sig = 1 / (1 + Math.exp(-x));

        // Normalize so output exactly hits 0 at input=0 and 100 at input=100
        const min = 1 / (1 + Math.exp(steepness / 2));
        const max = 1 / (1 + Math.exp(-steepness / 2));
        const normalized = (sig - min) / (max - min);

        return Math.round(normalized * 100); // 1 decimal place
    }
    function getBatteryIcon(percentage, state) {
        const transformed_percentage = sigmoidBatteryPerc((percentage * 100)) 
        const percentText = transformed_percentage + "%";
        if (state === UPowerDeviceState.FullyCharged){
            return ""
        }
        // Pick the right list based on state
        let list = (state === UPowerDeviceState.Charging) ? chargingIcons : normalIcons;
        // Clamp index between 0 and length-1
        let index = Math.floor((transformed_percentage / 100) * (list.length));
        return list[Math.max(0, Math.min(index, list.length - 1))] + " " + percentText;
    }

    // --- UI Properties ---
    // This binding updates automatically whenever percentage or state changes!
    text: {
        const device = UPower.displayDevice;
        return getBatteryIcon(device.percentage, device.state);
    }
    // --- Interactions ---
    MouseArea {
        anchors.fill: parent
        onClicked: Quickshell.execDetached(["omarchy-menu", "power"])
    }
}
