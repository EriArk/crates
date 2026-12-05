# Arrow Arena — rules

Each archer stands at a fixed end of the field and aims between 20° and 70°.
Up and Down adjust one degree per simulation tick; Fire releases a projectile.
Gravity pulls every arrow down while a light horizontal wind changes every
eight seconds. Land three hits to win. A two-minute round ends on score, with a
draw if tied.

The practice bot searches candidate launch angles against the current wind.
Arrows use bounded integer snapshots and are simulated by the organizer. This
is a casual duel without stored results or rewards.
