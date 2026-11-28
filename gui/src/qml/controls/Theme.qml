pragma Singleton
import QtQuick

// Design tokens shared by every screen. Dark, neutral and layered: each surface that sits
// higher is a step lighter, and the accent marks only focus, selection and changed values.
QtObject {
    // Surfaces, lowest to highest
    readonly property color canvas: "#0e0f12"
    readonly property color surface: "#16181c"
    readonly property color raised: "#1e2025"
    readonly property color overlay: "#272a30"
    readonly property color hover: "#2c2f36"

    // Strokes
    readonly property color border: "#2a2d34"
    readonly property color borderStrong: "#3a3e47"

    // Text
    readonly property color text: "#eceef1"
    readonly property color textSecondary: "#a3a9b3"
    readonly property color textTertiary: "#6f7682"

    // Accent and semantic colours (fixed meanings)
    readonly property color accent: "#00a7ff"
    readonly property color accentHover: "#33b9ff"
    readonly property color accentSoft: Qt.rgba(0, 0.655, 1, 0.14)
    readonly property color textOnAccent: "#04121c"
    readonly property color success: "#3dd68c"
    readonly property color successSoft: Qt.rgba(0.24, 0.84, 0.55, 0.14)
    readonly property color warning: "#f5b544"
    readonly property color warningSoft: Qt.rgba(0.96, 0.71, 0.27, 0.14)
    readonly property color danger: "#f2555a"
    readonly property color dangerSoft: Qt.rgba(0.95, 0.33, 0.35, 0.14)

    // Radius: one value per family
    readonly property int radiusSmall: 6     // chips, list items inside popups
    readonly property int radius: 8          // buttons, inputs
    readonly property int radiusLarge: 12    // cards, popups, dialogs

    // Spacing (4/8 grid)
    readonly property int space1: 4
    readonly property int space2: 8
    readonly property int space3: 12
    readonly property int space4: 16
    readonly property int space5: 24
    readonly property int space6: 32
    readonly property int space7: 48

    // Type scale
    readonly property int fontCaption: 13
    readonly property int fontSmall: 15
    readonly property int fontBody: 18
    readonly property int fontTitle: 20
    readonly property int fontHeading: 24
    readonly property int fontDisplay: 30

    // Sizes
    readonly property int controlHeight: 44
    readonly property int toolbarHeight: 72
    readonly property int pageMaxWidth: 960

    readonly property int animFast: 120
    readonly property int animNormal: 200
}
