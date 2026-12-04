// SPDX-License-Identifier: GPL-3.0-or-later
#include "ButtonWarsRules.h"
#include <algorithm>

namespace arcade {
void ButtonWarsRules::reset(quint32 value) {
    seed=value?value:1;tick=0;winner=-1;phase=0;round=0;cueTick=0;
    scores={0,0};reaction={-1,-1};falseStarts={0,0};intermission=0;
    nextCue();
}
void ButtonWarsRules::nextCue() {
    phase=0;
    waitTicks=45+int(random(seed)%76);
    botDelay=7+int(random(seed)%18);
}
void ButtonWarsRules::finishRound() {
    ++round;phase=2;intermission=24;
    if(round>=5)winner=scores[0]==scores[1]?2:(scores[0]>scores[1]?0:1);
}
void ButtonWarsRules::action(int player,int actionValue) {
    if(player<0||player>1||actionValue!=0||winner!=-1||tick<60||phase==2)return;
    if(phase==0){++falseStarts[player];++scores[1-player];finishRound();return;}
    reaction[player]=tick-cueTick;++scores[player];finishRound();
}
void ButtonWarsRules::step() {
    if(winner!=-1)return;
    ++tick;
    if(tick<60)return;
    if(phase==0){if(--waitTicks<=0){phase=1;cueTick=tick;}return;}
    if(phase==1){if(tick-cueTick>=90)finishRound();return;}
    if(intermission>0)--intermission;
    if(intermission==0&&winner==-1)nextCue();
}
int ButtonWarsRules::botAction(int player) const {
    return player==1&&winner==-1&&phase==1&&tick-cueTick>=botDelay?0:-1;
}
QJsonObject ButtonWarsRules::view() const {
    return {{"tick",tick},{"winner",winner},{"phase",phase},{"round",round},
            {"cueTick",cueTick},{"wait",waitTicks},{"intermission",intermission},
            {"botDelay",botDelay},{"s0",scores[0]},{"s1",scores[1]},
            {"r0",reaction[0]},{"r1",reaction[1]},
            {"f0",falseStarts[0]},{"f1",falseStarts[1]},{"width",960},{"height",540}};
}
bool ButtonWarsRules::validView(const QJsonObject& s) const {
    return baseView(s)&&integer(s["tick"],0,1000000)&&integer(s["phase"],0,2)
        &&integer(s["round"],0,5)&&integer(s["cueTick"],0,1000000)
        &&integer(s["wait"],0,121)&&integer(s["intermission"],0,24)
        &&integer(s["botDelay"],7,24)&&integer(s["s0"],0,5)&&integer(s["s1"],0,5)
        &&integer(s["r0"],-1,90)&&integer(s["r1"],-1,90)
        &&integer(s["f0"],0,5)&&integer(s["f1"],0,5)
        &&integer(s["width"],960,960)&&integer(s["height"],540,540)
        &&(s["winner"].toInt()==-1||s["round"].toInt()>=5);
}
}
