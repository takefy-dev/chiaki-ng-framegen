import QtQuick
import QtQuick.Controls

// Small neutral tag for bounded values ("SDR", "HDR", "Default"). Tones: neutral, accent,
// success, warning, danger. Shorter than buttons, never interactive.
Rectangle {
    id: chip
    property alias text: label.text
    property string tone: "neutral"
    implicitWidth: label.implicitWidth + 2 * Theme.space2
    implicitHeight: 22
    radius: Theme.radiusSmall
    color: tone === "accent" ? Theme.accentSoft
         : tone === "success" ? Theme.successSoft
         : tone === "warning" ? Theme.warningSoft
         : tone === "danger" ? Theme.dangerSoft
         : Theme.overlay
    Label {
        id: label
        anchors.centerIn: parent
        font.pixelSize: Theme.fontCaption
        font.weight: Font.Medium
        color: chip.tone === "accent" ? Theme.accentHover
             : chip.tone === "success" ? Theme.success
             : chip.tone === "warning" ? Theme.warning
             : chip.tone === "danger" ? Theme.danger
             : Theme.textSecondary
    }
}
