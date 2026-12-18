# Crates — Games and Apps for OctoFox OS

Games, apps, widgets and extensions for OctoFox OS. Most entries are currently
concepts; implementation and verification are recorded per project.

**Implemented projects:**

- [Micro Rally](games/competitive-minigames/micro-rally/) — coastal races, an arena and the Deadwater battle royale.
- [Bazaar](games/bazaar/) — Festival Park, the island counter, the Toy Gallery and Wanage.
- [Pocket Golf](games/pocket-golf/) — play the Open 7 greens solo, in a local pair or with a Lobby party. Festival visitors can enter the three-hole cup.

- [Session Timer](widgets/session-timer/) — a session stopwatch, Start widget and
  optional break reminders.
- [Pocket Artillery](games/competitive-minigames/pocket-artillery/) — a two-player
  duel with destructible terrain, local pass-controller play and optional TrainerOS Lobby integration.

These projects have experimental x86_64 and ARM64 builds in the signed TrainerOS
catalogue. Public download, installation and managed launch have been checked;
device evidence and remaining gameplay/network acceptance are recorded per version
in [PROJECT_STATUS](PROJECT_STATUS.md), not implied by package availability.

**New experimental desktop games:** [Pong](games/competitive-minigames/pong/),
[Snake Arena](games/competitive-minigames/snake-arena/) and
[Light Cycles](games/competitive-minigames/light-cycles/) add bot practice,
simultaneous local controls and matches through TrainerOS Lobby. Their separate
Linux packages are published and installed on Odin/Flip. New 0.1.2 packages add
Lobby-first launch and player portraits; separate-network acceptance remains open.

**Next games prepared:** [Falling Blocks](games/competitive-minigames/falling-blocks/),
[Minesweeper Race](games/competitive-minigames/minesweeper-race/) and
[Chain Reaction](games/competitive-minigames/chain-reaction/). These are now published
alongside the other native arcades; the preparation report below is historical.
See [the handoff](games/competitive-minigames/docs/puzzle-trio-preparation.md).

**Brick Game duo prepared:** [Brick Racing](games/competitive-minigames/mini-racing/)
and [Brick Tanks](games/competitive-minigames/tanks/) add shared-road overtaking
and destructible-cover duels, plus training bots. Both are published native games.
[Preparation and handoff](games/competitive-minigames/docs/brick-duo-preparation.md).

**New shared-runtime game source:** the competitive arcade branch adds
[Tower Climber](games/competitive-minigames/tower-climber/),
[Territory Wars](games/competitive-minigames/territory-wars/),
[Marble Rush](games/competitive-minigames/marble-rush/),
[Arrow Arena](games/competitive-minigames/arrow-arena/) and
[Echo Relay](games/competitive-minigames/echo-relay/). These five are wired into
the common rules, menus, activity records and tests. They are source previews
only: no signed release or handheld installation is claimed. [Micro Rally](games/competitive-minigames/micro-rally/)
adds Copper Coast and Cinder Circuit to quick play; Tower Climber has three
seeded courses. See the [implementation review](games/competitive-minigames/docs/IMPLEMENTATION_REVIEW_2026-12-04_RU.md).

**Experimental Linux x86_64 / ARM64 downloads:**
[Session Timer 0.1.0](https://github.com/EriArk/crates/releases/tag/session-timer-v0.1.0)
and [all game releases](https://github.com/EriArk/crates/releases).
Each release includes architecture-specific packages/installer records and the same
matching source archive. ARM additions use `SHA256SUMS-aarch64`; earlier x86_64
assets and `SHA256SUMS` remain unchanged. The x86_64 baseline uses Qt 6.4;
ARM64 targets Fedora 44 / Qt 6.11.2 with the host SDL2 runtime. TrainerOS integration
requires a compatible Platform SDK v1 and architecture-aware Crates helpers.

## Catalog

- [Games](games/) — [25 competitive mini-game projects](games/competitive-minigames/) and [interactive game shows](games/game-shows/).
- [Widgets](widgets/) — Start Dashboard widgets, including [Music Radio](widgets/music-radio/).
- [Apps](apps/) — standalone applications.
- [Extensions](extensions/) — optional integrations and features, including [Ghost Racing](extensions/ghost-racing/).
- [Game Tools](game-tools/) — [Speedrun Timer](game-tools/speedrun-timer/) and [deferred ideas](game-tools/ideas-for-later.md).
- [Unclassified Concepts](concepts/) — early ideas such as [Fluxer clans](concepts/clan-battles/) and [achievement coins](concepts/achievement-coins/); final packaging and ownership undecided.

## Architecture notes

- [Competitive mini-game shared approach](games/competitive-minigames/docs/shared-approach.md)
- [Competitive mini-game results & ratings](games/competitive-minigames/docs/ratings.md)
- [Opt-in support in other Fluxer communities](games/competitive-minigames/docs/community-support.md), including a future [clan-battle concept](concepts/clan-battles/)
- [Selected TrainerOS core ideas (not Crates)](docs/traineros-core-proposals.md)
- [TrainerOS ecosystem: first-party exclusives, account & monetization](docs/traineros-ecosystem.md) — AbyssTail games rely on common TrainerOS services, one shared coin economy, open cosmetics shop, Patreon/Ko-fi earnings multiplier up to ×3 and optional dev/beta access; **concept, not shipped**.
- [TrainerOS Backend integration](docs/backend-integration.md) — hosting boundaries, trusted match results, shared wallet/identity and official Crates metadata/install recipe policy.

Not all brainstormed ideas are accepted; only explicitly selected projects are recorded here. There are **no approved game addon projects yet**, and proposed author-creation tools from the initial brainstorm have not been selected.

Documentation records intent, not a claim that the applications or platform integration already work.
