// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include "Rules.h"
#include <QPoint>
#include <QVector>
#include <array>
namespace arcade {
class TerritoryWarsRules final : public Rules {
public:
    static constexpr int Width=24,Height=14,Goal=80;
    struct Player { QPoint pos;int score=0,cooldown=0,face=1,dash=0; };
    int tick=0,winner=-1;QVector<int> cells;std::array<Player,2> players;std::array<int,2> directions{-1,-1};
    void reset(quint32 seed) override;void input(int player,int direction) override;void action(int player,int action) override;
    void step() override;int bot(int player) const override;int botAction(int player) const override;
    QJsonObject view() const override;bool validView(const QJsonObject&) const override;
private:QPoint destination(QPoint from,int direction) const;bool passable(QPoint point,int player) const;void move(int player);int territory(int player) const;
};
}
