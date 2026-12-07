class MMGameRule extends GameRules;

#exec AUDIO IMPORT FILE="Sounds\monsterdown.WAV" NAME="MonsterDown" GROUP="MM"

function ScoreKill(Controller Killer, Controller Killed)
{
  local float KillScore;

  if( Killer!=none && Monster(Killed.Pawn)!=none && Killer.PlayerReplicationInfo!=none)
    {
      if( class'MutMonsterManager'.default.bUseKillSound )
        if( PlayerController(Killer) != none )
          PlayerController(Killer).ClientReliablePlaySound(sound'MonsterDown');// Sound'scorefrag');

if( class'MutMonsterManager'.default.bDebugLog )
log(Monster(Killed.Pawn).ScoringValue,'scoringvalue1');

      KillScore=Monster(Killed.Pawn).ScoringValue;//-Monster(Killed.Pawn).default.ScoringValue;

if( class'MutMonsterManager'.default.bDebugLog )
{
log(Monster(Killed.Pawn).ScoringValue,'scoringvalue2');
log(KillScore,'killscore');
log(Killer.PlayerReplicationInfo.Score,'playerscore1');
}
      Killer.PlayerReplicationInfo.Score += KillScore;
      Killer.PlayerReplicationInfo.Team.Score += KillScore;
      Killer.AwardAdrenaline(KillScore);
if( class'MutMonsterManager'.default.bDebugLog )
log(Killer.PlayerReplicationInfo.Score,'playerscore2');
    }

    if ( NextGameRules != None )
      NextGameRules.ScoreKill(Killer,Killed);

if( class'MutMonsterManager'.default.bDebugLog )
log(Killer.PlayerReplicationInfo.Score,'playerscore3');

//    super.ScoreKill(Killer,Killed);
}

defaultproperties
{
}
