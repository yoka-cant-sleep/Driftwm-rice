pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: theme

    property var palette: ({})

    function parseColors() {
        try {
            const raw = colorFile.text();
            if (raw && raw.trim().length > 0) {
                theme.palette = JSON.parse(raw);
            }
        } catch (e) {
            console.warn("Theme.qml: failed to parse colors.json:", e);
        }
    }

    FileView {
        id: colorFile
        path: Quickshell.env("HOME") + "/.config/quickshell/colors.json"
        blockLoading: true
        watchChanges: true
        onLoaded: theme.parseColors()
        onFileChanged: colorFile.reload()
    }

    Component.onCompleted: parseColors()

    function c(key, fallback) {
        return (palette && palette[key] !== undefined) ? palette[key] : fallback;
    }

    function alpha(hex, a) {
        const col = Qt.color(hex);
        return Qt.rgba(col.r, col.g, col.b, a);
    }

    readonly property string wallpaper: c("wallpaper", "")

    readonly property color background: c("background", "#111318")
    readonly property color surface: c("surface", "#111318")
    readonly property color surfaceDim: c("surfaceDim", "#111318")
    readonly property color surfaceBright: c("surfaceBright", "#37393e")
    readonly property color surfaceContainerLowest: c("surfaceContainerLowest", "#0c0e13")
    readonly property color surfaceContainerLow: c("surfaceContainerLow", "#191c20")
    readonly property color surfaceContainer: c("surfaceContainer", "#1d2024")
    readonly property color surfaceContainerHigh: c("surfaceContainerHigh", "#282a2f")
    readonly property color surfaceContainerHighest: c("surfaceContainerHighest", "#33353a")

    // NOTE: Never name QML properties "onXxx" — QML parses them as signal handlers!
    readonly property color fgSurface: c("onSurface", "#e4e2e9")
    readonly property color fgMuted: c("onSurfaceVariant", "#c4c6d0")

    readonly property color primary: c("primary", "#85da7a")
    readonly property color fgPrimary: c("onPrimary", "#0a3010")
    readonly property color primaryContainer: c("primaryContainer", "#235225")
    readonly property color fgPrimaryContainer: c("onPrimaryContainer", "#c8f7c0")

    readonly property color secondary: c("secondary", "#acd0a2")
    readonly property color fgSecondary: c("onSecondary", "#1c361a")
    readonly property color secondaryContainer: c("secondaryContainer", "#334d2f")
    readonly property color fgSecondaryContainer: c("onSecondaryContainer", "#d2f0c9")

    readonly property color tertiary: c("tertiary", "#a1d0c6")
    readonly property color fgTertiary: c("onTertiary", "#033730")
    readonly property color tertiaryContainer: c("tertiaryContainer", "#204e47")
    readonly property color fgTertiaryContainer: c("onTertiaryContainer", "#bcece1")

    readonly property color error: c("error", "#ffb4ab")
    readonly property color fgError: c("onError", "#690005")
    readonly property color errorContainer: c("errorContainer", "#93000a")

    readonly property color outline: c("outline", "#8e9099")
    readonly property color outlineVariant: c("outlineVariant", "#44474e")
    readonly property color shadow: c("shadow", "#000000")

    readonly property string fontSans: "Noto Sans"
    readonly property string fontMono: "JetBrainsMonoNL Nerd Font Propo"

    readonly property int radiusSm: 10
    readonly property int radiusMd: 16
    readonly property int radiusLg: 22
    readonly property int radiusPill: 999
}
