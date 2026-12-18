class MMRandomConfig extends Info config(NPAMonsterManager);

// The settings file's version (DevKit docs/unrealscript-conventions.md): when it is below CURRENT_CONFIG_VERSION,
// the whole section is written, so a missing file is created in full and a release's new settings are added.
var config int ConfigVersion;
const CURRENT_CONFIG_VERSION = 1;

var config bool bBalanced;
var config float BalancedHealthScale;
var config float BalancedGroundSpeedScale;
var config float BalancedAirSpeedScale;
var config float BalancedWaterSpeedScale;
var config float BalancedDamageScale;

var config bool ChangeSizeAllow;
var config float ChangeSizeProbability;
var config float ChangeSizeMinFct;
var config float ChangeSizeMaxFct;
var config int ChangeSizeMinNA;
var config int ChangeSizeMaxNA;
var config float ChangeSizeMinAddPts;
var config float ChangeSizeMaxAddPts;

var config bool ChangeHealthAllow;
var config float ChangeHealthProbability;
var config float ChangeHealthMinFct;
var config float ChangeHealthMaxFct;
var config int ChangeHealthMinNA;
var config int ChangeHealthMaxNA;
var config float ChangeHealthMinAddPts;
var config float ChangeHealthMaxAddPts;

var config bool ChangeSpeedGroundAllow;
var config float ChangeSpeedGroundProbability;
var config float ChangeSpeedGroundMinFct;
var config float ChangeSpeedGroundMaxFct;
var config int ChangeSpeedGroundMinNA;
var config int ChangeSpeedGroundMaxNA;
var config float ChangeSpeedGroundMinAddPts;
var config float ChangeSpeedGroundMaxAddPts;

var config bool ChangeSpeedAirAllow;
var config float ChangeSpeedAirProbability;
var config float ChangeSpeedAirMinFct;
var config float ChangeSpeedAirMaxFct;
var config int ChangeSpeedAirMinNA;
var config int ChangeSpeedAirMaxNA;
var config float ChangeSpeedAirMinAddPts;
var config float ChangeSpeedAirMaxAddPts;

var config bool ChangeSpeedWaterAllow;
var config float ChangeSpeedWaterProbability;
var config float ChangeSpeedWaterMinFct;
var config float ChangeSpeedWaterMaxFct;
var config int ChangeSpeedWaterMinNA;
var config int ChangeSpeedWaterMaxNA;
var config float ChangeSpeedWaterMinAddPts;
var config float ChangeSpeedWaterMaxAddPts;

var config bool ChangeDamageAllow;
var config float ChangeDamageProbability;
var config float ChangeDamageMinFct;
var config float ChangeDamageMaxFct;
var config float ChangeDamageMinAddPts;
var config float ChangeDamageMaxAddPts;

var config bool ScoreCalculated;
var config bool ScoreRandomized;
var config bool ScoreAdditive;
var config float ScoreChangeProbability;
var config float ScoreChangeMinFct;
var config float ScoreChangeMaxFct;

static event string GetDescriptionText (string PropName)
{
  switch (PropName)
  {
    case "bBalanced" : return "Health and Speed will be balanced based on Size changes";
    case "BalancedHealthScale" : return "The Health % change based on Size % change";
    case "BalancedGroundSpeedScale" : return "The Ground Speed % change based on Size % change";
    case "BalancedAirSpeedScale" : return "The Air Speed % change based on Size % change";
    case "BalancedWaterSpeedScale" : return "The Water Speed % change based on Size % change";
    case "BalancedDamageScale" : return "The Damage % change based on Size % change";
    case "ScoreCalculated" : return "Score changes will be calculated base on random config settings";
    case "ScoreRandomized" : return "Randomly make score value changes (overrides Score Calculated)";
    case "ScoreAdditive" : return "Scoring values will be added to the default values, if unchecked the values will be multiplied (be careful)";
    case "ScoreChangeProbability" : return "The probability that the random scoring ajustment will be applied (0.1=rare to 1.0=always)";
    case "ScoreChangeMinFct" : return "Lowest possible factor to be applied to score";
    case "ScoreChangeMaxFct" : return "Highest possible factor to be applied to score";
    case "ChangeSizeAllow" : return "Allow random changes to Size";
    case "ChangeSizeProbability" : return "Set the size change probability";
    case "ChangeSizeMinFct" : return "Set the size minimum factor";
    case "ChangeSizeMaxFct" : return "Set the size maximum factor";
    case "ChangeSizeMinNA" : return "Monsters smaller than this will not be reduced";
    case "ChangeSizeMaxNA" : return "Monsters larger than this will not be increased";
    case "ChangeSizeMinAddPts" : return "Point adjustment that will be made if the minimum random factor is used";
    case "ChangeSizeMaxAddPts" : return "Point adjustment that will be made if the maximum random factor is used";
    case "ChangeHealthAllow" : return "Allow random changes to health";
    case "ChangeHealthProbability" : return "Set the health change probability";
    case "ChangeHealthMinFct" : return "Set the health minimum factor";
    case "ChangeHealthMaxFct" : return "Set the health maximum factor";
    case "ChangeHealthMinNA" : return "Monsters weaker than this will not be reduced";
    case "ChangeHealthMaxNA" : return "Monsters stronger than this will not be increased";
    case "ChangeHealthMinAddPts" : return "Point adjustment that will be made if the minimum random factor is used";
    case "ChangeHealthMaxAddPts" : return "Point adjustment that will be made if the maximum random factor is used";
    case "ChangeSpeedGroundAllow" : return "Allow random changes to ground speed";
    case "ChangeSpeedGroundProbability" : return "Set the ground speed change probability";
    case "ChangeSpeedGroundMinFct" : return "Set the ground speed minimum factor";
    case "ChangeSpeedGroundMaxFct" : return "Set the ground speed maximum factor";
    case "ChangeSpeedGroundMinNA" : return "Monsters slower than this will not be reduced";
    case "ChangeSpeedGroundMaxNA" : return "Monsters faster than this will not be increased";
    case "ChangeSpeedGroundMinAddPts" : return "Point adjustment that will be made if the minimum random factor is used";
    case "ChangeSpeedGroundMaxAddPts" : return "Point adjustment that will be made if the maximum random factor is used";
    case "ChangeSpeedAirAllow" : return "Allow random changes to air speed";
    case "ChangeSpeedAirProbability" : return "Set the air speed change probability";
    case "ChangeSpeedAirMinFct" : return "Set the air speed minimum factor";
    case "ChangeSpeedAirMaxFct" : return "Set the air speed maximum factor";
    case "ChangeSpeedAirMinNA" : return "Monsters slower than this will not be reduced";
    case "ChangeSpeedAirMaxNA" : return "Monsters faster than this will not be increased";
    case "ChangeSpeedAirMinAddPts" : return "Point adjustment that will be made if the minimum random factor is used";
    case "ChangeSpeedAirMaxAddPts" : return "Point adjustment that will be made if the maximum random factor is used";
    case "ChangeSpeedWaterAllow" : return "Allow random changes to water speed";
    case "ChangeSpeedWaterProbability" : return "Set the water speed change probability";
    case "ChangeSpeedWaterMinFct" : return "Set the water speed minimum factor";
    case "ChangeSpeedWaterMaxFct" : return "Set the water speed maximum factor";
    case "ChangeSpeedWaterMinNA" : return "Monsters slower than this will not be reduced";
    case "ChangeSpeedWaterMaxNA" : return "Monsters faster than this will not be increased";
    case "ChangeSpeedWaterMinAddPts" : return "Point adjustment that will be made if the minimum random factor is used";
    case "ChangeSpeedWaterMaxAddPts" : return "Point adjustment that will be made if the maximum random factor is used";
    case "ChangeDamageAllow" : return "Allow random changes to damage amount";
    case "ChangeDamageProbability" : return "Set the damage amount change probability";
    case "ChangeDamageMinFct" : return "Set the damage amount minimum factor";
    case "ChangeDamageMaxFct" : return "Set the damage amount maximum factor";
    case "ChangeDamageMinAddPts" : return "Point adjustment that will be made if the minimum random factor is used";
    case "ChangeDamageMaxAddPts" : return "Point adjustment that will be made if the maximum random factor is used";

    default:
       return "Monster Manager Setting";
  }
  return Super.GetDescriptionText(PropName);
}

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
	BalancedHealthScale=10.000000
	BalancedGroundSpeedScale=5.000000
	BalancedAirSpeedScale=5.000000
	BalancedDamageScale=1.000000
	ChangeSizeAllow=True
	ChangeSizeProbability=0.500000
	ChangeSizeMinFct=0.500000
	ChangeSizeMaxFct=2.000000
	ChangeSizeMinNA=30
	ChangeSizeMaxNA=120
	ChangeSizeMinAddPts=1.000000
	ChangeSizeMaxAddPts=-1.000000
	ChangeHealthAllow=True
	ChangeHealthProbability=0.300000
	ChangeHealthMinFct=2.000000
	ChangeHealthMaxFct=10.000000
	ChangeHealthMaxNA=1000
	ChangeHealthMinAddPts=1.000000
	ChangeHealthMaxAddPts=5.000000
	ChangeSpeedGroundAllow=True
	ChangeSpeedGroundProbability=0.250000
	ChangeSpeedGroundMinFct=1.250000
	ChangeSpeedGroundMaxFct=2.500000
	ChangeSpeedGroundMaxNA=600
	ChangeSpeedGroundMaxAddPts=1.000000
	ChangeSpeedAirAllow=True
	ChangeSpeedAirProbability=0.250000
	ChangeSpeedAirMinFct=1.250000
	ChangeSpeedAirMaxFct=2.500000
	ChangeSpeedAirMaxNA=600
	ChangeSpeedAirMaxAddPts=1.000000
	ChangeSpeedWaterAllow=True
	ChangeSpeedWaterProbability=0.250000
	ChangeSpeedWaterMinFct=1.250000
	ChangeSpeedWaterMaxFct=2.500000
	ChangeSpeedWaterMaxNA=300
	ChangeSpeedWaterMaxAddPts=1.000000
	ChangeDamageAllow=True
	ChangeDamageProbability=0.500000
	ChangeDamageMinFct=1.500000
	ChangeDamageMaxFct=2.500000
	ChangeDamageMinAddPts=1.000000
	ChangeDamageMaxAddPts=3.000000
	ScoreCalculated=True
	ScoreAdditive=True
	ScoreChangeProbability=0.250000
	ScoreChangeMinFct=1.000000
	ScoreChangeMaxFct=5.000000
}
