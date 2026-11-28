import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material
import "controls" as C

Dialog {
    id: dialog
    property alias text: label.text
    property var callback
    property var rejectCallback
    property bool newDialogOpen: false
    property Item restoreFocusItem
    // Quitting and deleting can't be undone from here, so their confirm button is red.
    readonly property bool destructive: title === qsTr("Quit") || title === qsTr("Delete Console")
    parent: Overlay.overlay
    x: Math.round((root.width - width) / 2)
    y: Math.round((root.height - height) / 2)
    modal: true
    width: Math.min(560, root.width - 2 * C.Theme.space6)
    padding: C.Theme.space5
    topPadding: C.Theme.space3
    bottomPadding: C.Theme.space5

    background: Rectangle {
        color: C.Theme.raised
        radius: C.Theme.radiusLarge
        border.width: 1
        border.color: C.Theme.borderStrong
    }

    Overlay.modal: Rectangle {
        color: Qt.rgba(C.Theme.canvas.r, C.Theme.canvas.g, C.Theme.canvas.b, 0.72)
    }

    header: Label {
        text: dialog.title
        leftPadding: C.Theme.space5
        rightPadding: C.Theme.space5
        topPadding: C.Theme.space5
        wrapMode: Text.WordWrap
        font.pixelSize: C.Theme.fontTitle
        font.weight: Font.DemiBold
        color: C.Theme.text
    }
    onOpened: label.forceActiveFocus(Qt.TabFocusReason)
    onAccepted: {
        newDialogOpen = true;
        restoreFocus();
        callback();
    }
    onClosed: if(!newDialogOpen) { restoreFocus() }

    onRejected: {
        if(rejectCallback)
        {
            newDialogOpen = true;
            restoreFocus();
            rejectCallback();
        }
    }

    function restoreFocus() {
        if (restoreFocusItem)
            restoreFocusItem.forceActiveFocus(Qt.TabFocusReason);
        label.focus = false;
    }

    Component.onCompleted: {
        // Qt 6.6: Workaround dialog background becoming immediately transparent during close animation
        header.background = null;
    }

    ColumnLayout {
        width: dialog.availableWidth
        spacing: C.Theme.space5

        Label {
            id: label
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            lineHeight: 1.15
            font.pixelSize: C.Theme.fontBody
            color: C.Theme.textSecondary
            Keys.onEscapePressed: dialog.reject()
            Keys.onReturnPressed: dialog.accept()
        }

        RowLayout {
            Layout.alignment: Qt.AlignRight
            spacing: C.Theme.space2

            C.Button {
                text: qsTr("Yes")
                highlighted: true
                destructive: dialog.destructive
                onClicked: dialog.accept()
                icon.source: root.controllerButton("cross")
                icon.color: "transparent"
                icon.width: 24
                icon.height: 24
            }

            C.Button {
                text: qsTr("No")
                onClicked: dialog.reject()
                icon.source: root.controllerButton("moon")
                icon.color: "transparent"
                icon.width: 24
                icon.height: 24
            }
        }
    }
}
