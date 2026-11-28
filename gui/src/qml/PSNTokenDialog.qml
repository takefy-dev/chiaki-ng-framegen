import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import org.streetpea.chiaking

import "controls" as C

DialogView {
    id: dialog
    property var psnurl
    property var expired
    property bool closing: false
    title: {
        if(expired)
            qsTr("Reconnect to PSN")
        else
            qsTr("Connect to PSN")
    }
    header: expired ? qsTr("Your PSN sign-in expired") : ""
    buttonText: qsTr("Connect")
    buttonEnabled: url.text.trim()
    buttonVisible: false
    onAccepted: {
        logDialog.open()
        Chiaki.initPsnAuth(url.text.trim(), function(msg, ok, done) {
            if(ok)
                Chiaki.settings.remotePlayAsk = false;
            if (!done)
                logArea.text += msg + "\n";
            else
            {
                logArea.text += msg + "\n";
                logDialog.standardButtons = Dialog.Close;
            }
        });
    }
    StackView.onActivated: {
        Chiaki.settings.remotePlayAsk = true;
        nativeTokenForm.visible = true;
        nativeTokenForm.forceActiveFocus(Qt.TabFocusReason);
        if(Qt.platform.os == "linux" || Qt.platform.os == "osx")
            extBrowserButton.clicked();
    }
    function close() {
        if(webView.web)
        {
            dialog.closing = true;
            if(Chiaki.settings.remotePlayAsk)
                reloadTimer.start();
            else
                cacheClearTimer.start();
        }
        else
            root.closeDialog();
    }

    // One numbered step of the browser sign-in flow. Steps sit in one card, split by hairlines.
    component Step: Item {
        id: step
        property int number
        property string title
        property string description
        default property alias content: stepSlot.data
        Layout.fillWidth: true
        implicitHeight: stepBody.implicitHeight + 2 * C.Theme.space4

        Rectangle {
            anchors { left: parent.left; right: parent.right; top: parent.top; leftMargin: C.Theme.space5; rightMargin: C.Theme.space5 }
            height: 1
            color: C.Theme.border
            visible: step.y > 0
        }

        RowLayout {
            id: stepBody
            anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; leftMargin: C.Theme.space5; rightMargin: C.Theme.space5 }
            spacing: C.Theme.space4

            Rectangle {
                Layout.alignment: Qt.AlignTop
                implicitWidth: 28
                implicitHeight: 28
                radius: 14
                color: C.Theme.overlay
                border.width: 1
                border.color: C.Theme.borderStrong
                Label {
                    anchors.centerIn: parent
                    text: step.number
                    font.pixelSize: C.Theme.fontSmall
                    font.weight: Font.DemiBold
                    font.features: { "tnum": 1 }
                    color: C.Theme.text
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                Label {
                    Layout.fillWidth: true
                    Layout.minimumHeight: 28
                    verticalAlignment: Text.AlignVCenter
                    text: step.title
                    font.pixelSize: C.Theme.fontBody
                    font.weight: Font.Medium
                    color: C.Theme.text
                    wrapMode: Text.Wrap
                }
                Label {
                    Layout.fillWidth: true
                    text: step.description
                    visible: text.length > 0
                    font.pixelSize: C.Theme.fontSmall
                    color: C.Theme.textSecondary
                    wrapMode: Text.Wrap
                    lineHeight: 1.15
                }
                RowLayout {
                    id: stepSlot
                    Layout.fillWidth: true
                    Layout.topMargin: C.Theme.space3
                    visible: children.length > 0
                    spacing: C.Theme.space3
                }
            }
        }
    }

    // In-field hint. Material's own placeholder floats onto the border when the field is
    // focused, so the hint is drawn here and simply hides once there is text.
    component FieldHint: Label {
        anchors.fill: parent
        leftPadding: C.Theme.space4
        rightPadding: C.Theme.space4
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        font.pixelSize: C.Theme.fontBody
        color: C.Theme.textTertiary
        visible: parent.length === 0
    }

    Item {
        Item {
            id: nativeTokenForm
            Keys.onPressed: (event) => {
                if (event.modifiers)
                    return;
                switch (event.key) {
                case Qt.Key_PageUp:
                    reloadButton.clicked();
                    event.accepted = true;
                    break;
                case Qt.Key_PageDown:
                    extBrowserButton.clicked();
                    event.accepted = true;
                    break;
                }
            }
            anchors.fill: parent
            visible: false
            ToolBar {
                id: psnTokenToolbar
                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                }
                height: 64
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
                        rightMargin: C.Theme.space4
                    }
                    spacing: C.Theme.space4
                    C.Button {
                        id: reloadButton
                        flat: true
                        text: qsTr("Reload and clear cookies")
                        icon.source: "qrc:/icons/l1.svg"
                        icon.color: "transparent"
                        icon.width: 28
                        icon.height: 28
                        onClicked: reloadTimer.start()
                        focusPolicy: Qt.NoFocus
                    }
                    ProgressBar {
                        id: browserProgresss
                        Layout.fillWidth: true
                        Layout.maximumWidth: 360
                        Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                        from: 0
                        to: 100
                        value: webView.web.loadProgress
                        focusPolicy: Qt.NoFocus
                    }
                    C.Button {
                        id: extBrowserButton
                        flat: true
                        icon.source: "qrc:/icons/r1.svg"
                        icon.color: "transparent"
                        icon.width: 28
                        icon.height: 28
                        focusPolicy: Qt.NoFocus
                        text: qsTr("Use external browser")
                        onClicked: {
                            nativeTokenForm.visible = false;
                            psnTokenToolbar.visible = false;
                            nativeErrorGrid.visible = false;
                            webView.visible = false;
                            linkgrid.visible = true;
                            dialog.buttonVisible = true;
                            psnurl = Chiaki.openPsnLink();
                            if(psnurl)
                            {
                                openurl.selectAll();
                                openurl.copy();
                            }
                            pasteUrl.forceActiveFocus(Qt.TabFocusReason);
                        }
                    }
                }
            }
            Timer {
                id: reloadTimer
                interval: 0
                running: false
                onTriggered: {
                    Chiaki.clearCookies(webView.web.profile);
                    webView.web.profile.clearHttpCache();
                }
            }

            Timer {
                id: cacheClearTimer
                interval: 0
                running: false
                onTriggered: {
                    webView.web.profile.clearHttpCache();
                }
            }

            // Error state of the built-in browser: icon, what failed, and a retry.
            ColumnLayout {
                id: nativeErrorGrid
                visible: false
                anchors {
                    top: psnTokenToolbar.bottom
                    horizontalCenter: parent.horizontalCenter
                    topMargin: C.Theme.space7
                }
                width: Math.min(560, parent.width - 2 * C.Theme.space5)
                spacing: C.Theme.space3

                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.bottomMargin: C.Theme.space2
                    implicitWidth: 56
                    implicitHeight: 56
                    radius: 28
                    color: C.Theme.dangerSoft
                    C.Icon {
                        anchors.centerIn: parent
                        name: "alert"
                        size: 28
                        color: C.Theme.danger
                    }
                }

                Label {
                    id: nativeErrorHeader
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: qsTr("Couldn't connect to PSN")
                    wrapMode: Text.Wrap
                    font.pixelSize: C.Theme.fontTitle
                    font.weight: Font.DemiBold
                    color: C.Theme.text
                }

                Label {
                    id: nativeErrorLabel
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    font.pixelSize: C.Theme.fontSmall
                    color: C.Theme.textSecondary
                }

                Label {
                    id: retryButton
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: qsTr("Reload the sign-in page and try again.")
                    wrapMode: Text.Wrap
                    font.pixelSize: C.Theme.fontSmall
                    color: C.Theme.textTertiary
                }
                C.Button {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: C.Theme.space3
                    firstInFocusChain: true
                    lastInFocusChain: true
                    highlighted: true
                    text: qsTr("Try again")
                    onClicked: {
                        nativeErrorGrid.visible = false;
                        nativeErrorLabel.text = "";
                        nativeErrorLabel.visible = false;
                        webView.visible = true;
                        webView.web.url = Chiaki.psnLoginUrl();
                    }
                }
            }
            Item {
                id: webView
                property Item web: null
                anchors {
                    top: psnTokenToolbar.bottom
                    bottom: parent.bottom
                    left: parent.left
                    right: parent.right
                }
                property bool started: false
                Component.onCompleted: {
                    try {
                        web = Qt.createQmlObject("
                        import QtWebEngine
                        import QtQuick.Controls
                        import org.streetpea.chiaking
                        WebEngineView {
                            profile {
                                offTheRecord: false
                                storageName: 'psn-token'
                                onClearHttpCacheCompleted: {
                                    if(dialog.closing)
                                        root.closeDialog();
                                    else
                                        webView.web.reload();
                                }
                            }
                            settings {
                                // Load larger touch icons
                                touchIconsEnabled: true
                                localContentCanAccessRemoteUrls: true
                            }

                            onContextMenuRequested: (request) => request.accepted = true;
                            onNavigationRequested: (request) => {
                                if (Chiaki.checkPsnRedirectURL(request.url)) {
                                    logDialog.open()
                                    Chiaki.initPsnAuth(request.url, function(msg, ok, done) {
                                        if (!done)
                                            logArea.text += msg + '\n';
                                        else
                                        {
                                            logArea.text += msg + '\n';
                                            logDialog.standardButtons = Dialog.Close;
                                        }
                                    });
                                    request.reject();
                                }
                                else
                                    request.accept();
                            }
                            onCertificateError: console.error(error.description);
                        }", webView, "webView");
                        Chiaki.setWebEngineHints(web.profile);
                        web.url = Chiaki.psnLoginUrl();
                        web.anchors.fill = webView;
                    } catch (error) {
                        console.error('Create webengine view failed with error:' + error);
                        extBrowserButton.clicked();
                    }
                }
            }
        }
        // Sign in with an external browser: numbered steps, then Connect in the header.
        C.SettingsPage {
            id: linkgrid
            anchors.fill: parent
            maxWidth: 760
            visible: false

            C.Section {
                title: qsTr("Sign in with your browser")
                description: qsTr("Lets chiaki-ng register consoles for you and connect away from home without port forwarding. Sign-in happens in your web browser.")

                Step {
                    visible: psnurl
                    number: 1
                    title: qsTr("Sign in to PSN in your browser")
                    description: qsTr("The sign-in page should have opened. Its link is also on your clipboard, so you can paste it into any browser.")

                    TextField {
                        id: openurl
                        echoMode: Chiaki.settings.streamerMode ? TextInput.Password : TextInput.Normal
                        text: psnurl
                        visible: false
                        Layout.preferredWidth: 400
                    }

                    C.Button {
                        id: copyUrl
                        text: qsTr("Copy link again")
                        onClicked: {
                            openurl.selectAll()
                            openurl.copy()
                        }
                        KeyNavigation.priority: KeyNavigation.BeforeItem
                        KeyNavigation.up: copyUrl
                        KeyNavigation.down: url
                        visible: psnurl
                    }
                }

                Step {
                    number: psnurl ? 2 : 1
                    title: qsTr("Copy the address you land on")
                    description: qsTr("After you sign in, the browser shows a mostly blank page. Copy the full URL from its address bar.")
                }

                Step {
                    number: psnurl ? 3 : 2
                    title: qsTr("Paste it here")
                    description: qsTr("Then select Connect at the top.")

                    TextField {
                        id: url
                        echoMode: Chiaki.settings.streamerMode ? TextInput.Password : TextInput.Normal
                        Layout.fillWidth: true
                        implicitHeight: C.Theme.controlHeight
                        leftPadding: C.Theme.space4
                        rightPadding: C.Theme.space4
                        topPadding: 0
                        bottomPadding: 0
                        verticalAlignment: TextInput.AlignVCenter
                        font.pixelSize: C.Theme.fontBody
                        color: C.Theme.text
                        selectionColor: C.Theme.accent
                        selectedTextColor: C.Theme.textOnAccent
                        background: Rectangle {
                            implicitHeight: C.Theme.controlHeight
                            radius: C.Theme.radius
                            color: C.Theme.canvas
                            border.width: url.activeFocus ? 2 : 1
                            border.color: url.activeFocus ? C.Theme.accent : C.Theme.border
                        }
                        FieldHint { text: "https://remoteplay.dl.playstation.net/remoteplay/redirect?code=…" }
                        KeyNavigation.priority: {
                            if(readOnly)
                                KeyNavigation.BeforeItem
                            else
                                KeyNavigation.AfterItem
                        }
                        KeyNavigation.up: {
                            if(psnurl)
                                copyUrl
                            else
                                url
                        }
                        KeyNavigation.down: url
                        KeyNavigation.right: pasteUrl
                    }
                    C.Button {
                        id: pasteUrl
                        // Match the field height: no Material inset around the fill.
                        topInset: 0
                        bottomInset: 0
                        text: qsTr("Paste")
                        KeyNavigation.priority: KeyNavigation.BeforeItem
                        onClicked: url.paste()
                        KeyNavigation.left: url
                        KeyNavigation.up: {
                            if(psnurl)
                                copyUrl
                            else
                                pasteUrl
                        }
                        KeyNavigation.down: pasteUrl
                    }
                }
            }

        }

        Item {
            Dialog {
                id: logDialog
                parent: Overlay.overlay
                x: Math.round((root.width - width) / 2)
                y: Math.round((root.height - height) / 2)
                title: qsTr("Connecting to PSN")
                modal: true
                closePolicy: Popup.NoAutoClose
                standardButtons: Dialog.Cancel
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
                    implicitHeight: logDialogHeader.implicitHeight + C.Theme.space5
                    RowLayout {
                        id: logDialogHeader
                        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: C.Theme.space5; rightMargin: C.Theme.space5 }
                        spacing: C.Theme.space3
                        Label {
                            Layout.fillWidth: true
                            text: logDialog.title
                            wrapMode: Text.Wrap
                            font.pixelSize: C.Theme.fontTitle
                            font.weight: Font.DemiBold
                            color: C.Theme.text
                        }
                        // Spins until the process reports it is done (Cancel turns into Close).
                        BusyIndicator {
                            implicitWidth: 28
                            implicitHeight: 28
                            padding: 0
                            visible: logDialog.standardButtons == Dialog.Cancel
                            running: visible
                        }
                    }
                }
                footer: DialogButtonBox {
                    alignment: Qt.AlignRight
                    padding: C.Theme.space3
                    background: null
                }
                onOpened: logArea.forceActiveFocus(Qt.TabFocusReason)
                onClosed: root.showMainView();

                Flickable {
                    id: logFlick
                    implicitWidth: 600
                    implicitHeight: 400
                    clip: true
                    contentWidth: logArea.contentWidth
                    contentHeight: logArea.contentHeight
                    flickableDirection: Flickable.AutoFlickIfNeeded
                    ScrollBar.vertical: ScrollBar {
                        id: logScrollbar
                        policy: ScrollBar.AlwaysOn
                        visible: logFlick.contentHeight > logFlick.implicitHeight
                    }

                    Label {
                        id: logArea
                        width: logFlick.width
                        wrapMode: TextEdit.Wrap
                        font.pixelSize: C.Theme.fontSmall
                        lineHeight: 1.3
                        color: C.Theme.textSecondary
                        Keys.onReturnPressed: if (logDialog.standardButtons == Dialog.Close) logDialog.close()
                        Keys.onEscapePressed: logDialog.close()
                        Keys.onPressed: (event) => {
                            switch (event.key) {
                            case Qt.Key_Up:
                                if(logScrollbar.position > 0.001)
                                    logFlick.flick(0, 500);
                                event.accepted = true;
                                break;
                            case Qt.Key_Down:
                                if(logScrollbar.position < 1.0 - logScrollbar.size - 0.001)
                                    logFlick.flick(0, -500);
                                event.accepted = true;
                                break;
                            }
                        }
                    }
                }
            }
        }
    }
}