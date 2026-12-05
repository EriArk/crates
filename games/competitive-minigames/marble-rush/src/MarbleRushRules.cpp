// SPDX-License-Identifier: GPL-3.0-or-later
#include "MarbleRushRules.h"
#include <QtMath>
#include <algorithm>
namespace arcade {
QPoint MarbleRushRules::gate(int i) const { static const QPoint route[]={{220,160},{390,385},{570,155},{750,385},{900,270}};return route[i]; }
void MarbleRushRules::reset(quint32 seed){
    tick=0;winner=-1;directions={-1,-1};gates.clear();bumpers={{300,265},{475,270},{650,265}};
    for(int i=0;i<GateCount;++i){QPoint p=gate(i);if(seed&&i==1)p.ry()+=int(seed%61)-30;if(seed&&i==3)p.ry()+=int((seed>>6)%61)-30;gates.append(p);}
    balls={Ball{70,250,0,0,0,0,0},Ball{70,290,0,0,0,0,0}};
}
void MarbleRushRules::input(int p,int d){if(p>=0&&p<2&&d>=-1&&d<4)directions[p]=d;}
void MarbleRushRules::action(int p,int a){if(p>=0&&p<2&&a==0&&winner<0&&balls[p].cooldown==0){balls[p].boost=24;balls[p].cooldown=150;}}
void MarbleRushRules::moveBall(int p){
    auto& b=balls[p];if(b.next>=GateCount)return;const int d=directions[p];int ax=0,ay=0;
    if(d==0)ay=-1;else if(d==1)ax=1;else if(d==2)ay=1;else if(d==3)ax=-1;
    const int thrust=b.boost?20:12;b.vx+=ax*thrust;b.vy+=ay*thrust;b.vx=b.vx*985/1000;b.vy=b.vy*985/1000;
    const int max=b.boost?135:90;const int speed2=b.vx*b.vx+b.vy*b.vy;if(speed2>max*max){const double scale=double(max)/qSqrt(double(speed2));b.vx=qRound(b.vx*scale);b.vy=qRound(b.vy*scale);}
    b.x=std::clamp(b.x+b.vx,25,935);b.y=std::clamp(b.y+b.vy,25,515);
    for(const auto& obstacle:bumpers){const int dx=b.x-obstacle.x()*10,dy=b.y-obstacle.y()*10;const int distance2=dx*dx+dy*dy;if(distance2<420*420){if(qAbs(dx)>qAbs(dy))b.vx=(dx<0?-qAbs(b.vx):qAbs(b.vx));else b.vy=(dy<0?-qAbs(b.vy):qAbs(b.vy));b.x=obstacle.x()*10+(dx<0?-420:420);b.y=obstacle.y()*10+(dy<0?-420:420);}}
    if(b.boost>0)--b.boost;
    const QPoint target=gates[b.next];const int gx=b.x-target.x()*10,gy=b.y-target.y()*10;
    if(gx*gx+gy*gy<420*420){++b.next;if(b.next==GateCount&&winner<0)winner=p;}
}
void MarbleRushRules::step(){if(winner>=0)return;++tick;for(auto& b:balls)if(b.cooldown>0)--b.cooldown;if(tick<60||tick%2)return;moveBall(0);moveBall(1);if(winner<0&&tick>=Limit){if(balls[0].next==balls[1].next)winner=2;else winner=balls[0].next>balls[1].next?0:1;}}
int MarbleRushRules::bot(int p) const {if(p<0||p>1||balls[p].next>=GateCount)return -1;const auto& b=balls[p];const auto target=gates[b.next];const int dx=target.x()*10-b.x,dy=target.y()*10-b.y;if(qAbs(dx)>qAbs(dy))return dx>0?1:3;return dy>0?2:0;}
int MarbleRushRules::botAction(int p) const {return p>=0&&p<2&&balls[p].cooldown==0&&balls[p].next<GateCount?0:-1;}
QJsonObject MarbleRushRules::view() const {QJsonArray players,gs,bs;for(const auto& b:balls)players.append(QJsonObject{{"x",b.x},{"y",b.y},{"vx",b.vx},{"vy",b.vy},{"next",b.next},{"boost",b.boost},{"cooldown",b.cooldown}});for(const auto& p:gates)gs.append(QJsonObject{{"x",p.x()},{"y",p.y()}});for(const auto& p:bumpers)bs.append(QJsonObject{{"x",p.x()},{"y",p.y()}});return {{"tick",tick},{"winner",winner},{"players",players},{"gates",gs},{"bumpers",bs}};}
bool MarbleRushRules::validView(const QJsonObject& s) const {
    if(!baseView(s)||!integer(s["tick"],0,Limit)||!s["players"].isArray()||s["players"].toArray().size()!=2||!s["gates"].isArray()||s["gates"].toArray().size()!=GateCount||!s["bumpers"].isArray()||s["bumpers"].toArray().size()!=3)return false;
    for(const auto& gate:s["gates"].toArray()){auto g=gate.toObject();if(!integer(g["x"],0,Width)||!integer(g["y"],0,Height))return false;}
    for(int i=0;i<2;++i){auto b=s["players"].toArray()[i].toObject();if(!integer(b["x"],0,Width*10)||!integer(b["y"],0,Height*10)||!integer(b["vx"],-200,200)||!integer(b["vy"],-200,200)||!integer(b["next"],0,GateCount)||!integer(b["boost"],0,24)||!integer(b["cooldown"],0,150))return false;}
    for(const auto& bumper:s["bumpers"].toArray()){auto b=bumper.toObject();if(!integer(b["x"],0,Width)||!integer(b["y"],0,Height))return false;}return true;
}
}
