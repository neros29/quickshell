import QtQuick
import Quickshell
Text {
    id: root

    // These are the properties you pass in
    required property var icons        // e.g., ["󰤏", "󰤟", "󰤢"]
    required property int percentage   // e.g., 50
    required property string label     // Renamed 'text' to 'label' to avoid confusion with the 'text' property

    // This defines the order: e.g., ["icon", "label", "percentage"]
    property var layout: ["icon", "label", "percentage"]

    // We use a function to build the string so it's easy to debug
    function buildText() {
        let result = "";

        for (let i = 0; i < root.layout.length; i++) {
            let part = root.layout[i];
            switch(part) {
                case "icon":
                // Logic: Use the percentage to pick an icon from the array
                let index = Math.floor((root.percentage / 100) * (root.icons.length - 1));
                result += root.icons[index];
                break;

                case "label":
                result += root.label;
                break;

                case "percentage":
                result += root.percentage + "%";
                break;

                default:
                console.log("Unknown layout part: " + part);
                break;
            }
            if (i + 1 < root.layout.length){
                result += " "
            }
        }
        return result;
    }
    // The actual text displayed
    text: buildText()
}
