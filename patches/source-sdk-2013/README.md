# Source SDK patch set

## Baseline

- Upstream: [ValveSoftware/source-sdk-2013](https://github.com/ValveSoftware/source-sdk-2013)
- Pinned revision: `a8d287ef50ec77075dc67d9c012378e8bb4cb2a6` (2026-12-08)

Patches are intentionally kept small and separate from Valve's full source tree. Apply them to a checkout of the exact pinned revision; inspect the diff before porting them to a different revision.

## Patch 0001 — CTF flag route diagnostics

`0001-ctf-flag-route-diagnostics.patch` adds an opt-in ConVar around the existing `CTFBotFetchFlag` path computation. When enabled it logs bot/team, dropped/home status, start and goal nav-area IDs, whether computation succeeded, path result/length, and up to 32 areas in the selected path. The default is off.

It does **not** change route selection. This is deliberate: before adjusting route costs, we need to establish whether a route is missing from the nav mesh, rejected by traversability/height constraints, or simply scored worse by the existing path cost.

### Apply

From the root of a clean checkout at the pinned revision:

```sh
git apply /path/to/TFBots-Renowned/patches/source-sdk-2013/0001-ctf-flag-route-diagnostics.patch
```

The `sdk-patch-check` GitHub Actions job checks that the patch applies cleanly to the pinned source revision. It does not compile the Source SDK game DLL or validate in-game behavior.

### Test on a private server

After building a compatible server game DLL with this patch, run:

```text
tf_bot_renowned_ctf_route_debug 1
```

Collect logs for both teams on `ctf_doublecross`, then disable the ConVar:

```text
tf_bot_renowned_ctf_route_debug 0
```

Compare start/goal area IDs, route-area sequences, route length, and path result across repeated flag-fetch attempts. The in-game test must use the same nav file and server build where the canal-route issue is reproducible.
