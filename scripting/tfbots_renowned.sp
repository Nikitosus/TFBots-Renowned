#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>

#define PLUGIN_VERSION "0.1.0-dev"
#define TEAM_RED 2

public Plugin myinfo =
{
    name = "TFBots Renowned",
    author = "Nikitosus",
    description = "Small, configurable improvements for TF2 bots without replacing stock AI.",
    version = PLUGIN_VERSION,
    url = "https://github.com/Nikitosus/TFBots-Renowned"
};

ConVar g_cvRecoveryEnabled;
ConVar g_cvStuckTime;
ConVar g_cvJumpDuration;
ConVar g_cvJumpCooldown;
ConVar g_cvMaxAttempts;
ConVar g_cvResetDistance;
ConVar g_cvDebug;

bool g_bWantsToMove[MAXPLAYERS + 1];
bool g_bTrackingStuckEpisode[MAXPLAYERS + 1];
bool g_bRecoveryExhausted[MAXPLAYERS + 1];
int g_iJumpAttempts[MAXPLAYERS + 1];
float g_vecAnchor[MAXPLAYERS + 1][3];
float g_flStuckSince[MAXPLAYERS + 1];
float g_flJumpUntil[MAXPLAYERS + 1];
float g_flNextJump[MAXPLAYERS + 1];

public void OnPluginStart()
{
    CreateConVar("sm_tfbot_renowned_version", PLUGIN_VERSION, "TFBots Renowned version.", FCVAR_NOTIFY | FCVAR_DONTRECORD);

    g_cvRecoveryEnabled = CreateConVar(
        "sm_tfbot_renowned_recovery_enabled",
        "0",
        "Enable experimental jump-based stuck recovery for TF2 bots.",
        0, true, 0.0, true, 1.0);
    g_cvStuckTime = CreateConVar(
        "sm_tfbot_renowned_stuck_time",
        "2.0",
        "Seconds of low horizontal progress before recovery begins.",
        0, true, 0.5, true, 10.0);
    g_cvJumpDuration = CreateConVar(
        "sm_tfbot_renowned_jump_duration",
        "0.15",
        "Duration of each recovery jump input, in seconds.",
        0, true, 0.05, true, 0.5);
    g_cvJumpCooldown = CreateConVar(
        "sm_tfbot_renowned_jump_cooldown",
        "1.5",
        "Minimum time between recovery jumps, in seconds.",
        0, true, 0.5, true, 10.0);
    g_cvMaxAttempts = CreateConVar(
        "sm_tfbot_renowned_max_attempts",
        "3",
        "Maximum number of jump attempts during one stuck episode.",
        0, true, 1.0, true, 8.0);
    g_cvResetDistance = CreateConVar(
        "sm_tfbot_renowned_reset_distance",
        "32.0",
        "Horizontal movement distance, in Source units, that resets a stuck episode.",
        0, true, 8.0, true, 128.0);
    g_cvDebug = CreateConVar(
        "sm_tfbot_renowned_debug",
        "0",
        "Log experimental recovery attempts to the server console.",
        0, true, 0.0, true, 1.0);

    HookConVarChange(g_cvRecoveryEnabled, OnRecoveryEnabledChanged);

    AutoExecConfig(true, "tfbots_renowned");
    CreateTimer(0.25, Timer_UpdateStuckBots, _, TIMER_REPEAT);
}

public void OnRecoveryEnabledChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
    if (StringToInt(newValue) == 0)
    {
        for (int client = 1; client <= MaxClients; client++)
        {
            ResetClientState(client);
        }
    }
}

public void OnMapStart()
{
    for (int client = 1; client <= MaxClients; client++)
    {
        ResetClientState(client);
    }
}

public void OnClientPutInServer(int client)
{
    ResetClientState(client);
}

public void OnClientDisconnect(int client)
{
    ResetClientState(client);
}

public Action OnPlayerRunCmd(
    int client,
    int &buttons,
    int &impulse,
    float vel[3],
    float angles[3],
    int &weapon,
    int &subtype,
    int &cmdnum,
    int &tickcount,
    int &seed,
    int mouse[2])
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client) || !IsFakeClient(client))
    {
        return Plugin_Continue;
    }

    if (!g_cvRecoveryEnabled.BoolValue || !IsPlayerAlive(client) || GetClientTeam(client) < TEAM_RED)
    {
        g_bWantsToMove[client] = false;
        return Plugin_Continue;
    }

    // vel[] contains the bot's desired movement from the current user command.
    g_bWantsToMove[client] = (FloatAbs(vel[0]) > 1.0 || FloatAbs(vel[1]) > 1.0);

    if (g_bWantsToMove[client] && GetGameTime() < g_flJumpUntil[client])
    {
        buttons |= IN_JUMP;
    }

    return Plugin_Continue;
}

public Action Timer_UpdateStuckBots(Handle timer)
{
    if (!g_cvRecoveryEnabled.BoolValue)
    {
        return Plugin_Continue;
    }

    float now = GetGameTime();
    float resetDistance = g_cvResetDistance.FloatValue;
    float resetDistanceSquared = resetDistance * resetDistance;
    int maxAttempts = g_cvMaxAttempts.IntValue;

    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsFakeClient(client) || !IsPlayerAlive(client)
            || GetClientTeam(client) < TEAM_RED)
        {
            ResetClientState(client);
            continue;
        }

        // Only recover bots that are actively issuing a movement command.
        if (!g_bWantsToMove[client])
        {
            ResetClientState(client);
            continue;
        }

        float position[3];
        GetClientAbsOrigin(client, position);

        if (!g_bTrackingStuckEpisode[client])
        {
            StartStuckEpisode(client, position, now);
            continue;
        }

        // Compare horizontal displacement only: jumping itself must not count as progress.
        float dx = position[0] - g_vecAnchor[client][0];
        float dy = position[1] - g_vecAnchor[client][1];
        float horizontalDistanceSquared = (dx * dx) + (dy * dy);

        if (horizontalDistanceSquared >= resetDistanceSquared)
        {
            StartStuckEpisode(client, position, now);
            continue;
        }

        if (g_bRecoveryExhausted[client])
        {
            continue;
        }

        if ((now - g_flStuckSince[client]) < g_cvStuckTime.FloatValue || now < g_flNextJump[client])
        {
            continue;
        }

        // Avoid injecting jump commands while airborne; retry on a later timer tick.
        if ((GetEntityFlags(client) & FL_ONGROUND) == 0)
        {
            continue;
        }

        g_flJumpUntil[client] = now + g_cvJumpDuration.FloatValue;
        g_flNextJump[client] = now + g_cvJumpCooldown.FloatValue;
        g_iJumpAttempts[client]++;

        if (g_cvDebug.BoolValue)
        {
            LogMessage(
                "[TFBots Renowned] Recovery jump %d/%d for bot client %d (%N).",
                g_iJumpAttempts[client], maxAttempts, client, client);
        }

        if (g_iJumpAttempts[client] >= maxAttempts)
        {
            g_bRecoveryExhausted[client] = true;
        }
    }

    return Plugin_Continue;
}

void StartStuckEpisode(int client, const float position[3], float now)
{
    g_bTrackingStuckEpisode[client] = true;
    g_bRecoveryExhausted[client] = false;
    g_iJumpAttempts[client] = 0;
    g_flStuckSince[client] = now;
    g_flJumpUntil[client] = 0.0;
    g_flNextJump[client] = 0.0;

    g_vecAnchor[client][0] = position[0];
    g_vecAnchor[client][1] = position[1];
    g_vecAnchor[client][2] = position[2];
}

void ResetClientState(int client)
{
    g_bWantsToMove[client] = false;
    g_bTrackingStuckEpisode[client] = false;
    g_bRecoveryExhausted[client] = false;
    g_iJumpAttempts[client] = 0;
    g_flStuckSince[client] = 0.0;
    g_flJumpUntil[client] = 0.0;
    g_flNextJump[client] = 0.0;

    g_vecAnchor[client][0] = 0.0;
    g_vecAnchor[client][1] = 0.0;
    g_vecAnchor[client][2] = 0.0;
}
