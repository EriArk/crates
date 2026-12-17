# Bazaar — Festival market

**Market wares** shows a shelf of offers. Focus a card for the full quote.
Open **My goods** to change a price or withdraw a listing. The rental office
adds the keeper's fee to the stall price before the keeper selection.
Use **Resolve payment** to check an outstanding receipt before buying again.

The clan dashboard links to the member roster, territory, storage and projects.
Select a member to inspect their role. Owners can manage access there.
**Territory** shows the four bridge directions, attached sites and the current
position. The travel actions require the corresponding research.

Follow **Sky wheel** near the south end of the market to the pier. Use the
platform to board, look around with the usual camera controls, and leave
at any time. After one lap you step back onto the pier. **Market stalls**
takes you back to the square. The pier and pause menu also offer **Return
to ship** on visits from Egregore. The wheel ride is local. Other visitors
see your character at the boarding point.

The same waterfront geometry in `scripts/skyport.gd` is staged by Egregore
alongside the exported Crates pack. The original seven walker routes retain
their network IDs. The extra pier walker uses an optional snapshot field.

Outdoors the compass follows the camera. Landmark icons point to the market,
the harbour, the garden and the arena. Indoors only the headings remain.
The pause control stays in the upper right.

The shops, conversations, rental map, festival desk and pause menu share
Ship Home's vector icons, colours and input badges. In the fitting room use
the bumpers to turn. At Curios or the rental office they switch tabs.
The on-screen controls stay available for mouse and touch.

Open **Online → Bazaar → Festival Park** with your OctoFox account.
Vale's park map shows the weekly rent. Choose a keeper and review the
full price in OctoFox OS. At your counter select **List profile item**, pick the item in your bag,
then adjust the asking price with left/right or enter it directly. Another player
can see up to three goods on the counter before opening it. Move up/down to inspect the shelf. Press **A** on a row or tap it to
review the item and the price together. **Profile inventory** shows the delivered item. If a reply is lost,
choose **Resolve last checkout** at Vale's desk, also after restarting the game
or host. Ordinary visits and the personal-world previews use the normal profile.

## Merchant shelves

Visit Wisp at THREAD for clothing or Rook at Curios for supplies and the scene decorator. Inspect a row to see the server quote and review the purchase in OctoFox. The merchant shelf shows checkout availability. The ship computer sells reusable blueprints for printing at home. Personal stalls accept eligible finished goods, including their applied colours.

## Beach counter and prize shelf

On a device provisioned with both disposable profiles, open the field menu and choose **Test · Mika** or **Test · Ren**. On Mika’s island, walk to the **Island Counter** sign. Mika buys the first stall for 500 Sparks and sets the weekly rent. Ren can hire a keeper for the week by covering the rent plus 100 Sparks. Visitors on the island see each other move. When the host leaves the remaining visitor hosts the world. Ownership stays with Mika.

At a rented counter, select a listed item to **Change price** or **Take back**. The tenant sees the most recent sale on return. Festival plush appear as toys with price tags. The five toys stand on a shelf beside the gallery. A ribbon marks every plush this profile has won, including toys later sold.

## First festival

Select **Free practice** at Toy Gallery or Wanage to play without spending Sparks. Practice scores stay at the stall and award no prizes. Back leaves practice. An unfinished prize round resumes first.

Festival tickets cost 10 Sparks. OctoFox OS shows the price and asks the active
player to confirm. Unused attempts stay with the profile if the player leaves.
In the field menu, **Enter festival test · Ren** switches both the festival and
inventory to the separate test wallet on a device provisioned with the lab.

At the **Toy Gallery**, west of Wanage, aim with the right stick and shoot with
R2, or tap ahead of a toy. The two moving rows are 6.55 m from the sights. Allow for the cork’s flight, especially near the middle of the rail. Each ticket has five shots. Knock down three different toys
and the third plush goes into the profile inventory.

Follow the park promenade south to the teal **Wanage** counter. Aim with the
left stick, arrow keys or a touch drag, then press **A** or **Throw ring**. Each
round gives you three rings. Time the release as the moving guide passes over the peg. The ring must clear the tip on its descent. The near peg scores one, the left two and the far
right three. A second visitor in your two-player Lobby party can see the throws
on a festival-enabled host.

Follow the paved path east from Wanage to **Aki** at the Festival Cup board.
**Local pair · tickets** opens Pocket Golf for two people sharing one controller.
Play three holes, then choose **Return to the arena** to see both totals.
Leaving midway ends the local cup without a score. Odin uses the installed
Pocket Golf art preview. Other installations can set `TRAINEROS_FESTIVAL_GOLF`
to its absolute launcher path. The local cup uses a private runtime directory.

For online play both devices need the festival SDK host and matching Pocket
Golf installations in Crates. Join the same two-person party in Lobby. The host
enters at Aki's desk, followed by the guest. Visitors can walk away and play
Wanage while waiting. Lobby starts the match when both are ready. The board
labels local, unranked and Backend-confirmed results separately. Local players
share one ticket. Online players each buy a ticket after forming a pair. Player-owned arena facilities and additional festival games are planned.

## Voices of Festival Park

Walk up to someone and press the **west face button** (Xbox **X**, Switch **Y**,
PlayStation **□**) or **F** to talk. At a staffed counter that opens the shop.
Use the **north button** or **T** to talk there instead. Use the same west button
to sit at a table or on a bench, and again to stand up. **E** still works.
Tap the floating action directly on touch. In a conversation, follow the
displayed confirm and back icons, or use **F** and **Esc**.

The shared world control is vendored from OctoFox OS `sdk/godot/interaction_cue.gd`.
Refresh its entry in `addons/traineros/SOURCE.json` together with the file.
`tests/interaction_cue.gd` checks both raw and Crates-mapped button events.

The original *Awning Waltz* loops while exploring. The field menu remembers
Music, Effects and Fountain separately. Footsteps follow the actual surface and
animal calls come from nearby residents and birds. The score, footfalls, calls
and syllables can be regenerated with Python 3 and ffmpeg using
`python3 tools/compose_bazaar.py`.

## THREAD outfit sets

Choose Traveller, Mage, Merchant, Captain, Botanist or Polar at THREAD. A full
set costs 50 Sparks and gives you four wearable inventory items. Each piece
can be traded and dyed separately. The four item buttons cycle the top,
trousers, footwear and hat independently. Use the small Buy button beside
a piece to order it. A mixed look never submits an unrelated full set.
Own outfit restores the clothes from the active SDK profile.

Bazaar loads the active host avatar on entry and when its resolved model changes.
Revision 13 adds directional eyes and a head turn on top of locomotion. Approach
a merchant or a sign to see the effect. At THREAD the avatar follows the active
pattern or control and releases it when the curtain closes.

Open **Online → Bazaar → Festival Park** on Flip 2 or Odin 2. Visit Vale in the
Stall Office to select a numbered counter on the park map. Browse a counter in
person or visit Wisp at THREAD. Choose a pattern to see the outfit on your avatar;
the booth curtain closes while it changes. Turn the model to inspect the details,
select **Own outfit** to compare, or press **B** to return to the shop. Guests
preview on a wooden dress form. Trying on clothes is free.
[Service screens and checks](docs/counter-evidence/README.md).

Version 0.0.10 adds [two empty personal starting worlds](docs/personal-worlds/README.md):
Mika’s sea island and Ren’s orbital station under glass. The central square stays
clear for future paid facilities; no Sparks spending is enabled.

A standalone Godot 4.7.2 prototype of TrainerOS's first official fantasy Bazaar.
The island separates a **festival market in a park** from a **town square with
houses and shops**, connected by paths to gardens, a harbor terrace and room for
future districts. The park has twelve stalls, flowers, lantern strings and a
working fountain. Hills, a grassy meadow, clouds and distance haze use the same
lightweight approach as Pocket Golf. Four signed buildings have enterable rooms and exits, including the Stall Office.

People, rabbits, yetis, dino, frog and bird folk inhabit the island: thirteen
merchants and seven pedestrians, with humans in the majority. Humans have five
skin tones and dark facial details. Six animated birds fly around the
districts and climb away from a nearby visitor. Residents greet, stroll, pause
at corners and stop for the player. [Appearances and animation checks](docs/RESIDENT_APPEARANCE.md).

The existing TrainerOS avatar SDK supplies the profile character. CC0 Quaternius
idle/walk/run/sprint/crouch/jump animations are retargeted by the optional shared
SDK helper; the donor model stays hidden.
Version 0.0.4 corrects the SDK arms-down / donor T-pose mismatch, shoulder helpers
and finger motion. [Deformation review and before/after](docs/ANIMATION_REPAIR.md).
Missing host/assets use a labelled guest capsule. Revocation or disconnection
removes profile identity and its retargeter. No personal model is bundled.
The official park uses your OctoFox account. The separate test wallet only
appears on devices set up with a lab host. Moss & Tea sells eight takeaway meals.
Buy food at the counter, then use it from the ship inventory.

[Rental office, NPC selection and trading preparation](docs/SERVICES.md): walk to
the office for twelve numbered places and native seller previews. NPCs cost 100
Sparks per rental. Initial weekly rent is 150 Sparks. The service
interfaces use OctoFox OS to read the Backend and review supported checkouts.
The tailor continues to offer free previews.

## Run from source

```sh
godot --headless --path games/bazaar --editor --import --quit
godot --path games/bazaar
```

Use Godot **4.7.2 Standard**, with Compatibility rendering by default. Optional
`TRAINEROS_SDK_ENDPOINT` uses the normal SDK endpoint discovery; do not put a
credential, machine path or personal avatar in the game. Pause → Use my TrainerOS
character explicitly reconnects. Ordinary standalone walking works offline.

- **Keyboard:** WASD moves, Alt walks, Shift sprints, C toggles crouch, Space jumps;
  right-mouse drag or arrows rotates the camera.
- **Controller:** left stick moves (full run at 80% travel), LB/L3 sprints, R3
  toggles crouch, south jumps, right stick looks, west inspects a nearby
  sign or merchant. Start opens/closes the menu. The controller's ordinary UI navigation
  handles menu buttons.
- **Touch:** drag in the lower-left area to move, right side to look; tap the
  contextual inspect button or Menu. Opening a menu clears held touch input.
- **Menu:** field of view 75–105° (horizontal reference at 16:9, default 90°),
  fountain sound toggle. Choices persist locally.
- **Leave Bazaar** exits the ordinary game process. Losing window focus pauses
  movement. The third-person spring arm avoids clipping through world colliders.

## Implemented and still pending

Festival Park includes district navigation, local residents, a rental office,
shop entrances, the fitting room and player counters. Two handhelds can trade
profile items through their separate test hosts and a shared test Backend.
The installed shell opens the island from Online → Bazaar → Official Bazaar.

The pause menu switches between Public, Friends and Solo. Festival Park and
Mika’s island automatically group up to four visitors per instance on updated
shells. A visitor hosts the group and another can take over after departure.
Residents on the square follow the host’s routes. Trading remains server-side.
See the [shared SDK](https://github.com/EriArk/OctoFox-OS/blob/main/sdk/WORLD_SESSIONS.md)
for rollout requirements. Other personal layouts are previews. Transfers from
game saves are still pending.

The previous private 0.0.9 delivery is recorded separately. [Earlier polish/camera evidence](docs/POLISH.md).
The [island design report](docs/ISLAND.md) records version 0.0.2.
The [first square report](docs/FIRST_SQUARE.md) is historical version 0.0.1.

## Assets and code

- Residents/birds: [Quaternius Ultimate Monsters](https://quaternius.com/packs/ultimatemonsters.html)
  and [Ultimate Animated Character Pack](https://quaternius.com/packs/ultimatedanimatedcharacter.html),
  CC0; [animal provenance](assets/residents/provenance.json), [human provenance](assets/residents/humans-provenance.json).
  Original rigs and animations are used directly, without avatar retargeting.
- Nature assets: [Kenney Nature Kit](https://kenney.nl/assets/nature-kit), [provenance](assets/nature/provenance.json).
- Locomotion: [Quaternius](https://quaternius.itch.io/universal-animation-library), [provenance](addons/traineros/animations/provenance.json).
- Environment models and palette: [Kenney](https://kenney.nl/assets/fantasy-town-kit),
  [original CC0 notice](licenses/Kenney-Fantasy-Town-CC0.txt),
  [source archive and file hashes](assets/town/provenance.json).
- Fountain bed: original procedural audio, reproducible with
  `python3 games/bazaar/tools/generate_water.py`; GPL-3.0-or-later.
- Game/SDK code: GPL-3.0-or-later; see [LICENSE](LICENSE).
- The unmodified SDK client/presenter are copied from TrainerOS;
  [source commit/hashes](addons/traineros/SOURCE.json). Update both together.
- Generated import caches, local endpoints, test descriptors and binary builds
  are not source assets and are not committed.

[0.0.8 shared movement, proportions and festival layout](docs/MOVEMENT_AND_MARKET.md).

The Egregore loading flight uses the OctoFox Ship Studio hull, drive exhaust and
sky from revision `37b4572e`. Steer with the left stick or arrow keys. The
arrival artwork is captured in this game.

### Embedded clan visit

Egregore mounts the same clan scene in an isolated world. Set `embedded`
and the SDK endpoint before adding it to the viewport. Connect
`return_requested` to restore the ship after peer shutdown. The scene
retains its ordinary standalone exit when launched directly. The public
square and private clan still use different world keys. Test the workroom,
project dependencies, resource costs and return guard with
`godot --headless --path games/bazaar -s res://tests/clan_stations.gd`.
