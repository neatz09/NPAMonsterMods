class MMGameRule extends GameRules;

#exec AUDIO IMPORT FILE="Sounds\monsterdown.WAV" NAME="MonsterDown" GROUP="MM"

var MMKillEvent KillEvent;
var Pawn DeathPawn;                 // the last pawn to reach this rule's PreventDeath
var class<DamageType> DeathDamage;  // and its damage type, for the kill event's cause under stock Invasion

function PostBeginPlay()
{
    Super.PostBeginPlay();
    foreach DynamicActors(class'MMKillEvent', KillEvent)
        break;
    if (KillEvent == None)
        KillEvent = Spawn(class'MMKillEvent');
}

// Only remembers the damage type: ScoreKill doesn't get it. Never prevents a death itself.
function bool PreventDeath(Pawn Killed, Controller Killer, class<DamageType> damageType, vector HitLocation)
{
    DeathPawn = Killed;
    DeathDamage = damageType;
    if (NextGameRules != None)
        return NextGameRules.PreventDeath(Killed, Killer, damageType, HitLocation);
    return false;
}

function ScoreKill(Controller Killer, Controller Killed)
{
    local MMInvasion Game;
    local Monster Victim;
    local float KillScore;
    local bool bCombineAdrenaline;

    Game = MMInvasion(Level.Game);
    if (Killed != None)
        Victim = Monster(Killed.Pawn);

    // The kill event's death source under stock Invasion, which calls the chain for a death with no killer too;
    // MMInvasion announces from its own ScoreKill.
    if (Game == None && Victim != None && KillEvent != None && !KillEvent.IsFriendly(Killed, Victim) && DeathPawn == Victim)
        KillEvent.Announce(Killer, Victim, StockWave(), DeathDamage);
    else if (Game == None && Victim != None && KillEvent != None && !KillEvent.IsFriendly(Killed, Victim))
        KillEvent.Announce(Killer, Victim, StockWave());

    if (Victim != None && Killer != None && Killer.PlayerReplicationInfo != None
        && (Game == None || !Game.IsFriendlyMonster(Killed, Victim)))
    {
        if (class'MutMonsterManager'.default.bUseKillSound && PlayerController(Killer) != None)
            PlayerController(Killer).ClientReliablePlaySound(sound'MonsterDown');

        // MMInvasion awards the live value. Stock Invasion adds the class default
        // after this hook, so only contribute the configured difference there.
        if (Game == None)
        {
            KillScore = Victim.ScoringValue;
            if (Invasion(Level.Game) != None)
                KillScore -= Victim.default.ScoringValue;

            if (KillScore != 0)
            {
                Killer.PlayerReplicationInfo.Score += KillScore;
                if (Killer.PlayerReplicationInfo.Team != None)
                    Killer.PlayerReplicationInfo.Team.Score += KillScore;

                // A reduced reward must reach the native award without first
                // clamping the negative adjustment to zero.
                bCombineAdrenaline = KillScore < 0 && Invasion(Level.Game) != None
                    && Killer.bIsPlayer && MonsterController(Killer) == None
                    && Killer != Killed && !Killed.bIsPlayer;
                if (!bCombineAdrenaline)
                    Killer.AwardAdrenaline(KillScore);
            }
        }
        if (class'MutMonsterManager'.default.bDebugLog)
            Log("Monster value=" $ Victim.ScoringValue $ " rule adjustment=" $ KillScore, 'MonsterManager');
    }

    Super.ScoreKill(Killer, Killed);

    // Stock Invasion now adds its class-default award and clamps the sum.
    // This runs after the other rules so they see the original balance.
    if (bCombineAdrenaline && Killer != None && Killer.bAdrenalineEnabled)
        Killer.Adrenaline += KillScore;
}

// Stock Invasion's zero-based wave; -1 in a game without waves.
function int StockWave()
{
    if (Invasion(Level.Game) != None)
        return Invasion(Level.Game).WaveNum;
    return -1;
}

defaultproperties
{
}
