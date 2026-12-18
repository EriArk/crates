// SPDX-License-Identifier: GPL-3.0-or-later
#include "Rules.h"
#include "../pong/src/PongRules.h"
#include "../snake-arena/src/SnakeRules.h"
#include "../light-cycles/src/CyclesRules.h"
#include "../falling-blocks/src/BlocksRules.h"
#include "../minesweeper-race/src/MinesRules.h"
#include "../chain-reaction/src/ChainRules.h"
#include "../mini-racing/src/RacingRules.h"
#include "../tanks/src/TanksRules.h"
#include "../button-wars/src/ButtonWarsRules.h"
#include "../tower-climber/src/TowerClimberRules.h"
#include "../territory-wars/src/TerritoryWarsRules.h"
#include "../marble-rush/src/MarbleRushRules.h"
#include "../arrow-arena/src/ArrowArenaRules.h"
#include "../echo-relay/src/EchoRelayRules.h"
namespace arcade {
Identity identity(Kind kind) {
    switch(kind){
    case Kind::Pong:return {"pong","Pong","A small court. A good rivalry.","Move up / down. First to 5 points wins.\nAfter 3 minutes, the higher score wins.",kind};
    case Kind::Snake:return {"snake-arena","Snake Arena","A snack. A turn. A narrow escape.","Turn in four directions. Eat fruit to grow.\nAvoid walls and snakes. After 2 minutes, longest wins.",kind};
    case Kind::Cycles:return {"light-cycles","Light Cycles","Make a turn. Leave a wall.","Turn in four directions. Your trail stays behind.\nAvoid every wall and outlast your rival.",kind};
    case Kind::Blocks:return {"falling-blocks","Falling Blocks","Clear a line. Find your rhythm.","Left / right to move, down to fall faster. Rotate and Drop place pieces.\nFirst to 12 lines wins. A full stack loses; 3 minutes breaks ties by lines.",kind,"Rotate","Drop"};
    case Kind::Mines:return {"minesweeper-race","Minesweeper Race","Two fields. The same mystery.","Move the cursor. Open a square or place a Flag. A mine ends your round.\nIdentical fields, safe centre. Clear 69 safe squares first; 3 minutes breaks ties by squares.",kind,"Open","Flag"};
    case Kind::Chain:return {"chain-reaction","Chain Reaction","Find a match. Start a cascade.","Move a two-square cursor and Swap colours. Match 3 in a row.\nRaise adds a row. Cascades send grey blocks; adjacent matches clear them.\nFirst to 600 points wins; a full stack loses. Three-minute limit.",kind,"Swap","Raise"};
    case Kind::Racing:return {"mini-racing","Brick Racing","One road. Two rivals.","Left / right: change lane. Up: accelerate. Down: brake.\nFive lanes. Boost toggles on/off with unlimited energy.\nThree lives. Recover in 0.6s. First to 2000 wins; two-minute limit.",kind,"Boost",{}};
    case Kind::Tanks:return {"tanks","Brick Tanks","Break cover. Find an opening.","Move and aim in four directions. Fire to break bricks or hit your rival.\nSteel stops shots. Respawn shields end when you fire.\nFirst to 3 hits wins; after two minutes, most hits wins.",kind,"Fire",{}};
    case Kind::ButtonWars:return {"button-wars","Button Wars","Wait for the flash. Beat the buzzer.","Wait for the signal, then press TAP. Pressing early gives the point away.\nFive rounds. On a shared keyboard, Mint uses Space and Coral uses Enter.",kind,"TAP",{}};
    case Kind::TowerClimber:return {"tower-climber","Tower Climber","One more ledge. Then the summit.","A seeded match chooses Skyline Lift, Switchback Ridge or Corkscrew Spire. Steer left and right; jump from each platform to reach the 1,550-unit summit.\nA fall returns you to your last platform.",kind,"Jump",{}};
    case Kind::TerritoryWars:return {"territory-wars","Territory Wars","Take the open tile. Hold the route.","Move through neutral tiles to claim them. Rival ground and stone blocks stop you.\nDash moves two cells; first to 80 tiles wins.",kind,"Dash",{}};
    case Kind::MarbleRush:return {"marble-rush","Marble Rush","Roll clean. Catch the next gate.","Steer through five numbered gates and avoid the bumpers. Boost gives a short speed burst.\nFirst through the course wins; after 90 seconds, gate progress breaks the tie.",kind,"Boost",{}};
    case Kind::ArrowArena:return {"arrow-arena","Arrow Arena","Read the wind. Find your arc.","Up and Down tune your angle; Fire sends an arrow. Wind shifts during the duel.\nFirst to three hits wins; a two-minute limit can end in a draw.",kind,"Fire",{}};
    case Kind::EchoRelay:return {"echo-relay","Echo Relay","Watch the pattern. Send it back.","Memorize four to six arrows, then repeat them with the directions. Echo submits your answer; Clear starts it over.\nFirst to three correct signals wins; each round has a time limit.",kind,"Echo","Clear"};
    }return {};
}
std::unique_ptr<Rules> makeRules(Kind kind) {
    if(kind==Kind::Pong)return std::make_unique<PongRules>();
    if(kind==Kind::Snake)return std::make_unique<SnakeRules>();
    if(kind==Kind::Cycles)return std::make_unique<CyclesRules>();
    if(kind==Kind::Blocks)return std::make_unique<BlocksRules>();
    if(kind==Kind::Mines)return std::make_unique<MinesRules>();
    if(kind==Kind::Chain)return std::make_unique<ChainRules>();
    if(kind==Kind::Racing)return std::make_unique<RacingRules>();
    if(kind==Kind::Tanks)return std::make_unique<TanksRules>();
    if(kind==Kind::ButtonWars)return std::make_unique<ButtonWarsRules>();
    if(kind==Kind::TowerClimber)return std::make_unique<TowerClimberRules>();
    if(kind==Kind::TerritoryWars)return std::make_unique<TerritoryWarsRules>();
    if(kind==Kind::MarbleRush)return std::make_unique<MarbleRushRules>();
    if(kind==Kind::ArrowArena)return std::make_unique<ArrowArenaRules>();
    if(kind==Kind::EchoRelay)return std::make_unique<EchoRelayRules>();
    return std::make_unique<TanksRules>();
}
}
