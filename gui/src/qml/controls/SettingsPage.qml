import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

// Scrollable, centred column for settings content. Put Section items inside; they stack with
// a large gap between groups. When keyboard or gamepad focus moves to an item below or above
// the visible area, the page scrolls to keep it in view.
Flickable {
    id: page
    default property alias content: column.data
    property int maxWidth: Theme.pageMaxWidth
    property alias spacing: column.spacing
    property int topMargin: Theme.space5
    property int bottomMargin: Theme.space6

    clip: true
    contentWidth: width
    contentHeight: column.implicitHeight + topMargin + bottomMargin
    flickableDirection: Flickable.VerticalFlick
    boundsBehavior: Flickable.StopAtBounds
    ScrollBar.vertical: ScrollBar {
        policy: page.contentHeight > page.height ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff
    }

    function ensureVisible(item) {
        if (!item || !contains(item))
            return;
        const top = item.mapToItem(contentItem, 0, 0).y - Theme.space4;
        const bottom = top + item.height + 2 * Theme.space4;
        if (top < contentY)
            contentY = Math.max(0, top);
        else if (bottom > contentY + height)
            contentY = Math.min(Math.max(0, contentHeight - height), bottom - height);
    }
    function contains(item) {
        for (let p = item; p; p = p.parent)
            if (p === column)
                return true;
        return false;
    }

    Connections {
        target: page.Window.window
        function onActiveFocusItemChanged() {
            const item = page.Window.window ? page.Window.window.activeFocusItem : null;
            if (item && (item.visualFocus || item.activeFocus) && page.visible)
                page.ensureVisible(item);
        }
    }

    ColumnLayout {
        id: column
        y: page.topMargin
        x: Math.max(Theme.space5, (page.width - width) / 2)
        width: Math.min(page.maxWidth, page.width - 2 * Theme.space5)
        spacing: Theme.space6
    }
}
