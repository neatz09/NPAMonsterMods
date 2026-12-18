class MMMonsterOverride  extends Info config(NPAMonsterManager);

struct MonsterOverride
{
  var string MonsterName;
  var string MonsterClass;
  var float Size;
  var string SizeApply;
  var bool SizeRand;
  var float Health;
  var string HealthApply;
  var bool HealthRand;
  var float SpeedGround;
  var string SpeedGroundApply;
  var bool SpeedGroundRand;
  var float SpeedAir;
  var string SpeedAirApply;
  var bool SpeedAirRand;
  var float SpeedWater;
  var string SpeedWaterApply;
  var bool SpeedWaterRand;
  var float Damage;
  var bool DamageRand;
  var float Score;
  var string ScoreApply;
  var bool ScoreRand;
  var int MinWave;
  var int MaxWave;
};

// The settings file's version (DevKit docs/unrealscript-conventions.md): when it is below CURRENT_CONFIG_VERSION,
// the whole section is written, so a missing file is created in full and a release's new settings are added.
var config int ConfigVersion;
const CURRENT_CONFIG_VERSION = 1;

var config Array<MonsterOverride> MonsterOverrides;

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
}
