// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
Item {
    id:board
    property var sceneData: ({})
    Canvas {
        id:canvas;objectName:"boardCanvas";anchors.centerIn:parent;width:960;height:540;scale:Math.min(parent.width/width,parent.height/height)
        onPaint:{
            var c=getContext("2d"),s=board.sceneData;c.reset();c.scale(width/960,height/540)
            c.fillStyle="#142530";c.fillRect(0,0,960,540)
            c.strokeStyle="#314b55";c.lineWidth=54;c.lineCap="round";c.beginPath();c.moveTo(70,270);c.lineTo(220,160);c.lineTo(390,385);c.lineTo(570,155);c.lineTo(750,385);c.lineTo(900,270);c.stroke()
            c.strokeStyle="#8cb8b0";c.lineWidth=3;c.setLineDash([10,12]);c.stroke()
            var gates=s.gates||[],players=s.players||[],colors=["#83e1c0","#ffae7a"]
            for(var i=0;i<gates.length;i++){var g=gates[i];c.beginPath();c.strokeStyle="#e2d493";c.lineWidth=5;c.arc(g.x,g.y,34,0,Math.PI*2);c.stroke();c.fillStyle="#e2d493";c.font="bold 16px sans-serif";c.textAlign="center";c.fillText(""+(i+1),g.x,g.y+6)}
            var bumps=s.bumpers||[];for(var b=0;b<bumps.length;b++){c.fillStyle="#718895";c.beginPath();c.arc(bumps[b].x,bumps[b].y,25,0,Math.PI*2);c.fill();c.strokeStyle="#c4d4d0";c.lineWidth=3;c.stroke()}
            for(var p=0;p<players.length;p++){var v=players[p];c.fillStyle=colors[p];c.shadowColor=colors[p];c.shadowBlur=v.boost?24:6;c.beginPath();c.arc(v.x/10,v.y/10,16,0,Math.PI*2);c.fill();c.shadowBlur=0;c.fillStyle="#142530";c.font="bold 13px sans-serif";c.fillText(p===0?"M":"C",v.x/10,v.y/10+5)}
            c.textAlign="left";c.fillStyle="#dce7dc";c.font="bold 19px sans-serif";c.fillText("MINT · GATE "+(players[0]?Math.min(5,players[0].next+1):1)+"/5",30,34);c.textAlign="right";c.fillText("CORAL · GATE "+(players[1]?Math.min(5,players[1].next+1):1)+"/5",930,34)
            c.textAlign="center";c.fillStyle="#a9bfbe";c.font="15px sans-serif";c.fillText("STEER · BURST WHEN READY",480,518)
        }
    }
    onSceneDataChanged:canvas.requestPaint()
}
