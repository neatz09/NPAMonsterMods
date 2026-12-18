class MutMonsterManager extends Mutator
    config(NPAMonsterManager);

struct AllowRand
{
  var bool size;
  var bool health;
  var bool speedground;
  var bool speedair;
  var bool speedwater;
  var bool damage;
  var bool score;
};

// The settings file's version (DevKit docs/unrealscript-conventions.md): when it is below CURRENT_CONFIG_VERSION,
// the whole section is written, so a missing file is created in full and a release's new settings are added.
var config int ConfigVersion;
const CURRENT_CONFIG_VERSION = 1;

var AllowRand AllowRandom;

var const string Version;   // release version, shown in menus and the log
var config bool bUseWebAdmin;
var config bool bTeamWin;

var config bool bUseMonsterConfigs;
var config bool bUseRandomConfigs;
var config bool bUseWaves;
var config bool bUseGibReduction;
var config bool bUseMonsterCountMgmt;
var config bool bDumpMonsterConfigs;
var config bool bDebugLog;
var config bool bUseKillSound;
var config bool bUseClan;
var config bool bShowMonsterHealth;

var bool bIsMMInvasion, bServerShowMonsterHealth;

var Invasion Invasion;
var MMInvasion MMInvasion;
var MMStockSummonRules StockSummonRules;
var int CurrentWave;

struct StandardWaveEntry
{
  var class<Monster> MonsterClass;
  var int Weight;
};

var array<StandardWaveEntry> StandardWaveRoster;
var float StandardWaveTotalWeight;
var float StandardWaveNextMonsterTime;
var int StandardWaveSpawnCount;
var class<Monster> OriginalStandardFallback;
var class<Monster> OriginalStandardSlot;
var int OriginalStandardClassCount;
var bool bUsingStandardWaveRoster;

var localized string bUseMonsterConfigsDispText, bUseMonsterConfigsDescText, bUseRandomConfigsDispText, bUseRandomConfigsDescText,
                     bUseWavesDispText, bUseWavesDescText, bUseGibReductionDispText, bUseGibReductionDescText,
                     bUseKillSoundDispText, bUseKillSoundDescText, bUseMonsterCountMgmtDispText, bUseMonsterCountMgmtDescText,
                     bUseClanDispText, bUseClanDescText, bShowMonsterHealthDispText, bShowMonsterHealthDescText,
                     bTeamWinDispText, bTeamWinDescText;

replication
{
  reliable if(Role == Role_Authority)
    bServerShowMonsterHealth;
}

event PreBeginPlay()
{
  local int i;
  local string s;
  local class<Monster> MonsterClass;

  super.PreBeginPlay();

  log("NPAMonsterManager v" $ Version, 'NPAMonsterManager');

  if( role == ROLE_Authority )
    bServerShowMonsterHealth = bShowMonsterHealth;

  if( bDumpMonsterConfigs )
    {
      log("MonsterName; MonsterClassName; Health; ScoringValue; GroundSpeed; AirSpeed; WaterSpeed; Height; Radius",'Monster Manager Config Dump');
      for(i=0;i<class'MMMonsters'.default.MonsterTable.length;i++)
        {
          MonsterClass=class<Monster>(DynamicLoadObject(class'MMMonsters'.default.MonsterTable[i].MonsterClassName,class'class'));
          s = class'MMMonsters'.default.MonsterTable[i].MonsterName;
          s = s $ ";" $ class'MMMonsters'.default.MonsterTable[i].MonsterClassName;
          s = s $ ";" $ MonsterClass.default.Health;
          s = s $ ";" $ MonsterClass.default.ScoringValue;
          s = s $ ";" $ MonsterClass.default.GroundSpeed;
          s = s $ ";" $ MonsterClass.default.AirSpeed;
          s = s $ ";" $ MonsterClass.default.WaterSpeed;
          s = s $ ";" $ MonsterClass.default.CollisionHeight;
          s = s $ ";" $ MonsterClass.default.CollisionRadius;
          log(s,'Monster Manager Config Dump');
          }
      	log("This is the end",'Monster Manager Config Dump');
    }

}

function bool AlwaysKeep(Actor Other)
{
	if(Other.IsA('Weapon') && Other.Owner!=none && Other.Owner.IsA('SMPNaliFighter'))
		return true;
	return super.AlwaysKeep(Other);
}

simulated function SetupLocalInteractions(PlayerController PC, bool bEnableRadar, bool bEnableHealth)
{
  local Player LocalPlayer;
  local int i;

  if (PC == None || Viewport(PC.Player) == None)
    return;

  LocalPlayer = PC.Player;
  if (LocalPlayer.InteractionMaster == None)
    return;

  for (i = 0; i < LocalPlayer.LocalInteractions.Length; i++)
  {
    if (MMZoomRadarInteraction(LocalPlayer.LocalInteractions[i]) != None)
      bEnableRadar = false;
    if (MMShowMonsterHealthInteraction(LocalPlayer.LocalInteractions[i]) != None)
      bEnableHealth = false;
  }

  if (bEnableRadar)
    LocalPlayer.InteractionMaster.AddInteraction("NPAMonsterManager.MMZoomRadarInteraction", LocalPlayer);
  if (bEnableHealth)
    LocalPlayer.InteractionMaster.AddInteraction("NPAMonsterManager.MMShowMonsterHealthInteraction", LocalPlayer);
}

simulated function PostNetBeginPlay()
{
  Super.PostNetBeginPlay();

  if (Level.NetMode == NM_Client)
    SetupLocalInteractions(Level.GetLocalPlayerController(), true, bServerShowMonsterHealth);
}

simulated function PostBeginPlay()
{
  local GameRules G;
  local int i;
  local class<Monster> MonsterClass;

  Super.PostBeginPlay();
  if( role == ROLE_Authority )
    {
      WriteConfigFiles();
      G = spawn(class'MMGameRule');
      if ( Level.Game.GameRulesModifiers == None )
        Level.Game.GameRulesModifiers = G;
      else
        Level.Game.GameRulesModifiers.AddGameRules(G);
    }

  if( bUseGibReduction )// loop through the monsters and reassign their gib group...
    for(i=0;i<class'MMMonsters'.default.MonsterTable.Length;i++)
      if( class'MMMonsters'.default.MonsterTable[i].bUseGibReduction )
        {
          MonsterClass=class<Monster>(DynamicLoadObject(class'MMMonsters'.default.MonsterTable[i].MonsterClassName,class'class'));
          MonsterClass.default.GibGroupClass = class'NPAMonsterManager.xTinyGibGroup';
        }

  Invasion=Invasion(Level.Game);
  MMInvasion=MMInvasion(Level.Game);
  if( MMInvasion != none )
    bIsMMInvasion = true;

  if (bUseWaves && Invasion != None)
  {
    CurrentWave = -1;
    SetTimer(1, true);
  }
  else
    Disable('Tick');
}

function ModifyPlayer(Pawn Other)
{
  Super.ModifyPlayer(Other);

  // RPG mutators register their rules at startup. Wrap them after player setup
  // so the guard can see the final death veto and any existing count correction.
  if (StockSummonRules == None && Level.Game.Class == class'Invasion')
  {
    StockSummonRules = Spawn(class'MMStockSummonRules');
    if (StockSummonRules != None)
    {
      StockSummonRules.NextGameRules = Level.Game.GameRulesModifiers;
      Level.Game.GameRulesModifiers = StockSummonRules;
    }
  }

  if (!bShowMonsterHealth || Other.Controller == None || !Other.Controller.bIsPlayer || Level.NetMode == NM_DedicatedServer)
    return;

  SetupLocalInteractions(PlayerController(Other.Controller), MMInvasion(Level.Game) != None, true);
}

function Timer()
{
  local controller C;
  local int monstersfound;

  if( bUseMonsterCountMgmt && (Invasion.Level.TimeSeconds > (Invasion.WaveEndTime + 90)) && (Invasion.WaveMonsters >= (2*Invasion.MaxMonsters)) )
    {
      monstersfound = 0;
      for( C = Level.ControllerList; C != None; C = C.NextController )
        if ( Monster(c.Pawn) != none && !c.IsA('FriendlyMonsterController') )
          monstersfound++;
      if( MonstersFound != Invasion.NumMonsters )
        Invasion.NumMonsters = MonstersFound;
    }

}

event Tick(float DeltaTime)
{
  if (Invasion == None)
  {
    Disable('Tick');
    return;
  }

  if (!Invasion.bWaveInProgress || !bUseWaves)
  {
    if (bUsingStandardWaveRoster)
    {
      Invasion.WaveMonsterClass[0] = OriginalStandardSlot;
      Invasion.WaveNumClasses = OriginalStandardClassCount;
      Invasion.FallbackMonster = OriginalStandardFallback;
      bUsingStandardWaveRoster = false;
    }
    CurrentWave = -1;
    return;
  }

  if (CurrentWave != Invasion.WaveNum)
  {
    // Stock SetupWave has already rebuilt its fixed slots, even for waves above 15.
    if (bUsingStandardWaveRoster)
      Invasion.FallbackMonster = OriginalStandardFallback;
    bUsingStandardWaveRoster = false;
    CurrentWave = Invasion.WaveNum;
    SetupStandardWaveRoster();
    if (bUsingStandardWaveRoster)
      RollStandardWaveMonster();
  }
  else if (bUsingStandardWaveRoster && (Invasion.WaveMonsters != StandardWaveSpawnCount
           || Invasion.NextMonsterTime != StandardWaveNextMonsterTime))
    RollStandardWaveMonster();
}

function SetupStandardWaveRoster()
{
  local int i, WaveIndex, ExplicitWeights;
  local class<Monster> ConfiguredFallback;

  StandardWaveRoster.Length = 0;
  StandardWaveTotalWeight = 0;
  for (WaveIndex = 0; WaveIndex < class'MMWaveConfig'.default.Waves.Length; WaveIndex++)
    if (class'MMWaveConfig'.default.Waves[WaveIndex].WaveNum == CurrentWave
        && class'MMWaveConfig'.default.Waves[WaveIndex].Fallback != "")
      break;
  if (WaveIndex == class'MMWaveConfig'.default.Waves.Length)
    return;

  for (i = 0; i < 16; i++)
    AddStandardWaveEntry(class'MMWaveConfig'.default.Waves[WaveIndex].MonsterClass[i],
                         class'MMWaveConfig'.default.Waves[WaveIndex].Weight[i], ExplicitWeights);
  for (i = 0; i < class'MMWaveConfig'.default.WavesX.Length; i++)
    if (class'MMWaveConfig'.default.WavesX[i].WaveNum == CurrentWave)
      AddStandardWaveEntry(class'MMWaveConfig'.default.WavesX[i].MonsterClass,
                           class'MMWaveConfig'.default.WavesX[i].Weight, ExplicitWeights);

  // Old profiles that left every weight unset used equal odds.
  if (ExplicitWeights == 0)
    for (i = 0; i < StandardWaveRoster.Length; i++)
      StandardWaveRoster[i].Weight = 1;
  for (i = 0; i < StandardWaveRoster.Length; i++)
    StandardWaveTotalWeight += float(StandardWaveRoster[i].Weight);

  OriginalStandardFallback = Invasion.FallbackMonster;
  OriginalStandardSlot = Invasion.WaveMonsterClass[0];
  OriginalStandardClassCount = Invasion.WaveNumClasses;
  ConfiguredFallback = class<Monster>(DynamicLoadObject(class'MMWaveConfig'.default.Waves[WaveIndex].Fallback, class'Class', true));
  if (ConfiguredFallback != None)
    Invasion.FallbackMonster = ConfiguredFallback;
  if (Invasion.FallbackMonster == None)
    Invasion.FallbackMonster = class'EliteKrall';
  bUsingStandardWaveRoster = true;
  if (bDebugLog)
    Log("Standard wave " $ CurrentWave $ " configured weight " $ StandardWaveTotalWeight
        $ " with fallback " $ Invasion.FallbackMonster, 'Monster Manager');
}

function AddStandardWaveEntry(string ClassName, int Weight, out int ExplicitWeights)
{
  local class<Monster> MonsterClass;
  local int i;

  if (ClassName == "")
    return;
  if (Weight != 0)
    ExplicitWeights++;
  if (Weight < 0)
    return;

  MonsterClass = class<Monster>(DynamicLoadObject(ClassName, class'Class', true));
  if (MonsterClass == None)
    return;

  i = StandardWaveRoster.Length;
  StandardWaveRoster.Length = i + 1;
  StandardWaveRoster[i].MonsterClass = MonsterClass;
  StandardWaveRoster[i].Weight = Weight;
}

function RollStandardWaveMonster()
{
  local float Roll;
  local int i;
  local class<Monster> Selected;

  Selected = Invasion.FallbackMonster;
  Roll = FRand() * StandardWaveTotalWeight;
  for (i = 0; i < StandardWaveRoster.Length; i++)
  {
    if (StandardWaveRoster[i].Weight <= 0)
      continue;
    Selected = StandardWaveRoster[i].MonsterClass;
    Roll -= float(StandardWaveRoster[i].Weight);
    if (Roll < 0)
      break;
  }

  // Stock AddMonster picks uniformly from 16 fixed slots. Give it one weighted draw
  // so it still owns the actual spawn, collision, fallback and monster counts.
  Invasion.WaveMonsterClass[0] = Selected;
  Invasion.WaveNumClasses = 1;
  StandardWaveSpawnCount = Invasion.WaveMonsters;
  StandardWaveNextMonsterTime = Invasion.NextMonsterTime;
}

function float CalculateScore(float maxf, float minf, int maxa, int mina, float newval)
{
  local float tmpscorechange;
  local float changerange;
  local float changepct;
  local float pointsrange;

  changerange = Abs(maxf - minf);
  // A fixed factor uses the same lower award as the low end of a range.
  if (changerange == 0.0)
    return Min(maxa, mina);
  changepct = (newval + (0 - minf)) / changerange;
  pointsrange = Abs(maxa - mina);
  tmpscorechange = changepct*pointsrange;
  if( maxa > mina )
    tmpscorechange += mina;
  else
    tmpscorechange += maxa;

  if( bDebugLog )
    log("changerange: " $ changerange $ "  newval: " $ newval $ "  changepct: " $ changepct $ "  pointsrange: " $ pointsrange $ "  tmpscorechange: " $ tmpscorechange,'Monster Manager Calculate Score');

  return tmpscorechange;
}

function float CalculateChange(float maxf, float minf)
{
  local float calc;
  calc = rand(((maxf*1000)-(minf*1000)));
  calc /= 1000;
  calc += minf;
  if( bDebugLog )
    log("change: " $ calc ,'Monster Manager Calculate Change');
  return calc;
}

function Change_Size(Actor Other, float Amount, string Mode)
{
    local float OldRadius, OldHeight, NewRadius, NewHeight, NewScale, Factor;
    local vector OldLocation, NewLocation;

    OldLocation = Other.Location;
    OldRadius = Other.CollisionRadius;
    OldHeight = Other.CollisionHeight;

    if (Mode ~= "Add")
    {
        NewRadius = OldRadius + Amount;
        NewHeight = OldHeight + Amount;
        NewScale = Other.DrawScale + Amount;
    }
    else
    {
        if (Mode ~= "Multiply")
            Factor = Amount;
        else if (Mode ~= "Replace" && OldHeight > 0.0)
            Factor = Amount / OldHeight;
        else
            return;

        NewRadius = OldRadius * Factor;
        NewHeight = OldHeight * Factor;
        NewScale = Other.DrawScale * Factor;
    }

    if (NewRadius <= 0.0 || NewHeight <= 0.0 || NewScale <= 0.0)
        return;
    if (NewRadius == OldRadius && NewHeight == OldHeight && NewScale == Other.DrawScale)
        return;

    // Keep the bottom of the collision cylinder at the same world height.
    NewLocation = OldLocation + (NewHeight - OldHeight) * vect(0,0,1);
    if (!Other.SetCollisionSize(NewRadius, NewHeight))
        return;

    // Native placement can move the pawn to a nearby opening instead.
    if (!Other.SetLocation(NewLocation) || VSize(Other.Location - NewLocation) > 0.1)
    {
        Other.SetCollisionSize(OldRadius, OldHeight);
        if (Other.Location != OldLocation)
            Other.SetLocation(OldLocation);
        return;
    }

    Other.SetDrawScale(NewScale);
}

function Change_Otherf(out float what, float amt, string dowhat)
{
  if( dowhat == "Add" ) what+=amt;
  if( dowhat == "Multiply" ) what*=amt;
  if( dowhat == "Replace" ) what=amt;
}

function Change_Otheri(out int what, float amt, string dowhat)
{
  if( dowhat == "Add" ) what+=amt;
  if( dowhat == "Multiply" ) what*=amt;
  if( dowhat == "Replace" ) what=amt;
}

function bool ApplyOverride(float Attrib, string Apply)
{
  if( (Apply=="Add" && Attrib!=0.0 ) || (Apply=="Multiply" && Attrib!=1.0) || (Apply=="Replace") )
    return true;
  else
    return false;
}

function Monster_Override(Actor Other)
{
  local int i;
  local int wavenum;

  AllowRandom.health=true;
  AllowRandom.score=true;
  AllowRandom.size=true;
  AllowRandom.speedair=true;
  AllowRandom.speedground=true;
  AllowRandom.speedwater=true;
  AllowRandom.damage=true;

  if( bUseMonsterConfigs )
    {
      if(Invasion!=none)
        wavenum = invasion.WaveNum;
      else if( MMInvasion != none )
        wavenum = MMInvasion.WaveNum;
      else
        wavenum = -1;
      for(i=0;i<class'MMMonsterOverride'.default.MonsterOverrides.length;i++)
        if( string(Other.class)~=class'MMMonsterOverride'.default.MonsterOverrides[i].MonsterClass )
          if( wavenum > -1 )
            {
              if( wavenum >= class'MMMonsterOverride'.default.MonsterOverrides[i].MinWave && wavenum <= class'MMMonsterOverride'.default.MonsterOverrides[i].MaxWave )
                {
                  AllowRandom.size=class'MMMonsterOverride'.default.MonsterOverrides[i].SizeRand;
                  if( ApplyOverride(class'MMMonsterOverride'.default.MonsterOverrides[i].Size,class'MMMonsterOverride'.default.MonsterOverrides[i].SizeApply) )
                    Change_Size(Other, class'MMMonsterOverride'.default.MonsterOverrides[i].Size, class'MMMonsterOverride'.default.MonsterOverrides[i].SizeApply);

                  AllowRandom.health=class'MMMonsterOverride'.default.MonsterOverrides[i].HealthRand;
                  if( ApplyOverride(class'MMMonsterOverride'.default.MonsterOverrides[i].Health,class'MMMonsterOverride'.default.MonsterOverrides[i].HealthApply) )
                    Change_Otheri( Monster(Other).Health, class'MMMonsterOverride'.default.MonsterOverrides[i].Health, class'MMMonsterOverride'.default.MonsterOverrides[i].HealthApply);

                  AllowRandom.speedground=class'MMMonsterOverride'.default.MonsterOverrides[i].SpeedGroundRand;
                  if( ApplyOverride(class'MMMonsterOverride'.default.MonsterOverrides[i].SpeedGround,class'MMMonsterOverride'.default.MonsterOverrides[i].SpeedGroundApply) )
                    Change_Otherf( Monster(Other).GroundSpeed, class'MMMonsterOverride'.default.MonsterOverrides[i].SpeedGround, class'MMMonsterOverride'.default.MonsterOverrides[i].SpeedGroundApply);

                  AllowRandom.speedair=class'MMMonsterOverride'.default.MonsterOverrides[i].SpeedAirRand;
                  if( ApplyOverride(class'MMMonsterOverride'.default.MonsterOverrides[i].SpeedAir,class'MMMonsterOverride'.default.MonsterOverrides[i].SpeedAirApply) )
                    Change_Otherf( Monster(Other).AirSpeed, class'MMMonsterOverride'.default.MonsterOverrides[i].SpeedAir, class'MMMonsterOverride'.default.MonsterOverrides[i].SpeedAirApply);

                  AllowRandom.speedwater=class'MMMonsterOverride'.default.MonsterOverrides[i].SpeedWaterRand;
                  if( ApplyOverride(class'MMMonsterOverride'.default.MonsterOverrides[i].SpeedWater,class'MMMonsterOverride'.default.MonsterOverrides[i].SpeedWaterApply ) )
                    Change_Otherf( Monster(Other).WaterSpeed , class'MMMonsterOverride'.default.MonsterOverrides[i].SpeedWater, class'MMMonsterOverride'.default.MonsterOverrides[i].SpeedWaterApply);


                  AllowRandom.damage=class'MMMonsterOverride'.default.MonsterOverrides[i].DamageRand;
                  if( class'MMMonsterOverride'.default.MonsterOverrides[i].Damage != 1.0 )
                    Monster(Other).DamageScaling = class'MMMonsterOverride'.default.MonsterOverrides[i].Damage;

                  AllowRandom.score=class'MMMonsterOverride'.default.MonsterOverrides[i].ScoreRand;
                  if( ApplyOverride(class'MMMonsterOverride'.default.MonsterOverrides[i].Score,class'MMMonsterOverride'.default.MonsterOverrides[i].ScoreApply) )
                    Change_Otheri( Monster(Other).ScoringValue, class'MMMonsterOverride'.default.MonsterOverrides[i].Score, class'MMMonsterOverride'.default.MonsterOverrides[i].ScoreApply);
                }
            }
          else
            {
              if( bDebugLog )
                log("Its not an invasion game apply first change found!",'Monster Manager');
              break;
            }
    }
}

function bool CheckReplacement(Actor Other, out byte bSuperRelevant)
{
  local float bigger,healthy,speedg,speeda,speedw,scorechange,damage;

  if (Other.IsA('Monster'))
    {
      if( bDebugLog )
        log(other.class $ " drawscale:" $ Other.drawscale $ "  size:" $ Other.CollisionHeight $ "  health:" $ Monster(Other).health $ "  speed ground:" $ Monster(other).GroundSpeed $ "  speed air:" $ Monster(Other).AirSpeed $ "  speed water:" $ monster(other).WaterSpeed $ "  scoringvalue:" $ monster(other).ScoringValue $ "  damagescaling:" $ monster(other).DamageScaling,'Monster Manager Pre Override');
      Monster_Override(Other);
      if( bDebugLog )
        log(other.class $ " drawscale:" $ Other.drawscale $ "  size:" $ Other.CollisionHeight $ "  health:" $ Monster(Other).health $ "  speed ground:" $ Monster(other).GroundSpeed $ "  speed air:" $ Monster(Other).AirSpeed $ "  speed water:" $ monster(other).WaterSpeed $ "  scoringvalue:" $ monster(other).ScoringValue $ "  damagescaling:" $ monster(other).DamageScaling,'Monster Manager Post Override');

      scorechange = 0;

      if( bUseRandomConfigs )
        {
          //do size change
          if( AllowRandom.size && class'MMRandomConfig'.default.ChangeSizeAllow && class'MMRandomConfig'.default.ChangeSizeProbability >= frand() )
            {
              bigger = CalculateChange(class'MMRandomConfig'.default.ChangeSizeMaxFct,class'MMRandomConfig'.default.ChangeSizeMinFct);
              if( (bigger < 1.0 && Other.CollisionHeight < class'MMRandomConfig'.default.ChangeSizeMinNA) || ( bigger > 1.0 && Other.CollisionHeight > class'MMRandomConfig'.default.ChangeSizeMaxNA ) )
                 bigger = 1.0;
              else
                {
                  Change_Size(Other, bigger, "Multiply");
                  if( class'MMRandomConfig'.default.ScoreCalculated )
                    scorechange += CalculateScore(class'MMRandomConfig'.default.ChangeSizeMaxFct, class'MMRandomConfig'.default.ChangeSizeMinFct, class'MMRandomConfig'.default.ChangeSizeMaxAddPts, class'MMRandomConfig'.default.ChangeSizeMinAddPts, bigger);
                }
            }
          else
            bigger = 1.0;

          if( class'MMRandomConfig'.default.bBalanced )
            {
              if( bigger != 1.0 )
                {
                  if( AllowRandom.health && class'MMRandomConfig'.default.ChangeHealthAllow && class'MMRandomConfig'.default.BalancedHealthScale != 0.0 )
                    {
                      healthy = bigger * class'MMRandomConfig'.default.BalancedHealthScale;
                      Monster(Other).Health*=healthy;
                    }
                  else
                    healthy = 1.0;
                  if( AllowRandom.speedground && class'MMRandomConfig'.default.ChangeSpeedGroundAllow && class'MMRandomConfig'.default.BalancedGroundSpeedScale != 0.0 )
                    {
                      speedg = bigger * class'MMRandomConfig'.default.BalancedGroundSpeedScale;
                      Monster(Other).groundspeed*=speedg;
                    }
                  else
                    speedg = 1.0;

                  if( AllowRandom.speedair && class'MMRandomConfig'.default.ChangeSpeedAirAllow && class'MMRandomConfig'.default.BalancedAirSpeedScale != 0.0 )
                    {
                      speeda = bigger * class'MMRandomConfig'.default.BalancedAirSpeedScale;
                      Monster(Other).airspeed*=speeda;
                    }
                  else
                    speeda = 1.0;

                  if( AllowRandom.speedwater && class'MMRandomConfig'.default.ChangeSpeedWaterAllow && class'MMRandomConfig'.default.BalancedWaterSpeedScale != 0.0 )
                    {
                      speedw = bigger * class'MMRandomConfig'.default.BalancedWaterSpeedScale;
                      Monster(Other).waterspeed*=speedw;
                    }
                  else
                    speedw = 1.0;

                  if( AllowRandom.damage && class'MMRandomConfig'.default.ChangeDamageAllow && class'MMRandomConfig'.default.BalancedDamageScale != 0.0 )
                    {
                      damage = class'MMRandomConfig'.default.BalancedDamageScale;
                      Monster(Other).DamageScaling += bigger * damage-1.0;
                    }
                  else
                    damage = 1.0;
                }
            }
          else
            {
              //do health change
              if( AllowRandom.health && class'MMRandomConfig'.default.ChangeHealthAllow && class'MMRandomConfig'.default.ChangeHealthProbability >= frand() )
                {
                  healthy = CalculateChange(class'MMRandomConfig'.default.ChangeHealthMaxFct,class'MMRandomConfig'.default.ChangeHealthMinFct);
                  if( (healthy < 1.0 && Monster(Other).Health < class'MMRandomConfig'.default.ChangeHealthMinNA) || ( healthy > 1.0 && Monster(Other).Health > class'MMRandomConfig'.default.ChangeHealthMaxNA ) )
                    healthy = 1.0;
                  else
                    {
                      Monster(Other).Health*=healthy;
                      if( class'MMRandomConfig'.default.ScoreCalculated )
                        scorechange += CalculateScore(class'MMRandomConfig'.default.ChangeHealthMaxFct, class'MMRandomConfig'.default.ChangeHealthMinFct, class'MMRandomConfig'.default.ChangeHealthMaxAddPts, class'MMRandomConfig'.default.ChangeHealthMinAddPts, healthy);
                    }
                }
              else
                healthy = 1.0;

              //do ground speed change
              if( AllowRandom.speedground && class'MMRandomConfig'.default.ChangeSpeedGroundAllow && class'MMRandomConfig'.default.ChangeSpeedGroundProbability >= frand() )
                {
                  speedg = CalculateChange(class'MMRandomConfig'.default.ChangeSpeedGroundMaxFct,class'MMRandomConfig'.default.ChangeSpeedGroundMinFct);
                  if( (speedg < 1.0 && Monster(Other).groundspeed < class'MMRandomConfig'.default.ChangeSpeedGroundMinNA) || ( speedg > 1.0 && Monster(Other).groundspeed > class'MMRandomConfig'.default.ChangeSpeedGroundMaxNA ) )
                    speedg = 1.0;
                  else
                    {
                      Monster(Other).groundspeed*=speedg;
                      if( class'MMRandomConfig'.default.ScoreCalculated )
                        scorechange += CalculateScore(class'MMRandomConfig'.default.ChangeSpeedGroundMaxFct, class'MMRandomConfig'.default.ChangeSpeedGroundMinFct, class'MMRandomConfig'.default.ChangeSpeedGroundMaxAddPts, class'MMRandomConfig'.default.ChangeSpeedGroundMinAddPts, speedg);
                    }
                }
              else
                speedg = 1.0;

              //do air speed change
              if( AllowRandom.speedair && class'MMRandomConfig'.default.ChangeSpeedAirAllow && class'MMRandomConfig'.default.ChangeSpeedAirProbability >= frand() )
                {
                  speeda = CalculateChange(class'MMRandomConfig'.default.ChangeSpeedAirMaxFct,class'MMRandomConfig'.default.ChangeSpeedAirMinFct);
                  if( (speeda < 1.0 && Monster(Other).airspeed < class'MMRandomConfig'.default.ChangeSpeedAirMinNA) || ( speeda > 1.0 && Monster(Other).airspeed > class'MMRandomConfig'.default.ChangeSpeedAirMaxNA ) )
                    speeda = 1.0;
                  else
                    {
                      Monster(Other).airspeed*=speeda;
                      if( class'MMRandomConfig'.default.ScoreCalculated )
                        scorechange += CalculateScore(class'MMRandomConfig'.default.ChangeSpeedAirMaxFct, class'MMRandomConfig'.default.ChangeSpeedAirMinFct, class'MMRandomConfig'.default.ChangeSpeedAirMaxAddPts, class'MMRandomConfig'.default.ChangeSpeedAirMinAddPts, speeda);
                    }
                }
              else
                speeda = 1.0;

              //do water speed change
              if( AllowRandom.speedwater && class'MMRandomConfig'.default.ChangeSpeedWaterAllow && class'MMRandomConfig'.default.ChangeSpeedWaterProbability >= frand() )
                {
                  speedw = CalculateChange(class'MMRandomConfig'.default.ChangeSpeedWaterMaxFct,class'MMRandomConfig'.default.ChangeSpeedWaterMinFct);
                  if( (speedw < 1.0 && Monster(Other).waterspeed < class'MMRandomConfig'.default.ChangeSpeedWaterMinNA) || ( speedw > 1.0 && Monster(Other).waterspeed > class'MMRandomConfig'.default.ChangeSpeedWaterMaxNA ) )
                    speedw = 1.0;
                  else
                    {
                      Monster(Other).waterspeed*=speedw;
                      if( class'MMRandomConfig'.default.ScoreCalculated )
                        scorechange += CalculateScore(class'MMRandomConfig'.default.ChangeSpeedWaterMaxFct, class'MMRandomConfig'.default.ChangeSpeedWaterMinFct, class'MMRandomConfig'.default.ChangeSpeedWaterMaxAddPts, class'MMRandomConfig'.default.ChangeSpeedWaterMinAddPts, speedw);
                    }
                }
              else
                speedw = 1.0;

              //do damage change
              if( AllowRandom.damage && class'MMRandomConfig'.default.ChangeDamageAllow && class'MMRandomConfig'.default.ChangeDamageProbability >= frand() )
                {
                  damage = CalculateChange(class'MMRandomConfig'.default.ChangeDamageMaxFct,class'MMRandomConfig'.default.ChangeDamageMinFct);
                  Monster(Other).DamageScaling+=damage-1.0;
                  if( class'MMRandomConfig'.default.ScoreCalculated )
                    scorechange += CalculateScore(class'MMRandomConfig'.default.ChangeDamageMaxFct, class'MMRandomConfig'.default.ChangeDamageMinFct, class'MMRandomConfig'.default.ChangeDamageMaxAddPts, class'MMRandomConfig'.default.ChangeDamageMinAddPts, damage);
                }
              else
                damage = 1.0;
            }

          if( AllowRandom.score && class'MMRandomConfig'.default.ScoreRandomized && class'MMRandomConfig'.default.ScoreChangeProbability >= frand() )
            scorechange = CalculateChange(class'MMRandomConfig'.default.ScoreChangeMaxFct,class'MMRandomConfig'.default.ScoreChangeMinFct);

          if( AllowRandom.score && (class'MMRandomConfig'.default.ScoreCalculated || class'MMRandomConfig'.default.ScoreRandomized) && scorechange > 0 )
            if( class'MMRandomConfig'.default.ScoreAdditive )
              Monster(Other).ScoringValue += scorechange;
            else
              Monster(Other).ScoringValue = max(Monster(Other).ScoringValue * scorechange,1);

          if( bDebugLog )
            log(other.class $ "  size:" $ bigger $ "  health:" $ healthy $ "  speed ground:" $ speedg $ "  speed air:" $ speeda $ "  speed water:" $ speedw $ "  damagescaling:" $ damage $ "  scoringvalue:" $ scorechange,'Monster Manager Factors');

          if( bDebugLog )
            log(other.class $ " drawscale:" $ Other.drawscale $ "  size:" $ Other.CollisionHeight $ "  health:" $ Monster(Other).health $ "  speed ground:" $ Monster(other).GroundSpeed $ "  speed air:" $ Monster(Other).AirSpeed $ "  speed water:" $ monster(other).WaterSpeed $ "  damage scaling:" $ monster(Other).DamageScaling $ "  scoringvalue:" $ monster(other).ScoringValue,'Monster Manager Final');
        }
    }
  return true;
}

static event string GetDescriptionText (string PropName)
{
  switch (PropName)
  {
    case "bUseMonsterConfigs": return default.bUseMonsterConfigsDescText;
	case "bUseRandomConfigs": return default.bUseRandomConfigsDescText;
	case "bUseWaves": return default.bUseWavesDescText;
	case "bUseGibReduction": return default.bUseGibReductionDescText;
	case "bUseKillSound": return default.bUseKillSoundDescText;
	case "bUseMonsterCountMgmt": return default.bUseMonsterCountMgmtDescText;
	case "bUseClan": return default.bUseClanDescText;
	case "bShowMonsterHealth": return default.bShowMonsterHealthDescText;
	case "bTeamWin": return default.bTeamWinDescText;
    default:
       return "Monster Manager Setting";
  }
  return Super.GetDescriptionText(PropName);
}


static function FillPlayInfo (PlayInfo PlayInfo)
{
  Super.FillPlayInfo(PlayInfo);

  if( !default.bUseWebAdmin )
    return;

  // The WebAdmin settings pages, with their save and delete handling, are in MMWebAdminSettings.
  class'MMWebAdminSettings'.static.FillPlayInfo(PlayInfo, default.Class);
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

// NPAMonsterManager.ini in full on the first run (DevKit docs/unrealscript-conventions.md): the mutator's settings and
// those of the config classes the server reads. Called from MMInvasion.InitGame, before the URL's options apply, and
// from PostBeginPlay for another game type. The web admin's MMWebServer*Temp classes are left out: they are its
// scratch space, not settings.
static function WriteConfigFiles()
{
    WriteConfig();
    class'MMMonsters'.static.WriteConfig();
    class'MMMonsterOverride'.static.WriteConfig();
    class'MMWaveConfig'.static.WriteConfig();
    class'MMExtremeWaveConfig'.static.WriteConfig();
    class'MMClanConfig'.static.WriteConfig();
    class'MMRandomConfig'.static.WriteConfig();
}

defaultproperties
{
	bUseWebAdmin=True
	bUseMonsterConfigs=True
	bUseRandomConfigs=True
	bUseWaves=True
	bUseGibReduction=True
	bUseMonsterCountMgmt=True
	bShowMonsterHealth=True
	CurrentWave=-1
	bUseMonsterConfigsDispText="Use Monster Configs"
	bUseMonsterConfigsDescText="Use predefined monster configurations"
	bUseRandomConfigsDispText="Use Random Configs"
	bUseRandomConfigsDescText="Allow random changes to monsters"
	bUseWavesDispText="Use Waves"
	bUseWavesDescText="Use monsters in waves as defined in the Monster Manager"
	bUseGibReductionDispText="Use Gib Reduction"
	bUseGibReductionDescText="Limit the size of the GIBs for specified monsters"
	bUseKillSoundDispText="Use Kill Sound"
	bUseKillSoundDescText="A sound is heard when a monster is killed but only by the killer of the monster"
	bUseMonsterCountMgmtDispText="Use Monster Count Mgmt"
	bUseMonsterCountMgmtDescText="Allow Monster Manager to check the monster count and ensure the end of waves"
	bUseClanDispText="Use Clan Friendly Settings"
	bUseClanDescText="Clan members and Donators that are configured can join a wave in progress"
	bShowMonsterHealthDispText="Show Monster Health"
	bShowMonsterHealthDescText="A bar or number will be displayed above the monster showing the amount of remaining life use [ and ] to switch between them."
	bTeamWinDispText="Team Win"
	bTeamWinDescText="All team members get experience points for a victory, not just highest scoring team member"
	ConfigMenuClassName="NPAMonsterManager.MMConfigMenu"
	GroupName="MonsterManager"
	FriendlyName="NPA Monster Manager v1.0"
	Version="1.0"
	Description="Manage monster attributes and configure random various changes to monster attributes, including size, speed, points and health."
	bAlwaysRelevant=True
	RemoteRole=ROLE_SimulatedProxy
}
