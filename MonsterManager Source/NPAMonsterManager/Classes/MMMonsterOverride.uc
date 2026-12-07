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

var config Array<MonsterOverride> MonsterOverrides;

defaultproperties
{
}
