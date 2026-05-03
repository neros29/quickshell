# Bugs

### 1. AppLauncher search bar only gets focus at startup, not on open
- **File:** `AppLauncher/AppLauncher.qml:80`
- `Component.onCompleted: forceActiveFocus()` fires once when the component is instantiated at shell startup. When the launcher is toggled open later, the search bar does NOT get focus. The user must click the search bar before typing.

### 2. AppLauncher focus targets the wrong item
- **File:** `AppLauncher/AppLauncher.qml:36`
- `focus: parent.active` is on the container `Rectangle`, not on the search `TextField`. Keyboard input goes to the container, not the search bar.

### 3. WallpaperPicker PathView may never receive keyboard focus
- **File:** `WallpaperPicker/WallpaperPicker.qml:56`
- `PathView { focus: parent.active }` — the `FocusScope` is never pushed `focus: true` from outside, and there's no `forceActiveFocus()` call when the picker opens. Combined with bug #2, Escape is broken in both overlays.

### 4. Data.removeWithCaller silently fails when type not found
- **File:** `Data/Data.qml:45-59`
- If `removeWithCaller` is called with a type that doesn't exist (e.g. `"WndowTint"` from bugs #1/#2), it does nothing with no warning. Adding a `console.warn` would help debugging.

### 5. Tray icons show missing icon, icon.
- **File:** `Bar/Tray.qml:80-96`
- The try icon shows the missing icon, icon for most system tray icons.

