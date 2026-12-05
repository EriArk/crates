// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
Item {id:board;property var sceneData: ({})
    Canvas {id:canvas;objectName:"boardCanvas";anchors.centerIn:parent;width:960;height:540;scale:Math.min(parent.width/width,parent.height/height)
        onWidthChanged:requestPaint();onHeightChanged:requestPaint()
        onPaint:{var c=getContext("2d"),s=board.sceneData;c.reset();c.scale(width/960,height/540)
            var course=s.level||0,skies=["#17223a","#242039","#183040"],stripes=["#1b2945","#202f4d","#214254"],ledges=["#8bc6a4","#e59f72","#75c9cb"]
            c.fillStyle=skies[course];c.fillRect(0,0,960,540)
            for(var i=0;i<10;i++){c.fillStyle=i%2?stripes[course]:skies[course];c.fillRect(i*96,0,96,540)}
            var camera=s.camera||0,floors=s.platforms||[]
            for(var n=0;n<floors.length;n++){var f=floors[n],py=492-(f.y-camera);if(py<-30||py>530)continue;c.fillStyle=n%5===0?"#f2bd68":ledges[course];c.fillRect(f.x-f.width/2,py,f.width,12);c.fillStyle="#425c64";c.fillRect(f.x-f.width/2+12,py+12,f.width-24,5)}
            var racers=s.players||[],colors=["#a7e2bd","#f3b899"]
            for(var p=0;p<racers.length;p++){var r=racers[p],ry=492-(r.y-camera);c.fillStyle=colors[p];c.beginPath();c.arc(r.x,ry-18,15,0,Math.PI*2);c.fill();c.fillRect(r.x-9,ry-6,18,24)}
            var height=0;for(var q=0;q<racers.length;q++)height=Math.max(height,racers[q].best||0)
            c.fillStyle="#edf0e4";c.font="bold 22px sans-serif";c.textAlign="left";c.fillText("HEIGHT  "+height+" / "+(s.goal||1550),24,36)
            c.textAlign="center";c.fillStyle="#f2bd68";c.font="bold 17px sans-serif";c.fillText(s.course||"SKYLINE LIFT",480,36)
            c.textAlign="right";c.fillStyle="#c7d5cf";c.font="16px sans-serif";c.fillText("LEFT / RIGHT · JUMP TO CLIMB",936,36)
        }
    }
    onSceneDataChanged:canvas.requestPaint()
}
