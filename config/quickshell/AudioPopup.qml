import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: popup

    property bool open: false
    signal requestClose()

    property real animProgress: open ? 1.0 : 0.0
    Behavior on animProgress {
        NumberAnimation {
            duration: popup.open ? 240 : 150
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
    WlrLayershell.namespace: "quickshell-audio"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    implicitWidth: 368
    implicitHeight: Math.min(contentCol.implicitHeight + 36, 560)

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource]
    }

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource

    readonly property real sinkVol: (sink && sink.audio) ? sink.audio.volume : 0
    readonly property bool sinkMuted: (sink && sink.audio) ? sink.audio.muted : false

    readonly property real sourceVol: (source && source.audio) ? source.audio.volume : 0
    readonly property bool sourceMuted: (source && source.audio) ? source.audio.muted : false

    readonly property var outputSinks: {
        const list = [];
        const nodes = Pipewire.nodes ? Pipewire.nodes.values : [];
        for (let i = 0; i < nodes.length; i++) {
            const n = nodes[i];
            if (n && n.isSink && !n.isStream && n.audio) {
                list.push(n);
            }
        }
        return list;
    }

    readonly property var appStreams: {
        const list = [];
        const nodes = Pipewire.nodes ? Pipewire.nodes.values : [];
        for (let i = 0; i < nodes.length; i++) {
            const n = nodes[i];
            if (n && n.isStream && n.audio && !n.isSink) {
                list.push(n);
            }
        }
        return list;
    }

    Process {
        id: wpctlProc
    }

    function setDefaultNode(nodeId) {
        wpctlProc.command = ["wpctl", "set-default", String(nodeId)];
        wpctlProc.running = true;
    }

    function openPavucontrol() {
        Quickshell.execDetached(["pavucontrol"]);
        popup.requestClose();
    }

    Shortcut {
        sequence: "Escape"
        enabled: popup.open
        onActivated: popup.requestClose()
    }

    Rectangle {
        id: card
        anchors.fill: parent
        radius: Theme.radiusLg
        color: Theme.alpha(Theme.surfaceContainerLow, 0.94)
        border.color: Theme.alpha(Theme.primary, 0.35)
        border.width: 1
        clip: true

        opacity: popup.animProgress
        scale: 0.94 + 0.06 * popup.animProgress
        transformOrigin: Item.TopRight
        transform: Translate { y: (1.0 - popup.animProgress) * -14 }

        Flickable {
            anchors.fill: parent
            anchors.margins: 18
            contentHeight: contentCol.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: contentCol
                width: parent.width
                spacing: 14

                // Header
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Rectangle {
                        width: 36
                        height: 36
                        radius: 18
                        color: Theme.primaryContainer

                        Text {
                            anchors.centerIn: parent
                            text: popup.sinkMuted ? "󰝟" : "󰕾"
                            color: Theme.fgPrimaryContainer
                            font.family: Theme.fontMono
                            font.pixelSize: 17
                        }
                    }

                    ColumnLayout {
                        spacing: 1
                        Layout.fillWidth: true

                        Text {
                            text: "Sound"
                            color: Theme.fgSurface
                            font.family: Theme.fontSans
                            font.pixelSize: 15
                            font.weight: Font.Bold
                        }

                        Text {
                            text: popup.sink ? (popup.sink.description || popup.sink.name || "Output Device") : "No output device"
                            color: Theme.fgMuted
                            font.family: Theme.fontSans
                            font.pixelSize: 11
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }

                    Rectangle {
                        height: 28
                        width: mixerLabel.implicitWidth + 22
                        radius: 14
                        color: mixerMouse.containsMouse ? Theme.primaryContainer : Theme.surfaceContainerHigh
                        scale: mixerMouse.pressed ? 0.95 : 1.0
                        Behavior on color { ColorAnimation { duration: 150 } }
                        Behavior on scale { NumberAnimation { duration: 100 } }

                        Text {
                            id: mixerLabel
                            anchors.centerIn: parent
                            text: "Mixer"
                            color: mixerMouse.containsMouse ? Theme.fgPrimaryContainer : Theme.primary
                            font.family: Theme.fontSans
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                        }

                        MouseArea {
                            id: mixerMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: popup.openPavucontrol()
                        }
                    }
                }

                // Master Output Slider Card
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 64
                    radius: Theme.radiusMd
                    color: Theme.surfaceContainer
                    border.color: Theme.alpha(Theme.outlineVariant, 0.35)
                    border.width: 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 14
                        spacing: 12

                        Rectangle {
                            width: 38
                            height: 38
                            radius: 19
                            color: popup.sinkMuted ? Theme.errorContainer : Theme.primary
                            scale: muteOutMouse.pressed ? 0.92 : (muteOutMouse.containsMouse ? 1.05 : 1.0)
                            Behavior on color { ColorAnimation { duration: 160 } }
                            Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

                            Text {
                                anchors.centerIn: parent
                                text: popup.sinkMuted ? "󰝟" : (popup.sinkVol > 0.65 ? "󰕾" : (popup.sinkVol > 0.25 ? "󰖀" : "󰕿"))
                                color: popup.sinkMuted ? Theme.error : Theme.fgPrimary
                                font.family: Theme.fontMono
                                font.pixelSize: 17
                            }

                            MouseArea {
                                id: muteOutMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (popup.sink && popup.sink.audio) {
                                        popup.sink.audio.muted = !popup.sink.audio.muted;
                                    }
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    text: "Output Volume"
                                    color: Theme.fgSurface
                                    font.family: Theme.fontSans
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold
                                    Layout.fillWidth: true
                                }
                                Text {
                                    text: Math.round(popup.sinkVol * 100) + "%"
                                    color: popup.sinkMuted ? Theme.fgMuted : Theme.primary
                                    font.family: Theme.fontMono
                                    font.pixelSize: 12
                                    font.weight: Font.Bold
                                }
                            }

                            Item {
                                Layout.fillWidth: true
                                height: 16

                                Rectangle {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width
                                    height: 8
                                    radius: 4
                                    color: Theme.surfaceContainerHighest

                                    Rectangle {
                                        width: Math.max(8, Math.min(parent.width, parent.width * (popup.sinkVol / 1.5)))
                                        height: parent.height
                                        radius: 4
                                        color: popup.sinkMuted ? Theme.outline : Theme.primary
                                        Behavior on width { NumberAnimation { duration: 70; easing.type: Easing.OutCubic } }
                                        Behavior on color { ColorAnimation { duration: 150 } }
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    function updateVol(mx) {
                                        if (popup.sink && popup.sink.audio) {
                                            const ratio = Math.max(0, Math.min(1, mx / width));
                                            popup.sink.audio.muted = false;
                                            popup.sink.audio.volume = ratio * 1.5;
                                        }
                                    }
                                    onPressed: (mouse) => updateVol(mouse.x)
                                    onPositionChanged: (mouse) => { if (pressed) updateVol(mouse.x); }
                                }
                            }
                        }
                    }
                }

                // Microphone Input Slider Card
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 58
                    radius: Theme.radiusMd
                    color: Theme.surfaceContainer
                    border.color: Theme.alpha(Theme.outlineVariant, 0.35)
                    border.width: 1
                    visible: popup.source !== null && popup.source !== undefined

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 14
                        spacing: 12

                        Rectangle {
                            width: 34
                            height: 34
                            radius: 17
                            color: popup.sourceMuted ? Theme.errorContainer : Theme.secondaryContainer
                            scale: muteMicMouse.pressed ? 0.92 : (muteMicMouse.containsMouse ? 1.05 : 1.0)
                            Behavior on color { ColorAnimation { duration: 160 } }
                            Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

                            Text {
                                anchors.centerIn: parent
                                text: popup.sourceMuted ? "󰍭" : "󰍬"
                                color: popup.sourceMuted ? Theme.error : Theme.fgSecondaryContainer
                                font.family: Theme.fontMono
                                font.pixelSize: 16
                            }

                            MouseArea {
                                id: muteMicMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (popup.source && popup.source.audio) {
                                        popup.source.audio.muted = !popup.source.audio.muted;
                                    }
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    text: "Microphone"
                                    color: Theme.fgSurface
                                    font.family: Theme.fontSans
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold
                                    Layout.fillWidth: true
                                }
                                Text {
                                    text: Math.round(popup.sourceVol * 100) + "%"
                                    color: popup.sourceMuted ? Theme.fgMuted : Theme.secondary
                                    font.family: Theme.fontMono
                                    font.pixelSize: 12
                                    font.weight: Font.Bold
                                }
                            }

                            Item {
                                Layout.fillWidth: true
                                height: 14

                                Rectangle {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width
                                    height: 8
                                    radius: 4
                                    color: Theme.surfaceContainerHighest

                                    Rectangle {
                                        width: Math.max(8, Math.min(parent.width, parent.width * Math.min(1, popup.sourceVol)))
                                        height: parent.height
                                        radius: 4
                                        color: popup.sourceMuted ? Theme.outline : Theme.secondary
                                        Behavior on width { NumberAnimation { duration: 70; easing.type: Easing.OutCubic } }
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    function updateMic(mx) {
                                        if (popup.source && popup.source.audio) {
                                            const ratio = Math.max(0, Math.min(1, mx / width));
                                            popup.source.audio.muted = false;
                                            popup.source.audio.volume = ratio;
                                        }
                                    }
                                    onPressed: (mouse) => updateMic(mouse.x)
                                    onPositionChanged: (mouse) => { if (pressed) updateMic(mouse.x); }
                                }
                            }
                        }
                    }
                }

                // Output Devices Section
                Text {
                    text: "OUTPUT DEVICES"
                    color: Theme.primary
                    font.family: Theme.fontSans
                    font.pixelSize: 10
                    font.weight: Font.Bold
                    font.letterSpacing: 1.1
                    visible: popup.outputSinks.length > 0
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    visible: popup.outputSinks.length > 0

                    Repeater {
                        model: popup.outputSinks

                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool isDefault: popup.sink && popup.sink.id === modelData.id

                            Layout.fillWidth: true
                            implicitHeight: 40
                            radius: Theme.radiusSm
                            color: isDefault
                                ? Theme.primaryContainer
                                : (devMouse.containsMouse ? Theme.surfaceContainerHigh : Theme.surfaceContainer)
                            border.color: isDefault ? Theme.alpha(Theme.primary, 0.7) : "transparent"
                            border.width: 1
                            scale: devMouse.pressed ? 0.98 : 1.0
                            Behavior on color { ColorAnimation { duration: 150 } }
                            Behavior on scale { NumberAnimation { duration: 90 } }

                            PwObjectTracker {
                                objects: [modelData]
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 10

                                Text {
                                    text: isDefault ? "󰄬" : "󰓃"
                                    color: isDefault ? Theme.fgPrimaryContainer : Theme.fgMuted
                                    font.family: Theme.fontMono
                                    font.pixelSize: 15
                                }

                                Text {
                                    text: modelData.description || modelData.name || ("Device " + modelData.id)
                                    color: isDefault ? Theme.fgPrimaryContainer : Theme.fgSurface
                                    font.family: Theme.fontSans
                                    font.pixelSize: 12
                                    font.weight: isDefault ? Font.Bold : Font.Medium
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                            }

                            MouseArea {
                                id: devMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: popup.setDefaultNode(modelData.id)
                            }
                        }
                    }
                }

                // Per-App Streams Section
                Text {
                    text: "APPLICATIONS"
                    color: Theme.tertiary
                    font.family: Theme.fontSans
                    font.pixelSize: 10
                    font.weight: Font.Bold
                    font.letterSpacing: 1.1
                    visible: popup.appStreams.length > 0
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    visible: popup.appStreams.length > 0

                    Repeater {
                        model: popup.appStreams

                        delegate: Rectangle {
                            required property var modelData
                            readonly property real vol: modelData.audio ? modelData.audio.volume : 0

                            Layout.fillWidth: true
                            implicitHeight: 48
                            radius: Theme.radiusSm
                            color: Theme.surfaceContainer

                            PwObjectTracker {
                                objects: [modelData]
                            }

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 4

                                RowLayout {
                                    Layout.fillWidth: true
                                    Text {
                                        text: modelData.description || modelData.name || "App"
                                        color: Theme.fgSurface
                                        font.family: Theme.fontSans
                                        font.pixelSize: 11
                                        font.weight: Font.DemiBold
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                    Text {
                                        text: Math.round(vol * 100) + "%"
                                        color: Theme.tertiary
                                        font.family: Theme.fontMono
                                        font.pixelSize: 11
                                    }
                                }

                                Item {
                                    Layout.fillWidth: true
                                    height: 10

                                    Rectangle {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width
                                        height: 6
                                        radius: 3
                                        color: Theme.surfaceContainerHighest

                                        Rectangle {
                                            width: Math.max(6, Math.min(parent.width, parent.width * Math.min(1, vol)))
                                            height: parent.height
                                            radius: 3
                                            color: Theme.tertiary
                                            Behavior on width { NumberAnimation { duration: 70; easing.type: Easing.OutCubic } }
                                        }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        function setAppVol(mx) {
                                            if (modelData.audio) {
                                                modelData.audio.volume = Math.max(0, Math.min(1, mx / width));
                                            }
                                        }
                                        onPressed: (mouse) => setAppVol(mouse.x)
                                        onPositionChanged: (mouse) => { if (pressed) setAppVol(mouse.x); }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
