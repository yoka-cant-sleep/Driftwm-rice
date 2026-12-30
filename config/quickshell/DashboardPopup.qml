import Quickshell
import Quickshell.Io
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
            duration: popup.open ? 240 : 150
            easing.type: popup.open ? Easing.OutQuint : Easing.InCubic
        }
    }

    property string timeStr: ""
    property string dateStr: ""
    property string mediaTitle: "Nothing Playing"
    property string mediaArtist: "Start music or media to control here"
    property string mediaStatus: "Stopped"
    property int cpuUsage: 0
    property int memUsage: 0
    property string memDetail: ""
    property string gpuTemp: "--"
    property string gpuUtil: "--"

    visible: open || animProgress > 0.01
    color: "transparent"

    anchors {
        top: true
    }

    margins {
        top: 56
    }

    exclusiveZone: -1
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-dashboard"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    implicitWidth: 426
    implicitHeight: contentCol.implicitHeight + 36

    function updateClock() {
        const now = new Date();
        timeStr = Qt.formatTime(now, "HH:mm");
        dateStr = Qt.formatDate(now, "dddd, d MMMM yyyy");
    }

    onOpenChanged: {
        if (open) {
            updateClock();
            mediaProc.running = true;
            statsProc.running = true;
        }
    }

    Timer {
        interval: 2000
        running: popup.open
        repeat: true
        onTriggered: {
            popup.updateClock();
            mediaProc.running = true;
            statsProc.running = true;
        }
    }

    Process {
        id: mediaProc
        property string out: ""
        command: ["sh", "-c", "playerctl metadata --format '{{status}}||{{title}}||{{artist}}' 2>/dev/null || echo 'Stopped||Nothing Playing||No active media player'"]
        onRunningChanged: { if (running) out = ""; }
        stdout: SplitParser {
            onRead: (line) => { mediaProc.out = line.trim(); }
        }
        onExited: {
            const parts = out.split("||");
            if (parts.length >= 3) {
                popup.mediaStatus = parts[0] || "Stopped";
                popup.mediaTitle = parts[1] || "Nothing Playing";
                popup.mediaArtist = parts[2] || "";
            }
        }
    }

    Process {
        id: statsProc
        property string out: ""
        command: ["sh", "-c", "cpu=$(awk '/^cpu /{u=$2+$4; t=$2+$4+$5; print int(u*100/t)}' /proc/stat); mem=$(free -m | awk '/Mem:/{printf \"%d|%.1f/%.0fG\", $3*100/$2, $3/1024, $2/1024}'); gpu=$(if command -v nvidia-smi >/dev/null 2>&1; then nvidia-smi --query-gpu=temperature.gpu,utilization.gpu --format=csv,noheader,nounits 2>/dev/null | head -n1 | tr -d ' '; else t=$(cat /sys/class/drm/card*/device/hwmon/hwmon*/temp1_input 2>/dev/null | head -n1); [ -n \"$t\" ] && echo \"$((t/1000)),--\" || echo '--,--'; fi); echo \"$cpu|$mem|$gpu\""]
        onRunningChanged: { if (running) out = ""; }
        stdout: SplitParser {
            onRead: (line) => { statsProc.out = line.trim(); }
        }
        onExited: {
            const parts = out.split("|");
            if (parts.length >= 4) {
                popup.cpuUsage = parseInt(parts[0], 10) || 0;
                popup.memUsage = parseInt(parts[1], 10) || 0;
                popup.memDetail = parts[2] || "";
                const g = (parts[3] || "--,--").split(",");
                popup.gpuTemp = g[0] || "--";
                popup.gpuUtil = g[1] || "--";
            }
        }
    }

    Shortcut {
        sequence: "Escape"
        enabled: popup.open
        onActivated: popup.requestClose()
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusLg
        color: Theme.alpha(Theme.surfaceContainerLow, 0.94)
        border.color: Theme.alpha(Theme.primary, 0.35)
        border.width: 1
        clip: true

        opacity: popup.animProgress
        scale: 0.94 + 0.06 * popup.animProgress
        transformOrigin: Item.Top
        transform: Translate { y: (1.0 - popup.animProgress) * -14 }

        ColumnLayout {
            id: contentCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 18
            spacing: 14

            // Clock Banner
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 94
                radius: Theme.radiusMd
                color: Theme.primaryContainer
                border.color: Theme.alpha(Theme.primary, 0.5)
                border.width: 1

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 2

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: popup.timeStr || "00:00"
                        color: Theme.fgPrimaryContainer
                        font.family: Theme.fontMono
                        font.pixelSize: 38
                        font.weight: Font.Bold
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: popup.dateStr
                        color: Theme.alpha(Theme.fgPrimaryContainer, 0.88)
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        font.weight: Font.Medium
                    }
                }
            }

            // Media Player Card
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 74
                radius: Theme.radiusMd
                color: Theme.surfaceContainer
                border.color: Theme.alpha(Theme.outlineVariant, 0.35)
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 12

                    Rectangle {
                        width: 42
                        height: 42
                        radius: 12
                        color: Theme.tertiaryContainer

                        Text {
                            anchors.centerIn: parent
                            text: "󰎈"
                            color: Theme.fgTertiaryContainer
                            font.family: Theme.fontMono
                            font.pixelSize: 20
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            text: popup.mediaTitle
                            color: Theme.fgSurface
                            font.family: Theme.fontSans
                            font.pixelSize: 13
                            font.weight: Font.Bold
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        Text {
                            text: popup.mediaArtist
                            color: Theme.fgMuted
                            font.family: Theme.fontSans
                            font.pixelSize: 11
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }

                    RowLayout {
                        spacing: 6

                        Rectangle {
                            width: 28
                            height: 28
                            radius: 14
                            color: prevM.containsMouse ? Theme.surfaceContainerHighest : Theme.surfaceContainerHigh
                            scale: prevM.pressed ? 0.9 : 1.0
                            Behavior on scale { NumberAnimation { duration: 90 } }
                            Text {
                                anchors.centerIn: parent
                                text: "󰒮"
                                color: Theme.fgSurface
                                font.family: Theme.fontMono
                                font.pixelSize: 14
                            }
                            MouseArea {
                                id: prevM
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Quickshell.execDetached(["playerctl", "previous"])
                            }
                        }

                        Rectangle {
                            width: 34
                            height: 34
                            radius: 17
                            color: Theme.primary
                            scale: playM.pressed ? 0.9 : (playM.containsMouse ? 1.06 : 1.0)
                            Behavior on scale { NumberAnimation { duration: 100 } }
                            Text {
                                anchors.centerIn: parent
                                text: popup.mediaStatus === "Playing" ? "󰏤" : "󰐊"
                                color: Theme.fgPrimary
                                font.family: Theme.fontMono
                                font.pixelSize: 16
                            }
                            MouseArea {
                                id: playM
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Quickshell.execDetached(["playerctl", "play-pause"]);
                                    mediaProc.running = true;
                                }
                            }
                        }

                        Rectangle {
                            width: 28
                            height: 28
                            radius: 14
                            color: nextM.containsMouse ? Theme.surfaceContainerHighest : Theme.surfaceContainerHigh
                            scale: nextM.pressed ? 0.9 : 1.0
                            Behavior on scale { NumberAnimation { duration: 90 } }
                            Text {
                                anchors.centerIn: parent
                                text: "󰒭"
                                color: Theme.fgSurface
                                font.family: Theme.fontMono
                                font.pixelSize: 14
                            }
                            MouseArea {
                                id: nextM
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Quickshell.execDetached(["playerctl", "next"])
                            }
                        }
                    }
                }
            }

            // System Vitals Row (CPU / RAM / GPU)
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 68
                    radius: Theme.radiusMd
                    color: Theme.surfaceContainer
                    border.color: Theme.alpha(Theme.primary, 0.25)
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 4

                        Text {
                            text: "󰻠  CPU"
                            color: Theme.fgMuted
                            font.family: Theme.fontSans
                            font.pixelSize: 10
                            font.weight: Font.Bold
                        }

                        Text {
                            text: popup.cpuUsage + "%"
                            color: Theme.primary
                            font.family: Theme.fontMono
                            font.pixelSize: 18
                            font.weight: Font.Bold
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 68
                    radius: Theme.radiusMd
                    color: Theme.surfaceContainer
                    border.color: Theme.alpha(Theme.secondary, 0.25)
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 4

                        Text {
                            text: "󰍛  RAM"
                            color: Theme.fgMuted
                            font.family: Theme.fontSans
                            font.pixelSize: 10
                            font.weight: Font.Bold
                        }

                        Text {
                            text: popup.memUsage + "%"
                            color: Theme.secondary
                            font.family: Theme.fontMono
                            font.pixelSize: 18
                            font.weight: Font.Bold
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 68
                    radius: Theme.radiusMd
                    color: Theme.surfaceContainer
                    border.color: Theme.alpha(Theme.tertiary, 0.25)
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 4

                        Text {
                            text: "󰢮  GPU"
                            color: Theme.fgMuted
                            font.family: Theme.fontSans
                            font.pixelSize: 10
                            font.weight: Font.Bold
                        }

                        Text {
                            text: popup.gpuTemp + "°C"
                            color: Theme.tertiary
                            font.family: Theme.fontMono
                            font.pixelSize: 18
                            font.weight: Font.Bold
                        }
                    }
                }
            }
        }
    }
}
