# Tower Climber courses

Every new match uses the shared round seed to choose and build one of three
routes. Both Lobby players receive the same course ID and name in the host
snapshot.

| Seed remainder | Course | Route character |
| ---: | --- | --- |
| 0 | Skyline Lift | Seeded open platform route with broad lateral choices |
| 1 | Switchback Ridge | Repeating outward and inward ledge runs |
| 2 | Corkscrew Spire | Alternating left and right ramps around the tower |

All courses keep the same 29 platforms, 1,550-unit summit, movement, recovery,
and scoring rules. The bot follows the next platform in the selected route. No
course progress or reward is saved to a profile.

The snapshot now includes the course name and ID. The activity protocol is
therefore `tower-climber.3`; older `.2` clients are incompatible and must not be
matched with this source version. No package or release is produced here.

`ArcadeTests::towerClimberSeededCourseJumpAndRecovery` checks the three seed
families and snapshot validation. The existing `arcade_host` lifecycle test
drives the bot through Lobby. Native build tools and Qt are unavailable in the
current environment, so neither C++ test has been executed here. A matching
build should run the repository's `ctest --output-on-failure` after CMake
configuration. A separate integer logic mirror drove the bot through 100 seeds;
all reached the summit within 587 simulation ticks. That mirror is not a native
build or engine test.
