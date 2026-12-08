import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Dialogs

// MediaViewer shows a full-size image with zoom, pan, and save-as actions.
Dialog {
    id: dlg
    modal: true
    Overlay.modal: Scrim {}
    anchors.centerIn: Overlay.overlay
    width: Math.min(parent ? parent.width * 0.9 : 900, 900)
    height: Math.min(parent ? parent.height * 0.9 : 700, 700)
    padding: 0

    property string path: ""
    property string msgId: ""

    function show(path, msgId) {
        dlg.path = path;
        dlg.msgId = msgId || "";
        view.resetZoom();
        dlg.open();
    }

    onOpened: view.forceActiveFocus()

    contentItem: Item {
        id: view
        clip: true
        focus: true

        property real zoomFactor: 1
        property real panX: 0
        property real panY: 0
        readonly property real minZoom: 1
        readonly property real maxZoom: 8

        function clampedZoom(z) {
            return Math.max(minZoom, Math.min(maxZoom, z));
        }

        function clampPan() {
            var maxX = Math.max(0, (img.paintedWidth * zoomFactor - width) / 2);
            var maxY = Math.max(0, (img.paintedHeight * zoomFactor - height) / 2);
            panX = Math.max(-maxX, Math.min(maxX, panX));
            panY = Math.max(-maxY, Math.min(maxY, panY));
        }

        function panBy(dx, dy) {
            panX += dx;
            panY += dy;
            clampPan();
        }

        function resetZoom() {
            zoomFactor = minZoom;
            panX = 0;
            panY = 0;
        }

        function zoomAt(px, py, target) {
            target = clampedZoom(target);
            if (target === zoomFactor) {
                clampPan();
                return;
            }
            var factor = target / zoomFactor;
            var cx = width / 2;
            var cy = height / 2;
            panX = px - cx - factor * (px - cx - panX);
            panY = py - cy - factor * (py - cy - panY);
            zoomFactor = target;
            clampPan();
        }

        function zoomCenter(factor) {
            zoomAt(width / 2, height / 2, zoomFactor * factor);
        }

        onWidthChanged: clampPan()
        onHeightChanged: clampPan()

        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Plus || event.key === Qt.Key_Equal) {
                zoomCenter(1.25);
                event.accepted = true;
            } else if (event.key === Qt.Key_Minus) {
                zoomCenter(1 / 1.25);
                event.accepted = true;
            } else if (event.key === Qt.Key_0) {
                resetZoom();
                event.accepted = true;
            }
        }

        Image {
            id: img
            x: view.panX
            y: view.panY
            width: view.width
            height: view.height
            scale: view.zoomFactor
            transformOrigin: Item.Center
            source: Bridge.fileUrl(dlg.path)
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            smooth: true
            onStatusChanged: if (status === Image.Ready) view.clampPan()
            onPaintedWidthChanged: view.clampPan()
            onPaintedHeightChanged: view.clampPan()
        }

        PinchHandler {
            target: null
            rotationAxis.enabled: false
            grabPermissions: PointerHandler.CanTakeOverFromAnything
            onScaleChanged: (delta) => {
                if (delta !== 1)
                    view.zoomAt(centroid.position.x, centroid.position.y,
                        view.zoomFactor * delta);
            }
            onTranslationChanged: (delta) => view.panBy(delta.x, delta.y)
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            preventStealing: true
            cursorShape: view.zoomFactor > view.minZoom
                         ? (pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor)
                         : Qt.ArrowCursor

            property real lastX: 0
            property real lastY: 0

            onPressed: (mouse) => {
                lastX = mouse.x;
                lastY = mouse.y;
            }
            onPositionChanged: (mouse) => {
                if (!pressed) return;
                var dx = mouse.x - lastX;
                var dy = mouse.y - lastY;
                if (dx !== 0 || dy !== 0) {
                    view.panBy(dx, dy);
                    lastX = mouse.x;
                    lastY = mouse.y;
                }
            }
            onWheel: (wheel) => {
                var steps = wheel.angleDelta.y / 120;
                if (steps === 0)
                    steps = wheel.pixelDelta.y / 40;
                if (steps !== 0)
                    view.zoomAt(wheel.x, wheel.y,
                        view.zoomFactor * Math.pow(1.2, steps));
                wheel.accepted = true;
            }
            onDoubleClicked: (mouse) => {
                if (view.zoomFactor > view.minZoom)
                    view.resetZoom();
                else
                    view.zoomAt(mouse.x, mouse.y, 2);
            }
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 10
            implicitWidth: zoomControls.implicitWidth + 12
            implicitHeight: zoomControls.implicitHeight + 6
            radius: implicitHeight / 2
            color: "#aa000000"
            visible: img.status === Image.Ready

            Row {
                id: zoomControls
                anchors.centerIn: parent
                spacing: 2

                WdIconButton {
                    compact: true
                    enabled: view.zoomFactor > view.minZoom
                    icon.source: Qt.resolvedUrl("icons/zoom_out.svg")
                    icon.color: enabled ? "white" : "#66ffffff"
                    onClicked: view.zoomCenter(1 / 1.25)
                    ToolTip.text: qsTr("Zoom out")
                    ToolTip.visible: hovered
                    ToolTip.delay: 400
                }
                Label {
                    width: 46
                    height: parent.height
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: Math.round(view.zoomFactor * 100) + "%"
                    color: "white"
                    font.pixelSize: 12
                }
                WdIconButton {
                    compact: true
                    enabled: view.zoomFactor < view.maxZoom
                    icon.source: Qt.resolvedUrl("icons/zoom_in.svg")
                    icon.color: enabled ? "white" : "#66ffffff"
                    onClicked: view.zoomCenter(1.25)
                    ToolTip.text: qsTr("Zoom in")
                    ToolTip.visible: hovered
                    ToolTip.delay: 400
                }
                WdIconButton {
                    compact: true
                    enabled: view.zoomFactor > view.minZoom
                    icon.source: Qt.resolvedUrl("icons/fit_screen.svg")
                    icon.color: enabled ? "white" : "#66ffffff"
                    onClicked: view.resetZoom()
                    ToolTip.text: qsTr("Reset zoom")
                    ToolTip.visible: hovered
                    ToolTip.delay: 400
                }
            }
        }

        Row {
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: 8

            WdRoundButton {
                icon.source: Qt.resolvedUrl("icons/download.svg")
                icon.color: "white"
                Material.background: "#88000000"
                onClicked: saveDlg.open()
            }
            WdRoundButton {
                icon.source: Qt.resolvedUrl("icons/close.svg")
                icon.color: "white"
                Material.background: "#88000000"
                onClicked: dlg.close()
            }
        }
    }

    FileDialog {
        id: saveDlg
        fileMode: FileDialog.SaveFile
        onAccepted: {
            Bridge.cmd("saveMedia", {jid: App.chatJID, msgId: dlg.msgId,
                dest: String(saveDlg.selectedFile).replace(/^file:\/\//, "")}, function(ok, d, e) {
                Bridge.cmd("notify", {msg: ok ? qsTr("Saved to %1").arg(d.path) : qsTr("Save failed: %1").arg(e)});
            });
        }
    }
}
