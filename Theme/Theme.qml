pragma Singleton
import QtQuick
import Quickshell.Io

QtObject {
    id: root

    // --- Internal State ---
    property var _colorCache: ({})
    property var jsonData: null

    // --- File Handling ---
    property FileView jsonFile: FileView {
        path: Qt.resolvedUrl("/home/neros/.alice/theme/current/theme.json")
        blockLoading: true
        watchChanges: true

        onFileChanged: {
            console.log("[Theme] Theme file change detected on disk.");
            reload();
        }

        onTextChanged: {
            if (text()) {
                try {
                    let parsed = JSON.parse(text());
                    if (parsed && parsed.colors) {
                        root.jsonData = parsed;
                        console.log("[Theme] Theme has been updated.");
                    }
                } catch (e) {
                    // This often happens if the theme script is still writing the file
                    console.error("[Theme] JSON parse failed (file may be busy). Waiting for next update...");
                }
            }
        }
    }

    // --- Initialization ---
    Component.onCompleted: {
        if (jsonFile.text()) {
            try {
                jsonData = JSON.parse(jsonFile.text());
            } catch (e) {
                console.error("[Theme] Initial JSON parse failed.");
            }
        }
    }

    // --- Theme Mode Logic ---
    property bool useDarkMode: jsonData ? (jsonData.is_dark_mode || false) : false
    readonly property string themeMode: useDarkMode ? "dark" : "light"

    function toggleDarkMode() {
        useDarkMode = !useDarkMode;
        console.log("[Theme] Mode switched to:", themeMode);
    }

    // --- Core Color Picker Logic ---
    function getColor(colorPath) {
        // Fallback to Magenta so you know instantly if a key is missing
        let errorFallback = "#ff00ff";
        let emptyFallback = "#000000";

        if (!jsonData || !jsonData.colors)
            return emptyFallback;

        var colorObj = jsonData.colors[colorPath];
        if (!colorObj) {
            console.warn(`[Theme] Key missing in JSON: ${colorPath}`);
            return errorFallback;
        }

        var modeColor = colorObj[themeMode] || colorObj["default"];
        let newColor = (modeColor && modeColor.color) ? modeColor.color : errorFallback;

        // Debugging output for changes
        let oldColor = _colorCache[colorPath];
        // if (oldColor !== undefined && oldColor !== newColor) {
        //     console.log(`✨ [${colorPath}] ${oldColor} -> ${newColor}`);
        // }

        _colorCache[colorPath] = newColor;
        return newColor;
    }

    // --- Color Properties ---

    // Backgrounds
    readonly property color colBg: getColor("background")
    readonly property color colSurface: getColor("surface_container")

    // Foreground / Text
    readonly property color colFg: getColor("on_background")
    readonly property color colText1: getColor("primary")
    readonly property color colText1Muted: Qt.rgba(colText1.r, colText1.g, colText1.b, 0.5)
    readonly property color colText2: getColor("secondary")
    readonly property color colText2Muted: Qt.rgba(colText2.r, colText2.g, colText2.b, 0.5)

    // Error
    readonly property color colError: getColor("error")
    readonly property color colErrorContainer: getColor("error_container")
    readonly property color colOnError: getColor("on_error")
    readonly property color colOnErrorContainer: getColor("on_error_container")

    // Outlines
    readonly property color colOutline: getColor("outline")
    readonly property color colOutlineVariant: getColor("outline_variant")

    // Surface Variants
    readonly property color colSurfaceVariant: getColor("surface_variant")
    readonly property color colOnSurface: getColor("on_surface")
    readonly property color colOnSurfaceVariant: getColor("on_surface_variant")

    // Containers
    readonly property color colSurfaceContainerLowest: getColor("surface_container_lowest")
    readonly property color colSurfaceContainerLow: getColor("surface_container_low")
    readonly property color colSurfaceContainer: getColor("surface_container")
    readonly property color colSurfaceContainerHigh: getColor("surface_container_high")
    readonly property color colSurfaceContainerHighest: getColor("surface_container_highest")

    // fonts
    property string font: "monospace"
    property int fontSize: 13

    property string mediumFont: "monospace"
    property int mediumFontSize: 17

    property string bigFont: "monospace"
    property int bigFontSize: 24

    // Legacy / UI Helpers
    property int pillRadius: 12
}
