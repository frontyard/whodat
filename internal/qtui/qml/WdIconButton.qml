import QtQuick
import QtQuick.Controls.Material

// Compact flat icon button — a stock RoundButton is ~48px wide, which pushes
// header/composer icons far apart; 44px keeps comfortable padding around the
// glyph while still bringing adjacent icons closer together.
// Based on WdRoundButton for the pointing-hand hover cursor.
WdRoundButton {
    id: btn
    flat: true
    icon.width: 24
    icon.height: 24
    implicitWidth: 44
    implicitHeight: 44

    // circled draws a persistent disc behind the glyph. The stock background
    // paints its hover/focus overlays across the whole button — outside a
    // smaller disc they read as a ring — so the background is rebuilt here:
    // same overlays, clipped to the disc's 36px footprint when circled.
    // secondaryContainer is a tonal color — clearly distinct from the
    // neutral hover wash; pair it with onSecondaryContainer icon.color.
    property bool circled: false
    background: Item {
        Rectangle {
            anchors.centerIn: parent
            width: 36
            height: 36
            radius: 18
            color: Theme.secondaryContainer
            visible: btn.circled
        }
        Rectangle {
            anchors.centerIn: parent
            width: btn.circled ? 36 : parent.width
            height: btn.circled ? 36 : parent.height
            radius: btn.circled ? width / 2 : btn.radius
            color: btn.Material.rippleColor
            visible: btn.enabled && (btn.hovered || btn.visualFocus)
        }
        Rectangle {
            anchors.centerIn: parent
            width: btn.circled ? 36 : parent.width
            height: btn.circled ? 36 : parent.height
            radius: btn.circled ? width / 2 : btn.radius
            color: btn.Material.rippleColor
            visible: btn.down
        }
    }
}
