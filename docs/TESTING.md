# Testing plan

The tests should measure whether bots make better decisions, not merely whether code compiles.

## Baselines

For each scenario, run the stock bot behavior and the changed behavior under equivalent conditions. Record the map, game mode, class, skill, bot count, spawn/setup state, route/goal configuration, and relevant ConVars. Prefer repeated trials with fixed start conditions.

## Navigation and goals

### Doublecross intelligence retrieval

- Verify that the installed nav mesh contains connected areas through the canal and connections from spawn to the canal to the intelligence room.
- Check team-blocking attributes, spawn-room restrictions, jump/drop height constraints, and whether any relevant areas are marked as unsafe or blocked.
- Log the target flag position, start and goal nav areas, selected route type, path length, path-compute failures, and the areas the resulting path traverses.
- Repeat flag-fetch trials from both teams and compare canal use, time to intelligence, failed paths, and deaths.
- Do not count forcing the canal as success if the canal is blocked or substantially more dangerous in the current state.

### Other objective cases

Test flag-carrier escort and interception, friendly-intelligence defense, dropped flags, contested objectives, setup gates, and mode transitions. Ensure bots don't thrash between goals when the situation changes.

## Movement

Test edge approaches, small/large height changes, stairs, ramps, narrow doorways, water/canals, moving payloads, and crowded corridors. For jumping, record successful traversals, failed jumps/falls, repeated jump spam, stuck events, and path-following regressions.

For Scout double jumps, verify that the second jump is used for a reachable traversal, a meaningful dodge, or combat positioning, and is not wasted immediately after takeoff without reason. Evaluate bunnyhops for actual horizontal speed retention under TF2 movement physics rather than raw jump count.

## Combat

- **Scout:** evaluate close-range strafe variety, time spent in effective Scattergun range, damage per close engagement, deaths, and predictability across repeated encounters.
- **Heavy:** test corners, close and long range, rev timing, line-of-fire acquisition, time exposed to enemy fire, and whether cover is used after a failed peek.
- Test other classes separately; a generic movement change can help one class and harm another.

Bots must still obey game visibility, ammo/reload state, and plausible reaction limits.

## Voice commands

Track voice lines by concept, triggering event, context, cooldown, and team relevance. Flag duplicate bursts, lines that contradict the bot's current role, and useful opportunities where the bot stayed silent.

## Performance and regression

Record server frame time/CPU and per-bot update cost at the expected bot counts. Ensure no path recomputation or global scan is accidentally moved to every server frame. Keep feature toggles so a regression can be bisected quickly.

## Status

Only the temporary SourcePawn prototype has passed SourcePawn compilation in GitHub Actions. No feature in this broader behavior plan has been validated in an in-game TF2 server yet.
