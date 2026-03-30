# Quickshell QML Learning Examples
## For Hyprland on Arch Linux

A progressive set of annotated `shell.qml` files teaching Quickshell from scratch.
Each file is heavily commented explaining the *why*, not just the *what*.

---

## Setup

### Install Quickshell (Arch)
```bash
# From AUR
paru -S quickshell-git
# or
yay -S quickshell-git
```

### Install optional dependencies
```bash
# For volume (examples 4–6)
paru -S pamixer

# For a Nerd Font (icons in example 4)
paru -S ttf-jetbrains-mono-nerd
```

### Run an example
```bash
# Copy to your quickshell config dir
mkdir -p ~/.config/quickshell/EXAMPLE_NAME
cp shell.qml ~/.config/quickshell/EXAMPLE_NAME/

# Run it
quickshell -c EXAMPLE_NAME

# Add to Hyprland autostart (in ~/.config/hypr/hyprland.conf)
exec-once = quickshell -c EXAMPLE_NAME
```

> **Hot-reload**: Quickshell watches your config files and reloads automatically on save.
> No need to restart — just save your `.qml` file and the bar updates instantly.

---

## Examples Index

| File | What you'll learn |
|------|-------------------|
| `01_hello_bar/` | PanelWindow, anchors, implicitHeight, color, Text |
| `02_clock_bar/` | Variants (multi-monitor), Process, StdioCollector, Timer, Row layout, theme properties |
| `03_workspaces_bar/` | Hyprland IPC, Repeater, TapHandler, HoverHandler, Hyprland.dispatch() |
| `04_system_stats_bar/` | Multiple Processes, progress bars, volume, CPU, RAM |
| `05_autohide_bar/` | **Auto-hide with animation**, margins, Behavior/NumberAnimation, peek strip, ExclusionMode |
| `06_full_bar/` | Singletons (QtObject), IpcHandler, FloatingWindow popups, States/Transitions, Hyprland.onEvent |

---

## Core Concepts Quick Reference

### PanelWindow
The foundation. Docks to screen edges, reserves space for the bar.
```qml
PanelWindow {
    anchors { top: true; left: true; right: true }
    implicitHeight: 36
    color: "#1e1e2e"
}
```

### Variants — multi-monitor support
Creates one instance per screen automatically.
```qml
Variants {
    model: Quickshell.screens
    PanelWindow {
        property var modelData
        screen: modelData
        // ...
    }
}
```

### Process + Timer — external commands
The idiomatic way to get system data (there's no built-in battery/CPU/network).
```qml
Process {
    id: myProc
    command: ["date", "+%H:%M"]
    stdout: StdioCollector {
        onStreamFinished: myText.text = this.text.trim()
    }
}
Timer {
    interval: 1000; running: true; repeat: true
    onTriggered: myProc.running = true
}
```

### Hyprland IPC — workspaces, window titles
No polling needed — these are reactive and update instantly.
```qml
import Quickshell.Hyprland

// All workspaces (sorted by ID)
Hyprland.workspaces

// Currently focused workspace
Hyprland.focusedWorkspace?.id

// Currently focused window
Hyprland.focusedClient?.title

// Send a dispatcher command
Hyprland.dispatch("workspace 3")
Hyprland.dispatch("movetoworkspace 2")
```

### Auto-hide with animation
The key pattern: set a negative margin to slide off-screen, animate with Behavior.
```qml
PanelWindow {
    id: bar
    property bool barHidden: false

    // Negative margin slides bar above the screen
    margins.top: barHidden ? -implicitHeight : 0

    // Behavior makes the margin change animated
    Behavior on margins.top {
        NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
    }

    // Don't reserve space when hidden
    exclusionMode: barHidden ? ExclusionMode.Ignore : ExclusionMode.Auto

    HoverHandler {
        onHoveredChanged: {
            if (hovered) { hideTimer.stop(); bar.barHidden = false }
            else         { hideTimer.restart() }
        }
    }
    Timer { id: hideTimer; interval: 800; onTriggered: bar.barHidden = true }
}

// Invisible 2px peek strip always at y=0 to re-trigger reveal
PanelWindow {
    anchors { top: true; left: true; right: true }
    implicitHeight: 2
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    HoverHandler {
        onHoveredChanged: if (hovered) bar.barHidden = false
    }
}
```

### Easing curves cheatsheet
| Curve | Feel | Good for |
|-------|------|----------|
| `Easing.OutCubic` | Smooth deceleration | General hide/show |
| `Easing.InCubic` | Smooth acceleration | Hiding |
| `Easing.OutBack` | Springy overshoot | Reveal (satisfying!) |
| `Easing.OutElastic` | Bouncy | Decorative effects |
| `Easing.Linear` | Constant speed | Progress bars |

### IPC — call shell functions from terminal
```qml
IpcHandler {
    target: "mybar"
    function toggle_menu(): void { /* ... */ }
}
```
```bash
# From terminal or Hyprland keybind
qs ipc call mybar toggle_menu
```

---

## Useful Hyprland Config Snippets
Add to `~/.config/hypr/hyprland.conf`:

```ini
# Start your bar on login
exec-once = quickshell -c 05_autohide_bar

# Keybind to toggle the quick menu (example 6)
bind = $mainMod, M, exec, qs ipc call mybar toggle_menu

# Keybind to reload the shell
bind = $mainMod SHIFT, R, exec, qs ipc call mybar reload

# Layer rules for blur effect on the bar
layerrule = blur, quickshell
layerrule = ignorealpha 0.5, quickshell
```

---

## Further Reading
- **Quickshell Docs**: https://quickshell.org/docs/guide/introduction/
- **Quickshell Type Reference**: https://quickshell.org/docs/
- **QML Language Reference**: https://doc.qt.io/qt-6/qmlreference.html
- **Hyprland Wiki**: https://wiki.hypr.land/
- **Real-world configs to study**:
  - https://github.com/tonybanters/quickshell-btw
  - https://github.com/doannc2212/quickshell-config
  - https://github.com/end-4/dots-hyprland
