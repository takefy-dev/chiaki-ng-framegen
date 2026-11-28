import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

// A titled group of settings: the title and an optional one-line description sit above a card,
// and the rows inside the card are separated by hairlines (SettingRow draws them).
ColumnLayout {
    id: section
    default property alias rows: card.data
    property string title
    property string description
    property alias cardVisible: cardFrame.visible
    Layout.fillWidth: true
    spacing: Theme.space3

    ColumnLayout {
        Layout.fillWidth: true
        Layout.leftMargin: Theme.space1
        spacing: Theme.space1
        visible: section.title.length > 0 || section.description.length > 0
        Label {
            Layout.fillWidth: true
            text: section.title
            visible: text.length > 0
            font.pixelSize: Theme.fontSmall
            font.weight: Font.DemiBold
            font.letterSpacing: 0.4
            font.capitalization: Font.AllUppercase
            color: Theme.textSecondary
        }
        Label {
            Layout.fillWidth: true
            text: section.description
            visible: text.length > 0
            wrapMode: Text.Wrap
            font.pixelSize: Theme.fontSmall
            color: Theme.textTertiary
        }
    }

    Rectangle {
        id: cardFrame
        Layout.fillWidth: true
        implicitHeight: card.implicitHeight
        radius: Theme.radiusLarge
        color: Theme.surface
        border.width: 1
        border.color: Theme.border
        ColumnLayout {
            id: card
            anchors { left: parent.left; right: parent.right; top: parent.top }
            spacing: 0
        }
    }
}
