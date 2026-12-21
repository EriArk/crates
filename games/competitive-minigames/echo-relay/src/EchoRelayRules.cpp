// SPDX-License-Identifier: GPL-3.0-or-later
#include "EchoRelayRules.h"
#include <algorithm>

namespace arcade {
void EchoRelayRules::reset(quint32 value) {
    seed=value?value:1;tick=0;winner=-1;round=1;scores={0,0};entries={};wrong={false,false};
    phase=0;showTicks=0;elapsed=0;intermission=0;nextRound();
}
void EchoRelayRules::nextRound() {
    prompt.clear();entries={};wrong={false,false};elapsed=0;intermission=0;phase=0;
    const int length=4+int(random(seed)%3);
    for(int i=0;i<length;++i)prompt.append(int(random(seed)%4));
    showTicks=48+length*12;
}
void EchoRelayRules::input(int player,int direction) {
    if(player<0||player>1||phase!=1||winner!=-1||direction<0||direction>3||wrong[player])return;
    auto& answer=entries[player];
    if(answer.size()<prompt.size())answer.append(direction);
}
void EchoRelayRules::action(int player,int value) {
    if(player<0||player>1||phase!=1||winner!=-1||(value!=0&&value!=1))return;
    auto& answer=entries[player];
    if(value==1){answer.clear();wrong[player]=false;return;}
    if(wrong[player])return;
    if(answer.size()!=prompt.size())return;
    if(answer==prompt){++scores[player];endRound(player);}
    else wrong[player]=true;
}
void EchoRelayRules::endRound(int scoredPlayer) {
    phase=2;intermission=45;
    if(scoredPlayer>=0&&scores[scoredPlayer]>=3){winner=scoredPlayer;return;}
    if(round>=5){winner=scores[0]==scores[1]?2:(scores[0]>scores[1]?0:1);return;}
}
void EchoRelayRules::step() {
    if(winner!=-1)return;
    ++tick;
    if(phase==0){if(--showTicks<=0){phase=1;elapsed=0;}return;}
    if(phase==1){if(++elapsed>=600)endRound();return;}
    if(phase==2&&intermission>0&&--intermission==0){++round;nextRound();}
}
int EchoRelayRules::bot(int player) const {
    if(player!=1||phase!=1||winner!=-1||wrong[1]||entries[1].size()>=prompt.size())return -1;
    return elapsed%8==1?prompt[entries[1].size()]:-1;
}
int EchoRelayRules::botAction(int player) const {
    return player==1&&phase==1&&winner==-1&&!wrong[1]&&entries[1].size()==prompt.size()?0:-1;
}
QJsonObject EchoRelayRules::view() const {
    QJsonArray code,first,second;
    for(int v:prompt)code.append(v);
    for(int v:entries[0])first.append(v);
    for(int v:entries[1])second.append(v);
    return {{"tick",tick},{"winner",winner},{"phase",phase},{"round",round},{"show",showTicks},{"elapsed",elapsed},
            {"intermission",intermission},{"prompt",code},{"e0",first},{"e1",second},
            {"wrong0",wrong[0]},{"wrong1",wrong[1]},{"s0",scores[0]},{"s1",scores[1]}};
}
bool EchoRelayRules::validView(const QJsonObject& state) const {
    if(!baseView(state)||!integer(state["phase"],0,2)||!integer(state["round"],1,5)
       ||!integer(state["show"],0,120)||!integer(state["elapsed"],0,600)
       ||!integer(state["intermission"],0,45)||!integer(state["s0"],0,3)||!integer(state["s1"],0,3)
       ||!state["wrong0"].isBool()||!state["wrong1"].isBool()
       ||!state["prompt"].isArray()||!state["e0"].isArray()||!state["e1"].isArray())return false;
    const auto promptValue=state["prompt"].toArray(),first=state["e0"].toArray(),second=state["e1"].toArray();
    if(promptValue.size()<4||promptValue.size()>6||first.size()>promptValue.size()||second.size()>promptValue.size())return false;
    for(const auto& v:promptValue)if(!integer(v,0,3))return false;
    for(const auto& v:first)if(!integer(v,0,3))return false;
    for(const auto& v:second)if(!integer(v,0,3))return false;
    const auto matchesPrefix=[&](const QJsonArray& answer){for(int i=0;i<answer.size();++i)if(answer[i]!=promptValue[i])return false;return true;};
    const bool wrong0=state["wrong0"].toBool(),wrong1=state["wrong1"].toBool();
    if(state["phase"].toInt()==0&&(!first.isEmpty()||!second.isEmpty()||wrong0||wrong1))return false;
    if(state["phase"].toInt()==1){
        if((wrong0&&(first.size()!=promptValue.size()||matchesPrefix(first)))
           ||(wrong1&&(second.size()!=promptValue.size()||matchesPrefix(second))))return false;
        if((!wrong0&&!matchesPrefix(first))||(!wrong1&&!matchesPrefix(second)))return false;
    }
    if(state["phase"].toInt()==0&&state["show"].toInt()==0)return false;
    if(state["phase"].toInt()!=0&&state["show"].toInt()!=0)return false;
    if(state["phase"].toInt()==2&&state["intermission"].toInt()==0&&state["winner"].toInt()==-1)return false;
    if(state["winner"].toInt()!=-1&&state["phase"].toInt()!=2)return false;
    const int resolved=state["winner"].toInt(),score0=state["s0"].toInt(),score1=state["s1"].toInt(),roundValue=state["round"].toInt();
    if(roundValue==5&&state["phase"].toInt()==2&&resolved==-1)return false;
    if(resolved==2&&(roundValue!=5||score0!=score1))return false;
    if(resolved==0&&((score0<3&&!(roundValue==5&&score0>score1))||score1>=3))return false;
    if(resolved==1&&((score1<3&&!(roundValue==5&&score1>score0))||score0>=3))return false;
    return true;
}
}
