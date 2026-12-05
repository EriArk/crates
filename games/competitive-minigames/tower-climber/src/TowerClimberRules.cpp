// SPDX-License-Identifier: GPL-3.0-or-later
#include "TowerClimberRules.h"
#include <algorithm>
#include <cmath>
namespace arcade {
void TowerClimberRules::reset(quint32 seed){
    tick=0;winner=-1;camera=0;level=int(seed%3);directions={-1,-1};platforms.clear();platforms.append({480,0,300});int x=480,y=0;
    static const int switchback[]={92,72,-60,-105,-80,55,110,45};
    static const int corkscrew[]={-98,-66,80,112,75,-83,-112,-45};
    for(int i=1;i<=28;++i){
        if(level==0)x=std::clamp(x+int(random(seed)%261)-130,110,850);
        else if(level==1)x=std::clamp(x+switchback[(i-1)%8],110,850);
        else x=std::clamp(x+corkscrew[(i-1)%8],110,850);
        y+=55+int(random(seed)%20);platforms.append({x,y,i<6?170:i<16?145:120});
    }
    players={Player{430,0,0,0,0,0,true},Player{530,0,0,0,0,0,true}};
}
QString TowerClimberRules::courseName() const {static const QString names[]={"Skyline Lift","Switchback Ridge","Corkscrew Spire"};return names[std::clamp(level,0,2)];}
void TowerClimberRules::input(int p,int d){if(p>=0&&p<2&&d>=-1&&d<4)directions[p]=d;}
void TowerClimberRules::action(int p,int a){if(p>=0&&p<2&&a==0&&tick>=60&&winner<0&&players[p].grounded){players[p].vy=14;players[p].grounded=false;}}
void TowerClimberRules::advance(int p){
    auto& player=players[p];int d=directions[p];
    if(d==1)player.vx=std::min(7,player.vx+2);else if(d==3)player.vx=std::max(-7,player.vx-2);
    else player.vx=player.vx>0?std::max(0,player.vx-1):std::min(0,player.vx+1);
    player.x=std::clamp(player.x+player.vx,18,942);int oldY=player.y;
    if(!player.grounded){player.vy=std::max(-15,player.vy-1);player.y+=player.vy;}
    if(!player.grounded&&player.vy<=0)for(int i=player.checkpoint;i<platforms.size();++i){const auto& f=platforms[i];
        if(oldY>=f.y&&player.y<=f.y&&std::abs(player.x-f.x)<=f.width/2+14){player.y=f.y;player.vy=0;player.grounded=true;player.checkpoint=i;break;}}
    player.best=std::max(player.best,player.y);
    if(player.y<camera-120){
        int safe=std::clamp(player.checkpoint,0,int(platforms.size())-1);
        if(platforms[safe].y<camera-40)for(int i=safe+1;i<platforms.size()&&platforms[i].y<=camera+100;++i)safe=i;
        player.checkpoint=safe;const auto& f=platforms[safe];player.x=f.x;player.y=f.y;player.vx=player.vy=0;player.grounded=true;
    }
}
void TowerClimberRules::step(){if(winner>=0)return;++tick;if(tick<=60)return;advance(0);advance(1);
    if(players[0].y>=Goal&&players[1].y>=Goal)winner=2;else if(players[0].y>=Goal)winner=0;else if(players[1].y>=Goal)winner=1;
    camera=std::max(0,std::max(players[0].best,players[1].best)-420);
    if(winner<0&&tick>=1800)winner=players[0].best==players[1].best?2:(players[0].best>players[1].best?0:1);}
int TowerClimberRules::bot(int p) const {if(p<0||p>1)return -1;int target=std::min(players[p].checkpoint+1,platforms.size()-1),delta=platforms[target].x-players[p].x;return std::abs(delta)<18?-1:(delta>0?1:3);}
int TowerClimberRules::botAction(int p) const {if(p<0||p>1||!players[p].grounded||tick<60)return -1;int target=std::min(players[p].checkpoint+1,platforms.size()-1);return std::abs(platforms[target].x-players[p].x)<=125?0:-1;}
QJsonObject TowerClimberRules::view() const {
    QJsonArray floors,racers;for(const auto& f:platforms)floors.append(QJsonObject{{"x",f.x},{"y",f.y},{"width",f.width}});
    for(const auto& p:players)racers.append(QJsonObject{{"x",p.x},{"y",p.y},{"vx",p.vx},{"vy",p.vy},{"grounded",p.grounded},{"checkpoint",p.checkpoint},{"best",p.best}});
    return {{"tick",tick},{"winner",winner},{"camera",camera},{"goal",Goal},{"level",level},{"course",courseName()},{"platforms",floors},{"players",racers},{"width",960},{"height",540}};
}
bool TowerClimberRules::validView(const QJsonObject& s) const {
    if(!baseView(s)||!integer(s["tick"],0,1000000)||!integer(s["camera"],0,Goal)||s["goal"]!=Goal||!integer(s["level"],0,2)||s["level"].toInt()!=level||s["course"].toString()!=courseName()||s["width"]!=960||s["height"]!=540||!s["platforms"].isArray()||s["platforms"].toArray().size()!=platforms.size()||!s["players"].isArray()||s["players"].toArray().size()!=2)return false;
    for(const auto& v:s["platforms"].toArray()){auto f=v.toObject();if(!integer(f["x"],110,850)||!integer(f["y"],0,2100)||!integer(f["width"],120,300))return false;}
    for(const auto& v:s["players"].toArray()){auto p=v.toObject();if(!integer(p["x"],18,942)||!integer(p["y"],-120,2000)||!integer(p["vx"],-7,7)||!integer(p["vy"],-15,14)||!integer(p["checkpoint"],0,platforms.size()-1)||!integer(p["best"],0,2000)||!p["grounded"].isBool())return false;}
    return true;
}
}
