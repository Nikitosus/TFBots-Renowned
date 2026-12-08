# Testing notes

## Current feature: stuck-recovery jump assist

### Preconditions

- Test on a private TF2 server with SourceMod and SDKTools loaded.
- Confirm bots are enabled and normal stock bot navigation works with the plugin disabled.
- Keep the recovery ConVar off for the baseline run.

### Test matrix

Try multiple classes (Scout, Soldier, Pyro, Demoman, Heavy, Engineer, Medic, Sniper, Spy) on more than one map layout, including:

- narrow doorways and corners;
- stairs and changes in elevation;
- props and crowded spawn exits;
- payload-cart approaches and control-point routes;
- combat situations where bots strafe or hold position;
- sniper positions and engineer-building interactions.

### Observe

- Does a bot appear to want to move while its horizontal position remains unchanged?
- Is a jump attempted only after the configured delay?
- Does normal movement reset the stuck episode?
- Are jumps suppressed after the configured maximum number of attempts?
- Do bots jump while intentionally holding a position, aiming, healing, building, or sniping?
- Is there a measurable server performance difference with the feature enabled?

### Report

For each issue, record the map, game mode, bot class, relevant ConVars, reproduction steps, expected behavior, observed behavior, and whether disabling the recovery feature removes the issue. If available, include a short demo or server log with debug enabled.

## Status

No in-game tests have been run as part of this initial scaffold. The above is a proposed test plan, not a claim of passing results.
