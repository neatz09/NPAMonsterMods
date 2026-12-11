class MMGameRule extends GameRules;

#exec AUDIO IMPORT FILE="Sounds\monsterdown.WAV" NAME="MonsterDown" GROUP="MM"

function ScoreKill(Controller Killer, Controller Killed)
{
    local MMInvasion Game;
    local Monster Victim;
    local float KillScore;

    Game = MMInvasion(Level.Game);
    if (Killed != None)
        Victim = Monster(Killed.Pawn);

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
                Killer.AwardAdrenaline(KillScore);
            }
        }
        if (class'MutMonsterManager'.default.bDebugLog)
            Log("Monster value=" $ Victim.ScoringValue $ " rule adjustment=" $ KillScore, 'MonsterManager');
    }

    Super.ScoreKill(Killer, Killed);
}

defaultproperties
{
}
