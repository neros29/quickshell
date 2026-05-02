import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import "../Theme/"
import "../Data/"

Item {
    id: notificationArea

    required property var screen
    anchors.right: parent.right
    anchors.top: parent.top
    property bool active: Data.get(screen, "Notification")
    // Use implicit sizing - Item will be as small as its content
    implicitWidth: notifyColumn.implicitWidth
    implicitHeight: active ? notifyColumn.implicitHeight : 0
    property var focused: Data.notification == screen

    property int notificationWidth: 300
    property int notificationHeight: 70
    property int margin: 10
    property int spacing: 8
    NotificationServer {
        id: notificationServer
        onNotification: notification => {
            if (!notificationArea.active && notificationArea.screen === Hyprland.focusedMonitor.name) {
                console.log(active);
                Data.toggle(notificationArea.screen, "Notification");
                console.log(active);
            }
            notification.tracked = true;
        }
    }
    Column {
        id: notifyColumn
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: parent.margin
        spacing: notificationArea.spacing

        Repeater {
            model: notificationServer.trackedNotifications

            delegate: Item {
                id: notificationDelegate
                width: notificationWidth
                height: notificationHeight

                property bool isDismissed: false

                Rectangle {
                    id: notificationCard
                    visible: active
                    anchors.fill: parent
                    color: Theme.colBg
                    border.color: Theme.colShadow
                    border.width: 1
                    height: text.implicitHeight
                    radius: 8

                    // Track the drag offset separately
                    property real dragOffset: 0

                    transform: Translate {
                        x: notificationCard.dragOffset
                    }

                    RowLayout {
                        id: text
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 12

                        Rectangle {
                            width: 4
                            Layout.fillHeight: true
                            color: Theme.colText1
                            radius: 2
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 4

                            Text {
                                text: modelData.summary
                                color: Theme.colText2
                                font.family: Theme.font
                                font.pixelSize: Theme.fontSize
                                font.bold: true
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }

                            Text {
                                text: modelData.body
                                color: Theme.colText2Muted
                                font.family: Theme.font
                                font.pixelSize: 11
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                                maximumLineCount: 2
                                wrapMode: Text.Wrap
                            }
                        }
                    }

                    // Entry animation on creation
                    Component.onCompleted: {
                        entryAnimation.start();
                    }

                    SequentialAnimation {
                        id: entryAnimation

                        ParallelAnimation {
                            NumberAnimation {
                                target: notificationCard
                                property: "opacity"
                                from: 0
                                to: 1
                                duration: 250
                                easing.type: Easing.OutCubic
                            }

                            NumberAnimation {
                                target: notificationCard
                                property: "scale"
                                from: 0.85
                                to: 1
                                duration: 300
                                easing.type: Easing.OutBack
                                easing.overshoot: 1.2
                            }
                        }
                    }

                    // Slide back animation
                    NumberAnimation {
                        id: slideBackAnimation
                        target: notificationCard
                        property: "dragOffset"
                        to: 0
                        duration: 250
                        easing.type: Easing.OutCubic
                    }

                    // Dismiss animation
                    SequentialAnimation {
                        id: dismissAnimation

                        ParallelAnimation {
                            NumberAnimation {
                                id: dismissSlideAnimation
                                target: notificationCard
                                property: "dragOffset"
                                to: notificationWidth + 50
                                // Duration will be set dynamically based on remaining distance
                                easing.type: Easing.OutCubic
                            }

                            NumberAnimation {
                                target: notificationCard
                                property: "opacity"
                                to: 0
                                duration: 200
                            }
                        }

                        ScriptAction {
                            script: {
                                if (notificationServer.trackedNotifications.values.length <= 1) {
                                    Data.toggle(screen, "Notification");
                                }
                                modelData.dismiss();
                            }
                        }
                    }

                    MouseArea {
                        id: mouseArea
                        anchors.fill: parent

                        property real startX: 0
                        property real lastX: 0
                        property real lastTime: 0
                        property bool isDragging: false

                        onPressed: mouse => {
                            startX = mouse.x;
                            lastX = mouse.x;
                            lastTime = Date.now();
                            isDragging = true;
                        }

                        onReleased: {
                            isDragging = false;

                            // Calculate velocity (pixels per millisecond)
                            let currentTime = Date.now();
                            let deltaTime = currentTime - lastTime;
                            let deltaX = notificationCard.dragOffset - (lastX - startX);
                            let velocity = deltaTime > 0 ? Math.abs(deltaX / deltaTime) : 0;

                            if (notificationCard.dragOffset > 30 || velocity > 0.5) {
                                // Dismiss if dragged far enough OR fast enough
                                let remainingDistance = (notificationWidth + 50) - notificationCard.dragOffset;

                                // Calculate duration based on velocity
                                // Clamp between 150-400ms for reasonable animation
                                let calculatedDuration = velocity > 0.1 ? Math.min(400, Math.max(150, remainingDistance / velocity)) : 300;
                                dismissSlideAnimation.duration = calculatedDuration;

                                dismissAnimation.start();
                            } else {
                                // Snap back
                                slideBackAnimation.start();
                            }
                        }

                        onPositionChanged: mouse => {
                            if (isDragging) {
                                let offset = mouse.x - startX;
                                // Only allow dragging to the right
                                if (offset > 0) {
                                    notificationCard.dragOffset = offset;
                                    lastX = mouse.x;
                                    lastTime = Date.now();
                                }
                            }
                        }

                        onCanceled: {
                            isDragging = false;
                            slideBackAnimation.start();
                        }
                    }
                }
            }
        }
    }
}
