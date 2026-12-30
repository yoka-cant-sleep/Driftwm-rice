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

    property bool wifiEnabled: true
    property bool scanning: false
    property string ethernetInfo: ""
    property var networks: []
    property string passwordSsid: ""
    property string statusMessage: ""
    property bool statusError: false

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
    WlrLayershell.namespace: "quickshell-network"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    implicitWidth: 374
    implicitHeight: Math.min(contentCol.implicitHeight + 36, 560)

    onOpenChanged: {
        if (open) {
            passwordSsid = "";
            statusMessage = "";
            refreshAll(false);
        }
    }

    function refreshAll(rescan) {
        wifiStateProc.running = true;
        ethProc.running = true;
        if (rescan) {
            scanning = true;
            rescanProc.running = true;
        } else {
            listProc.running = true;
        }
    }

    function signalIcon(sig) {
        if (sig >= 75) return "󰤨";
        if (sig >= 50) return "󰤥";
        if (sig >= 25) return "󰤢";
        return "󰤟";
    }

    Process {
        id: wifiStateProc
        command: ["nmcli", "radio", "wifi"]
        stdout: SplitParser {
            onRead: (line) => {
                popup.wifiEnabled = line.trim() === "enabled";
            }
        }
    }

    Process {
        id: ethProc
        property string buf: ""
        command: ["sh", "-c", "nmcli -t -f DEVICE,TYPE,STATE,CONNECTION device status | awk -F: '$2==\"ethernet\" && $3==\"connected\" {print $1\" • \"$4; exit}'"]
        onRunningChanged: { if (running) buf = ""; }
        stdout: SplitParser {
            onRead: (line) => { ethProc.buf = line.trim(); }
        }
        onExited: popup.ethernetInfo = buf
    }

    Process {
        id: rescanProc
        command: ["nmcli", "device", "wifi", "rescan"]
        onExited: {
            listProc.running = true;
        }
    }

    Process {
        id: listProc
        property var rawLines: []
        command: ["nmcli", "-t", "-f", "IN-USE,SSID,SIGNAL,SECURITY", "device", "wifi", "list"]
        onRunningChanged: { if (running) rawLines = []; }
        stdout: SplitParser {
            onRead: (line) => { listProc.rawLines.push(line); }
        }
        onExited: {
            const seen = {};
            const parsed = [];
            for (let i = 0; i < rawLines.length; i++) {
                const parts = rawLines[i].split(":");
                if (parts.length < 4) continue;
                const active = parts[0].trim() === "*";
                const security = parts[parts.length - 1].trim();
                const signal = parseInt(parts[parts.length - 2], 10) || 0;
                const ssid = parts.slice(1, parts.length - 2).join(":").trim();
                if (!ssid) continue;

                if (!seen[ssid] || active || signal > seen[ssid].signal) {
                    seen[ssid] = {
                        ssid: ssid,
                        active: active,
                        signal: signal,
                        secured: security !== "" && security !== "--",
                        security: security
                    };
                }
            }
            for (const key in seen) {
                parsed.push(seen[key]);
            }
            parsed.sort((a, b) => {
                if (a.active !== b.active) return a.active ? -1 : 1;
                return b.signal - a.signal;
            });
            popup.networks = parsed;
            popup.scanning = false;
        }
    }

    Process {
        id: toggleWifiProc
        onExited: popup.refreshAll(false)
    }

    Process {
        id: connectProc
        property string errBuf: ""
        property string targetSsid: ""
        property bool targetSecured: false
        property bool triedPassword: false
        onRunningChanged: { if (running) errBuf = ""; }
        stderr: SplitParser {
            onRead: (line) => { connectProc.errBuf += line + " "; }
        }
        onExited: (code) => {
            if (code === 0) {
                popup.passwordSsid = "";
                popup.statusError = false;
                popup.statusMessage = "Connected to " + targetSsid;
                popup.refreshAll(false);
            } else if (!triedPassword && targetSecured) {
                popup.passwordSsid = targetSsid;
                popup.statusError = false;
                popup.statusMessage = "Enter password for " + targetSsid;
            } else {
                popup.statusError = true;
                popup.statusMessage = errBuf.trim() || ("Could not connect to " + targetSsid);
            }
        }
    }

    Process {
        id: disconnectProc
        onExited: {
            popup.statusError = false;
            popup.statusMessage = "Disconnected";
            popup.refreshAll(false);
        }
    }

    function toggleWifi() {
        toggleWifiProc.command = ["nmcli", "radio", "wifi", wifiEnabled ? "off" : "on"];
        toggleWifiProc.running = true;
    }

    function connectNetwork(net, pwd) {
        statusError = false;
        statusMessage = "Connecting to " + net.ssid + "...";
        connectProc.targetSsid = net.ssid;
        connectProc.targetSecured = net.secured;
        if (pwd && pwd.length > 0) {
            connectProc.triedPassword = true;
            connectProc.command = ["nmcli", "device", "wifi", "connect", net.ssid, "password", pwd];
        } else {
            connectProc.triedPassword = false;
            connectProc.command = ["nmcli", "device", "wifi", "connect", net.ssid];
        }
        connectProc.running = true;
    }

    function disconnectActive(ssid) {
        disconnectProc.command = ["nmcli", "connection", "down", ssid];
        disconnectProc.running = true;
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
        border.color: Theme.alpha(Theme.tertiary, 0.35)
        border.width: 1
        clip: true

        opacity: popup.animProgress
        scale: 0.94 + 0.06 * popup.animProgress
        transformOrigin: Item.TopRight
        transform: Translate { y: (1.0 - popup.animProgress) * -14 }

        ColumnLayout {
            id: contentCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 18
            spacing: 12

            // Header
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Rectangle {
                    width: 36
                    height: 36
                    radius: 18
                    color: Theme.tertiaryContainer

                    Text {
                        anchors.centerIn: parent
                        text: popup.wifiEnabled ? "󰤨" : "󰤭"
                        color: Theme.fgTertiaryContainer
                        font.family: Theme.fontMono
                        font.pixelSize: 17
                    }
                }

                ColumnLayout {
                    spacing: 1
                    Layout.fillWidth: true

                    Text {
                        text: "Network"
                        color: Theme.fgSurface
                        font.family: Theme.fontSans
                        font.pixelSize: 15
                        font.weight: Font.Bold
                    }

                    Text {
                        text: popup.scanning ? "Scanning Wi-Fi..." : (popup.wifiEnabled ? "Wi-Fi Enabled" : "Wi-Fi Off")
                        color: Theme.fgMuted
                        font.family: Theme.fontSans
                        font.pixelSize: 11
                    }
                }

                // Refresh button with smooth spin while scanning
                Rectangle {
                    width: 30
                    height: 30
                    radius: 15
                    color: scanMouse.containsMouse ? Theme.surfaceContainerHighest : Theme.surfaceContainerHigh
                    visible: popup.wifiEnabled
                    Behavior on color { ColorAnimation { duration: 150 } }

                    Text {
                        id: scanIcon
                        anchors.centerIn: parent
                        text: "󰑐"
                        color: Theme.tertiary
                        font.family: Theme.fontMono
                        font.pixelSize: 15

                        RotationAnimation on rotation {
                            from: 0
                            to: 360
                            duration: 900
                            loops: Animation.Infinite
                            running: popup.scanning
                        }
                    }

                    MouseArea {
                        id: scanMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: popup.refreshAll(true)
                    }
                }

                // Wi-Fi Switch
                Rectangle {
                    width: 44
                    height: 24
                    radius: 12
                    color: popup.wifiEnabled ? Theme.tertiary : Theme.surfaceContainerHighest
                    Behavior on color { ColorAnimation { duration: 180 } }

                    Rectangle {
                        width: 18
                        height: 18
                        radius: 9
                        anchors.verticalCenter: parent.verticalCenter
                        x: popup.wifiEnabled ? parent.width - width - 3 : 3
                        color: popup.wifiEnabled ? Theme.fgTertiary : Theme.fgMuted
                        Behavior on x { NumberAnimation { duration: 180; easing.type: Easing.OutQuint } }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: popup.toggleWifi()
                    }
                }
            }

            // Wired Ethernet Card (when connected)
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 44
                radius: Theme.radiusMd
                color: Theme.secondaryContainer
                border.color: Theme.alpha(Theme.secondary, 0.5)
                border.width: 1
                visible: popup.ethernetInfo.length > 0

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 10

                    Text {
                        text: "󰈀"
                        color: Theme.fgSecondaryContainer
                        font.family: Theme.fontMono
                        font.pixelSize: 16
                    }

                    Text {
                        text: "Ethernet  (" + popup.ethernetInfo + ")"
                        color: Theme.fgSecondaryContainer
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    Text {
                        text: "Connected"
                        color: Theme.primary
                        font.family: Theme.fontSans
                        font.pixelSize: 11
                        font.weight: Font.Bold
                    }
                }
            }

            // Status Banner
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 32
                radius: Theme.radiusSm
                color: popup.statusError ? Theme.errorContainer : Theme.surfaceContainerHigh
                visible: popup.statusMessage.length > 0

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 10
                    text: popup.statusMessage
                    color: popup.statusError ? Theme.error : Theme.fgSurface
                    font.family: Theme.fontSans
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }
            }

            // Inline Password Box
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 78
                radius: Theme.radiusMd
                color: Theme.surfaceContainerHigh
                border.color: Theme.primary
                border.width: 1
                visible: popup.passwordSsid.length > 0

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 8

                    Rectangle {
                        Layout.fillWidth: true
                        height: 28
                        radius: 8
                        color: Theme.surfaceContainerLowest

                        TextInput {
                            id: pwdInput
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            verticalAlignment: TextInput.AlignVCenter
                            color: Theme.fgSurface
                            font.family: Theme.fontSans
                            font.pixelSize: 12
                            echoMode: TextInput.Password
                            focus: popup.passwordSsid.length > 0
                            onAccepted: {
                                if (text.length > 0) {
                                    popup.connectNetwork({ ssid: popup.passwordSsid, secured: true }, text);
                                    text = "";
                                }
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Item { Layout.fillWidth: true }

                        Rectangle {
                            width: 64
                            height: 24
                            radius: 12
                            color: Theme.surfaceContainer

                            Text {
                                anchors.centerIn: parent
                                text: "Cancel"
                                color: Theme.fgMuted
                                font.family: Theme.fontSans
                                font.pixelSize: 11
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    popup.passwordSsid = "";
                                    pwdInput.text = "";
                                }
                            }
                        }

                        Rectangle {
                            width: 72
                            height: 24
                            radius: 12
                            color: Theme.primary

                            Text {
                                anchors.centerIn: parent
                                text: "Connect"
                                color: Theme.fgPrimary
                                font.family: Theme.fontSans
                                font.pixelSize: 11
                                font.weight: Font.Bold
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (pwdInput.text.length > 0) {
                                        popup.connectNetwork({ ssid: popup.passwordSsid, secured: true }, pwdInput.text);
                                        pwdInput.text = "";
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Wi-Fi Network List
            Flickable {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(wifiCol.implicitHeight, 290)
                contentHeight: wifiCol.implicitHeight
                clip: true
                visible: popup.wifiEnabled
                boundsBehavior: Flickable.StopAtBounds

                ColumnLayout {
                    id: wifiCol
                    width: parent.width
                    spacing: 6

                    Repeater {
                        model: popup.networks

                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            implicitHeight: 44
                            radius: Theme.radiusSm
                            color: modelData.active
                                ? Theme.primaryContainer
                                : (netMouse.containsMouse ? Theme.surfaceContainerHigh : Theme.surfaceContainer)
                            border.color: modelData.active ? Theme.alpha(Theme.primary, 0.7) : "transparent"
                            border.width: 1
                            scale: netMouse.pressed ? 0.98 : 1.0
                            Behavior on color { ColorAnimation { duration: 150 } }
                            Behavior on scale { NumberAnimation { duration: 90 } }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 10

                                Text {
                                    text: popup.signalIcon(modelData.signal)
                                    color: modelData.active ? Theme.fgPrimaryContainer : Theme.tertiary
                                    font.family: Theme.fontMono
                                    font.pixelSize: 17
                                }

                                ColumnLayout {
                                    spacing: 1
                                    Layout.fillWidth: true

                                    Text {
                                        text: modelData.ssid
                                        color: modelData.active ? Theme.fgPrimaryContainer : Theme.fgSurface
                                        font.family: Theme.fontSans
                                        font.pixelSize: 12
                                        font.weight: modelData.active ? Font.Bold : Font.Medium
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }

                                    Text {
                                        text: (modelData.active ? "Connected • " : "") + modelData.signal + "%" + (modelData.secured ? " • Secured" : " • Open")
                                        color: modelData.active ? Theme.alpha(Theme.fgPrimaryContainer, 0.8) : Theme.fgMuted
                                        font.family: Theme.fontSans
                                        font.pixelSize: 10
                                    }
                                }

                                Text {
                                    visible: modelData.secured && !modelData.active
                                    text: "󰌾"
                                    color: Theme.fgMuted
                                    font.family: Theme.fontMono
                                    font.pixelSize: 14
                                }

                                Rectangle {
                                    visible: modelData.active
                                    height: 24
                                    width: discLabel.implicitWidth + 16
                                    radius: 12
                                    color: Theme.alpha(Theme.surfaceContainerLow, 0.45)

                                    Text {
                                        id: discLabel
                                        anchors.centerIn: parent
                                        text: "Disconnect"
                                        color: Theme.fgPrimaryContainer
                                        font.family: Theme.fontSans
                                        font.pixelSize: 10
                                        font.weight: Font.Bold
                                    }
                                }
                            }

                            MouseArea {
                                id: netMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (modelData.active) {
                                        popup.disconnectActive(modelData.ssid);
                                    } else {
                                        popup.connectNetwork(modelData, "");
                                    }
                                }
                            }
                        }
                    }

                    Text {
                        visible: popup.networks.length === 0 && !popup.scanning
                        text: "No Wi-Fi networks found"
                        color: Theme.fgMuted
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        Layout.alignment: Qt.AlignHCenter
                        Layout.topMargin: 12
                        Layout.bottomMargin: 12
                    }
                }
            }

            // Footer Quick Actions
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Rectangle {
                    Layout.fillWidth: true
                    height: 34
                    radius: Theme.radiusSm
                    color: btMouse.containsMouse ? Theme.primaryContainer : Theme.surfaceContainer
                    scale: btMouse.pressed ? 0.96 : 1.0
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on scale { NumberAnimation { duration: 90 } }

                    Text {
                        anchors.centerIn: parent
                        text: "󰂯  Bluetooth"
                        color: btMouse.containsMouse ? Theme.fgPrimaryContainer : Theme.primary
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                    }

                    MouseArea {
                        id: btMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Quickshell.execDetached(["blueman-manager"]);
                            popup.requestClose();
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 34
                    radius: Theme.radiusSm
                    color: advMouse.containsMouse ? Theme.tertiaryContainer : Theme.surfaceContainer
                    scale: advMouse.pressed ? 0.96 : 1.0
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on scale { NumberAnimation { duration: 90 } }

                    Text {
                        anchors.centerIn: parent
                        text: "󰒓  Connections"
                        color: advMouse.containsMouse ? Theme.fgTertiaryContainer : Theme.tertiary
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                    }

                    MouseArea {
                        id: advMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Quickshell.execDetached(["nm-connection-editor"]);
                            popup.requestClose();
                        }
                    }
                }
            }
        }
    }
}
