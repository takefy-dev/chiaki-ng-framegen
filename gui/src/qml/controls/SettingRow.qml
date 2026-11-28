import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

// One setting: a title and short description on the left, the control on the right.
// Give `modified` (value differs from default) plus `defaultText`, and handle `reset()`, to show
// "Default: …" and a Reset action only when the value was changed. Set `stacked: true` for
// wide controls (lists, long sliders) that should sit under the text.
Item {
    id: row
    default property alias control: slot.data
    property string title
    property string description
    property bool modified: false
    property string defaultText
    property bool resettable: true
    property bool stacked: false
    property bool showDivider: y > 0
    signal reset()

    Layout.fillWidth: true
    implicitHeight: body.implicitHeight + 2 * Theme.space4

    Rectangle {
        anchors { left: parent.left; right: parent.right; top: parent.top; leftMargin: Theme.space5; rightMargin: Theme.space5 }
        height: 1
        color: Theme.border
        visible: row.showDivider
    }

    GridLayout {
        id: body
        anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
            leftMargin: Theme.space5
            rightMargin: Theme.space5
        }
        columns: row.stacked ? 1 : 2
        rowSpacing: Theme.space3
        columnSpacing: Theme.space5

        ColumnLayout {
            Layout.fillWidth: true
            Layout.minimumWidth: 160
            spacing: 2
            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.space2
                Rectangle {
                    implicitWidth: 6
                    implicitHeight: 6
                    radius: 3
                    color: Theme.accent
                    visible: row.modified
                }
                Label {
                    Layout.fillWidth: true
                    text: row.title
                    font.pixelSize: Theme.fontBody
                    font.weight: Font.Medium
                    color: row.enabled ? Theme.text : Theme.textTertiary
                    wrapMode: Text.Wrap
                }
            }
            Label {
                Layout.fillWidth: true
                text: row.description
                visible: text.length > 0
                font.pixelSize: Theme.fontSmall
                color: Theme.textSecondary
                wrapMode: Text.Wrap
                lineHeight: 1.15
            }
            RowLayout {
                visible: row.modified && (row.defaultText.length > 0 || row.resettable)
                spacing: Theme.space2
                Layout.topMargin: 2
                Label {
                    text: qsTr("Default: %1").arg(row.defaultText)
                    visible: row.defaultText.length > 0
                    font.pixelSize: Theme.fontCaption
                    color: Theme.textTertiary
                }
                Label {
                    id: resetLink
                    text: qsTr("Reset")
                    visible: row.resettable
                    font.pixelSize: Theme.fontCaption
                    font.weight: Font.Medium
                    color: resetArea.containsMouse ? Theme.accentHover : Theme.accent
                    MouseArea {
                        id: resetArea
                        anchors.fill: parent
                        anchors.margins: -6
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: row.reset()
                    }
                }
            }
        }

        RowLayout {
            id: slot
            Layout.alignment: row.stacked ? Qt.AlignLeft : (Qt.AlignRight | Qt.AlignVCenter)
            Layout.fillWidth: row.stacked
            spacing: Theme.space3
        }
    }
}
