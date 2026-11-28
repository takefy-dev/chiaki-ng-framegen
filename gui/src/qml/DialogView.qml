import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import "controls" as C

Item {
    id: dialog
    property alias header: headerLabel.text
    property alias title: titleLabel.text
    property alias buttonText: okButton.text
    property alias buttonEnabled: okButton.enabled
    property alias buttonVisible: okButton.visible
    property alias buttonDestructive: okButton.destructive
    property Item restoreFocusItem
    default property Item mainItem: null

    signal accepted()
    signal rejected()

    function close() {
        root.closeDialog();
    }

    Keys.onEscapePressed: close()

    Keys.onMenuPressed: {
        if (okButton.enabled)
            okButton.clicked()
    }

    StackView.onDeactivating: {
        restoreFocusItem = Window.window.activeFocusItem;
    }

    StackView.onActivated: {
        if (!restoreFocusItem) {
            let item = mainItem.nextItemInFocusChain();
            if (item)
                item.forceActiveFocus(Qt.TabFocusReason);
        } else {
            restoreFocusItem.forceActiveFocus(Qt.TabFocusReason);
            restoreFocusItem = null;
        }
    }

    onMainItemChanged: {
        if (mainItem) {
            mainItem.parent = contentItem;
            mainItem.anchors.fill = contentItem;
        }
    }

    // Header: back on the left with the title next to it, the primary action on the right.
    ToolBar {
        id: toolBar
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
        }
        height: C.Theme.toolbarHeight
        background: Rectangle {
            color: C.Theme.surface
            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: 1
                color: C.Theme.border
            }
        }

        RowLayout {
            anchors {
                fill: parent
                leftMargin: C.Theme.space4
                rightMargin: C.Theme.space5
            }
            spacing: C.Theme.space3

            Button {
                id: backButton
                Layout.preferredWidth: 44
                Layout.preferredHeight: 44
                flat: true
                focusPolicy: Qt.NoFocus
                padding: 0
                Accessible.name: qsTr("Back")
                ToolTip.visible: hovered
                ToolTip.delay: 600
                ToolTip.text: qsTr("Back (Esc)")
                onClicked: {
                    dialog.rejected();
                    dialog.close();
                }
                contentItem: Item {
                    C.Icon {
                        anchors.centerIn: parent
                        name: "chevron-left"
                        size: 24
                        color: backButton.hovered ? C.Theme.text : C.Theme.textSecondary
                    }
                }
                background: Rectangle {
                    radius: C.Theme.radius
                    color: backButton.down ? C.Theme.overlay : backButton.hovered ? C.Theme.raised : "transparent"
                }
            }

            Label {
                id: titleLabel
                Layout.fillWidth: true
                elide: Text.ElideRight
                verticalAlignment: Qt.AlignVCenter
                font.pixelSize: C.Theme.fontHeading
                font.weight: Font.DemiBold
                font.letterSpacing: -0.3
                color: C.Theme.text
            }

            Label {
                id: headerLabel
                Layout.maximumWidth: toolBar.width * 0.4
                visible: text.length > 0
                horizontalAlignment: Qt.AlignRight
                verticalAlignment: Qt.AlignVCenter
                elide: Text.ElideRight
                font.pixelSize: C.Theme.fontSmall
                color: C.Theme.textTertiary
            }

            C.Button {
                id: okButton
                highlighted: true
                focusPolicy: Qt.NoFocus
                leftPadding: C.Theme.space4
                rightPadding: C.Theme.space5
                onClicked: dialog.accepted()
                icon.source: "qrc:/icons/options.svg"
                icon.width: 26
                icon.height: 26
            }
        }
    }

    Rectangle {
        anchors.fill: contentItem
        color: C.Theme.canvas
    }

    Item {
        id: contentItem
        anchors {
            top: toolBar.bottom
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }
    }
}
