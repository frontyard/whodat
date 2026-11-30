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
    // The default rung is 40px with a 24px glyph; circled (secondaryContainer
    // disc) is 42px with a 20px glyph; compact is the in-field 34px rung for
    // clear-search buttons — also a 20px glyph.
    icon.width: circled || compact ? 20 : 24
    icon.height: circled || compact ? 20 : 24
    implicitWidth: compact ? 34 : circled ? 42 : 40
    implicitHeight: compact ? 34 : circled ? 42 : 40

    // circled paints the button face itself as a secondaryContainer disc —
    // the Dux "tonal" variant; pair it with onSecondaryContainer icon.color.
    // The stock background paints its hover/focus overlays across the whole
    // button, so the background is rebuilt here with the same overlays.
    property bool circled: false
    property bool compact: false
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
