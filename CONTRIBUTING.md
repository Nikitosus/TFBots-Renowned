# Contributing

## Project scope

TFBots Renowned improves stock TF2 bot movement, goal selection, navigation, combat decisions, and contextual voice usage. The primary implementation target is the existing TF2 bot/game code, with small extensions to the current NextBot actions, navigation cost policy, and locomotion interfaces. This is not a rewrite of the bot framework.

The SourcePawn plugin in `scripting/` is currently an experimental prototype and may be useful for quick diagnostics. It is not the architecture for advanced route selection or deep class-specific behavior.

## Rules for new behavior

1. **Extend existing decision points.** Prefer targeted changes to `CTFBot`, `CTFBotPathCost`, `CTFBotLocomotion`, and the relevant scenario/combat actions over a parallel action stack or replacement pathfinder.
2. **Diagnose before changing route weights.** Check nav-area presence/connectivity, team blocking, height/jump/drop limits, goal choice, and actual path costs before adding a map-specific detour.
3. **Keep changes isolated.** Use narrowly scoped helpers and ConVars for experimental behavior; avoid changing unrelated classes or game modes in one patch.
4. **Respect game physics.** Validate ground/air transitions, movement abilities, hull clearance, landing space, class-specific equipment, ammo/reload, and valid lines of fire.
5. **Preserve believable information limits.** Do not give bots hidden perfect information, impossible aim, or omniscient route knowledge.
6. **Keep work bounded.** Avoid unbounded scans, path recomputation every frame, unnecessary per-bot global work, and unbounded diagnostic output.
7. **Pin the source baseline.** SDK patches must state the upstream Source SDK revision and the intended game/server build assumptions.
8. **Separate implementation from validation.** A compile pass is not an in-game behavior pass. Report each status separately.

## Test expectations

- Navigation changes should include a reproducible map/mode/start-condition case, path diagnostic output, and a comparison with stock behavior.
- Movement changes should report successful traversal, falls/failed jumps, stuck events, and regressions across representative classes/maps.
- Combat changes should be evaluated by class, weapon, range, line of sight, damage/survival outcomes, and repeatability.
- Voice behavior should be checked for relevance, cooldowns, duplication, and spam.
- Any performance-sensitive change should compare server frame cost at expected bot counts.

## Pull request checklist

- [ ] Scope is narrow and rationale is documented.
- [ ] Source SDK baseline/build assumptions or SourcePawn compiler target are recorded.
- [ ] Experimental behavior can be disabled or rolled back.
- [ ] State is reset across death, disconnect, round, and map lifecycle as appropriate.
- [ ] No unrelated human-player inputs are modified.
- [ ] Test procedure, observed results, and remaining limitations are documented.
