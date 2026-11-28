import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material
import "controls" as C

import org.streetpea.chiaking

Dialog {
    id: dialog
    property alias text: label.text
    property var remotePlay
    property var callback
    property bool newDialogOpen: false
    property Item restoreFocusItem
    parent: Overlay.overlay
    x: Math.round((root.width - width) / 2)
    y: Math.round((root.height - height) / 2)
    modal: true
    width: Math.min(680, root.width - 2 * C.Theme.space6)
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
    onRejected: {
        if(dialog.remotePlay)
            Chiaki.settings.remotePlayAsk = false;
        else
            Chiaki.settings.addSteamShortcutAsk = false;
    }
    onClosed: {
        if(newDialogOpen)
            return;
        restoreFocus();
        if(!remotePlay && Chiaki.settings.remotePlayAsk)
        {
            if(!Chiaki.settings.psnRefreshToken || !Chiaki.settings.psnAuthToken || !Chiaki.settings.psnAuthTokenExpiry || !Chiaki.settings.psnAccountId)
                root.showRemindDialog(qsTr("Remote Play via PSN"), qsTr("Would you like to connect to PSN?\nThis enables:\n- Automatic registration\n- Playing outside of your home network without port forwarding?") + "\n\n" + qsTr("(Note: If you select no now and want to do this later, go to the Config section of the settings.)"), true, () => root.showPSNTokenDialog(false));
            else
                Chiaki.settings.remotePlayAsk = false;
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
            Keys.onYesPressed: dialog.close()
        }

        RowLayout {
            Layout.alignment: Qt.AlignRight
            spacing: C.Theme.space2

            C.Button {
                text: qsTr("Yes")
                highlighted: true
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

            C.Button {
                text: qsTr("Remind me later")
                flat: true
                onClicked: dialog.close()
                icon.source: root.controllerButton("pyramid")
                icon.color: "transparent"
                icon.width: 24
                icon.height: 24
            }
        }
    }
}
