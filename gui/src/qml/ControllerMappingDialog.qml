import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import org.streetpea.chiaking

import "controls" as C

DialogView {
    id: dialog
    property bool finalClosing: false
    property bool quitButtonMapping: true
    title: Chiaki.currentControllerType
    buttonText: qsTr("Save Mapping")
    buttonEnabled: Chiaki.controllerMappingAltered
    onAccepted: {
        Chiaki.controllerMappingApply();
        Chiaki.controllerMappingQuit();
    }
    Component.onDestruction: {
        if(Chiaki.controllerMappingInProgress)
        {
            finalClosing = true;
            Chiaki.controllerMappingButtonQuit();
            Chiaki.controllerMappingQuit();
        }  
    }

    Item {
        C.SettingsPage {
            anchors.fill: parent
            maxWidth: 1240

            C.Section {
                title: qsTr("Button mapping")
                description: qsTr("Each DualSense button can take up to two buttons from your controller. Select a slot, then press the button to assign.")

                Item {
                    id: mappingCard
                    Layout.fillWidth: true
                    implicitHeight: mappingGrid.implicitHeight + 2 * C.Theme.space2

                    // Hairlines between grid rows (all rows have the same height).
                    Repeater {
                        model: Math.max(0, Math.ceil((chiakiButtons.count + 1) / 3) - 1)
                        Rectangle {
                            x: C.Theme.space5
                            y: mappingGrid.y + (index + 1) * mappingGrid.cellHeight
                            width: mappingCard.width - 2 * C.Theme.space5
                            height: 1
                            color: C.Theme.border
                        }
                    }

                    // The mapping currently waiting for a button press.
                    Rectangle {
                        property Item cell: buttonDialog.visible ? chiakiButtons.itemAt(buttonDialog.mappingIndex) : null
                        visible: cell !== null
                        x: mappingGrid.x + (cell ? cell.x : 0) - C.Theme.space3
                        y: mappingGrid.y + (cell ? cell.y : 0) + C.Theme.space1
                        width: (cell ? cell.width : 0) + 2 * C.Theme.space3
                        height: (cell ? cell.height : 0) - 2 * C.Theme.space1
                        radius: C.Theme.radius
                        color: C.Theme.accentSoft
                    }

                    // Controller Mapping
                    GridLayout {
                        id: mappingGrid
                        readonly property int cellHeight: 64
                        anchors {
                            top: parent.top
                            left: parent.left
                            right: parent.right
                            topMargin: C.Theme.space2
                            leftMargin: C.Theme.space5
                            rightMargin: C.Theme.space5
                        }
                        columns: 3
                        rowSpacing: 0
                        columnSpacing: C.Theme.space6
                        uniformCellWidths: true

                        CheckBox {
                            id: analogStickMapping
                            property bool firstInFocusChain: true
                            property bool lastInFocusChain: false
                            Layout.fillWidth: true
                            Layout.preferredHeight: mappingGrid.cellHeight
                            font.pixelSize: C.Theme.fontBody
                            text: qsTr("Map sticks and L2/R2")
                            checked: Chiaki.enableAnalogStickMapping
                            onToggled: Chiaki.enableAnalogStickMapping = checked
                            Keys.onPressed: (event) => {
                                switch (event.key) {
                                case Qt.Key_Down:
                                    if (!lastInFocusChain) {
                                        let item = nextItemInFocusChain();
                                        if (item)
                                            item.forceActiveFocus(Qt.TabFocusReason);
                                        for(var i = 0; i < 5; i++)
                                        {
                                            let item2 = item.nextItemInFocusChain();
                                            if (item)
                                            {
                                                item.forceActiveFocus(Qt.TabFocusReason);
                                                item = item2;
                                            }
                                        }
                                        event.accepted = true;
                                    }
                                    break;
                                case Qt.Key_Right:
                                    if (!lastInFocusChain) {
                                        let item = nextItemInFocusChain();
                                        if (item)
                                            item.forceActiveFocus(Qt.TabFocusReason);
                                        event.accepted = true;
                                    }
                                    break;
                                case Qt.Key_Return:
                                    if (visualFocus) {
                                        toggle();
                                        toggled();
                                    }
                                    event.accepted = true;
                                    break;
                                }
                            }
                        }

                        Repeater {
                            activeFocusOnTab: true
                            id: chiakiButtons
                            model: Chiaki.currentControllerMapping
                            RowLayout {
                                Layout.fillWidth: true
                                Layout.preferredHeight: mappingGrid.cellHeight
                                spacing: C.Theme.space2

                                Label {
                                    Layout.fillWidth: true
                                    text: modelData.buttonName
                                    elide: Text.ElideRight
                                    font.pixelSize: C.Theme.fontBody
                                    color: C.Theme.text
                                }

                                // Plain Button (not C.Button): its own Keys handler below moves focus across the
                                // grid, and C.Button's Up/Down handling would run as well.
                                Button {
                                    id: primaryButton
                                    property bool firstInFocusChain: false
                                    property bool lastInFocusChain: false
                                    readonly property bool capturing: buttonDialog.visible && buttonDialog.mappingIndex == index && buttonDialog.buttonIndex == 0
                                    Layout.preferredWidth: 112
                                    Layout.preferredHeight: C.Theme.controlHeight
                                    topInset: 0
                                    bottomInset: 0
                                    leftPadding: C.Theme.space2
                                    rightPadding: C.Theme.space2
                                    font.pixelSize: C.Theme.fontSmall
                                    font.weight: Font.Medium
                                    font.capitalization: Font.MixedCase
                                    text: {
                                        if(modelData.physicalButton.length > 0)
                                            modelData.physicalButton[0]
                                    }
                                    contentItem: Label {
                                        text: primaryButton.text ? primaryButton.text : (primaryButton.capturing ? qsTr("Press…") : "—")
                                        font: primaryButton.font
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                        elide: Text.ElideRight
                                        color: primaryButton.text ? C.Theme.text : C.Theme.textTertiary
                                    }
                                    background: Rectangle {
                                        radius: C.Theme.radius
                                        color: primaryButton.down ? C.Theme.hover : primaryButton.hovered ? C.Theme.overlay : C.Theme.raised
                                        border.width: primaryButton.visualFocus || primaryButton.capturing ? 2 : 1
                                        border.color: primaryButton.visualFocus || primaryButton.capturing ? C.Theme.accent : C.Theme.border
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
                                            case Qt.Key_Left:
                                                if (!firstInFocusChain && (((index + 1)% 3) != 0)) {
                                                    let item = nextItemInFocusChain(false);
                                                    if (item)
                                                        item.forceActiveFocus(Qt.TabFocusReason);
                                                    event.accepted = true;
                                                }
                                                break;
                                            case Qt.Key_Right:
                                                if (!lastInFocusChain) {
                                                    let item = nextItemInFocusChain();
                                                    if (item)
                                                        item.forceActiveFocus(Qt.TabFocusReason);
                                                    event.accepted = true;
                                                }
                                                break;
                                            case Qt.Key_Up:
                                                if (!firstInFocusChain && index > 1)
                                                {
                                                    let item = nextItemInFocusChain(false);
                                                    if (item)
                                                        item.forceActiveFocus(Qt.TabFocusReason);
                                                    let count = index == 2 ? 5 : 6;
                                                    for(var i = 0; i < count; i++)
                                                    {
                                                        let item2 = item.nextItemInFocusChain(false);
                                                        if (item)
                                                        {
                                                            item.forceActiveFocus(Qt.TabFocusReason);
                                                            item = item2;
                                                        }
                                                    }
                                                    event.accepted = true;
                                                }
                                                break;
                                            case Qt.Key_Down:
                                                if (!lastInFocusChain && index < (chiakiButtons.count - 3)) {
                                                    let item = nextItemInFocusChain();
                                                    if (item)
                                                        item.forceActiveFocus(Qt.TabFocusReason);
                                                    for(var i = 0; i < 6; i++)
                                                    {
                                                        let item2 = item.nextItemInFocusChain();
                                                        if (item)
                                                        {
                                                            item.forceActiveFocus(Qt.TabFocusReason);
                                                            item = item2;
                                                        }
                                                    }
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
                                    onClicked: {
                                        buttonDialog.show({
                                            value: modelData.buttonValue,
                                            buttonIndex: 0,
                                            mappingIndex: index,
                                        });
                                    }
                                }

                                // Plain Button (not C.Button): its own Keys handler below moves focus across the
                                // grid, and C.Button's Up/Down handling would run as well.
                                Button {
                                    id: secondaryButton
                                    property bool firstInFocusChain: false
                                    property bool lastInFocusChain: index == (chiakiButtons.count - 1)
                                    readonly property bool capturing: buttonDialog.visible && buttonDialog.mappingIndex == index && buttonDialog.buttonIndex == 1
                                    Layout.preferredWidth: 112
                                    Layout.preferredHeight: C.Theme.controlHeight
                                    topInset: 0
                                    bottomInset: 0
                                    leftPadding: C.Theme.space2
                                    rightPadding: C.Theme.space2
                                    font.pixelSize: C.Theme.fontSmall
                                    font.weight: Font.Medium
                                    font.capitalization: Font.MixedCase
                                    text: {
                                        if(modelData.physicalButton.length > 1)
                                            modelData.physicalButton[1]
                                    }
                                    contentItem: Label {
                                        text: secondaryButton.text ? secondaryButton.text : (secondaryButton.capturing ? qsTr("Press…") : "—")
                                        font: secondaryButton.font
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                        elide: Text.ElideRight
                                        color: secondaryButton.text ? C.Theme.text : C.Theme.textTertiary
                                    }
                                    background: Rectangle {
                                        radius: C.Theme.radius
                                        color: secondaryButton.down ? C.Theme.hover : secondaryButton.hovered ? C.Theme.overlay : C.Theme.raised
                                        border.width: secondaryButton.visualFocus || secondaryButton.capturing ? 2 : 1
                                        border.color: secondaryButton.visualFocus || secondaryButton.capturing ? C.Theme.accent : C.Theme.border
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
                                            case Qt.Key_Left:
                                                if (!firstInFocusChain) {
                                                    let item = nextItemInFocusChain(false);
                                                    if (item)
                                                        item.forceActiveFocus(Qt.TabFocusReason);
                                                    event.accepted = true;
                                                }
                                                break;
                                            case Qt.Key_Right:
                                                if  (!lastInFocusChain && ((index - 1) % 3) != 0) {
                                                    let item = nextItemInFocusChain();
                                                    if (item)
                                                        item.forceActiveFocus(Qt.TabFocusReason);
                                                    event.accepted = true;
                                                }
                                                break;
                                            case Qt.Key_Up:
                                                if (!firstInFocusChain && index > 1) {
                                                    let item = nextItemInFocusChain(false);
                                                    if (item)
                                                        item.forceActiveFocus(Qt.TabFocusReason);
                                                    for(var i = 0; i < 6; i++)
                                                    {
                                                        let item2 = item.nextItemInFocusChain(false);
                                                        if (item)
                                                        {
                                                            item.forceActiveFocus(Qt.TabFocusReason);
                                                            item = item2;
                                                        }
                                                    }
                                                    event.accepted = true;
                                                }
                                                break;
                                            case Qt.Key_Down:
                                                if (!lastInFocusChain && index < (chiakiButtons.count - 3)) {
                                                    let item = nextItemInFocusChain();
                                                    if (item)
                                                        item.forceActiveFocus(Qt.TabFocusReason);
                                                    for(var i = 0; i < 6; i++)
                                                    {
                                                        let item2 = item.nextItemInFocusChain();
                                                        if (item)
                                                        {
                                                            item.forceActiveFocus(Qt.TabFocusReason);
                                                            item = item2;
                                                        }
                                                    }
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
                                    onClicked: {
                                        buttonDialog.show({
                                            value: modelData.buttonValue,
                                            buttonIndex: 1,
                                            mappingIndex: index,
                                        });
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        Dialog {
            id: buttonDialog
            property int buttonValue
            property int buttonIndex
            property int mappingIndex
            property bool resetFocus: true
            focus: false
            parent: Overlay.overlay
            x: Math.round((root.width - width) / 2)
            y: Math.round((root.height - height) / 2)
            width: Math.min(560, root.width - 2 * C.Theme.space6)
            title: Chiaki.currentControllerMapping[mappingIndex] ? qsTr("Assign %1").arg(Chiaki.currentControllerMapping[mappingIndex].buttonName) : qsTr("Assign button")
            modal: true
            standardButtons: Dialog.Close
            closePolicy: Popup.CloseOnPressOutside
            onOpened: {
                Chiaki.controllerMappingSelectButton();
                buttonLabel.forceActiveFocus((Qt.TabFocusReason));
            }
            onClosed: {
                if(quitButtonMapping)
                    Chiaki.controllerMappingButtonQuit();
                else
                    quitButtonMapping = true;
                if(resetFocus)
                {
                    let item = chiakiButtons.itemAt(mappingIndex)
                    if(item)
                    {
                        let item2 = item.children[buttonIndex + 1];
                        if(item2)
                            item2.forceActiveFocus(Qt.TabFocusReason);
                    }
                }
                else
                    resetFocus = true;
                buttonLabel.focus = false;
                focus = false;
            }
            Material.roundedScale: Material.MediumScale
            padding: C.Theme.space5
            topPadding: C.Theme.space4
            bottomPadding: C.Theme.space2
            background: Rectangle {
                color: C.Theme.raised
                radius: C.Theme.radiusLarge
                border.width: 1
                border.color: C.Theme.borderStrong
            }
            Overlay.modal: Rectangle {
                color: Qt.rgba(C.Theme.canvas.r, C.Theme.canvas.g, C.Theme.canvas.b, 0.72)
            }
            header: Item {
                implicitHeight: buttonDialogHeader.implicitHeight + C.Theme.space5
                RowLayout {
                    id: buttonDialogHeader
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: C.Theme.space5; rightMargin: C.Theme.space5 }
                    spacing: C.Theme.space3
                    Label {
                        Layout.fillWidth: true
                        text: buttonDialog.title
                        wrapMode: Text.Wrap
                        font.pixelSize: C.Theme.fontTitle
                        font.weight: Font.DemiBold
                        color: C.Theme.text
                    }
                }
            }
            footer: DialogButtonBox {
                alignment: Qt.AlignRight
                padding: C.Theme.space3
                background: null
            }

            function show(opts) {
                buttonValue = opts.value;
                buttonIndex = opts.buttonIndex;
                mappingIndex = opts.mappingIndex;
                open();
            }

            Label {
                width: buttonDialog.availableWidth
                id: buttonLabel
                text: qsTr("Press the button on your %1 that should act as this DualSense button, or close to cancel.").arg(Chiaki.currentControllerType)
                wrapMode: Text.Wrap
                font.pixelSize: C.Theme.fontBody
                color: C.Theme.textSecondary
            }
        }

        Connections {
            target: Chiaki

            function onControllerMappingInProgressChanged()
            {
                if(!Chiaki.controllerMappingInProgress && !finalClosing)
                    dialog.close();
            }

            function onControllerMappingButtonSelected(pressedButton, chiaki_button_value, chiaki_button_name)
            {
                Chiaki.updateButton(buttonDialog.buttonValue, pressedButton, buttonDialog.buttonIndex);
                quitButtonMapping = false;
                buttonDialog.close();
            }
        }
    }
}
