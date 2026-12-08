# Architecture

## Target: extend the existing TF2 bot systems

The central goal is to preserve TF2's existing NextBot action framework, nav mesh, path follower, vision, weapon selection, and game-mode actions while improving the decisions made at their existing seams.

The relevant publicly available Source SDK code includes:

- `src/game/server/tf/bot/tf_bot.h`: `CTFBotPathCost`, the existing cost policy used by path computations.
- `src/game/server/tf/bot/tf_bot_locomotion.cpp`: `CTFBotLocomotion`, the current TF2-specific locomotion interface.
- `src/game/server/tf/bot/behavior/scenario/capture_the_flag/tf_bot_fetch_flag.cpp`: the flag-fetch action and its path recomputation.
- Related scenario actions for capture, defense, attack, health/ammo seeking, and combat.

Useful upstream references:
- [Source SDK 2013 TF2 source](https://github.com/ValveSoftware/source-sdk-2013)
- [CTFBotPathCost in tf_bot.h](https://github.com/ValveSoftware/source-sdk-2013/blob/master/src/game/server/tf/bot/tf_bot.h)
- [TFBot locomotion](https://github.com/ValveSoftware/source-sdk-2013/blob/master/src/game/server/tf/bot/tf_bot_locomotion.cpp)
- [CTFBot fetch-flag action](https://github.com/ValveSoftware/source-sdk-2013/blob/master/src/game/server/tf/bot/behavior/scenario/capture_the_flag/tf_bot_fetch_flag.cpp)

We should keep the actual SDK source as an explicit upstream dependency and maintain small patches or commits against a pinned revision, instead of copying large amounts of Valve source into this repository without a reason.

## Behavior layers

### 1. Goal policy

Goal policy chooses *what the bot is trying to accomplish*: fetch/return intelligence, escort a carrier, intercept a carrier, defend the intelligence room, capture/defend a point, regroup, or fight a blocker. It should use real game-state events and periodically re-evaluate only when circumstances materially change.

This policy should augment existing scenario actions and mission/goal selection, not create a competing autonomous action stack.

### 2. Route policy

Route policy chooses *how to reach a goal* using the existing nav graph and A* path machinery. The existing `CTFBotPathCost` abstraction already considers traversability, height changes, jump/drop constraints, route type, danger attributes, and path distance. Improvements should add only the missing tactical signals and keep their weights bounded.

Before altering the path cost, instrument the selected route. For a symptom such as Doublecross's canal route being ignored, establish whether the nav areas are connected, allowed for that team, correctly annotated, and reachable with the current locomotion limits. If the route is absent or disconnected in the nav mesh, a cost change alone cannot make it usable.

### 3. Locomotion policy

Locomotion adds movement skills to the existing path follower: jumping at suitable transitions, Scout second-jump decisions, momentum-aware bunnyhops, and tactical movement during fights. Every maneuver must respect ground/air state, class movement abilities, hull/obstacle checks, landing space, and the current path goal.

### 4. Combat movement

Combat movement is coupled to class, weapon, target distance, visibility, line of fire, available cover, and current goal urgency. Examples:
- Scout uses controlled strafing/circling at close range and aims for Scattergun meatshot distance, while varying direction and saving the second jump when useful.
- Heavy approaches cover, can rev before exposing itself if an enemy is likely to be around a corner, then peeks only when it has a viable firing line and retreat/cover options.
- Other classes get narrowly scoped maneuvers rather than one generic dodge routine.

These are decision improvements, not permission to give bots perfect information or artificially accurate aim.

### 5. Communication policy

Voice commands should be event/context driven. A small utility policy selects useful concepts based on objective state, team requests, threats, and class role, then applies per-concept cooldowns and duplicate suppression.

## Prototype status

`scripting/tfbots_renowned.sp` is a SourceMod experiment for stuck-recovery only. Its compile workflow proves only that the SourcePawn file compiles; it does not build the SDK changes described above and does not validate game behavior. It remains optional and disabled by default.

## Deployment remains a design constraint

Changing the existing C++ bot classes and building them is not the same as installing a SourceMod plugin into a stock TF2 server. Before shipping any core patch, document the intended server/game build, compilation method, and deployment path. Keep binary replacement or engine-hooking decisions separate from behavior design, and prefer the least invasive path that actually supports the desired feature set.
