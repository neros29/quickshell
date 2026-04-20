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
            console.log("📁 Theme file change detected on disk.");
            reload();
        }

        onTextChanged: {
            if (text()) {
                try {
                    let parsed = JSON.parse(text());
                    if (parsed && parsed.colors) {
                        root.jsonData = parsed;
                        console.log("✅ Theme data successfully parsed and updated.");
                    }
                } catch (e) {
                    // This often happens if the theme script is still writing the file
                    console.log("⏳ JSON parse failed (file may be busy). Waiting for next update...");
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
                console.log("Initial JSON parse failed.");
            }
        }
    }

    // --- Theme Mode Logic ---
    property bool useDarkMode: jsonData ? (jsonData.is_dark_mode || false) : false
    readonly property string themeMode: useDarkMode ? "dark" : "light"

    function toggleDarkMode() {
        useDarkMode = !useDarkMode;
        console.log("🌗 Theme mode switched to:", themeMode);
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
            console.warn(`⚠️ Key missing in JSON: ${colorPath}`);
            return errorFallback;
        }

        var modeColor = colorObj[themeMode] || colorObj["default"];
        let newColor = (modeColor && modeColor.color) ? modeColor.color : errorFallback;

        // Debugging output for changes
        let oldColor = _colorCache[colorPath];
        if (oldColor !== undefined && oldColor !== newColor) {
            console.log(`✨ [${colorPath}] ${oldColor} -> ${newColor}`);
        }

        _colorCache[colorPath] = newColor;
        return newColor;
    }

    // --- Color Properties ---
    // Note: We include 'jsonData' in the block to force QML to re-evaluate
    // the binding whenever the jsonData object is replaced.

    // Backgrounds
    readonly property color colBg: {
        jsonData;
        return getColor("background");
    }
    readonly property color colBgMuted: {
        jsonData;
        return getColor("surface_container");
    }
    readonly property color colSurface: {
        jsonData;
        return getColor("surface");
    }
    readonly property color colSurfaceDim: {
        jsonData;
        return getColor("surface_dim");
    }
    readonly property color colSurfaceBright: {
        jsonData;
        return getColor("surface_bright");
    }

    // Borders / Shadows
    readonly property color colBorder: {
        jsonData;
        return getColor("outline_variant");
    }
    readonly property color colShadow: {
        jsonData;
        return getColor("surface_container_lowest");
    }

    // Foreground / Text
    readonly property color colFg: {
        jsonData;
        return getColor("on_background");
    }
    readonly property color colText1: {
        jsonData;
        return getColor("primary");
    }
    readonly property color colText1Muted: {
        jsonData;
        return getColor("primary_container");
    }
    readonly property color colText2: {
        jsonData;
        return getColor("secondary");
    }
    readonly property color colText2Muted: {
        jsonData;
        return getColor("secondary_container");
    }

    // Primary
    readonly property color colPrimary: {
        jsonData;
        return getColor("primary");
    }
    readonly property color colPrimaryContainer: {
        jsonData;
        return getColor("primary_container");
    }
    readonly property color colOnPrimary: {
        jsonData;
        return getColor("on_primary");
    }
    readonly property color colOnPrimaryContainer: {
        jsonData;
        return getColor("on_primary_container");
    }

    // Secondary
    readonly property color colSecondary: {
        jsonData;
        return getColor("secondary");
    }
    readonly property color colSecondaryContainer: {
        jsonData;
        return getColor("secondary_container");
    }
    readonly property color colOnSecondary: {
        jsonData;
        return getColor("on_secondary");
    }
    readonly property color colOnSecondaryContainer: {
        jsonData;
        return getColor("on_secondary_container");
    }

    // Tertiary
    readonly property color colTertiary: {
        jsonData;
        return getColor("tertiary");
    }
    readonly property color colTertiaryContainer: {
        jsonData;
        return getColor("tertiary_container");
    }
    readonly property color colOnTertiary: {
        jsonData;
        return getColor("on_tertiary");
    }
    readonly property color colOnTertiaryContainer: {
        jsonData;
        return getColor("on_tertiary_container");
    }

    // Error
    readonly property color colError: {
        jsonData;
        return getColor("error");
    }
    readonly property color colErrorContainer: {
        jsonData;
        return getColor("error_container");
    }
    readonly property color colOnError: {
        jsonData;
        return getColor("on_error");
    }
    readonly property color colOnErrorContainer: {
        jsonData;
        return getColor("on_error_container");
    }

    // Outlines
    readonly property color colOutline: {
        jsonData;
        return getColor("outline");
    }
    readonly property color colOutlineVariant: {
        jsonData;
        return getColor("outline_variant");
    }

    // Surface Variants
    readonly property color colSurfaceVariant: {
        jsonData;
        return getColor("surface_variant");
    }
    readonly property color colOnSurface: {
        jsonData;
        return getColor("on_surface");
    }
    readonly property color colOnSurfaceVariant: {
        jsonData;
        return getColor("on_surface_variant");
    }

    // Containers
    readonly property color colSurfaceContainerLowest: {
        jsonData;
        return getColor("surface_container_lowest");
    }
    readonly property color colSurfaceContainerLow: {
        jsonData;
        return getColor("surface_container_low");
    }
    readonly property color colSurfaceContainer: {
        jsonData;
        return getColor("surface_container");
    }
    readonly property color colSurfaceContainerHigh: {
        jsonData;
        return getColor("surface_container_high");
    }
    readonly property color colSurfaceContainerHighest: {
        jsonData;
        return getColor("surface_container_highest");
    }

    // Legacy / UI Helpers
    readonly property color colPillBorder: colBorder
    property int pillRadius: 12
    property string font: "monospace"
    property int fontSize: 13
}
