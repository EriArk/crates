// SPDX-License-Identifier: GPL-3.0-or-later
#include "TerritoryWarsRules.h"
#include <algorithm>
namespace arcade {
QPoint TerritoryWarsRules::destination(QPoint p,int d) const {static const QPoint delta[]={{0,-1},{1,0},{0,1},{-1,0}};auto v=p+delta[d];return {(v.x()+Width)%Width,(v.y()+Height)%Height};}
bool TerritoryWarsRules::passable(QPoint p,int player) const {const int tile=cells[p.y()*Width+p.x()];return tile!=3&&tile!=2-player;}
int TerritoryWarsRules::territory(int p) const {return int(std::count(cells.cbegin(),cells.cend(),p+1));}
void TerritoryWarsRules::reset(quint32 seed){
    tick=0;winner=-1;directions={-1,-1};cells=QVector<int>(Width*Height,0);
    for(auto p:{QPoint(9,4),QPoint(10,4),QPoint(13,9),QPoint(14,9),QPoint(11,6),QPoint(12,7)})cells[p.y()*Width+p.x()]=3;
    players={Player{QPoint(2,7),0,0,1,0},Player{QPoint(21,7),0,0,3,0}};
    for(int p=0;p<2;++p)for(int dy=-1;dy<=1;++dy)for(int dx=-1;dx<=1;++dx){auto q=players[p].pos+QPoint(dx,dy);q.setX((q.x()+Width)%Width);q.setY((q.y()+Height)%Height);if(cells[q.y()*Width+q.x()]!=3)cells[q.y()*Width+q.x()]=p+1;}
    Q_UNUSED(seed);for(int p=0;p<2;++p)players[p].score=territory(p);
}
void TerritoryWarsRules::input(int p,int d){if(p>=0&&p<2&&d>=-1&&d<4){directions[p]=d;if(d>=0)players[p].face=d;}}
void TerritoryWarsRules::action(int p,int a){if(p>=0&&p<2&&a==0&&tick>=60&&winner<0&&players[p].cooldown==0){players[p].dash=1;players[p].cooldown=90;}}
void TerritoryWarsRules::move(int p){int steps=players[p].dash?2:1;players[p].dash=0;const int d=directions[p];if(d<0)return;for(int n=0;n<steps;++n){QPoint to=destination(players[p].pos,d);if(!passable(to,p)||to==players[1-p].pos)break;players[p].pos=to;int& tile=cells[to.y()*Width+to.x()];if(tile==0){tile=p+1;++players[p].score;}}}
void TerritoryWarsRules::step(){
    if(winner>=0)return;++tick;for(auto& p:players)if(p.cooldown>0)--p.cooldown;if(tick<60||tick%6)return;
    const QPoint from0=players[0].pos,from1=players[1].pos;QPoint to0=directions[0]<0?from0:destination(from0,directions[0]),to1=directions[1]<0?from1:destination(from1,directions[1]);
    if(to0==to1||(to0==from1&&to1==from0))players[0].dash=players[1].dash=0;else{move(0);move(1);}
    for(int p=0;p<2;++p)players[p].score=territory(p);const bool a=players[0].score>=Goal,b=players[1].score>=Goal;
    if(a||b)winner=a&&b?2:(a?0:1);if(winner<0&&tick>=2700)winner=players[0].score==players[1].score?2:(players[0].score>players[1].score?0:1);
}
int TerritoryWarsRules::bot(int p) const {if(p<0||p>1)return -1;int best=-10000,bestD=players[p].face;for(int offset=0;offset<4;++offset){int d=(tick/6+offset+p)%4;QPoint q=destination(players[p].pos,d);if(!passable(q,p)||q==players[1-p].pos)continue;int score=cells[q.y()*Width+q.x()]==0?20:2;for(int a=0;a<4;++a){QPoint n=destination(q,a);if(cells[n.y()*Width+n.x()]==0)score+=3;}if(score>best){best=score;bestD=d;}}return bestD;}
int TerritoryWarsRules::botAction(int p) const {return p>=0&&p<2&&players[p].cooldown==0?0:-1;}
QJsonObject TerritoryWarsRules::view() const {QJsonArray board,roster;for(int c:cells)board.append(c);for(int p=0;p<2;++p){const auto& v=players[p];roster.append(QJsonObject{{"x",v.pos.x()},{"y",v.pos.y()},{"face",v.face},{"score",v.score},{"cooldown",v.cooldown}});}return {{"tick",tick},{"winner",winner},{"width",Width},{"height",Height},{"goal",Goal},{"cells",board},{"players",roster}};}
bool TerritoryWarsRules::validView(const QJsonObject& s) const {
    if(!baseView(s)||!integer(s["tick"],0,2700)||s["width"]!=Width||s["height"]!=Height||s["goal"]!=Goal||!s["cells"].isArray()||s["cells"].toArray().size()!=Width*Height||!s["players"].isArray()||s["players"].toArray().size()!=2)return false;
    int totals[2]={0,0};for(const auto& c:s["cells"].toArray()){if(!integer(c,0,3))return false;if(c.toInt()==1)++totals[0];if(c.toInt()==2)++totals[1];}
    for(int i=0;i<2;++i){auto p=s["players"].toArray()[i].toObject();if(!integer(p["x"],0,Width-1)||!integer(p["y"],0,Height-1)||!integer(p["face"],0,3)||!integer(p["score"],0,Width*Height)||p["score"].toInt()!=totals[i]||!integer(p["cooldown"],0,90)||s["cells"].toArray()[p["y"].toInt()*Width+p["x"].toInt()].toInt()!=i+1)return false;}
    return true;
}
}
