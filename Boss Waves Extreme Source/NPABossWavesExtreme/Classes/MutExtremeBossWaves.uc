class MutExtremeBossWaves extends MutBossWaves;

var MMInvasion Extreme;
var ExtremeBossWaveRules Rules;
var float SavedGameTimer, NextActionAt, GiveUpAt;
var int HandledWave, PendingBossLine;
var bool bWaitingForEggs;

event PreBeginPlay()
{
    Extreme = MMInvasion(Level.Game);
    if (Extreme == None)
    {
        Log("The Extreme adapter requires NPAMonsterManager.MMInvasion", 'BossWaves');
        Destroy();
        return;
    }
    Super(Mutator).PreBeginPlay();

    BossTable = class'MutBossWaves'.default.BossTable;
    SpawnAttemptTime = class'MutBossWaves'.default.SpawnAttemptTime;
    bDestroyEggs = class'MutBossWaves'.default.bDestroyEggs;
    bCountEggsAsMonsters = class'MutBossWaves'.default.bCountEggsAsMonsters;
    BRI = Spawn(class'BossReplicationInfo');
    Rules = Spawn(class'ExtremeBossWaveRules', self);
    if (BRI == None || Rules == None)
    {
        Log("Unable to initialize the Extreme adapter", 'BossWaves');
        Destroy();
        return;
    }
    BRI.TimerIconColourR = class'MutBossWaves'.default.TimerIconColourR;
    BRI.TimerIconColourG = class'MutBossWaves'.default.TimerIconColourG;
    BRI.TimerIconColourB = class'MutBossWaves'.default.TimerIconColourB;
    BRI.TimerIconColourA = class'MutBossWaves'.default.TimerIconColourA;
    BRI.TimerDigitsColourR = class'MutBossWaves'.default.TimerDigitsColourR;
    BRI.TimerDigitsColourG = class'MutBossWaves'.default.TimerDigitsColourG;
    BRI.TimerDigitsColourB = class'MutBossWaves'.default.TimerDigitsColourB;
    BRI.TimerDigitsColourA = class'MutBossWaves'.default.TimerDigitsColourA;
    BRI.bDisplayTimer = class'MutBossWaves'.default.bDisplayTimer;

    Rules.Adapter = self;
    // Observe a scored death before later rules can omit forwarding the event.
    Rules.NextGameRules = Extreme.GameRulesModifiers;
    Extreme.GameRulesModifiers = Rules;
}

function int FindBossLine(int Start)
{
    local int i;

    for (i = Start; i < BossTable.Length; ++i)
        if (BossTable[i].WaveNum == Extreme.WaveNum + 1)
            return i;
    return -1;
}

function bool HasLiveHostile(optional Pawn Dead)
{
    local Controller C;
    local Monster M;
    local array<Pawn> Friendlies;

    Extreme.GetFriendlyPawns(Friendlies);
    for (C = Level.ControllerList; C != None; C = C.NextController)
    {
        M = Monster(C.Pawn);
        if (M != None && M != Dead && !M.bDeleteMe && M.Health > 0
            && !Extreme.IsWaveFriendly(C, M, Friendlies))
            return true;
    }
    return false;
}

function bool HasPendingEggs()
{
    local Actor Egg;

    if (bCountEggsAsMonsters || bDestroyEggs)
        foreach DynamicActors(class'Actor', Egg)
            if (!Egg.bDeleteMe && Egg.IsA('SpiderEggActor'))
            {
                if (bCountEggsAsMonsters)
                    return true;
                Egg.Destroy();
            }
    return false;
}

function TryHandoff(optional Pawn Dead)
{
    local int Line;

    if (SavedGameTimer > 0 || Extreme.bGameEnded || !Extreme.IsInState('MatchInProgress')
        || !Extreme.bWaveInProgress || HandledWave == Extreme.WaveNum || Extreme.TimerRate <= 0
        || Extreme.WaveEndTime <= 0
        || Level.TimeSeconds + FMax(0, Extreme.TimerRate - Extreme.TimerCounter) <= Extreme.WaveEndTime)
        return;
    Line = FindBossLine(0);
    if (Line < 0 || HasLiveHostile(Dead))
        return;

    // The next Extreme timer pulse could finish this wave. Reserve it before it can.
    // Extreme retains its wave number, deadline, intermission, scoring and replication.
    SavedGameTimer = Extreme.TimerRate;
    Extreme.SetTimer(0, false);
    HandledWave = Extreme.WaveNum;
    CurrentWave = Extreme.WaveNum;
    BossLine = Line;
    bBossEncounterInProgress = true;
    bWaitingForEggs = HasPendingEggs();
    if (!bWaitingForEggs)
        BeginInterval();
}

function BeginInterval()
{
    if (BossTable[BossLine].bResurrectPlayers)
        Resurrect();
    UpdateMessages();
    bDisplayInterval = true;
    NextActionAt = FMax(Level.TimeSeconds, Extreme.WaveEndTime) + FMax(0, BossTable[BossLine].IntervalTime);
    GiveUpAt = NextActionAt + FMax(0.2, SpawnAttemptTime);
}

function ExtremeBossAnnouncementRelay GetAnnouncementRelay(PlayerController PC)
{
    local ExtremeBossAnnouncementRelay Relay;

    foreach DynamicActors(class'ExtremeBossAnnouncementRelay', Relay)
        if (Relay.Owner == PC)
            return Relay;
    return Spawn(class'ExtremeBossAnnouncementRelay', PC);
}

simulated function DisplayMessage(int Message)
{
    local Controller C;
    local PlayerController PC;
    local ExtremeBossAnnouncementRelay Relay;
    local class<LocalMessage> NoticeClass;
    local string AnnouncementText;

    if (Role != ROLE_Authority || BRI == None)
        return;
    NoticeClass = BossWaveMessages[Message];
    AnnouncementText = NoticeClass.static.GetString(BossLine,,, BRI);
    if (AnnouncementText == "")
        return;

    for (C = Level.ControllerList; C != None; C = C.NextController)
    {
        PC = PlayerController(C);
        if (PC == None || !Extreme.BroadcastHandler.AcceptBroadcastLocalized(PC, self, NoticeClass, BossLine,,, BRI))
            continue;
        Relay = GetAnnouncementRelay(PC);
        if (Relay != None)
            Relay.ClientAnnounce(NoticeClass, BossLine, AnnouncementText);
    }
}

function NotifyLogout(Controller Exiting)
{
    local ExtremeBossAnnouncementRelay Relay;

    foreach DynamicActors(class'ExtremeBossAnnouncementRelay', Relay)
        if (Relay.Owner == Exiting)
        {
            Relay.Destroy();
            break;
        }
    Super.NotifyLogout(Exiting);
}

function bool TrySpawnBoss()
{
    local NavigationPoint Spot;
    local class<Monster> BossClass;
    local Monster Creature;
    local class<Inventory> AbilityClass;
    local Inventory Ability;
    local BossTimer Overtime;
    local Sound Warning;
    local Controller C;
    local PlayerController PC;

    BossClass = class<Monster>(DynamicLoadObject(BossTable[BossLine].MonsterClassName, class'Class', true));
    if (BossClass == None)
        return false;
    Spot = Extreme.FindPlayerStart(None, 1);
    if (Spot == None)
        return false;
    Creature = Spawn(BossClass,,, Spot.Location
        + (BossClass.default.CollisionHeight - Spot.CollisionHeight) * vect(0,0,1), Spot.Rotation);
    if (Creature == None)
        return false;

    Boss = Creature;
    Creature.bBoss = true;
    Creature.CreateInventory("BossWavesv1_6.BossInv");
    if (BossTable[BossLine].bUseHealth)
    {
        Creature.Health = Max(1, BossTable[BossLine].BossHealth);
        Creature.HealthMax = Max(Creature.Health, Creature.HealthMax);
    }
    if (BossTable[BossLine].bUseSpeed)
    {
        Creature.GroundSpeed *= BossTable[BossLine].BossSpeed;
        Creature.AirSpeed *= BossTable[BossLine].BossSpeed;
        Creature.WaterSpeed *= BossTable[BossLine].BossSpeed;
    }
    if (ValidString(BossTable[BossLine].AdditionalAbility))
    {
        AbilityClass = class<Inventory>(DynamicLoadObject(BossTable[BossLine].AdditionalAbility, class'Class', true));
        if (AbilityClass != None && Creature.FindInventoryType(AbilityClass) == None)
        {
            Ability = Spawn(AbilityClass, Creature);
            if (Ability != None)
                Ability.GiveTo(Creature);
        }
    }

    BRI.BossTimeLimit = Max(0, BossTable[BossLine].TimeLimit);
    BRI.BossTimeCount = BRI.BossTimeLimit;
    BRI.bBossEncounterInProgress = true;
    BRI.SetTimer(1, true);
    if (BRI.BossTimeLimit > 0 && BossTable[BossLine].OvertimeDamagePerSec > 0)
    {
        Overtime = Spawn(class'BossTimer', Creature);
        if (Overtime != None)
        {
            BossTimerActor = Overtime;
            Overtime.OvertimeDamagePerSec = BossTable[BossLine].OvertimeDamagePerSec;
            Overtime.SetTimer(BRI.BossTimeLimit, false);
        }
    }
    bDisplayBoss = true;
    if (ValidString(BossTable[BossLine].WarningSound))
        Warning = Sound(DynamicLoadObject(BossTable[BossLine].WarningSound, class'Sound', true));
    if (Warning != None)
        for (C = Level.ControllerList; C != None; C = C.NextController)
        {
            PC = PlayerController(C);
            if (PC != None)
                PC.ClientReliablePlaySound(Warning);
        }
    Extreme.RecountWaveMonsters();
    return true;
}

function ClearBoss()
{
    if (BossTimerActor != None)
        BossTimerActor.Destroy();
    BossTimerActor = None;
    Boss = None;
    if (BRI != None)
    {
        BRI.bBossEncounterInProgress = false;
        BRI.SetTimer(0, false);
    }
}

function ReleaseWave()
{
    ClearBoss();
    if (SavedGameTimer > 0 && Extreme != None && Extreme.TimerRate == 0)
        Extreme.SetTimer(SavedGameTimer, true);
    SavedGameTimer = 0;
    PendingBossLine = -1;
    bBossEncounterInProgress = false;
}

function NextBoss(bool bDefeated)
{
    local int Line;

    Line = FindBossLine(BossLine + 1);
    if (Line < 0)
        ReleaseWave();
    else
    {
        ClearBoss();
        // Keep the defeated boss's message active until its announcement has gone out.
        PendingBossLine = Line;
        NextActionAt = Level.TimeSeconds + 7;
    }
    bDisplayVanquished = bDefeated;
}

function UpdateHandoff()
{
    if (Extreme.bGameEnded || !Extreme.IsInState('MatchInProgress')
        || !Extreme.bWaveInProgress || CurrentWave != Extreme.WaveNum)
    {
        bDisplayVictory = Boss != None && Boss.Health > 0 && Extreme.bGameEnded;
        ReleaseWave();
    }
    else if (bWaitingForEggs)
    {
        if (!HasPendingEggs() && !HasLiveHostile())
        {
            bWaitingForEggs = false;
            BeginInterval();
        }
    }
    else if (Boss != None && !Boss.bDeleteMe && Boss.Health > 0)
        return;
    else if (BRI.bBossEncounterInProgress)
        NextBoss(true);
    else if (PendingBossLine >= 0)
    {
        if (Level.TimeSeconds >= NextActionAt && !bDisplayVanquished)
        {
            BossLine = PendingBossLine;
            PendingBossLine = -1;
            BeginInterval();
        }
    }
    else if (Level.TimeSeconds >= NextActionAt && !TrySpawnBoss())
    {
        if (Level.TimeSeconds >= GiveUpAt)
        {
            Log(BossTable[BossLine].MonsterClassName @ "failed to spawn in Extreme", 'BossWaves');
            NextBoss(false);
        }
        else
            NextActionAt = Level.TimeSeconds + 0.2;
    }
}

simulated function Tick(float DeltaTime)
{
    Super.Tick(DeltaTime);
    if (Role != ROLE_Authority || Extreme == None)
        return;
    if (SavedGameTimer > 0)
        UpdateHandoff();
    else
        TryHandoff();
}

event Destroyed()
{
    local ExtremeBossAnnouncementRelay Relay;

    if (Role == ROLE_Authority)
    {
        ReleaseWave();
        foreach DynamicActors(class'ExtremeBossAnnouncementRelay', Relay)
            Relay.Destroy();
        if (Rules != None)
            Rules.Adapter = None;
        if (BRI != None)
            BRI.Destroy();
    }
    Super.Destroyed();
}

// The inherited states assume a stock Invasion GameInfo.
state ExtremeHandoff
{
}

defaultproperties
{
    FriendlyName="Boss Waves v1.6 for Extreme Invasion"
    Description="Runs Boss Waves v1.6 encounters in MonsterManager Extreme Invasion."
    InitialState="ExtremeHandoff"
    HandledWave=-1
    PendingBossLine=-1
}
