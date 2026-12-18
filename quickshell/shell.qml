// Glassy Quickshell config — macOS-taste glass bar for layer-shell
// compositors (Hyprland, Sway, niri). NOT GNOME: Mutter has no
// layer-shell, so this cannot replace the GNOME extension build.
// Run: quickshell -p quickshell/shell.qml
import QtQuick
import Quickshell
import Quickshell.Wayland

Scope {
    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            anchors { top: true; left: true; right: true }
            implicitHeight: 36
            color: "transparent"
            Rectangle {
                anchors.fill: parent
                anchors.margins: 6
                radius: 18
                color: Qt.rgba(1, 1, 1, 0.12)
                border.color: Qt.rgba(1, 1, 1, 0.35)
                border.width: 1
                Text {
                    anchors.centerIn: parent
                    text: Qt.formatDateTime(new Date(), "ddd d MMM  h:mm AP")
                    color: "white"
                    font.pixelSize: 13
                    font.bold: true
                }
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Glassy"
                    color: "white"
                    font.pixelSize: 13
                    font.bold: true
                }
            }
        }
    }
}
