# Roadmap

## Phase 0 — Establish a safe baseline

- [x] Create a clean SourcePawn project structure.
- [x] Add an experimental, opt-in stuck-recovery prototype.
- [ ] Compile against the intended SourceMod toolchain.
- [ ] Run a private-server test matrix and record false positives.
- [ ] Decide whether the recovery feature should be retained, adjusted, or removed.

## Phase 1 — Improve reliability before adding complexity

- Add a repeatable checklist for map/class combinations.
- Track known edge cases and performance observations in issues.
- Add automated compile validation once the compiler/toolchain version is selected.
- Keep runtime features separately configurable so regressions can be isolated.

## Phase 2 — Behavior improvements

Candidates to evaluate, in order of feasibility:

1. **Movement recovery:** refine stuck detection with grounded state, move intent, and map observations; avoid interfering with intentional holds and combat strafing.
2. **Support awareness:** improve when bots seek nearby health/ammo or respond to team-support opportunities, using public APIs where feasible.
3. **Objective awareness:** small, mode-specific corrections for objective interaction, with behavior gated to the relevant game modes.
4. **Combat decision helpers:** prioritize narrowly defined cases where stock behavior can be supplemented without taking over target selection or aim control.
5. **Class-specific extensions:** optional modules with independent settings and explicit test coverage.

These are candidates, not promises. Each should begin with a reproducible problem report and a small prototype.

## Non-goals

- Replacing the complete stock bot AI.
- Rebuilding pathfinding or navigation meshes as a first step.
- Adding expensive global scans to every server frame.
- Depending on private engine offsets without proving a public API is insufficient.
