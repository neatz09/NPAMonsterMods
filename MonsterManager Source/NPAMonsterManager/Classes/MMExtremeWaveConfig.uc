class MMExtremeWaveConfig extends Info config(NPAMonsterManager);

struct ExtremeWaveInfos
{
  var int WaveNum;
  var byte WaveMaxMonsters;
  var byte WaveDuration;
  var float WaveDifficulty;
  var string WaveName;
  var byte WaveMonsterInitCount;
  var byte WaveMonstersPerPlayer;
};

struct ExtremeWaveMonsters
{
  var int WaveNum;
  var string MonsterClass;
  var int Weight;
};

var config array<ExtremeWaveInfos> ExtremeWaveInfo;
var config array<ExtremeWaveMonsters> ExtremeWaveMonster;
var config string FallbackMonsterClass;
var config int InitialWave;
var config int FinalWave;

defaultproperties
{
	ExtremeWaveInfo(0)=(WaveNum=-1,WaveMaxMonsters=40,WaveDuration=30,WaveMonsterInitCount=15,WaveMonstersPerPlayer=5)
	ExtremeWaveMonster(0)=(Weight=1)
	FallbackMonsterClass="SkaarjPack.EliteKrall"
	FinalWave=20
}
