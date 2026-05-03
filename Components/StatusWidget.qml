import QtQuick

Text {
    id: root

    // These are the properties you pass in
    required property var icons
    required property int percentage
    required property string label

    property var layout: ["icon", "label", "percentage"]

    function buildText() {
        let result = "";

        for (let i = 0; i < root.layout.length; i++) {
            let part = root.layout[i];
            switch (part) {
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
                console.warn("[StatusWidget] Unknown layout part: " + part);
                break;
            }
            if (i + 1 < root.layout.length) {
                result += " ";
            }
        }
        return result;
    }
    text: buildText()
}
