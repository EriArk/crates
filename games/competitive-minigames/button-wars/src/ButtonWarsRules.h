// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include "Rules.h"
#include <array>

namespace arcade {
class ButtonWarsRules final : public Rules {
public:
    int tick=0,winner=-1,phase=0,round=0,cueTick=0,waitTicks=0,intermission=0;
    std::array<int,2> scores{0,0},reaction{ -1,-1 },falseStarts{0,0};
    quint32 seed=1;
    int botDelay=12;
    QString outcome;
    void reset(quint32 value) override;
    void input(int,int) override {}
    void action(int player,int action) override;
    void step() override;
    int bot(int) const override { return -1; }
    int botAction(int player) const override;
    QJsonObject view() const override;
    bool validView(const QJsonObject&) const override;
private:
    void finishRound();
    void nextCue();
};
}
