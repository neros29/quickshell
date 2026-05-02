import Quickshell.Hyprland
import QtQuick
import "Data/"

Item {
    GlobalShortcut {
        name: "applauncher"
        appid: "quickshell"
        onPressed: {
            let index = Data.toggle(Hyprland.focusedMonitor.name, "AppLauncher");
            Data.toggle(Hyprland.focusedMonitor.name, "WindowTint", index);
        }
    }
    GlobalShortcut {
        name: "wallpaperpicker"
        appid: "quickshell"
        onPressed: {
            let index = Data.toggle(Hyprland.focusedMonitor.name, "WallpaperPicker");
            Data.toggle(Hyprland.focusedMonitor.name, "WindowTint", index);
        }
    }
}
