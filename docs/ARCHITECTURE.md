# Initial architecture

The project starts as a SourceMod plugin rather than a replacement bot AI. This keeps the initial implementation outside Valve's navigation and targeting systems.

## Stuck-recovery flow

1. `OnPlayerRunCmd` observes fake clients' desired movement commands. Human clients are never modified.
2. A low-frequency repeating timer (4 checks per second) inspects only client slots, not the full entity list.
3. For each living bot issuing a movement command, the timer compares horizontal position against an anchor recorded at the start of the current stuck episode.
4. If horizontal progress remains below the reset distance for the configured delay, and the bot is on the ground, the plugin briefly adds `IN_JUMP` to the bot's command.
5. Each episode has a cooldown and a maximum number of attempts. Meaningful horizontal movement or stopping the movement command resets tracking.

## Important constraints

- This is a heuristic, not authoritative knowledge that the game's nav system considers a bot stuck. It may misclassify combat movement, path transitions, or intentional holds.
- Jump recovery is therefore disabled by default and attempts are capped.
- Position changes are evaluated in the horizontal plane so a jump's vertical motion does not count as navigation progress.
- The plugin only uses SourceMod's public SDKTools hooks, movement state, client state, and timer APIs. It does not patch engine memory or replace stock targeting/navigation.
- If runtime testing shows that command intent or horizontal displacement is not a reliable signal for TF2 bots on the target SourceMod build, remove or redesign the feature rather than layering more heuristics on top blindly.
