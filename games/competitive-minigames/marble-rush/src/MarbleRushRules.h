// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include "Rules.h"
#include <QPoint>
#include <QVector>
#include <array>
namespace arcade {
class MarbleRushRules final : public Rules {
public:
    static constexpr int Width=960,Height=540,GateCount=5,Limit=2700;
    struct Ball { int x=0,y=0,vx=0,vy=0,next=0,boost=0,cooldown=0; };
    int tick=0,winner=-1;std::array<Ball,2> balls{};std::array<int,2> directions{-1,-1};QVector<QPoint> gates,bumpers;
    void reset(quint32 seed) override;void input(int player,int direction) override;void action(int player,int action) override;
    void step() override;int bot(int player) const override;int botAction(int player) const override;
    QJsonObject view() const override;bool validView(const QJsonObject&) const override;
private:void moveBall(int player);QPoint gate(int index) const;
};
}
