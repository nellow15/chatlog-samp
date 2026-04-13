#include <a_samp>
#include <YSI\y_hooks>
#include <filemanager>

#define CHATLOG_DIR     "scriptfiles/chatlog"
#define CHATLOG_PATH    "scriptfiles/chatlog/%s.log"
#define MAX_BUFFER_LINES 64
#define MAX_LINE_LEN     256

new File:gChatFile[MAX_PLAYERS];
new bool:gFileOpen[MAX_PLAYERS];
new bool:gSpawned[MAX_PLAYERS];
new gPlayerName[MAX_PLAYERS][MAX_PLAYER_NAME + 1];
new gBuffer[MAX_PLAYERS][MAX_BUFFER_LINES][MAX_LINE_LEN];
new gBufferCount[MAX_PLAYERS];

stock ChatLog_Open(playerid)
{
    if (gFileOpen[playerid]) ChatLog_Close(playerid);
    if (!dir_exists(CHATLOG_DIR)) dir_create(CHATLOG_DIR);

    new path[128];
    format(path, sizeof(path), CHATLOG_PATH, gPlayerName[playerid]);

    gChatFile[playerid] = f_open(path, "w");
    if (gChatFile[playerid]) gFileOpen[playerid] = true;
    else printf("[ChatLog] ERROR: Gagal buka file -> %s", path);
}

stock ChatLog_Close(playerid)
{
    if (!gFileOpen[playerid]) return;
    f_close(gChatFile[playerid]);
    gFileOpen[playerid] = false;
}

stock ChatLog_FlushBuffer(playerid)
{
    for (new i = 0; i < gBufferCount[playerid]; i++)
    {
        new buf[MAX_LINE_LEN + 4];
        format(buf, sizeof(buf), "%s\r\n", gBuffer[playerid][i]);
        f_write(gChatFile[playerid], buf);
    }
    gBufferCount[playerid] = 0;
}

stock ChatLog_BufferLine(playerid, const line[])
{
    if (gBufferCount[playerid] >= MAX_BUFFER_LINES) return;
    strcat(gBuffer[playerid][gBufferCount[playerid]], line, MAX_LINE_LEN);
    gBufferCount[playerid]++;
}

public ChatLog_WriteLine(playerid, const text[])
{
    new h, m, s, buf[MAX_LINE_LEN];
    gettime(h, m, s);
    format(buf, sizeof(buf), "[%02d:%02d:%02d] %s", h, m, s, text);

    if (!gSpawned[playerid])
    {
        ChatLog_BufferLine(playerid, buf);
        return 0;
    }

    if (!gFileOpen[playerid]) return 0;

    new out[MAX_LINE_LEN + 4];
    format(out, sizeof(out), "%s\r\n", buf);
    f_write(gChatFile[playerid], out);
    return 1;
}

hook OnFilterScriptInit()
{
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        gBufferCount[i] = 0;
        gSpawned[i]     = false;
        gFileOpen[i]    = false;

        if (IsPlayerConnected(i) && !IsPlayerNPC(i))
        {
            GetPlayerName(i, gPlayerName[i], MAX_PLAYER_NAME + 1);
            ChatLog_Open(i);
            gSpawned[i] = true;
        }
    }
    return 1;
}

hook OnFilterScriptExit()
{
    for (new i = 0; i < MAX_PLAYERS; i++)
        if (gFileOpen[i]) ChatLog_Close(i);
    return 1;
}

hook OnPlayerConnect(playerid)
{
    if (!IsPlayerNPC(playerid))
    {
        gSpawned[playerid]     = false;
        gFileOpen[playerid]    = false;
        gBufferCount[playerid] = 0;
        gPlayerName[playerid]  = "\0";
    }
    return 1;
}

hook OnPlayerDisconnect(playerid, reason)
{
    ChatLog_Close(playerid);
    gSpawned[playerid]  = false;
    gBufferCount[playerid] = 0;
    return 1;
}

hook OnPlayerSpawn(playerid)
{
    if (!IsPlayerNPC(playerid))
    {
        GetPlayerName(playerid, gPlayerName[playerid], MAX_PLAYER_NAME + 1);

        ChatLog_Open(playerid);
        gSpawned[playerid] = true;

        ChatLog_FlushBuffer(playerid);
    }
    return 1;
}