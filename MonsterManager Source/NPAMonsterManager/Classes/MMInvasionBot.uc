//=============================================================================
// MMInvasionBot: stock InvasionBot, but SeeMonster reads the wave number from
// MMInvasion too. Stock SeeMonster casts Level.Game to Invasion, which is None
// under MMInvasion (an xTeamGame), and logs Accessed None each time.
//=============================================================================
class MMInvasionBot extends InvasionBot;

// The current wave: stock Invasion or MMInvasion; -1 in any other game.
function int CurrentWave()
{
    if ( Invasion(Level.Game) != None )
        return Invasion(Level.Game).WaveNum;
    if ( MMInvasion(Level.Game) != None )
        return MMInvasion(Level.Game).WaveNum;
    return -1;
}

event SeeMonster(Pawn Seen)
{
    local Pawn CurrentEnemy;
    local InvasionSquad ISquad;
    local int Wave;

    CurrentEnemy = Enemy;

    if ( !Seen.bAmbientCreature )
        SeePlayer(Seen);

    ISquad = InvasionSquad(Squad);
    if ( Enemy == None || ISquad == None )
        return;

    if ( CurrentEnemy == None )
    {
        Wave = CurrentWave();
        if ( ISquad.IncomingWave != Wave )
        {
            SendMessage(None, 'OTHER', 14, 12, 'TEAM');
            ISquad.IncomingWave = Wave;
        }
    }
    else if ( (CurrentEnemy != Enemy) && (Pawn != None) && (Pawn.Health < 80) && LineOfSightTo(CurrentEnemy) )
    {
        if ( ISquad.bHeavyAttack )
            SendMessage(None, 'OTHER', 21, 12, 'TEAM');
        else
            SendMessage(None, 'OTHER', 22, 12, 'TEAM');
        ISquad.bHeavyAttack = !ISquad.bHeavyAttack;
    }
}

defaultproperties
{
}
