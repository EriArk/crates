// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

Item {
    id: board
    property var sceneData: ({})
    readonly property bool signalOn: sceneData.phase === 1
    readonly property bool between: sceneData.phase === 2
    readonly property color ink: "#f4f1dd"
    readonly property color accent: signalOn ? "#e4ff82" : between ? "#f3bc92" : "#88cec0"
    readonly property int roundNumber: Math.min(5, (sceneData.round || 0) + (between ? 0 : 1))

    readonly property var results: ({
        "mint-early": "Mint jumped early · Coral scores",
        "coral-early": "Coral jumped early · Mint scores",
        "mint-tap": "Mint takes the point",
        "coral-tap": "Coral takes the point",
        "timeout": "Signal missed · No point"
    })
    Rectangle { anchors.fill: parent; color: "#101d27" }

    Item {
        id: dial
        objectName: "boardCanvas"
        width: 960; height: 540
        anchors.centerIn: parent
        scale: Math.min(parent.width / width, parent.height / height)

        Text {
            x: 28; y: 22
            text: "BUTTON WARS"; font.pixelSize: 24; font.bold: true
            font.letterSpacing: 2; color: board.ink
        }
        Rectangle { x: 28; y: 62; width: 904; height: 1; color: "#3b5159" }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter; y: 83
            text: "ROUND   " + board.roundNumber + " / 5"
            color: "#c2d2d0"; font.pixelSize: 19; font.bold: true; font.letterSpacing: 2
        }
        Item {
            anchors.centerIn: parent
            width: 262; height: width
            Repeater {
                model: 48
                Item {
                    required property int index
                    anchors.fill: parent; rotation: index * 7.5
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: index % 4 === 0 ? 3 : 2; height: index % 4 === 0 ? 11 : 5
                        color: index % 4 === 0 ? board.accent : "#49616a"
                    }
                }
            }
            Rectangle {
                anchors.centerIn: parent; width: 220; height: width; radius: width / 2
                color: board.signalOn ? board.accent : "#1c3039"
                border.width: board.signalOn ? 4 : 2; border.color: board.accent
                Column {
                    anchors.centerIn: parent; spacing: 5
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: board.signalOn ? "●" : board.between ? "✓" : "•••"
                        color: board.signalOn ? "#274735" : board.accent; font.pixelSize: 24
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: board.signalOn ? "TAP!" : board.between ? "DONE" : "WAIT"
                        font.pixelSize: 46; font.bold: true; font.letterSpacing: 1
                        color: board.signalOn ? "#142b26" : board.ink
                    }
                }
            }
        }
        Repeater {
            model: 2
            Item {
                id: scorePanel
                required property int index
                readonly property color team: index === 0 ? "#9be0bd" : "#ffb396"
                readonly property int reaction: index === 0 ? (board.sceneData.r0 ?? -1) : (board.sceneData.r1 ?? -1)
                x: index === 0 ? 38 : 682; y: 180; width: 240; height: 167
                readonly property var results: ({
        "mint-early": "Mint jumped early · Coral scores",
        "coral-early": "Coral jumped early · Mint scores",
        "mint-tap": "Mint takes the point",
        "coral-tap": "Coral takes the point",
        "timeout": "Signal missed · No point"
    })
    Rectangle { anchors.fill: parent; radius: 12; color: "#192c36"; border.color: "#354d56" }
                Text {
                    x: 58; y: 19; text: scorePanel.index === 0 ? "MINT" : "CORAL"
                    color: scorePanel.team; font.bold: true; font.pixelSize: 20; font.letterSpacing: 2
                }
                Text {
                    x: 18; y: 46; text: scorePanel.index === 0 ? (board.sceneData.s0 || 0) : (board.sceneData.s1 || 0)
                    color: board.ink; font.pixelSize: 58; font.bold: true
                }
                Rectangle { x: 18; y: 121; width: parent.width - 36; height: 1; color: "#354d56" }
                Text {
                    x: 18; y: 132; text: scorePanel.reaction < 0 ? "Last tap   —" : "Last tap   " + Math.round(scorePanel.reaction * 33) + " ms"
                    font.pixelSize: 17; color: "#c4d7d3"
                }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter; y: 424
            text: board.signalOn ? "Press now" : board.between ? (board.results[board.sceneData.outcome] || "") : "Hold until the signal"
            color: board.accent; font.pixelSize: 21; font.bold: true
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter; y: 469; spacing: 8
            Repeater {
                model: 5
                Rectangle {
                    required property int index
                    width: 28; height: 5; radius: 2
                    color: index < (board.sceneData.round || 0) ? board.ink : index === board.roundNumber - 1 ? board.accent : "#38515a"
                }
            }
        }
    }
}
