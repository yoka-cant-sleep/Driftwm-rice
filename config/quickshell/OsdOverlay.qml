import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: osd

    property bool active: false

    property real animProgress: active ? 1.0 : 0.0
    Behavior on animProgress {
        NumberAnimation {
            duration: osd.active ? 200 : 220
            easing.type: osd.active ? Easing.OutQuint : Easing.InCubic
        }
    }

    visible: active || animProgress > 0.01
    color: "transparent"

    anchors {
        bottom: true
    }

    margins {
        bottom: 42
    }

    exclusiveZone: -1
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-osd"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    implicitWidth: 268
    implicitHeight: 54

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real vol: (sink && sink.audio) ? sink.audio.volume : 0
    readonly property bool muted: (sink && sink.audio) ? sink.audio.muted : false

    function trigger() {
        active = true;
        hideTimer.restart();
    }

    Timer {
        id: hideTimer
        interval: 1800
        onTriggered: osd.active = false
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusPill
        color: Theme.alpha(Theme.surfaceContainerLow, 0.94)
        border.color: Theme.alpha(Theme.primary, 0.6)
        border.width: 1

        opacity: osd.animProgress
        scale: 0.94 + 0.06 * osd.animProgress
        transform: Translate { y: (1.0 - osd.animProgress) * 16 }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            spacing: 12

            Text {
                text: osd.muted ? "󰝟" : (osd.vol > 0.65 ? "󰕾" : (osd.vol > 0.25 ? "󰖀" : "󰕿"))
                color: osd.muted ? Theme.error : Theme.primary
                font.family: Theme.fontMono
                font.pixelSize: 18
            }

            Rectangle {
                Layout.fillWidth: true
                height: 8
                radius: 4
                color: Theme.surfaceContainerHighest

                Rectangle {
                    width: Math.max(8, Math.min(parent.width, parent.width * (osd.vol / 1.5)))
                    height: parent.height
                    radius: 4
                    color: osd.muted ? Theme.outline : Theme.primary
                    Behavior on width { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }
                }
            }

            Text {
                text: osd.muted ? "Mute" : (Math.round(osd.vol * 100) + "%")
                color: Theme.primary
                font.family: Theme.fontMono
                font.pixelSize: 12
                font.weight: Font.Bold
                Layout.minimumWidth: 38
                horizontalAlignment: Text.AlignRight
            }
        }
    }
}
