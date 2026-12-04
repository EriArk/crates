# Button Wars

![Button Wars design preview, not a captured build](docs/play.png)

**Playable source implementation:** a best-of-five reaction duel built on the
shared Crates arcade runtime. Wait through a random interval, then press **TAP**
when the signal changes. A false start gives the point to the other side. The
practice bot reacts after a seeded delay; two local players can use separate
controllers or touch buttons, and admitted Lobby matches use the existing
two-seat reliable record protocol.

The game reports reaction time in simulation ticks (30 ticks per second). It is
for casual play; network latency affects remote reaction results and they are
not ranked or server-verified. No currency or progression is awarded.

Build and packaging use the [shared arcade instructions](../arcade-common/README.md).
The GPL-3.0-or-later source and artwork are original to this project.

## Current scope

This is an experimental source implementation on the working branch. It has not
been packaged, published, or accepted on handheld controls. Remote reaction
times are latency-sensitive; the result is not suitable for ranked records.
The board preview is an illustration of the UI, not a captured running build.
