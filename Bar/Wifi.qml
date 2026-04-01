import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

Text {
    id: wifi
    text: "missing"
    font.pixelSize: 14
    
    property string ssid: ""
    property int rssi: -100

    // Improved icon mapping
    function get_icon(percent) {
        let icons = ["󰤯", "󰤟", "󰤢", "󰤥", "󰤨"]
        // Divide by 25 to get an index between 0 and 4
        let index = Math.floor(percent / 25)
        // Clamp the index to prevent array out-of-bounds errors
        if (index < 0) index = 0
        if (index > 4) index = 4
        return icons[index]
    }

    Timer {
        interval: 2000 // 2 seconds is usually better for iwctl to save CPU
        running: true
        repeat: true
        onTriggered: {
            wifiProc.running = true 
        }
    }

    Process {
        id: wifiProc
        // Calling iwctl directly is slightly faster than wrapping it in bash
        command: ["iwctl", "station", "wlan0", "show"]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                let lines = this.text.split("\n")

                // Safely find lines (returns undefined if not found)
                let stateLine = lines.find(l => l.includes("State"))
                let stationLine = lines.find(l => l.includes("Station"))
                let rssiLine = lines.find(l => l.includes(" RSSI"))
                
                // 1. Check if we are disconnected first
                if (stateLine && stateLine.includes("disconnected")) {
                    wifi.text = "󰤮 "
                    wifi.ssid = ""
                    wifi.rssi = -100
                    return // Stop executing the rest of the function
                }
                else if (stationLine && !stationLine.includes("wlan0")){
                    wifi.text = "󰀂" 
                    return
                }
                
                // 2. Parse RSSI safely
                else if (rssiLine) {
                    // splits "  AverageRSSI   -60 dBm" -> ["AverageRSSI", "-60", "dBm"]
                    let rssiParts = rssiLine.trim().split(/\s+/)
                    wifi.rssi = parseInt(rssiParts[1]) 
                }

                // 4. Calculate Percentage and clamp it between 0 and 100
                let percent = 2 * (wifi.rssi + 100)
                if (percent > 100) percent = 100
                if (percent < 0) percent = 0
                // 5. Update the text
                //
                wifi.text = get_icon(percent) + " " + Math.round(percent) + "%"
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        // Use standard Quickshell detached execution for external scripts
        onClicked: Quickshell.execDetached(["omarchy-launch-wifi"]) 
    }
}
