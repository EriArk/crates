// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
Item {
    id:board
    property var sceneData: ({})
    Canvas {
        id:canvas;objectName:"boardCanvas";anchors.centerIn:parent;width:960;height:540;scale:Math.min(parent.width/width,parent.height/height)
        onPaint:{
            var c=getContext("2d"),s=board.sceneData,players=s.players||[],shots=s.arrows||[];c.reset();c.scale(width/960,height/540)
            var sky=c.createLinearGradient(0,0,0,450);sky.addColorStop(0,"#20243d");sky.addColorStop(1,"#6a6671");c.fillStyle=sky;c.fillRect(0,0,960,540)
            c.fillStyle="#282b2d";c.fillRect(0,450,960,90);c.fillStyle="#bfae78";c.fillRect(0,447,960,4)
            c.fillStyle="#e7ddbf";c.font="bold 22px sans-serif";c.textAlign="center";c.fillText("MINT  "+(players[0]?players[0].score:0)+"  /  3",180,42);c.fillText((players[1]?players[1].score:0)+"  /  3  CORAL",780,42)
            var wind=s.wind||0;c.font="16px sans-serif";c.fillStyle="#d8dddb";c.fillText("WIND  "+(wind===0?"CALM":wind>0?"→ "+wind:"← "+(-wind)),480,74)
            var xs=[90,870];for(var p=0;p<2;p++){
                var x=xs[p],color=p===0?"#83e1c0":"#ffae7a",angle=players[p]?players[p].angle:45,rad=angle*Math.PI/180,sign=p===0?1:-1
                c.strokeStyle=color;c.lineWidth=8;c.beginPath();c.arc(x,402,24,0,Math.PI*2);c.stroke();c.fillStyle=color;c.beginPath();c.arc(x,398,10,0,Math.PI*2);c.fill()
                c.strokeStyle="#e8e1c7";c.lineWidth=3;c.beginPath();c.moveTo(x,407);c.lineTo(x+sign*95*Math.cos(rad),407-95*Math.sin(rad));c.stroke()
                c.fillStyle="#e8e1c7";c.font="bold 18px sans-serif";c.textAlign="center";c.fillText(angle+"°",x+(p===0?70:-70),365)
            }
            for(var i=0;i<shots.length;i++){var a=shots[i],col=a.owner===0?"#83e1c0":"#ffae7a",px=a.x/10,py=a.y/10;c.strokeStyle=col;c.lineWidth=4;c.beginPath();c.moveTo(px,py);c.lineTo(px-a.vx*0.16,py-a.vy*0.16);c.stroke();c.fillStyle="#fff0ce";c.beginPath();c.arc(px,py,3,0,Math.PI*2);c.fill()}
            c.textAlign="center";c.fillStyle="#ddd8ca";c.font="15px sans-serif";c.fillText("↑ / ↓  AIM     ·     FIRE  ·     FIRST TO THREE HITS",480,510)
        }
    }
    onSceneDataChanged:canvas.requestPaint()
}
