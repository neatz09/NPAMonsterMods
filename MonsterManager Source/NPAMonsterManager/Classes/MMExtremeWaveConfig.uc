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

// The settings file's version (DevKit docs/unrealscript-conventions.md): when it is below CURRENT_CONFIG_VERSION,
// the whole section is written, so a missing file is created in full and a release's new settings are added.
var config int ConfigVersion;
const CURRENT_CONFIG_VERSION = 1;

var config array<ExtremeWaveInfos> ExtremeWaveInfo;
var config array<ExtremeWaveMonsters> ExtremeWaveMonster;
var config string FallbackMonsterClass;
var config int InitialWave;
var config int FinalWave;

// Writes every setting of this class once, and again when a release raises CURRENT_CONFIG_VERSION. It saves the class
// defaults: the values the file already holds and defaultproperties for the rest, so an admin's values are kept.
static function WriteConfig()
{
    if (default.ConfigVersion >= CURRENT_CONFIG_VERSION)
        return;
    default.ConfigVersion = CURRENT_CONFIG_VERSION;
    StaticSaveConfig();
}

defaultproperties
{
	ExtremeWaveInfo(0)=(WaveNum=-1,WaveMaxMonsters=40,WaveDuration=30,WaveMonsterInitCount=15,WaveMonstersPerPlayer=5)
	ExtremeWaveMonster(0)=(Weight=1)
	FallbackMonsterClass="SkaarjPack.EliteKrall"
	FinalWave=20
}
