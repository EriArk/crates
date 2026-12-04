// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include "Rules.h"
#include <array>
#include <QVector>
namespace arcade {
class TowerClimberRules final : public Rules {
public:
    static constexpr int Goal=1550;
    struct Platform { int x=0,y=0,width=0; };
    struct Player { int x=0,y=0,vx=0,vy=0,checkpoint=0,best=0;bool grounded=true; };
    int tick=0,winner=-1,camera=0,level=0;
    QVector<Platform> platforms;std::array<Player,2> players;std::array<int,2> directions{-1,-1};
    void reset(quint32 seed) override;void input(int player,int direction) override;
    void action(int player,int action) override;void step() override;
    int bot(int player) const override;int botAction(int player) const override;
    QJsonObject view() const override;bool validView(const QJsonObject&) const override;
    QString courseName() const;
private:void advance(int player);
};
}
