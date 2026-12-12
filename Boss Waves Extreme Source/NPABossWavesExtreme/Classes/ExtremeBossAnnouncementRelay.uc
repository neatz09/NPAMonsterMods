class ExtremeBossAnnouncementRelay extends ReplicationInfo;

replication
{
    reliable if (Role == ROLE_Authority)
        ClientAnnounce;
}

simulated function ClientAnnounce(class<LocalMessage> NoticeClass, int BossIndex, string AnnouncementText)
{
    local PlayerController PC;

    if (Level.NetMode == NM_DedicatedServer)
        return;
    if (Role == ROLE_Authority)
        PC = PlayerController(Owner);
    else
        PC = Level.GetLocalPlayerController();
    if (PC == None || PC.Player == None)
        return;

    // Supply the actual text to the original HUD message class in the same call.
    if (PC.myHUD != None)
        PC.myHUD.LocalizedMessage(NoticeClass, BossIndex,,,, AnnouncementText);
    if (NoticeClass.static.IsConsoleMessage(BossIndex) && PC.Player.Console != None)
    {
        if (PC.Player.InteractionMaster != None)
            PC.Player.InteractionMaster.Process_Message(AnnouncementText, 6.0, PC.Player.LocalInteractions);
        PC.Player.Console.Message(AnnouncementText, 0);
    }
}

defaultproperties
{
    bAlwaysRelevant=False
    bOnlyRelevantToOwner=True
}
