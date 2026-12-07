class MMWebServerMonsterOverrideTemp extends Info config(NPAMonsterManager);

var config bool SaveSettings;
var config bool DeleteSettings;
var config string MonsterName;
var config string MonsterClass;
var config float Size;
var config string SizeApply;
var config bool SizeRand;
var config float Health;
var config string HealthApply;
var config bool HealthRand;
var config float SpeedGround;
var config string SpeedGroundApply;
var config bool SpeedGroundRand;
var config float SpeedAir;
var config string SpeedAirApply;
var config bool SpeedAirRand;
var config float SpeedWater;
var config string SpeedWaterApply;
var config bool SpeedWaterRand;
var config float Damage;
var config bool DamageRand;
var config float Score;
var config string ScoreApply;
var config bool ScoreRand;
var config int MinWave;
var config int MaxWave;

var string PrevMonsterClass;

static event string GetDescriptionText (string PropName)
{
  switch (PropName)
  {
    case "SaveSettings" : return "Save This Config! (THIS MUST BE CHECKED TO SAVE)";
    case "DeleteSettings" : return "Delete This Config! (save will override this!)";
    case "MonsterName" : return "Name the monster (whatever you want to call it!)";
    case "MonsterClass" : return "After pressing the accept button press the Refresh button for these settings to be available!";
    case "Size" : return "Change the monsters default size";
    case "SizeApply" : return "How to apply the new change: Add, Multiply or Replace";
    case "SizeRand" : return "Allow random size changes to apply to this monster";
    case "Health" : return "Change the monsters default health";
    case "HealthApply" : return "How to apply the new change: Add, Multiply or Replace";
    case "HealthRand" : return "Allow random health changes to apply to this monster";
    case "SpeedGround" : return "Change the monsters default ground speed";
    case "SpeedGroundApply" : return "How to apply the new change: Add, Multiply or Replace";
    case "SpeedGroundRand" : return "Allow random ground speed changes to apply to this monster";
    case "SpeedAir" : return "Change the monsters default air speed";
    case "SpeedAirApply" : return "How to apply the new change: Add, Multiply or Replace";
    case "SpeedAirRand" : return "Allow random air speed changes to apply to this monster";
    case "SpeedWater" : return "Change the monsters default water speed";
    case "SpeedWaterApply" : return "How to apply the new change: Add, Multiply or Replace";
    case "SpeedWaterRand" : return "Allow random water speed changes to apply to this monster";
    case "Damage" : return "Change the monsters default damage";
    case "DamageRand" : return "Allow random damage changes to apply to this monster";
    case "Score" : return "Change the monsters default score value";
    case "ScoreApply" : return "How to apply the new change: Add, Multiply or Replace";
    case "ScoreRand" : return "Allow random score value changes to apply to this monster";
    case "MinWave" : return "Minimum wave this change applies to";
    case "MaxWave" : return "Maximum wave this change applies to";

    default : return "";
  }
  return Super.GetDescriptionText(PropName);
}

defaultproperties
{
	SizeApply="Add"
	SizeRand=True
	HealthApply="Add"
	HealthRand=True
	SpeedGroundApply="Add"
	SpeedGroundRand=True
	SpeedAirApply="Add"
	SpeedAirRand=True
	SpeedWaterApply="Add"
	SpeedWaterRand=True
	DamageRand=True
	ScoreApply="Add"
	ScoreRand=True
	MaxWave=15
}
