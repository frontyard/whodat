import QtQuick
import QtQuick.Controls.Material

// Compact flat icon button — metrics mirror the shared Dux style
// (dux-qml-common DCommon/Common/Style.qml): buttonHeightS 40px cells with
// a 24px glyph; a stock RoundButton is ~48px wide, which pushes
// header/composer icons far apart.
// Based on WdRoundButton for the pointing-hand hover cursor.
WdRoundButton {
    id: btn
    flat: true
    icon.width: 24
    icon.height: 24
    // circled buttons take the prominent 48px footprint
    // (Style.minimumTouchTargetSize); flat buttons stay on the 40px rung.
    implicitWidth: circled ? 48 : 40
    implicitHeight: circled ? 48 : 40

    // circled paints the button face itself as a secondaryContainer disc —
    // the Dux "tonal" variant; pair it with onSecondaryContainer icon.color.
    // The stock background paints its hover/focus overlays across the whole
    // button, so the background is rebuilt here with the same overlays.
    property bool circled: false
    background: Item {
        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: Theme.secondaryContainer
            visible: btn.circled
        }
        Rectangle {
            anchors.fill: parent
            radius: btn.radius
            color: btn.Material.rippleColor
            visible: btn.enabled && (btn.hovered || btn.visualFocus)
        }
        Rectangle {
            anchors.fill: parent
            radius: btn.radius
            color: btn.Material.rippleColor
            visible: btn.down
        }
    }
}
