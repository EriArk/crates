// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include "Rules.h"
#include <QVector>
#include <array>
namespace arcade {
class ArrowArenaRules final : public Rules {
public:
    static constexpr int Width=960,Height=540,Ground=450,Limit=3600,Goal=3;
    struct Archer { int angle=45,score=0,cooldown=0; };
    struct Arrow { int owner=0,x=0,y=0,vx=0,vy=0,age=0; };
    int tick=0,winner=-1,wind=0;quint32 seed=1;std::array<Archer,2> archers{};std::array<int,2> directions{-1,-1};QVector<Arrow> arrows;
    void reset(quint32 seed) override;void input(int player,int direction) override;void action(int player,int action) override;
    void step() override;int bot(int player) const override;int botAction(int player) const override;
    QJsonObject view() const override;bool validView(const QJsonObject&) const override;
private:int bestAim(int player) const;void fire(int player);int targetX(int player) const;
};
}
