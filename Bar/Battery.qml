import QtQuick
import Quickshell
import Quickshell.Services.UPower
import "../Components/"
import "../Theme/"

Item {
    id: root
    readonly property var device: UPower.displayDevice
    readonly property var state: device.state
    implicitHeight: battery.implicitHeight
    implicitWidth: battery.implicitWidth
    StatusWidget {
        id: battery

        icons: ["󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"]
        label: "Battery"
        percentage: device.percentage * 100
        layout: ["icon", "percentage"]

        color: Theme.colText1
        font.family: Theme.font
        font.pixelSize: Theme.fontSize

        states: [
            State {
                name: "charging"
                when: device.state === UPowerDeviceState.Charging
                PropertyChanges {
                    target: battery
                    icons: ["󰢜", "󰂆", "󰂇", "󰂈", "󰢝", "󰂉", "󰢞", "󰂊", "󰂋", "󰂅"]
                    layout: ["icon", "percentage"]
                }
            },
            State {
                name: "charged"
                when: device.state === UPowerDeviceState.FullyCharged
                PropertyChanges {
                    target: battery
                    icons: [""]
                    layout: ["icon"]
                }
            },
            State {
                name: "pendingcharge"
                when: device.state === UPowerDeviceState.PendingCharge
                PropertyChanges {
                    target: battery
                    icons: ["󰔟"]
                    layout: ["icon", "percentage"] // Kept percentage here so you can see your 9% while waiting!
                }
            },
            State {
                name: "discharging"
                // EXPLICITLY check that it is not charging, full, OR pending
                when: device.state !== UPowerDeviceState.Charging && device.state !== UPowerDeviceState.FullyCharged && device.state !== UPowerDeviceState.PendingCharge
                PropertyChanges {
                    target: battery
                    icons: ["󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"]
                    layout: ["icon", "percentage"]
                }
            }
        ]

        MouseArea {
            anchors.fill: parent
            onClicked: Quickshell.execDetached(["omarchy-menu", "power"])
        }
    }
}
