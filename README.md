# TFBots Renowned

[![Compile SourcePawn prototype](https://github.com/Nikitosus/TFBots-Renowned/actions/workflows/compile.yml/badge.svg)](https://github.com/Nikitosus/TFBots-Renowned/actions/workflows/compile.yml)

TFBots Renowned aims to make Team Fortress 2's stock bots substantially more capable at movement, objective choice, navigation, combat tactics, and contextual voice commands—without replacing the existing NextBot behavior, navigation mesh, or pathfinding systems wholesale.

> **Current status:** the repository contains a compiling SourcePawn experiment, not yet the core behavior improvements described by the project vision. The experiment has not been tested in-game. It must not be mistaken for the final architecture.

## Project direction

The main improvements should be targeted changes to the existing TF2 bot code and its established navigation/behavior interfaces. Valve's public [Source SDK 2013 repository](https://github.com/ValveSoftware/source-sdk-2013) includes TF2 server game code, including the existing `CTFBot`, `CTFBotPathCost`, and `CTFBotLocomotion` extension points.

We should preserve and improve the existing systems:

- **Goals and team decisions:** select objectives and tactical roles based on game mode, flag state, team strength, enemy positions, and urgency.
- **Route choice:** make the existing nav graph and path-cost logic choose tactically useful routes; diagnose missing or disconnected nav areas before inventing detours.
- **Advanced movement:** class-aware jumping, Scout double jumps, momentum-preserving bunnyhops where valid under TF2 physics, and obstacle/corner traversal.
- **Class-specific combat:** Scout close-range circling and meatshot positioning; Heavy corner-peeking with the minigun revved when a threat is expected; other class-aware movement and weapon decisions.
- **Team communication:** context-sensitive voice commands, acknowledgements, help calls, and objective updates with cooldowns to avoid spam.

The design target is an *incremental patch set* against existing TF2 bot classes and actions, not a reimplementation of the NextBot action stack or navigation engine.

See [implementation strategy](docs/IMPLEMENTATION_STRATEGY.md), [architecture](docs/ARCHITECTURE.md), [roadmap](docs/ROADMAP.md), and [testing plan](docs/TESTING.md).

## First SDK-side change

The initial patch adds opt-in diagnostics to the existing CTF flag-fetch route computation. It logs the start/goal nav areas, path result/length, and selected area sequence; it intentionally does not alter path choice yet. The patch is pinned to Source SDK revision `a8d287ef50ec77075dc67d9c012378e8bb4cb2a6`, and CI verifies that it applies cleanly.

- [Patch file](patches/source-sdk-2013/0001-ctf-flag-route-diagnostics.patch)
- [Patch instructions and test command](patches/source-sdk-2013/README.md)
- [Tracking issue: Doublecross canal route](https://github.com/Nikitosus/TFBots-Renowned/issues/1)

The next required step is to build the compatible game DLL and capture route logs on the server/nav mesh where the issue occurs. The patch has not yet been compiled as a Source SDK DLL or validated in-game.

## Current SourceMod prototype (temporary)

`scripting/tfbots_renowned.sp` currently contains an opt-in stuck-recovery jump experiment. It checks whether an alive fake client is issuing movement commands but making little horizontal progress; after a delay, it briefly adds a jump input. It has a cooldown and a per-episode attempt cap, and is **disabled by default**.

This prototype is kept because it compiles and can serve as a small experiment or diagnostic aid. It is not a solution to route planning, objective choice, bunnyhopping, Scout double jumps, class-specific combat maneuvers, or tactical voice usage. If it proves unreliable in a real server test, remove it rather than treating it as core behavior.

## Prototype build

Requirements:

- Team Fortress 2 dedicated server with SourceMod
- SourceMod 1.12 and SDKTools
- SourcePawn compiler (`spcomp`) and matching include files

From the repository root:

```sh
make SPCOMP=/path/to/sourcemod/addons/sourcemod/scripting/spcomp \
     INCLUDE_DIR=/path/to/sourcemod/addons/sourcemod/scripting/include
```

The plugin is written to `build/tfbots_renowned.smx`. GitHub Actions also compiles this SourcePawn prototype. That workflow does **not** build or validate a Source SDK game-code patch.

## Experimental ConVars

| ConVar | Default | Description |
| --- | ---: | --- |
| `sm_tfbot_renowned_recovery_enabled` | `0` | Enables the experimental recovery behavior. |
| `sm_tfbot_renowned_stuck_time` | `2.0` | Seconds of low horizontal progress before recovery begins. |
| `sm_tfbot_renowned_jump_duration` | `0.15` | Duration of each injected jump input, in seconds. |
| `sm_tfbot_renowned_jump_cooldown` | `1.5` | Minimum time between recovery jumps, in seconds. |
| `sm_tfbot_renowned_max_attempts` | `3` | Maximum jump attempts per stuck episode. |
| `sm_tfbot_renowned_reset_distance` | `32.0` | Horizontal distance that resets a stuck episode, in Source units. |
| `sm_tfbot_renowned_debug` | `0` | Logs recovery attempts. |

## Development rules

- Preserve the stock navigation graph, NextBot path follower, action system, and weapon/vision systems unless a narrowly scoped change proves insufficient.
- Prefer small patches to the existing code paths over global rewrites.
- Do not infer a navigation defect from observed bot behavior alone: inspect nav connectivity, area attributes, jump/drop constraints, and route costs first.
- Put experimental behaviors behind ConVars until they pass a repeatable test matrix.
- Measure route usage, objective completion time, stuck frequency, combat outcomes, voice-command usefulness, and server cost.
- Be explicit about the target game-code build and deployment method before distributing binary modifications.

