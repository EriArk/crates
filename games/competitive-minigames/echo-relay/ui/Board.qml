// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

Item {
    id: board
    property var sceneData: ({})
    readonly property var arrows: ["↑", "→", "↓", "←"]
    readonly property color ink: "#eff5eb"
    readonly property color mint: "#94e0bd"
    readonly property color coral: "#f3a98e"
    Rectangle { anchors.fill: parent; color: "#152934" }
    Item {
        anchors.centerIn: parent
        width: 960; height: 540
        scale: Math.min(parent.width / width, parent.height / height)
        Text { anchors.horizontalCenter: parent.horizontalCenter; y: 24; text: "ECHO RELAY"; color: board.ink; font.pixelSize: 24; font.bold: true; font.letterSpacing: 3 }
        Text { anchors.horizontalCenter: parent.horizontalCenter; y: 60; text: "ROUND  " + (board.sceneData.round || 1) + " / 5"; color: "#a9c2c3"; font.pixelSize: 17; font.bold: true; font.letterSpacing: 2 }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter; y: 171; spacing: 10
            Repeater {
                model: board.sceneData.phase === 0 ? (board.sceneData.prompt || []) : []
                Rectangle {
                    required property int modelData
                    width: 58; height: 64; radius: 12; color: "#26444d"; border.width: 2; border.color: "#81cdb4"
                    Text { anchors.centerIn: parent; text: board.arrows[parent.modelData]; color: board.ink; font.pixelSize: 34; font.bold: true }
                }
            }
            Text { visible: board.sceneData.phase === 1; text: "REPEAT THE SIGNAL"; color: "#e5c982"; font.pixelSize: 25; font.bold: true; anchors.verticalCenter: parent.verticalCenter }
            Text { visible: board.sceneData.phase === 2; text: board.sceneData.winner >= 0 ? "MATCH COMPLETE" : "NEXT SIGNAL"; color: "#e5c982"; font.pixelSize: 25; font.bold: true; anchors.verticalCenter: parent.verticalCenter }
        }
        Repeater {
            model: 2
            Item {
                required property int index
                readonly property string key: index === 0 ? "e0" : "e1"
                readonly property string wrongKey: index === 0 ? "wrong0" : "wrong1"
                readonly property string scoreKey: index === 0 ? "s0" : "s1"
                x: index === 0 ? 86 : 514; y: 239; width: 360; height: 165
                Rectangle { anchors.fill: parent; radius: 16; color: "#1d3741"; border.width: board.sceneData[wrongKey] ? 3 : 1; border.color: board.sceneData[wrongKey] ? "#f08a7d" : "#47616a" }
                Text { x: 20; y: 14; text: index === 0 ? "MINT" : "CORAL"; color: index === 0 ? board.mint : board.coral; font.pixelSize: 18; font.bold: true; font.letterSpacing: 2 }
                Text { anchors.right: parent.right; anchors.rightMargin: 20; y: 8; text: board.sceneData[scoreKey] || 0; color: board.ink; font.pixelSize: 32; font.bold: true }
                Row {
                    x: 18; y: 62; spacing: 6
                    Repeater {
                        model: board.sceneData[key] || []
                        Rectangle {
                            required property int modelData
                            width: 46; height: 52; radius: 8; color: "#2b4a53"
                            Text { anchors.centerIn: parent; text: board.arrows[parent.modelData]; color: board.ink; font.pixelSize: 28; font.bold: true }
                        }
                    }
                    Text { visible: !((board.sceneData[key] || []).length); text: board.sceneData.phase === 1 ? "Enter the arrows" : "Ready"; color: "#88a6aa"; font.pixelSize: 18; anchors.verticalCenter: parent.verticalCenter }
                }
                Text { x: 20; y: 126; text: board.sceneData[wrongKey] ? "Incorrect · clear and try again" : board.sceneData.phase === 1 ? "Arrows · Echo · Clear" : ""; color: board.sceneData[wrongKey] ? "#ffb39d" : "#9cb6b6"; font.pixelSize: 15 }
            }
        }
        Text { anchors.horizontalCenter: parent.horizontalCenter; y: 426; text: board.sceneData.phase === 0 ? "Watch the pattern. It disappears before your turn." : board.sceneData.phase === 1 ? "First to three correct echoes wins." : board.sceneData.winner === 2 ? "Draw. Try a new pattern." : board.sceneData.winner >= 0 ? (board.sceneData.winner === 0 ? "MINT WINS" : "CORAL WINS") : "Signal remembered"; color: "#c4d4cb"; font.pixelSize: 18; font.bold: true }
    }
}
