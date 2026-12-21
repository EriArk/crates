// SPDX-License-Identifier: GPL-3.0-or-later
#include "ArrowArenaRules.h"
#include <QtMath>
#include <algorithm>
#include <limits>
namespace arcade {
namespace { constexpr int Speed=210,Gravity=4,HitRadius=300,MaxArrows=8; }
int ArrowArenaRules::targetX(int p) const { return p==0?8700:900; }
void ArrowArenaRules::reset(quint32 value){tick=0;winner=-1;seed=value?value:1;wind=int(random(seed)%3)-1;directions={-1,-1};archers={Archer{},Archer{}};arrows.clear();}
void ArrowArenaRules::input(int p,int d){if(p>=0&&p<2&&d>=-1&&d<4)directions[p]=d;}
void ArrowArenaRules::fire(int p){const int sign=p==0?1:-1,x=p==0?1000:8600,angle=archers[p].angle;const double radians=qDegreesToRadians(double(angle));arrows.append({p,x,4000,sign*qRound(Speed*qCos(radians)),-qRound(Speed*qSin(radians)),0});archers[p].cooldown=60;}
void ArrowArenaRules::action(int p,int a){if(p>=0&&p<2&&a==0&&winner<0&&archers[p].cooldown==0&&arrows.size()<MaxArrows)fire(p);}
int ArrowArenaRules::bestAim(int p) const {
    int bestAngle=archers[p].angle,bestDistance=std::numeric_limits<int>::max();const int sign=p==0?1:-1;
    for(int angle=20;angle<=70;++angle){const double radians=qDegreesToRadians(double(angle));int x=p==0?1000:8600,y=4000;int vx=sign*qRound(Speed*qCos(radians)),vy=-qRound(Speed*qSin(radians));
        for(int age=0;age<180;++age){vx+=wind;vy+=Gravity;x+=vx;y+=vy;if(y>=Ground*10||(sign>0&&x>Width*10)||(sign<0&&x<0))break;const int dx=x-targetX(p),dy=y-4100,dist=dx*dx+dy*dy;if(dist<bestDistance){bestDistance=dist;bestAngle=angle;}}
    }return bestAngle;
}
int ArrowArenaRules::bot(int p) const {if(p<0||p>1)return -1;const int aim=bestAim(p);return archers[p].angle<aim?0:archers[p].angle>aim?2:-1;}
int ArrowArenaRules::botAction(int p) const {return p>=0&&p<2&&winner<0&&archers[p].cooldown==0&&arrows.size()<MaxArrows&&archers[p].angle==bestAim(p)?0:-1;}
void ArrowArenaRules::step(){if(winner>=0)return;++tick;for(auto& archer:archers)if(archer.cooldown>0)--archer.cooldown;
    for(int p=0;p<2;++p){if(directions[p]==0)archers[p].angle=qMin(70,archers[p].angle+1);else if(directions[p]==2)archers[p].angle=qMax(20,archers[p].angle-1);}
    if(tick%240==0)wind=int(random(seed)%3)-1;
    QVector<Arrow> live;int hits[2]={0,0};for(auto arrow:arrows){arrow.vx+=wind;arrow.vy+=Gravity;arrow.x+=arrow.vx;arrow.y+=arrow.vy;++arrow.age;
        const int dx=arrow.x-targetX(arrow.owner),dy=arrow.y-4100;if(dx*dx+dy*dy<=HitRadius*HitRadius){++hits[arrow.owner];continue;}
        if(arrow.age<180&&arrow.x>=-1000&&arrow.x<=Width*10+1000&&arrow.y>-3000&&arrow.y<Ground*10)live.append(arrow);
    }arrows=live;for(int p=0;p<2;++p)archers[p].score=qMin(Goal,archers[p].score+hits[p]);
    if(archers[0].score>=Goal||archers[1].score>=Goal)winner=archers[0].score==archers[1].score?2:(archers[0].score>archers[1].score?0:1);
    if(winner<0&&tick>=Limit)winner=archers[0].score==archers[1].score?2:(archers[0].score>archers[1].score?0:1);
}
QJsonObject ArrowArenaRules::view() const {QJsonArray players,shots;for(const auto& p:archers)players.append(QJsonObject{{"angle",p.angle},{"score",p.score},{"cooldown",p.cooldown}});for(const auto& a:arrows)shots.append(QJsonObject{{"owner",a.owner},{"x",a.x},{"y",a.y},{"vx",a.vx},{"vy",a.vy},{"age",a.age}});return {{"tick",tick},{"winner",winner},{"wind",wind},{"goal",Goal},{"players",players},{"arrows",shots}};}
bool ArrowArenaRules::validView(const QJsonObject& s) const {
    if(!baseView(s)||!integer(s["tick"],0,Limit)||!integer(s["wind"],-1,1)||s["goal"]!=Goal||!s["players"].isArray()||s["players"].toArray().size()!=2||!s["arrows"].isArray()||s["arrows"].toArray().size()>MaxArrows)return false;
    for(const auto& value:s["players"].toArray()){auto p=value.toObject();if(!integer(p["angle"],20,70)||!integer(p["score"],0,Goal)||!integer(p["cooldown"],0,60))return false;}
    for(const auto& value:s["arrows"].toArray()){auto a=value.toObject();if(!integer(a["owner"],0,1)||!integer(a["x"],-1000,Width*10+1000)||!integer(a["y"],-3000,Ground*10)||!integer(a["vx"],-300,300)||!integer(a["vy"],-300,300)||!integer(a["age"],0,179))return false;}return true;
}
}
