# Roadmap

The project target is substantially smarter stock TFBots, not merely fewer stuck moments. Improvements should fit into existing TF2 bot actions, navmesh/path-cost logic, and locomotion rather than replacing those systems.

## Phase 0 — Establish the correct integration target

- [x] Create the repository and a compiling SourcePawn proof of concept.
- [x] Add an automated compile check for that prototype.
- [ ] Decide and document the supported deployment model for core game-code changes.
- [x] Pin Source SDK baseline revision `a8d287ef50ec77075dc67d9c012378e8bb4cb2a6`.
- [ ] Establish a reproducible local TF2 server/test environment and capture stock-bot baselines.
- [ ] Keep the SourcePawn stuck-recovery experiment optional and off by default until tested.

## Phase 1 — Navigation diagnostics and objective routing

This comes first because route-making underlies several of the user's stated problems.

- [x] Add an opt-in diagnostic patch for CTF flag-fetch route choice, path result/length, and path area IDs; verify it applies cleanly in CI.
- [ ] Inspect the Doublecross CTF nav mesh to verify that the canal route has connected traversable areas, valid height/jump/drop transitions, and correct attributes.
- [ ] Determine why the flag-fetch action chooses the current route: connectivity, area restrictions, path cost, goal position, or objective logic.
- [ ] Improve route scoring in the existing path-cost abstraction using explicit, bounded terms for travel time, tactical risk, objective urgency, class mobility, and route diversity.
- [ ] Add map-specific route annotations only when generic nav/path scoring cannot represent a real map feature.
- [ ] Measure route choice distribution across repeated runs; avoid a single deterministic corridor while not forcing unsafe novelty.

**Acceptance criteria:** a bot retrieves intelligence on Doublecross using the canal when it is a valid, competitive route; it still rejects the canal if the route is blocked, tactically unsafe, or genuinely worse. Route selection should be explainable in debug output.

## Phase 2 — Jump and traversal mechanics

- [ ] Make jump decisions depend on the current path segment, obstacle/edge geometry, class ability, ground/air state, and tactical context.
- [ ] Implement and test Scout double-jump decisions: when to use the second jump, when to preserve it for a dodge or gap, and when it helps close-range combat.
- [ ] Evaluate momentum-preserving bunnyhop logic under actual TF2 movement physics. Do not equate holding jump with useful bunnyhopping.
- [ ] Improve recovery from failed jumps and blocked routes without spamming jump or fighting the stock path follower.
- [ ] Ensure all maneuvers remain compatible with ladders, water, payload geometry, control points, and class-specific constraints.

**Acceptance criteria:** movement improves completion time and reduces stalls without increasing falls, route failures, or needless jumping.

## Phase 3 — Goal selection and team tactics

- [ ] Make CTF roles explicit: retrieve, escort, protect the friendly carrier, intercept an enemy carrier, defend intelligence, or regroup.
- [ ] Re-evaluate goals on meaningful game events (flag state changes, point state changes, team advantage, carrier death), with cooldowns to prevent oscillation.
- [ ] Prefer flank/alternate routes when their exposure and expected time are better, not simply because they are less-used.
- [ ] Improve target/goal transitions so bots do not abandon an urgent objective for an incidental nearby fight.
- [ ] Extend the same policy carefully to other game modes after CTF behavior is measurable.

**Acceptance criteria:** fewer aimless detours and abandoned goals; bots respond promptly to objective-state changes while still engaging threats that must be dealt with.

## Phase 4 — Class-aware combat movement

- [ ] **Scout:** model close-range strafe/circle movement around a target; combine movement with aim stability and Scattergun meatshot range, avoiding predictable one-direction orbits.
- [ ] **Heavy:** prepare the minigun before a likely engagement, approach cover, peek when firing is viable, and avoid needlessly jumping when it harms tracking or exposes the bot.
- [ ] **Soldier/Demoman:** traverse useful gaps/height changes when class mechanics allow, with resource and landing checks.
- [ ] **Medic/Engineer/Sniper/Spy/Pyro:** refine positioning and movement using class goals, threat range, support needs, and weapon constraints.
- [ ] Preserve fairness: respect visibility, reaction time, weapon range, reload, ammo, and human-readable movement rather than giving bots hidden perfect information.

**Acceptance criteria:** combat actions are context-dependent, are readable to human opponents, and improve damage/survival metrics without granting artificial aim or omniscience.

## Phase 5 — Smart voice command usage

- [ ] Trigger voice lines from high-value context: requesting/announcing help, acknowledging a team request, warning about an enemy push, coordinating objective focus, or reacting to carrier/point events.
- [ ] Add per-bot and per-concept cooldowns, priority, and duplicate suppression.
- [ ] Avoid voice spam while idle, dead, respawning, or in situations where the voice line conveys no useful information.
- [ ] Respect game mode, class, current state, and whether the concept/response is allowed.

**Acceptance criteria:** voice lines convey relevant information more often than noise, and repeated events do not flood voice chat.

## Phase 6 — Release hardening

- [ ] Automate build/test steps supported by the chosen integration target.
- [ ] Test across representative CTF, 5CP, payload, and KOTH maps and all nine classes.
- [ ] Record known limitations, performance cost, configuration, and rollback procedure.
- [ ] Enable new behaviors by default only after passing the acceptance criteria.

## Non-goals

- Reimplementing the NextBot action stack or pathfinding engine wholesale.
- Forcing every bot to take the same route.
- Adding hard-coded map hacks before checking nav data and existing path cost.
- Giving bots perfect knowledge, impossible aim, or physically invalid movement.
- Treating a successful SourcePawn compile as proof that core AI behavior has improved.
