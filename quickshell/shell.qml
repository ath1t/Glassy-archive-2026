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
// Dock: bottom glass pill (layer-shell compositors only).
Scope {
    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            anchors { bottom: true }
            implicitWidth: 420
            implicitHeight: 64
            color: "transparent"
            Rectangle {
                anchors.fill: parent
                anchors.margins: 8
                radius: 24
                color: Qt.rgba(1, 1, 1, 0.14)
                border.color: Qt.rgba(1, 1, 1, 0.35)
                Text {
                    anchors.centerIn: parent
                    text: "Glassy Dock"
                    color: "white"
                    font.pixelSize: 13
                }
            }
        }
    }
}
// Launcher placeholder: centered glass card (toggle via IPC later).
Scope {
    PanelWindow {
        anchors { top: true }
        implicitWidth: 520
        implicitHeight: 72
        color: "transparent"
        visible: false
        Rectangle {
            anchors.fill: parent
            anchors.margins: 10
            radius: 20
            color: Qt.rgba(1, 1, 1, 0.16)
            border.color: Qt.rgba(1, 1, 1, 0.35)
            Text { anchors.centerIn: parent; text: "Search"; color: "white" }
        }
    }
}
// Notifications + lock placeholders (glass cards, hidden by default).
Scope {
    PanelWindow {
        anchors { top: true; right: true }
        implicitWidth: 344; implicitHeight: 80; color: "transparent"; visible: false
        Rectangle { anchors.fill: parent; anchors.margins: 8; radius: 20
            color: Qt.rgba(1,1,1,0.16); border.color: Qt.rgba(1,1,1,0.35)
            Text { anchors.centerIn: parent; text: "Notification"; color: "white" } }
    }
}
