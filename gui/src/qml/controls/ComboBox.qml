import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

// Dropdown with a calm surface, a chevron, and a list where the current choice carries a check.
// A trailing "(…)" in an option ("sRGB (SDR)", "Hardware (Default)") is shown as a neutral
// chip instead of inline text. `recommendedIndex` marks one option with a "Recommended" chip.
ComboBox {
    id: control
    property bool firstInFocusChain: false
    property bool lastInFocusChain: false
    property int recommendedIndex: -1
    property bool splitSuffix: true
    implicitContentWidthPolicy: ComboBox.WidestText
    implicitHeight: Theme.controlHeight
    font.pixelSize: Theme.fontBody

    function nameOf(text) {
        if (!splitSuffix || !text) return text || "";
        const m = text.match(/^(.*\S)\s*\(([^()]+)\)$/);
        return m ? m[1] : text;
    }
    function tagOf(text) {
        if (!splitSuffix || !text) return "";
        const m = text.match(/^(.*\S)\s*\(([^()]+)\)$/);
        return m ? m[2] : "";
    }

    leftPadding: Theme.space4
    rightPadding: Theme.space4 + 24

    contentItem: RowLayout {
        spacing: Theme.space2
        Label {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            text: control.nameOf(control.displayText)
            font: control.font
            color: control.enabled ? Theme.text : Theme.textTertiary
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
        }
        Chip {
            text: control.tagOf(control.displayText)
            visible: text.length > 0
        }
    }

    indicator: Icon {
        x: control.width - width - Theme.space3
        y: (control.height - height) / 2
        name: control.popup.visible ? "chevron-up" : "chevron-down"
        size: 18
        color: Theme.textSecondary
    }

    background: Rectangle {
        implicitWidth: 200
        implicitHeight: Theme.controlHeight
        radius: Theme.radius
        color: control.hovered && control.enabled ? Theme.overlay : Theme.raised
        border.width: control.visualFocus || control.popup.visible ? 2 : 1
        border.color: control.visualFocus || control.popup.visible ? Theme.accent : Theme.border
        Behavior on color { ColorAnimation { duration: Theme.animFast } }
    }

    delegate: ItemDelegate {
        id: option
        required property int index
        width: ListView.view ? ListView.view.width : control.width
        height: 40
        highlighted: control.highlightedIndex === index
        leftPadding: Theme.space3
        rightPadding: Theme.space3
        readonly property string fullText: control.textAt(index)
        readonly property bool current: control.currentIndex === index
        contentItem: RowLayout {
            spacing: Theme.space2
            Label {
                Layout.fillWidth: true
                text: control.nameOf(option.fullText)
                font.pixelSize: Theme.fontBody - 1
                color: option.current ? Theme.text : Theme.textSecondary
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
            }
            Chip {
                text: qsTr("Recommended")
                tone: "accent"
                visible: option.index === control.recommendedIndex
            }
            Chip {
                text: control.tagOf(option.fullText)
                visible: text.length > 0
            }
            Item {
                implicitWidth: 18
                implicitHeight: 18
                Icon {
                    anchors.centerIn: parent
                    name: "check"
                    size: 18
                    color: Theme.accent
                    visible: option.current
                }
            }
        }
        background: Rectangle {
            radius: Theme.radiusSmall
            color: option.highlighted || option.hovered ? Theme.hover : "transparent"
        }
    }

    popup: Popup {
        y: control.height + Theme.space1
        width: Math.max(control.width, 320)
        implicitHeight: Math.min(contentItem.implicitHeight + topPadding + bottomPadding,
                                 control.Window.height ? control.Window.height * 0.6 : 480)
        padding: Theme.space1 + 2
        Material.elevation: 0
        enter: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.animFast; easing.type: Easing.OutCubic } }
        exit: Transition { NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Theme.animFast; easing.type: Easing.InCubic } }
        contentItem: ListView {
            clip: true
            implicitHeight: contentHeight
            model: control.popup.visible ? control.delegateModel : null
            currentIndex: control.highlightedIndex
            spacing: 2
            boundsBehavior: Flickable.StopAtBounds
            highlightMoveDuration: 0
            ScrollIndicator.vertical: ScrollIndicator { }
        }
        background: Rectangle {
            radius: Theme.radiusLarge
            color: Theme.raised
            border.width: 1
            border.color: Theme.borderStrong
        }
    }

    Keys.onPressed: (event) => {
        switch (event.key) {
        case Qt.Key_Up:
            if (!popup.visible) {
                let item = nextItemInFocusChain(false);
                if (!firstInFocusChain && item)
                    item.forceActiveFocus(Qt.TabFocusReason);
                event.accepted = true;
            }
            break;
        case Qt.Key_Down:
            if (!popup.visible) {
                let item = nextItemInFocusChain();
                if (!lastInFocusChain && item)
                    item.forceActiveFocus(Qt.TabFocusReason);
                event.accepted = true;
            }
            break;
        case Qt.Key_Return:
            if (popup.visible) {
                activated(highlightedIndex);
                popup.close();
            } else {
                popup.open();
            }
            event.accepted = true;
            break;
        }
    }

    Keys.onReleased: (event) => {
        if (event.key == Qt.Key_Return)
            event.accepted = true;
    }
}
