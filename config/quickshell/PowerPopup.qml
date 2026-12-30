import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: popup

    property bool open: false
    signal requestClose()

    property real animProgress: open ? 1.0 : 0.0
    Behavior on animProgress {
        NumberAnimation {
            duration: popup.open ? 220 : 140
            easing.type: popup.open ? Easing.OutQuint : Easing.InCubic
        }
    }

    visible: open || animProgress > 0.01
    color: "transparent"

    anchors {
        top: true
        right: true
    }

    margins {
        top: 56
        right: 16
    }

    exclusiveZone: -1
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-power"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    implicitWidth: 224
    implicitHeight: col.implicitHeight + 28

    Shortcut {
        sequence: "Escape"
        enabled: popup.open
        onActivated: popup.requestClose()
    }

    readonly property var actions: [
        { label: "Lock Screen", icon: "󰌾", cmd: ["swaylock", "-f"], danger: false },
        { label: "Log Out", icon: "󰍃", cmd: ["driftwm", "msg", "action", "quit"], danger: false },
        { label: "Suspend", icon: "󰤄", cmd: ["sh", "-c", "command -v systemctl >/dev/null 2>&1 && systemctl suspend || (command -v loginctl >/dev/null 2>&1 && loginctl suspend || zzz)"], danger: false },
        { label: "Reboot", icon: "󰜉", cmd: ["sh", "-c", "command -v systemctl >/dev/null 2>&1 && systemctl reboot || loginctl reboot"], danger: false },
        { label: "Power Off", icon: "⏻", cmd: ["sh", "-c", "command -v systemctl >/dev/null 2>&1 && systemctl poweroff || loginctl poweroff"], danger: true }
    ]

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusLg
        color: Theme.alpha(Theme.surfaceContainerLow, 0.94)
        border.color: Theme.alpha(Theme.primary, 0.35)
        border.width: 1

        opacity: popup.animProgress
        scale: 0.94 + 0.06 * popup.animProgress
        transformOrigin: Item.TopRight
        transform: Translate { y: (1.0 - popup.animProgress) * -12 }

        ColumnLayout {
            id: col
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 14
            spacing: 6

            Repeater {
                model: popup.actions

                delegate: Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    implicitHeight: 38
                    radius: Theme.radiusSm
                    color: actMouse.containsMouse
                        ? (modelData.danger ? Theme.errorContainer : Theme.primaryContainer)
                        : Theme.surfaceContainer
                    scale: actMouse.pressed ? 0.96 : 1.0
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on scale { NumberAnimation { duration: 90 } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 10

                        Text {
                            text: modelData.icon
                            color: modelData.danger ? Theme.error : Theme.primary
                            font.family: Theme.fontMono
                            font.pixelSize: 16
                        }

                        Text {
                            text: modelData.label
                            color: actMouse.containsMouse
                                ? (modelData.danger ? Theme.error : Theme.fgPrimaryContainer)
                                : Theme.fgSurface
                            font.family: Theme.fontSans
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            Layout.fillWidth: true
                        }
                    }

                    MouseArea {
                        id: actMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            popup.requestClose();
                            Quickshell.execDetached(modelData.cmd);
                        }
                    }
                }
            }
        }
    }
}
