// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
Item {id:board;property var sceneData: ({})
    Canvas {id:canvas;objectName:"boardCanvas";anchors.centerIn:parent;width:960;height:540;scale:Math.min(parent.width/width,parent.height/height)
        onWidthChanged:requestPaint();onHeightChanged:requestPaint()
        onPaint:{var c=getContext("2d"),s=board.sceneData;c.reset();c.scale(width/960,height/540);c.fillStyle="#152334";c.fillRect(0,0,960,540)
            var cols=s.width||24,rows=s.height||14,size=32,ox=(960-cols*size)/2,oy=(540-rows*size)/2,cells=s.cells||[],shades=["#263c4c","#4ca888","#edac64","#536273"]
            for(var i=0;i<cells.length;i++){var x=i%cols,y=Math.floor(i/cols);c.fillStyle=shades[cells[i]];c.fillRect(ox+x*size+1,oy+y*size+1,size-2,size-2)}
            var ps=s.players||[],colors=["#c1f2d0","#ffe0b4"]
            for(var p=0;p<ps.length;p++){var v=ps[p];c.fillStyle=colors[p];c.beginPath();c.arc(ox+(v.x+0.5)*size,oy+(v.y+0.5)*size,11,0,Math.PI*2);c.fill()}
            c.textAlign="left";c.font="bold 22px sans-serif";c.fillStyle="#c1f2d0";c.fillText("MINT  "+(ps[0]?ps[0].score:0),24,34)
            c.textAlign="right";c.fillStyle="#ffe0b4";c.fillText((ps[1]?ps[1].score:0)+"  CORAL",936,34)
            c.textAlign="center";c.font="16px sans-serif";c.fillStyle="#bbcad0";c.fillText("CLAIM NEUTRAL TILES · DASH TO BREAK THROUGH",480,516)} }
    onSceneDataChanged:canvas.requestPaint()
}
