import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../Components/"
import "../Theme/"

Item {
    id: root
    implicitHeight: statusWidget.implicitHeight
    implicitWidth: statusWidget.implicitWidth

    StatusWidget {
        id: statusWidget
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
        color: Theme.colText1
        icons: wifiProc.parsed[0]
        label: "emtpy"
        percentage: wifiProc.parsed.length > 1 ? wifiProc.parsed[1] : -1
        layout: percentage != -1 ? ["icon", "percentage"] : ["icon"]
    }
    Process {
        id: wifiProc
        function parseStream(lines) {
            let stateLine = lines.find(l => l.includes("State"));
            let stationLine = lines.find(l => l.includes("Station"));
            let rssiLine = lines.find(l => l.includes(" RSSI"));
            let rssi = undefined;
            if (stateLine && stateLine.includes("disconnected")) {
                return [["󰤮 "]];
            } else if (stationLine && !stationLine.includes("wlan0")) {
                return [["󰀂"]];
            } else if (rssiLine) {
                // splits "  AverageRSSI   -60 dBm" -> ["AverageRSSI", "-60", "dBm"]
                let rssiParts = rssiLine.trim().split(/\s+/);
                rssi = parseInt(rssiParts[1]);
            }

            let percent = 2 * (rssi + 100);
            if (precent === NaN) {
                return [["󰤯", "󰤟", "󰤢", "󰤥", "󰤨"], percent];
            }
            percent = Math.min(percent, 100);
            percent = Math.max(percent, 0);
            return [["󰤯", "󰤟", "󰤢", "󰤥", "󰤨"], percent];
        }
        command: ["iwctl", "station", "wlan0", "show"]
        running: true
        property var parsed: [["󰤯", "󰤟", "󰤢", "󰤥", "󰤨"], 0]
        stdout: StdioCollector {
            onStreamFinished: {
                let lines = this.text.split("\n");
                wifiProc.parsed = wifiProc.parseStream(lines);
            }
        }
    }
    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: {
            wifiProc.running = true;
        }
    }
    MouseArea {
        anchors.fill: parent
        onClicked: Quickshell.execDetached(["omarchy-launch-wifi"])
    }
}
