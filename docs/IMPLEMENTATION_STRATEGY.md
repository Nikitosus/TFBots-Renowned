# Implementation strategy

## Decision

Use targeted changes to the existing TF2 bot game code as the primary route to the intended feature set. A SourceMod-only approach can observe or alter user commands, but it does not provide a clean, general interface to the stock bot's goal selection, nav path cost, and action transitions. It is appropriate for experiments and server-side diagnostics—not as the only architecture for advanced route planning and class tactics.

The official [Source SDK 2013 repository includes TF2 server code](https://github.com/ValveSoftware/source-sdk-2013). Start by extending the existing types and actions rather than introducing a replacement AI framework.

## First implementation sequence

1. **[Done] Pin a source baseline.** Initial baseline: `ValveSoftware/source-sdk-2013@a8d287ef50ec77075dc67d9c012378e8bb4cb2a6`.
2. **[Done—diagnostic patch authored] Add diagnostic-only CTF route logging.** The patch reports start/goal nav areas, compute result, path length/result, and up to 32 selected path areas. The ConVar is off by default, and CI verifies the patch applies to the pinned source baseline. The SDK DLL is not yet compiled.
3. **Diagnose Doublecross.** Inspect the installed nav mesh and path selection to determine whether the canal is missing/disconnected, rejected by traversability or height limits, or merely assigned a worse cost. Do not fabricate a special route until that root cause is known.
4. **Improve route utility.** Build on `CTFBotPathCost` and existing objective actions. Consider objective urgency, expected travel time, hazard exposure, mobility capabilities, and mild route diversity; don't let novelty override reachability or safety.
5. **Add locomotion maneuvers.** Implement and test Scout double-jump usage and momentum-aware bunnyhops in the current locomotion/user-command path. Ground truth and landing feasibility come before jump cadence.
6. **Add combat action extensions.** Make Scout circling and Heavy pre-rev/corner peeking state-driven and weapon-aware; keep each maneuver isolated.
7. **Add communication policy.** Call existing voice concepts only when a specific event and role make them useful, with cooldowns and anti-duplication.
8. **Run an acceptance matrix.** Compare stock and modified behavior under repeated test cases; keep unproven features disabled.

## Repository layout going forward

- `docs/`: design, decisions, test matrix, and acceptance criteria.
- `patches/source-sdk-2013/`: small patch files against a pinned upstream revision (once the baseline is selected and patches are being authored).
- `scripting/`: optional SourceMod experiments or diagnostics that can ship independently.
- `.github/workflows/`: compile checks for each implementation target separately, named so they are not confused with in-game validation.

## Critical limitation

An SDK compile check proves source compatibility; a successful plugin load proves only that the plugin loads. Neither demonstrates good bot behavior. The first meaningful gameplay milestone is evidence that the bot can choose and traverse a valid alternate route more intelligently while preserving existing path following.
