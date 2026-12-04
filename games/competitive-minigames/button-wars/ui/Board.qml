// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
Item {
    id:board
    property var sceneData: ({})
    Canvas {
        id:canvas;objectName:"boardCanvas";anchors.centerIn:parent
        width:960;height:540;scale:Math.min(parent.width/width,parent.height/height)
        onWidthChanged:requestPaint();onHeightChanged:requestPaint()
        onPaint:{
            var c=getContext("2d"),s=board.sceneData;c.reset();c.scale(width/960,height/540)
            c.fillStyle="#121b32";c.fillRect(0,0,960,540)
            c.fillStyle="#233254";c.fillRect(0,0,960,112);c.fillRect(0,428,960,112)
            c.textAlign="center";c.font="bold 28px sans-serif";c.fillStyle="#a7e2bd";c.fillText("MINT  "+(s.s0||0),190,70)
            c.fillStyle="#f3b899";c.fillText((s.s1||0)+"  CORAL",770,70)
            c.font="15px sans-serif";c.fillStyle="#b8c6dc"
            c.fillText("LAST: "+((s.r0===undefined||s.r0<0)?"—":s.r0+" ticks"),190,98)
            c.fillText("LAST: "+((s.r1===undefined||s.r1<0)?"—":s.r1+" ticks"),770,98)
            var cue=s.phase===1,done=s.phase===2
            var colors=cue?"#f2d75d":done?"#7389b8":"#405174"
            c.shadowColor=cue?"#ffe875":"transparent";c.shadowBlur=cue?46:0
            c.fillStyle=colors;c.beginPath();c.arc(480,264,112,0,Math.PI*2);c.fill();c.shadowBlur=0
            c.fillStyle=cue?"#15203a":"#f4f3e8";c.font="bold 42px sans-serif"
            c.fillText(cue?"NOW!":done?"NEXT ROUND":"WAIT",480,278)
            c.font="20px sans-serif";c.fillStyle="#dce5f5"
            c.fillText("ROUND "+Math.min(5,(s.round||0)+1)+" / 5",480,454)
            c.fillStyle="#aab8d0";c.font="18px sans-serif"
            c.fillText("Press TAP only when the signal lights",480,490)
            if((s.f0||0)+(s.f1||0)>0){c.fillStyle="#f4a987";c.fillText("FALSE STARTS  "+(s.f0||0)+"  :  "+(s.f1||0),480,526)}
        }
    }
    onSceneDataChanged:canvas.requestPaint()
}
