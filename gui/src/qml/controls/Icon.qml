import QtQuick
import QtQuick.Shapes

// Stroke icon drawn on a 24×24 grid (outline style, 2 px stroke), so it scales and takes any
// colour without image files. Set `name` to one of the paths below or `path` to an SVG path.
Item {
    id: icon
    property string name
    property string path: icon.paths[name] || ""
    property color color: "#eceef1"
    property real strokeWidth: 2
    property int size: 20
    implicitWidth: size
    implicitHeight: size

    readonly property var paths: ({
        "chevron-left": "M15 18 L9 12 L15 6",
        "chevron-right": "M9 18 L15 12 L9 6",
        "chevron-down": "M6 9 L12 15 L18 9",
        "chevron-up": "M18 15 L12 9 L6 15",
        "check": "M20 6 L9 17 L4 12",
        "x": "M18 6 L6 18 M6 6 L18 18",
        "reset": "M3 12 A9 9 0 1 0 6 5.3 L3 8 M3 3 L3 8 L8 8",
        "plus": "M12 5 L12 19 M5 12 L19 12",
        "settings": "M12 15 A3 3 0 1 0 12 9 A3 3 0 1 0 12 15 M19.4 15 A1.65 1.65 0 0 0 19.73 16.82 L19.79 16.88 A2 2 0 1 1 16.96 19.71 L16.9 19.65 A1.65 1.65 0 0 0 15.08 19.32 A1.65 1.65 0 0 0 14.08 20.83 L14.08 21 A2 2 0 1 1 10.08 21 L10.08 20.91 A1.65 1.65 0 0 0 9 19.4 A1.65 1.65 0 0 0 7.18 19.73 L7.12 19.79 A2 2 0 1 1 4.29 16.96 L4.35 16.9 A1.65 1.65 0 0 0 4.68 15.08 A1.65 1.65 0 0 0 3.17 14.08 L3 14.08 A2 2 0 1 1 3 10.08 L3.09 10.08 A1.65 1.65 0 0 0 4.6 9 A1.65 1.65 0 0 0 4.27 7.18 L4.21 7.12 A2 2 0 1 1 7.04 4.29 L7.1 4.35 A1.65 1.65 0 0 0 8.92 4.68 L9 4.68 A1.65 1.65 0 0 0 10 3.17 L10 3 A2 2 0 1 1 14 3 L14 3.09 A1.65 1.65 0 0 0 15 4.6 A1.65 1.65 0 0 0 16.82 4.27 L16.88 4.21 A2 2 0 1 1 19.71 7.04 L19.65 7.1 A1.65 1.65 0 0 0 19.32 8.92 L19.32 9 A1.65 1.65 0 0 0 20.83 10 L21 10 A2 2 0 1 1 21 14 L20.91 14 A1.65 1.65 0 0 0 19.4 15 Z",
        "info": "M12 22 A10 10 0 1 0 12 2 A10 10 0 1 0 12 22 M12 16 L12 12 M12 8 L12.01 8",
        "alert": "M12 22 A10 10 0 1 0 12 2 A10 10 0 1 0 12 22 M12 8 L12 12 M12 16 L12.01 16",
        "refresh": "M21 12 A9 9 0 1 1 18.36 5.64 L21 8 M21 3 L21 8 L16 8",
        "power": "M12 2 L12 12 M18.36 6.64 A9 9 0 1 1 5.64 6.64",
        "trash": "M3 6 L21 6 M19 6 L18 20 A2 2 0 0 1 16 22 L8 22 A2 2 0 0 1 6 20 L5 6 M8 6 L8 4 A2 2 0 0 1 10 2 L14 2 A2 2 0 0 1 16 4 L16 6",
        "external": "M15 3 L21 3 L21 9 M10 14 L21 3 M18 13 L18 19 A2 2 0 0 1 16 21 L5 21 A2 2 0 0 1 3 19 L3 8 A2 2 0 0 1 5 6 L11 6",
        "wifi": "M5 12.55 A11 11 0 0 1 19.08 12.55 M1.42 9 A16 16 0 0 1 22.58 9 M8.53 16.11 A6 6 0 0 1 15.47 16.11 M12 20 L12.01 20",
        "globe": "M12 22 A10 10 0 1 0 12 2 A10 10 0 1 0 12 22 M2 12 L22 12 M12 2 A15.3 15.3 0 0 1 12 22 A15.3 15.3 0 0 1 12 2",
        "monitor": "M4 3 L20 3 A2 2 0 0 1 22 5 L22 15 A2 2 0 0 1 20 17 L4 17 A2 2 0 0 1 2 15 L2 5 A2 2 0 0 1 4 3 Z M8 21 L16 21 M12 17 L12 21",
        "gamepad": "M6 11 L10 11 M8 9 L8 13 M15 12 L15.01 12 M18 10 L18.01 10 M17.32 5 L6.68 5 A4 4 0 0 0 2.7 8.59 L2.03 15.2 A3 3 0 0 0 7.5 17.22 L9 15 L15 15 L16.5 17.22 A3 3 0 0 0 21.97 15.2 L21.3 8.59 A4 4 0 0 0 17.32 5 Z",
        "user": "M19 21 L19 19 A4 4 0 0 0 15 15 L9 15 A4 4 0 0 0 5 19 L5 21 M12 11 A4 4 0 1 0 12 3 A4 4 0 1 0 12 11",
        "lock": "M5 11 L19 11 A2 2 0 0 1 21 13 L21 20 A2 2 0 0 1 19 22 L5 22 A2 2 0 0 1 3 20 L3 13 A2 2 0 0 1 5 11 Z M7 11 L7 7 A5 5 0 0 1 17 7 L17 11",
        "search": "M11 19 A8 8 0 1 0 11 3 A8 8 0 1 0 11 19 M21 21 L16.65 16.65",
        "mic": "M12 2 A3 3 0 0 0 9 5 L9 12 A3 3 0 0 0 15 12 L15 5 A3 3 0 0 0 12 2 Z M19 10 L19 12 A7 7 0 0 1 5 12 L5 10 M12 19 L12 22",
        "mic-off": "M2 2 L22 22 M18.89 13.23 A7 7 0 0 0 19 12 L19 10 M5 10 L5 12 A7 7 0 0 0 17 16.95 M15 9.34 L15 5 A3 3 0 0 0 9.12 4.13 M9 9 L9 12 A3 3 0 0 0 14.12 14.12 M12 19 L12 22",
        "wifi-off": "M12 20 L12.01 20 M8.5 16.43 A5 5 0 0 1 15.5 16.43 M5 12.86 A10 10 0 0 1 10.17 10.17 M19 12.86 A10 10 0 0 0 16.99 11.34 M2 8.82 A15 15 0 0 1 6.18 6.18 M22 8.82 A15 15 0 0 0 10.71 5.06 M2 2 L22 22",
        "play": "M7 4 L19 12 L7 20 Z",
        "eye-off": "M9.88 9.88 A3 3 0 1 0 14.12 14.12 M10.73 5.08 A10.43 10.43 0 0 1 12 5 C19 5 22 12 22 12 A13.16 13.16 0 0 1 20.32 14.68 M6.61 6.61 A13.53 13.53 0 0 0 2 12 C2 12 5 19 12 19 A9.74 9.74 0 0 0 17.39 17.39 M2 2 L22 22",
        "link": "M10 13 A5 5 0 0 0 17.54 13.54 L20.54 10.54 A5 5 0 0 0 13.47 3.47 L11.75 5.18 M14 11 A5 5 0 0 0 6.46 10.46 L3.46 13.46 A5 5 0 0 0 10.53 20.53 L12.24 18.82"
    })

    Shape {
        anchors.centerIn: parent
        width: 24
        height: 24
        scale: icon.size / 24
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: icon.color
            strokeWidth: icon.strokeWidth
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: icon.path }
        }
    }
}
