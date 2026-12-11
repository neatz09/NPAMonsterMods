class MMStockSummonRules extends GameRules;

struct PendingSummonPRI
{
    var Controller Victim;
    var PlayerReplicationInfo PRI;
};

var array<PendingSummonPRI> Pending;

function bool PreventDeath(Pawn Killed, Controller Killer, class<DamageType> DamageType, vector HitLocation)
{
    local Invasion Game;
    local MonsterController Victim;
    local PlayerReplicationInfo PRI;
    local int Count, Index;
    local bool bSummon;

    Game = Invasion(Level.Game);
    Victim = MonsterController(Killed.Controller);
    bSummon = Victim != None && !Victim.bIsPlayer && Victim.IsA('FriendlyMonsterController');
    if (bSummon)
        Count = Game.NumMonsters;

    // Run RPG death rules first. They can veto, replay or credit a death.
    if (Super.PreventDeath(Killed, Killer, DamageType, HitLocation))
        return true;
    if (!bSummon || Victim == None || Victim.bDeleteMe || Victim.Pawn != Killed)
        return false;

    // Stock Killed subtracts one. Some RPG rules already offset that subtraction.
    if (Game.NumMonsters <= Count)
        Game.NumMonsters++;

    PRI = Victim.PlayerReplicationInfo;
    if (PRI != None && PRI.Owner == Victim && PRI.RemoteRole == ROLE_None)
    {
        // Stock ScoreKill uses the controller PRI to eliminate real players.
        // Keep the pawn's copy and hide the private summon PRI from that check.
        Index = Pending.Length;
        Pending.Length = Index + 1;
        Pending[Index].Victim = Victim;
        Pending[Index].PRI = PRI;
        Victim.PlayerReplicationInfo = None;
        SetTimer(0.01, false);
    }
    return false;
}

function RestorePRI(int Index)
{
    local Controller Victim;
    local PlayerReplicationInfo PRI;

    Victim = Pending[Index].Victim;
    PRI = Pending[Index].PRI;
    Pending.Remove(Index, 1);
    if (PRI == None || PRI.bDeleteMe)
        return;

    if (Victim != None && !Victim.bDeleteMe && Victim.PlayerReplicationInfo == None)
        Victim.PlayerReplicationInfo = PRI;
    else
        PRI.Destroy();
}

function ScoreKill(Controller Killer, Controller Killed)
{
    local int Index;

    // Stock checks the victim PRI again after this hook on world kills and suicides.
    // Leave those records pending through native death and release them in Timer.
    if (Killer != None && Killer != Killed)
        for (Index = 0; Index < Pending.Length; Index++)
            if (Pending[Index].Victim == Killed)
            {
                RestorePRI(Index);
                break;
            }

    Super.ScoreKill(Killer, Killed);
}

function Timer()
{
    while (Pending.Length > 0)
        RestorePRI(Pending.Length - 1);
}

defaultproperties
{
}
