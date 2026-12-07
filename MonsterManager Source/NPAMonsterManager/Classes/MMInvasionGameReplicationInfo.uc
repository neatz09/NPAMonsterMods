class MMInvasionGameReplicationInfo extends GameReplicationInfo;

var int WaveNumber,WaveDifficulty,WaveTimer;
var byte ZoomLevel,NumMonsters;
var string WaveName;
var bool bShowMonsterHealth,bShowWaveMessage;

replication
{
	reliable if ( bNetInitial && (Role == ROLE_Authority) )
		bShowMonsterHealth;

	unreliable if(Role == ROLE_Authority)
		NumMonsters,ZoomLevel,bShowWaveMessage,WaveTimer,WaveName,WaveNumber,WaveDifficulty;
}

defaultproperties
{
}
