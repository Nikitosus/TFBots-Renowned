# Contributing

## Scope

TFBots Renowned should improve stock TF2 bot behavior without replacing their core navigation, sensing, or decision systems unless a narrowly scoped extension cannot achieve the goal.

## Rules for new behavior

1. **Isolate it.** Prefer a separate function/module and a dedicated enable ConVar for every experimental feature.
2. **Be conservative by default.** Experimental or map-sensitive behavior stays disabled by default until in-game testing supports enabling it.
3. **Keep work bounded.** Avoid unbounded loops, recurring full-entity scans, per-tick expensive traces, and persistent state that is not reset when a client disconnects or a map changes.
4. **Preserve player control.** Only modify fake clients unless a feature explicitly documents otherwise.
5. **Use public APIs first.** Avoid hard-coded offsets and SDKCalls until there is a specific, documented reason.
6. **Document failure modes.** Each behavior should list its ConVars, known risks, dependency requirements, and test procedure.
7. **Measure before optimizing.** Reproduce the issue, record a baseline, change one behavior, and compare with it enabled and disabled.

## Pull request checklist

- [ ] SourcePawn builds with the documented SourceMod version.
- [ ] New state is reset on client disconnect and relevant lifecycle events.
- [ ] New behavior has a feature flag or ConVar if it can change gameplay.
- [ ] No changes to human-player commands unless explicitly intended.
- [ ] Test procedure and known limitations are documented.
- [ ] No unverified claim that the change is tested or production-ready.
