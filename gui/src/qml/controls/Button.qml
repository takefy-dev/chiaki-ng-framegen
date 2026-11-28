import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Controls.impl

// Buttons by importance: flat (ghost) → default (light fill) → highlighted (solid accent).
// Set `destructive: true` for actions that delete or reset data (semantic red).
// Keyboard and gamepad focus shows as an accent ring, so it is visible from the couch.
Button {
    id: control
    property bool firstInFocusChain: false
    property bool lastInFocusChain: false
    property bool sendOutput: false
    property bool destructive: false

    implicitHeight: Math.max(Theme.controlHeight, implicitContentHeight + topPadding + bottomPadding)
    leftPadding: Theme.space4
    rightPadding: Theme.space4
    topPadding: Theme.space2
    bottomPadding: Theme.space2
    font.pixelSize: Theme.fontBody
    font.weight: Font.Medium
    font.capitalization: Font.MixedCase
    Material.roundedScale: Material.SmallScale
    topInset: 0
    bottomInset: 0

    readonly property color fillColor: {
        if (!enabled)
            return flat ? "transparent" : Theme.raised;
        if (highlighted)
            return destructive ? Theme.danger : (down ? Qt.darker(Theme.accent, 1.15) : hovered ? Theme.accentHover : Theme.accent);
        if (flat)
            return down ? Theme.overlay : (hovered || visualFocus) ? Theme.raised : "transparent";
        return down ? Theme.hover : hovered ? Theme.overlay : Theme.raised;
    }
    readonly property color labelColor: {
        if (!enabled)
            return Theme.textTertiary;
        if (highlighted)
            return destructive ? "#ffffff" : Theme.textOnAccent;
        if (destructive)
            return Theme.danger;
        return Theme.text;
    }

    icon.color: labelColor
    icon.width: 20
    icon.height: 20

    contentItem: IconLabel {
        spacing: Theme.space2
        mirrored: control.mirrored
        display: control.display
        icon: control.icon
        text: control.text
        font: control.font
        color: control.labelColor
    }

    background: Rectangle {
        implicitWidth: 64
        implicitHeight: Theme.controlHeight
        radius: Theme.radius
        color: control.fillColor
        border.width: control.visualFocus ? 2 : (control.flat || control.highlighted ? 0 : 1)
        // On a solid accent fill an accent ring would vanish, so focused primary buttons get a light ring.
        border.color: control.visualFocus ? (control.highlighted ? Theme.text : Theme.accent) : Theme.border
        Behavior on color { ColorAnimation { duration: Theme.animFast } }
    }

    Component.onDestruction: {
        if (visualFocus) {
            let item = nextItemInFocusChain();
            if (item)
                item.forceActiveFocus(Qt.TabFocusReason);
        }
    }

    Keys.onPressed: (event) => {
        switch (event.key) {
        case Qt.Key_Up:
            if (!firstInFocusChain) {
                let item = nextItemInFocusChain(false);
                if (item)
                    item.forceActiveFocus(Qt.TabFocusReason);
                if(!sendOutput)
                    event.accepted = true;
            }
            break;
        case Qt.Key_Down:
            if (!lastInFocusChain) {
                let item = nextItemInFocusChain();
                if (item)
                    item.forceActiveFocus(Qt.TabFocusReason);
                if(!sendOutput)
                    event.accepted = true;
            }
            break;
        case Qt.Key_Return:
            if (visualFocus) {
                clicked();
            }
            event.accepted = true;
            break;
        }
    }
}
