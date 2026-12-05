# Competitive mini-games

This collection contains compact two-player games that share the Crates arcade
runtime, controls, local play and the existing TrainerOS Lobby integration.
Rules and source are separate from signed catalogue packages: source presence
does not claim a public release, managed installation or handheld acceptance.

## Shared-runtime games

Fourteen source games are registered in the common CMake build and menu:

- [Pong](pong/) — paddle duel.
- [Snake Arena](snake-arena/) — shared-field survival.
- [Light Cycles](light-cycles/) — trail-avoidance race.
- [Falling Blocks](falling-blocks/) — competitive falling-block puzzle.
- [Minesweeper Race](minesweeper-race/) — mirrored minefield race.
- [Chain Reaction](chain-reaction/) — cascading colour puzzle.
- [Brick Racing](mini-racing/) — five-lane sprint.
- [Brick Tanks](tanks/) — destructible-cover arena.
- [Button Wars](button-wars/) — reaction and false-start duel.
- [Tower Climber](tower-climber/) — vertical platform race with three seeded courses.
- [Territory Wars](territory-wars/) — simultaneous tile-claiming strategy.
- [Marble Rush](marble-rush/) — gate race with momentum, bumpers and boosts.
- [Arrow Arena](arrow-arena/) — wind-aware archery duel.
- [Echo Relay](echo-relay/) — memorize and repeat a changing arrow signal.

The last five entries are new source implementations in the current work branch.
They reuse the same authoritative rules loop and package contract. Native build,
signed package publication, ARM64 performance and physical handheld controls are
still separate acceptance steps.

## Other game projects

- [Micro Rally](micro-rally/) is a separate Godot game. Two additional routes,
  Copper Coast and Cinder Circuit, are included in its quick-play rotation.
- [Pocket Artillery](pocket-artillery/) is a separate turn-based artillery duel.
- [Remaining game concepts](docs/idea.md) are proposals, not source implementations.

## Shared foundation and build

Each game owns its deterministic rules and board while the common library owns
the menu, controller/touch mapping, avatars, Lobby handshake, ordered input
records, snapshot validation and rematch lifecycle. The Lobby host remains the
casual match authority; this does not provide ranked-result verification or a
new relay service. See [the shared architecture](docs/shared-approach.md),
[results and ratings](docs/ratings.md), and [controls and presentation](docs/controls-and-presentation.md).

Build and test instructions, protocol identities, packaging boundaries and
current limitations are documented in the [arcade runtime guide](arcade-common/README.md).
The [mini-game implementation review](docs/IMPLEMENTATION_REVIEW_2026-12-04_RU.md)
records the current code scope, checked items and remaining work in Russian.
