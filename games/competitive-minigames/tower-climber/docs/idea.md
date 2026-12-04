# Tower Climber — course rules

Each match builds one of three deterministic courses on every client: Skyline
Lift, Switchback Ridge, or Corkscrew Spire. All share a broad starting deck and
28 platforms; the course seed selects the horizontal route, while ledges narrow
higher up. Players steer and jump in a 30 Hz simulation. Landing records a
checkpoint; a fall below the camera returns the player to it. If that checkpoint
is outside the visible course, recovery moves it to the highest safe ledge still
in view.

The first player to reach 1,550 units wins. If neither reaches the summit within
60 seconds, the higher attained height wins and equal heights draw. The practice
bot aims at the next platform in the host-generated course. This is casual
client-hosted play through the existing arcade channel, not ranked verification.
The expanded snapshot is `tower-climber.3`; it does not interoperate with `.2`
clients. The source branch is not packaged or published.
