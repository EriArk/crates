# Button Wars

![Button Wars in play on Linux](docs/play.png)

**Playable source implementation:** a five-round reaction duel built on the
shared Crates arcade runtime. Wait through a random interval, then press **TAP**
when the signal changes. A false start gives the point to the other side. The
practice bot reacts after a seeded delay; two local players can use separate
controllers or touch buttons, and admitted Lobby matches use the existing
two-seat reliable record protocol.

The game displays reaction time in milliseconds, rounded to the simulation tick (about 33 ms). It is
for casual play; network latency affects remote reaction results and they are
not ranked or server-verified. No currency or progression is awarded.

Build and packaging use the [shared arcade instructions](../arcade-common/README.md).
The GPL-3.0-or-later source and artwork are original to this project.

## Current scope

For online play, install the same version on both devices. Open Lobby, invite a
friend and select Button Wars. Both players choose Ready, then the host starts.
The in-game Open Lobby button returns you to the shell when its SDK is available.
Both players vote for a rematch. Leaving a match keeps the lobby together.

Press the primary gamepad button, tap your on-screen button, or use Space (Mint)
and Enter (Coral) on one keyboard. Touch scores on press. The round banner
identifies false starts, missed signals and successful taps.

[Waiting for the signal](docs/wait.png) · [Round result](docs/score.png)
