#if defined CHATLOG_HOOK_INC
    #endinput
#endif
#define CHATLOG_HOOK_INC

forward ChatLog_WriteLine(playerid, const text[]);
forward ChatLog_SetName(playerid, const name[]);

native _SCM(playerid, color, const msg[])   = SendClientMessage;
native _SCMTA(color, const msg[])           = SendClientMessageToAll;

#define SendClientMessage(%0,%1,%2) \
    (_SCM(%0,%1,%2), ChatLog_WriteLine(%0,%2))

#define SendClientMessageToAll(%0,%1) \
    ChatLog_SCMTAHook(%0,%1)

stock ChatLog_SCMTAHook(color, const msg[])
{
    _SCMTA(color, msg);
    for (new i = 0; i < MAX_PLAYERS; i++)
        if (IsPlayerConnected(i) && !IsPlayerNPC(i))
            ChatLog_WriteLine(i, msg);
}