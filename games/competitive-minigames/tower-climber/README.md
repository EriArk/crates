# Tower Climber

![Tower Climber design preview, not a captured build](docs/play.png)

Climb a seeded tower of narrow ledges. Each round chooses **Skyline Lift**,
**Switchback Ridge**, or **Corkscrew Spire**. Steer left or right, jump with
**A / TAP**, and reach the 1,550-unit summit before your rival. A fall returns
you to a safe ledge near the bottom of the visible course. A practice bot aims
for the next ledge on the same course.

Play against the bot, pass two local controllers/touch areas, or enter an admitted
two-player TrainerOS Lobby match. The host simulates the course through the
existing reliable arcade protocol. No persistent progress, rewards, or ranked
results are attached. Physical controls and device performance remain unverified.

Build and packaging use the [shared arcade instructions](../arcade-common/README.md).
The board preview is an illustration, not a captured running build.

The source implementation is experimental: it is not packaged or published, and
physical-controller behavior and device performance have not been accepted.
Course details and the source-only protocol update are in [COURSES.md](docs/COURSES.md).
