// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include "Rules.h"
#include <QVector>
#include <array>

namespace arcade {
class EchoRelayRules final : public Rules {
public:
    int tick=0,winner=-1,phase=0,round=1,showTicks=0,elapsed=0,intermission=0;
    std::array<int,2> scores{0,0};
    std::array<QVector<int>,2> entries;
    std::array<bool,2> wrong{false,false};
    QVector<int> prompt;
    quint32 seed=1;
    void reset(quint32 value) override;
    void input(int player,int direction) override;
    void action(int player,int action) override;
    void step() override;
    int bot(int player) const override;
    int botAction(int player) const override;
    QJsonObject view() const override;
    bool validView(const QJsonObject&) const override;
private:
    void nextRound();
    void endRound(int scoredPlayer=-1);
};
}
