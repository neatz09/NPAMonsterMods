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
  local int i,cnt,wave,moindex,moindex1;
  local string s,MonsterList,CurrMonsterClass,PrevMonsterClass,ApplyList,MonsterName;
  local bool fnd;

  Super.FillPlayInfo(PlayInfo);

  if( !default.bUseWebAdmin )
    return;

  PlayInfo.AddClass(Default.Class);

  PlayInfo.AddSetting("Monster Manager","bUseMonsterConfigs",default.bUseMonsterConfigsDispText,0,0,"Check");
  PlayInfo.AddSetting("Monster Manager","bUseRandomConfigs",default.bUseRandomConfigsDispText,0,0,"Check");
  PlayInfo.AddSetting("Monster Manager","bUseGibReduction",default.bUseGibReductionDispText,0,0,"Check");
  PlayInfo.AddSetting("Monster Manager","bUseKillSound",default.bUseKillSoundDispText,0,0,"Check");

  if( !default.bIsMMInvasion )
    {
      PlayInfo.AddSetting("Monster Manager","bUseWaves",default.bUseWavesDispText,0,0,"Check");
      PlayInfo.AddSetting("Monster Manager","bUseMonsterCountMgmt",default.bUseMonsterCountMgmtDispText,0,0,"Check");
      PlayInfo.AddSetting("Monster Manager","bTeamWin",default.bTeamWinDispText,0,0,"Check");
    }
  else
    PlayInfo.AddSetting("Monster Manager","bUseClan",default.bUseClanDispText,0,1,"Check");

  PlayInfo.AddSetting("Monster Manager","bShowMonsterHealth",default.bShowMonsterHealthDispText,0,1,"Check");

  PlayInfo.PopClass();

  PlayInfo.AddClass(class'MMWebServerMonsterTemp');

//=============================== monsters =====================================

  MonsterList = ";;";
  for(i=0;i<class'MMMonsters'.default.MonsterTable.length;i++)
    MonsterList $= class'MMMonsters'.default.MonsterTable[i].MonsterClassName $ ";" $ class'MMMonsters'.default.MonsterTable[i].MonsterClassName $";";

  if( class'MMWebServerMonsterTemp'.default.SelectMonsterClassName == "" )
    class'MMWebServerMonsterTemp'.default.DeleteSettings = false;

  if( class'MMWebServerMonsterTemp'.default.SaveSettings &&
      class'MMWebServerMonsterTemp'.default.MonsterName != "" &&
      class'MMWebServerMonsterTemp'.default.MonsterClassName != "" )
    {
      class'MMWebServerMonsterTemp'.default.DeleteSettings = false;

      i=0;
      fnd = false;
      while( i<class'MMMonsters'.default.MonsterTable.length && !fnd )
        {
          if( class'MMMonsters'.default.MonsterTable[i].MonsterClassName == class'MMWebServerMonsterTemp'.default.SelectMonsterClassName )
            {
              fnd = true;
              class'MMMonsters'.default.MonsterTable[i].MonsterName = class'MMWebServerMonsterTemp'.default.MonsterName;
              class'MMMonsters'.default.MonsterTable[i].bUseMonster = class'MMWebServerMonsterTemp'.default.bUseMonster;
              class'MMMonsters'.default.MonsterTable[i].bUseGibReduction = class'MMWebServerMonsterTemp'.default.bUseGibReduction;
            }
          else
            i++;
        }
      if( !fnd )
        {
          i = class'MMMonsters'.default.MonsterTable.Length;
          class'MMMonsters'.default.MonsterTable.Insert(i,1);
          class'MMMonsters'.default.MonsterTable[i].MonsterName = class'MMWebServerMonsterTemp'.default.MonsterName;
          class'MMMonsters'.default.MonsterTable[i].MonsterClassName = class'MMWebServerMonsterTemp'.default.MonsterClassName;
          class'MMMonsters'.default.MonsterTable[i].bUseMonster = class'MMWebServerMonsterTemp'.default.bUseMonster;
          class'MMMonsters'.default.MonsterTable[i].bUseGibReduction = class'MMWebServerMonsterTemp'.default.bUseGibReduction;
        }
      class'MMMonsters'.static.StaticSaveConfig();
    }

  if( class'MMWebServerMonsterTemp'.default.DeleteSettings )
    {
      i=0;
      fnd = false;
      while( i<class'MMMonsters'.default.MonsterTable.length && !fnd )
        {
          if( class'MMMonsters'.default.MonsterTable[i].MonsterClassName == class'MMWebServerMonsterTemp'.default.SelectMonsterClassName )
            {
              fnd = true;
              class'MMMonsters'.default.MonsterTable.Remove(i,1);
              class'MMMonsters'.static.StaticSaveConfig();
              class'MMWebServerMonsterTemp'.default.SelectMonsterClassName = "";
            }
          else
            i++;
        }
    }

  class'MMWebServerMonsterTemp'.default.SaveSettings = false;
  class'MMWebServerMonsterTemp'.default.DeleteSettings = false;

  if( class'MMWebServerMonsterTemp'.default.SelectMonsterClassName != "" )
    {
      class'MMWebServerMonsterTemp'.default.MonsterClassName = class'MMWebServerMonsterTemp'.default.SelectMonsterClassName;
      i=0;
      fnd = false;
      while( i<class'MMMonsters'.default.MonsterTable.length && !fnd )
        {
          if( class'MMMonsters'.default.MonsterTable[i].MonsterClassName == class'MMWebServerMonsterTemp'.default.SelectMonsterClassName )
            {
              class'MMWebServerMonsterTemp'.default.MonsterName = class'MMMonsters'.default.MonsterTable[i].MonsterName;
              class'MMWebServerMonsterTemp'.default.bUseMonster = class'MMMonsters'.default.MonsterTable[i].bUseMonster;
              class'MMWebServerMonsterTemp'.default.bUseGibReduction = class'MMMonsters'.default.MonsterTable[i].bUseGibReduction;
              fnd = true;
            }
          else
            i++;
        }
      if( !fnd )
        {
          class'MMWebServerMonsterTemp'.default.MonsterName = "";
          class'MMWebServerMonsterTemp'.default.bUseMonster = false;
          class'MMWebServerMonsterTemp'.default.bUseGibReduction = false;
        }

      class'MMWebServerMonsterTemp'.default.MonsterStats =
        class'MMMonsters'.static.GetMonsterStats(class'MMMonsters'.static.LoadMonsterClass(class'MMWebServerMonsterTemp'.default.SelectMonsterClassName));

      PlayInfo.AddSetting("Monsters","MonsterStats","Monster Stats (read only)",0,1,"Text","120");
      PlayInfo.AddSetting("Monsters","DeleteSettings","Delete This Monster (Press Refresh after Accept)",0,7,"Check");
    }
  else
    class'MMWebServerMonsterTemp'.default.MonsterStats = "";
  class'MMWebServerMonsterTemp'.static.StaticSaveConfig();

  PlayInfo.AddSetting("Monsters","SelectMonsterClassName", "Select Monster class (Press Refresh after Accept)" , 0, 0, "Select",MonsterList);
  PlayInfo.AddSetting("Monsters","MonsterName","Monster Name",0,2,"Text","35");
  PlayInfo.AddSetting("Monsters","MonsterClassName","Monster Class",0,3,"Text","50");
  PlayInfo.AddSetting("Monsters","bUseMonster","Use Monster",0,4,"Check");
  PlayInfo.AddSetting("Monsters","bUseGibReduction","Use GIB Reduction",0,5,"Check");
  PlayInfo.AddSetting("Monsters","SaveSettings","Save These Settings (Press Refresh after Accept)",0,6,"Check");

  PlayInfo.PopClass();

//==============================================================================

  PlayInfo.AddClass(class'MMRandomConfig');

  PlayInfo.AddSetting("Monster Mgr Scoring","ScoreCalculated","Score Calculated",0,0,"Check");
  PlayInfo.AddSetting("Monster Mgr Scoring","ScoreRandomized","Score Randomized",0,1,"Check");
  PlayInfo.AddSetting("Monster Mgr Scoring","ScoreAdditive","Score Additive",0,2,"Check");
  PlayInfo.AddSetting("Monster Mgr Scoring","ScoreChangeProbability","Score Change Probability",0,3,"Text","8;0.0:1.0");
  PlayInfo.AddSetting("Monster Mgr Scoring","ScoreChangeMinFct","Score Minimum Factor",0,4,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Scoring","ScoreChangeMaxFct","Score Maximum Factor",0,5,"Text","8;-9999.0000:9999.0000");

  PlayInfo.AddSetting("Monster Mgr Size","ChangeSizeAllow","Allow Size Change",0,0,"Check");
  PlayInfo.AddSetting("Monster Mgr Size","ChangeSizeProbability","Size Change Probability",0,1,"Text","8;0.0:1.0");
  PlayInfo.AddSetting("Monster Mgr Size","ChangeSizeMinFct","Size Minimum Factor",0,2,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Size","ChangeSizeMaxFct","Size Maximum Factor",0,3,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Size","ChangeSizeMinNA","Size Minimum N/A",0,4,"Text","8;0.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Size","ChangeSizeMaxNA","Size Maximum N/A",0,5,"Text","8;0.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Size","ChangeSizeMinAddPts","Size Min Pts",0,6,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Size","ChangeSizeMaxAddPts","Size Max Pts",0,7,"Text","8;-9999.0000:9999.0000");

  PlayInfo.AddSetting("Monster Mgr Health","ChangeHealthAllow","Allow Health Change",0,0,"Check");
  PlayInfo.AddSetting("Monster Mgr Health","ChangeHealthProbability","Health Change Probability",0,1,"Text","8;0.0:1.0");
  PlayInfo.AddSetting("Monster Mgr Health","ChangeHealthMinFct","Health Minimum Factor",0,2,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Health","ChangeHealthMaxFct","Health Maximum Factor",0,3,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Health","ChangeHealthMinNA","Health Minimum N/A",0,4,"Text","8;0.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Health","ChangeHealthMaxNA","Health Maximum N/A",0,5,"Text","8;0.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Health","ChangeHealthMinAddPts","Health Min Pts",0,6,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Health","ChangeHealthMaxAddPts","Health Max Pts",0,7,"Text","8;-9999.0000:9999.0000");

  PlayInfo.AddSetting("Monster Mgr Ground Spd","ChangeSpeedGroundAllow","Allow Ground Speed Change",0,0,"Check");
  PlayInfo.AddSetting("Monster Mgr Ground Spd","ChangeSpeedGroundProbability","Ground Speed Change Probability",0,1,"Text","8;0.0:1.0");
  PlayInfo.AddSetting("Monster Mgr Ground Spd","ChangeSpeedGroundMinFct","Ground Speed Minimum Factor",0,2,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Ground Spd","ChangeSpeedGroundMaxFct","Ground Speed Maximum Factor",0,3,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Ground Spd","ChangeSpeedGroundMinNA","Ground Speed Minimum N/A",0,4,"Text","8;0.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Ground Spd","ChangeSpeedGroundMaxNA","Ground Speed Maximum N/A",0,5,"Text","8;0.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Ground Spd","ChangeSpeedGroundMinAddPts","Ground Speed Min Pts",0,6,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Ground Spd","ChangeSpeedGroundMaxAddPts","Ground Speed Max Pts",0,7,"Text","8;-9999.0000:9999.0000");

  PlayInfo.AddSetting("Monster Mgr Air Spd","ChangeSpeedAirAllow","Allow Air Speed Change",0,0,"Check");
  PlayInfo.AddSetting("Monster Mgr Air Spd","ChangeSpeedAirProbability","Air Speed Change Probability",0,1,"Text","8;0.0:1.0");
  PlayInfo.AddSetting("Monster Mgr Air Spd","ChangeSpeedAirMinFct","Air Speed Minimum Factor",0,2,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Air Spd","ChangeSpeedAirMaxFct","Air Speed Maximum Factor",0,3,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Air Spd","ChangeSpeedAirMinNA","Air Speed Minimum N/A",0,4,"Text","8;0.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Air Spd","ChangeSpeedAirMaxNA","Air Speed Maximum N/A",0,5,"Text","8;0.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Air Spd","ChangeSpeedAirMinAddPts","Air Speed Min Pts",0,6,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Air Spd","ChangeSpeedAirMaxAddPts","Air Speed Max Pts",0,7,"Text","8;-9999.0000:9999.0000");

  PlayInfo.AddSetting("Monster Mgr Water Spd","ChangeSpeedWaterAllow","Allow Water Speed Change",0,0,"Check");
  PlayInfo.AddSetting("Monster Mgr Water Spd","ChangeSpeedWaterProbability","Water Speed Change Probability",0,1,"Text","8;0.0:1.0");
  PlayInfo.AddSetting("Monster Mgr Water Spd","ChangeSpeedWaterMinFct","Water Speed Minimum Factor",0,2,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Water Spd","ChangeSpeedWaterMaxFct","Water Speed Maximum Factor",0,3,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Water Spd","ChangeSpeedWaterMinNA","Water Speed Minimum N/A",0,4,"Text","8;0.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Water Spd","ChangeSpeedWaterMaxNA","Water Speed Maximum N/A",0,5,"Text","8;0.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Water Spd","ChangeSpeedWaterMinAddPts","Water Speed Min Pts",0,6,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Water Spd","ChangeSpeedWaterMaxAddPts","Water Speed Max Pts",0,7,"Text","8;-9999.0000:9999.0000");

  PlayInfo.AddSetting("Monster Mgr Damage","ChangeDamageAllow","Allow Damage Change",0,0,"Check");
  PlayInfo.AddSetting("Monster Mgr Damage","ChangeDamageProbability","Damage Change Probability",0,1,"Text","8;0.0:1.0");
  PlayInfo.AddSetting("Monster Mgr Damage","ChangeDamageMinFct","Damage Minimum Factor",0,2,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Damage","ChangeDamageMaxFct","Damage Maximum Factor",0,3,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Damage","ChangeDamageMinAddPts","Damage Min Pts",0,6,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Damage","ChangeDamageMaxAddPts","Damage Max Pts",0,7,"Text","8;-9999.0000:9999.0000");

  PlayInfo.PopClass();

  PlayInfo.AddClass(class'MMWebServerWaveTemp');

  if( !default.bIsMMInvasion )
    {

      wave=class'MMWebServerWaveTemp'.default.WaveNum;
      if( class'MMWebServerWaveTemp'.default.PrevWaveNum != wave )
        {
          class'MMWebServerWaveTemp'.default.Monster00 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[0];
          class'MMWebServerWaveTemp'.default.Weight00 = class'MMWaveConfig'.default.Waves[wave].Weight[0];
          class'MMWebServerWaveTemp'.default.Monster01 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[1];
          class'MMWebServerWaveTemp'.default.Weight01 = class'MMWaveConfig'.default.Waves[wave].Weight[1];
          class'MMWebServerWaveTemp'.default.Monster02 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[2];
          class'MMWebServerWaveTemp'.default.Weight02 = class'MMWaveConfig'.default.Waves[wave].Weight[2];
          class'MMWebServerWaveTemp'.default.Monster03 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[3];
          class'MMWebServerWaveTemp'.default.Weight03 = class'MMWaveConfig'.default.Waves[wave].Weight[3];
          class'MMWebServerWaveTemp'.default.Monster04 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[4];
          class'MMWebServerWaveTemp'.default.Weight04 = class'MMWaveConfig'.default.Waves[wave].Weight[4];
          class'MMWebServerWaveTemp'.default.Monster05 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[5];
          class'MMWebServerWaveTemp'.default.Weight05 = class'MMWaveConfig'.default.Waves[wave].Weight[5];
          class'MMWebServerWaveTemp'.default.Monster06 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[6];
          class'MMWebServerWaveTemp'.default.Weight06 = class'MMWaveConfig'.default.Waves[wave].Weight[6];
          class'MMWebServerWaveTemp'.default.Monster07 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[7];
          class'MMWebServerWaveTemp'.default.Weight07 = class'MMWaveConfig'.default.Waves[wave].Weight[7];
          class'MMWebServerWaveTemp'.default.Monster08 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[8];
          class'MMWebServerWaveTemp'.default.Weight08 = class'MMWaveConfig'.default.Waves[wave].Weight[8];
          class'MMWebServerWaveTemp'.default.Monster09 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[9];
          class'MMWebServerWaveTemp'.default.Weight09 = class'MMWaveConfig'.default.Waves[wave].Weight[9];
          class'MMWebServerWaveTemp'.default.Monster10 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[10];
          class'MMWebServerWaveTemp'.default.Weight10 = class'MMWaveConfig'.default.Waves[wave].Weight[10];
          class'MMWebServerWaveTemp'.default.Monster11 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[11];
          class'MMWebServerWaveTemp'.default.Weight11 = class'MMWaveConfig'.default.Waves[wave].Weight[11];
          class'MMWebServerWaveTemp'.default.Monster12 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[12];
          class'MMWebServerWaveTemp'.default.Weight12 = class'MMWaveConfig'.default.Waves[wave].Weight[12];
          class'MMWebServerWaveTemp'.default.Monster13 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[13];
          class'MMWebServerWaveTemp'.default.Weight13 = class'MMWaveConfig'.default.Waves[wave].Weight[13];
          class'MMWebServerWaveTemp'.default.Monster14 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[14];
          class'MMWebServerWaveTemp'.default.Weight14 = class'MMWaveConfig'.default.Waves[wave].Weight[14];
          class'MMWebServerWaveTemp'.default.Monster15 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[15];
          class'MMWebServerWaveTemp'.default.Weight15 = class'MMWaveConfig'.default.Waves[wave].Weight[15];
          class'MMWebServerWaveTemp'.default.Fallback = class'MMWaveConfig'.default.Waves[wave].Fallback;
          class'MMWebServerWaveTemp'.default.PrevWaveNum = Wave;
        }
      else
        {
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[0]  = class'MMWebServerWaveTemp'.default.Monster00;
          class'MMWaveConfig'.default.Waves[wave].Weight[0] = class'MMWebServerWaveTemp'.default.Weight00;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[1]  = class'MMWebServerWaveTemp'.default.Monster01;
          class'MMWaveConfig'.default.Waves[wave].Weight[1] = class'MMWebServerWaveTemp'.default.Weight01;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[2]  = class'MMWebServerWaveTemp'.default.Monster02;
          class'MMWaveConfig'.default.Waves[wave].Weight[2] = class'MMWebServerWaveTemp'.default.Weight02;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[3]  = class'MMWebServerWaveTemp'.default.Monster03;
          class'MMWaveConfig'.default.Waves[wave].Weight[3] = class'MMWebServerWaveTemp'.default.Weight03;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[4]  = class'MMWebServerWaveTemp'.default.Monster04;
          class'MMWaveConfig'.default.Waves[wave].Weight[4] = class'MMWebServerWaveTemp'.default.Weight04;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[5]  = class'MMWebServerWaveTemp'.default.Monster05;
          class'MMWaveConfig'.default.Waves[wave].Weight[5] = class'MMWebServerWaveTemp'.default.Weight05;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[6]  = class'MMWebServerWaveTemp'.default.Monster06;
          class'MMWaveConfig'.default.Waves[wave].Weight[6] = class'MMWebServerWaveTemp'.default.Weight06;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[7]  = class'MMWebServerWaveTemp'.default.Monster07;
          class'MMWaveConfig'.default.Waves[wave].Weight[7] = class'MMWebServerWaveTemp'.default.Weight07;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[8]  = class'MMWebServerWaveTemp'.default.Monster08;
          class'MMWaveConfig'.default.Waves[wave].Weight[8] = class'MMWebServerWaveTemp'.default.Weight08;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[9]  = class'MMWebServerWaveTemp'.default.Monster09;
          class'MMWaveConfig'.default.Waves[wave].Weight[9] = class'MMWebServerWaveTemp'.default.Weight09;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[10] = class'MMWebServerWaveTemp'.default.Monster10;
          class'MMWaveConfig'.default.Waves[wave].Weight[10] = class'MMWebServerWaveTemp'.default.Weight10;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[11] = class'MMWebServerWaveTemp'.default.Monster11;
          class'MMWaveConfig'.default.Waves[wave].Weight[11] = class'MMWebServerWaveTemp'.default.Weight11;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[12] = class'MMWebServerWaveTemp'.default.Monster12;
          class'MMWaveConfig'.default.Waves[wave].Weight[12] = class'MMWebServerWaveTemp'.default.Weight12;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[13] = class'MMWebServerWaveTemp'.default.Monster13;
          class'MMWaveConfig'.default.Waves[wave].Weight[13] = class'MMWebServerWaveTemp'.default.Weight13;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[14] = class'MMWebServerWaveTemp'.default.Monster14;
          class'MMWaveConfig'.default.Waves[wave].Weight[14] = class'MMWebServerWaveTemp'.default.Weight14;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[15] = class'MMWebServerWaveTemp'.default.Monster15;
          class'MMWaveConfig'.default.Waves[wave].Weight[15] = class'MMWebServerWaveTemp'.default.Weight15;
          class'MMWaveConfig'.default.Waves[wave].Fallback = class'MMWebServerWaveTemp'.default.Fallback;
          class'MMWaveConfig'.static.StaticSaveConfig();
        }

      MonsterList = ";;";

      for(i=0;i<class'MMMonsters'.default.MonsterTable.length;i++)
        if( class'MMMonsters'.default.MonsterTable[i].bUseMonster )
          MonsterList $= class'MMMonsters'.default.MonsterTable[i].MonsterClassName $ ";" $ class'MMMonsters'.default.MonsterTable[i].MonsterClassName $";";

      PlayInfo.AddSetting("Monster Mgr Wave Select","WaveNum","Wave (press REFRESH after Accept!)",0,0,"Text","2;0:15");

      for(i=0;i<16;i++)
        {
          s=String(i);
          if( Len(s)<2 )
            s = "0" $ s;
          PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"Monster" $ s, "Monster " $ i+1, 0, i*2+1, "Select",MonsterList);
          PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"Weight" $ s, "Weight " $ i+1, 0, i*2+2, "Text","3;1:99");
    	}
      PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"Fallback", "Fallback Monster", 0, 0, "Select",MonsterList);
    }
  else
    {
      wave=class'MMWebServerWaveTemp'.default.WaveNum;
      if( class'MMWebServerWaveTemp'.default.PrevWaveNum != Wave )
        {
          class'MMWebServerWaveTemp'.default.InitialWave = class'MMExtremeWaveConfig'.default.InitialWave;
          class'MMWebServerWaveTemp'.default.FinalWave = class'MMExtremeWaveConfig'.default.FinalWave;
          i = 0;
          cnt = -1;
          while( i < class'MMExtremeWaveConfig'.default.ExtremeWaveInfo.Length && cnt == -1 )
            {
              if( class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[i].WaveNum == wave )
                {
                  class'MMWebServerWaveTemp'.default.WaveMaxMonsters = class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[i].WaveMaxMonsters;
                  class'MMWebServerWaveTemp'.default.WaveMonsterInitCount = class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[i].WaveMonsterInitCount;
                  class'MMWebServerWaveTemp'.default.WaveMonstersPerPlayer = class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[i].WaveMonstersPerPlayer;
                  class'MMWebServerWaveTemp'.default.WaveDuration = class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[i].WaveDuration;
                  class'MMWebServerWaveTemp'.default.WaveDifficulty = class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[i].WaveDifficulty;
                  class'MMWebServerWaveTemp'.default.WaveName = class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[i].WaveName;
                  cnt = i;
                }
               i++;
             }
          if( cnt == -1 )
            {
              class'MMWebServerWaveTemp'.default.WaveMaxMonsters = 40;
              class'MMWebServerWaveTemp'.default.WaveMonsterInitCount = 15;
              class'MMWebServerWaveTemp'.default.WaveMonstersPerPlayer = 5;
              class'MMWebServerWaveTemp'.default.WaveDuration = 60;
              class'MMWebServerWaveTemp'.default.WaveDifficulty = 1.0;
              class'MMWebServerWaveTemp'.default.WaveName = "";
            }
          cnt = 0;
          for(i=0;i<class'MMExtremeWaveConfig'.default.ExtremeWaveMonster.Length;i++)
            if( class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].WaveNum == wave )
              {
                if( class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight == -1)
                  class'MMWebServerWaveTemp'.default.Fallback = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                else
                  {
                    switch( cnt )
                    {
                      case 00 :
                        class'MMWebServerWaveTemp'.default.Monster00 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight00 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 01 :
                        class'MMWebServerWaveTemp'.default.Monster01 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight01 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 02 :
                        class'MMWebServerWaveTemp'.default.Monster02 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight02 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 03 :
                        class'MMWebServerWaveTemp'.default.Monster03 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight03 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 04 :
                        class'MMWebServerWaveTemp'.default.Monster04 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight04 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 05 :
                        class'MMWebServerWaveTemp'.default.Monster05 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight05 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 06 :
                        class'MMWebServerWaveTemp'.default.Monster06 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight06 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 07 :
                        class'MMWebServerWaveTemp'.default.Monster07 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight07 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 08 :
                        class'MMWebServerWaveTemp'.default.Monster08 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight08 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 09 :
                        class'MMWebServerWaveTemp'.default.Monster09 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight09 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 10 :
                        class'MMWebServerWaveTemp'.default.Monster10 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight10 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 11 :
                        class'MMWebServerWaveTemp'.default.Monster11 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight11 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 12 :
                        class'MMWebServerWaveTemp'.default.Monster12 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight12 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 13 :
                        class'MMWebServerWaveTemp'.default.Monster13 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight13 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 14 :
                        class'MMWebServerWaveTemp'.default.Monster14 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight14 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 15 :
                        class'MMWebServerWaveTemp'.default.Monster15 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight15 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 16 :
                        class'MMWebServerWaveTemp'.default.Monster16 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight16 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 17 :
                        class'MMWebServerWaveTemp'.default.Monster17 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight17 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 18 :
                        class'MMWebServerWaveTemp'.default.Monster18 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight18 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 19 :
                        class'MMWebServerWaveTemp'.default.Monster19 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight19 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 20 :
                        class'MMWebServerWaveTemp'.default.Monster20 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight20 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 21 :
                        class'MMWebServerWaveTemp'.default.Monster21 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight21 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 22 :
                        class'MMWebServerWaveTemp'.default.Monster22 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight22 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 23 :
                        class'MMWebServerWaveTemp'.default.Monster23 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight23 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 24 :
                        class'MMWebServerWaveTemp'.default.Monster24 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight24 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 25 :
                        class'MMWebServerWaveTemp'.default.Monster25 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight25 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 26 :
                        class'MMWebServerWaveTemp'.default.Monster26 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight26 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 27 :
                        class'MMWebServerWaveTemp'.default.Monster27 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight27 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 28 :
                        class'MMWebServerWaveTemp'.default.Monster28 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight28 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 29 :
                        class'MMWebServerWaveTemp'.default.Monster29 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight29 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 30 :
                        class'MMWebServerWaveTemp'.default.Monster30 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight30 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 31 :
                        class'MMWebServerWaveTemp'.default.Monster31 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight31 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 32 :
                        class'MMWebServerWaveTemp'.default.Monster32 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight32 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 33 :
                        class'MMWebServerWaveTemp'.default.Monster33 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight33 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 34 :
                        class'MMWebServerWaveTemp'.default.Monster34 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight34 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 35 :
                        class'MMWebServerWaveTemp'.default.Monster35 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight35 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 36 :
                        class'MMWebServerWaveTemp'.default.Monster36 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight36 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 37 :
                        class'MMWebServerWaveTemp'.default.Monster37 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight37 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 38 :
                        class'MMWebServerWaveTemp'.default.Monster38 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight38 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 39 :
                        class'MMWebServerWaveTemp'.default.Monster39 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight39 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 40 :
                        class'MMWebServerWaveTemp'.default.Monster40 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight40 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 41 :
                        class'MMWebServerWaveTemp'.default.Monster41 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight41 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 42 :
                        class'MMWebServerWaveTemp'.default.Monster42 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight42 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 43 :
                        class'MMWebServerWaveTemp'.default.Monster43 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight43 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 44 :
                        class'MMWebServerWaveTemp'.default.Monster44 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight44 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 45 :
                        class'MMWebServerWaveTemp'.default.Monster45 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight45 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 46 :
                        class'MMWebServerWaveTemp'.default.Monster46 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight46 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 47 :
                        class'MMWebServerWaveTemp'.default.Monster47 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight47 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 48 :
                        class'MMWebServerWaveTemp'.default.Monster48 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight48 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 49 :
                        class'MMWebServerWaveTemp'.default.Monster49 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight49 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                    }
                    cnt++;
                  }
              }

          while( cnt < 50 )
            {
              switch( cnt )
                {
                  case 00 :
                    class'MMWebServerWaveTemp'.default.Monster00 = "";
                    class'MMWebServerWaveTemp'.default.Weight00 = 1;
                  case 01 :
                    class'MMWebServerWaveTemp'.default.Monster01 = "";
                    class'MMWebServerWaveTemp'.default.Weight01 = 1;
                  case 02 :
                    class'MMWebServerWaveTemp'.default.Monster02 = "";
                    class'MMWebServerWaveTemp'.default.Weight02 = 1;
                  case 03 :
                    class'MMWebServerWaveTemp'.default.Monster03 = "";
                    class'MMWebServerWaveTemp'.default.Weight03 = 1;
                  case 04 :
                    class'MMWebServerWaveTemp'.default.Monster04 = "";
                    class'MMWebServerWaveTemp'.default.Weight04 = 1;
                  case 05 :
                    class'MMWebServerWaveTemp'.default.Monster05 = "";
                    class'MMWebServerWaveTemp'.default.Weight05 = 1;
                  case 06 :
                    class'MMWebServerWaveTemp'.default.Monster06 = "";
                    class'MMWebServerWaveTemp'.default.Weight06 = 1;
                  case 07 :
                    class'MMWebServerWaveTemp'.default.Monster07 = "";
                    class'MMWebServerWaveTemp'.default.Weight07 = 1;
                  case 08 :
                    class'MMWebServerWaveTemp'.default.Monster08 = "";
                    class'MMWebServerWaveTemp'.default.Weight08 = 1;
                  case 09 :
                    class'MMWebServerWaveTemp'.default.Monster09 = "";
                    class'MMWebServerWaveTemp'.default.Weight09 = 1;
                  case 10 :
                    class'MMWebServerWaveTemp'.default.Monster10 = "";
                    class'MMWebServerWaveTemp'.default.Weight10 = 1;
                  case 11 :
                    class'MMWebServerWaveTemp'.default.Monster11 = "";
                    class'MMWebServerWaveTemp'.default.Weight11 = 1;
                  case 12 :
                    class'MMWebServerWaveTemp'.default.Monster12 = "";
                    class'MMWebServerWaveTemp'.default.Weight12 = 1;
                  case 13 :
                    class'MMWebServerWaveTemp'.default.Monster13 = "";
                    class'MMWebServerWaveTemp'.default.Weight13 = 1;
                  case 14 :
                    class'MMWebServerWaveTemp'.default.Monster14 = "";
                    class'MMWebServerWaveTemp'.default.Weight14 = 1;
                  case 15 :
                    class'MMWebServerWaveTemp'.default.Monster15 = "";
                    class'MMWebServerWaveTemp'.default.Weight15 = 1;
                  case 16 :
                    class'MMWebServerWaveTemp'.default.Monster16 = "";
                    class'MMWebServerWaveTemp'.default.Weight16 = 1;
                  case 17 :
                    class'MMWebServerWaveTemp'.default.Monster17 = "";
                    class'MMWebServerWaveTemp'.default.Weight17 = 1;
                  case 18 :
                    class'MMWebServerWaveTemp'.default.Monster18 = "";
                    class'MMWebServerWaveTemp'.default.Weight18 = 1;
                  case 19 :
                    class'MMWebServerWaveTemp'.default.Monster19 = "";
                    class'MMWebServerWaveTemp'.default.Weight19 = 1;
                  case 20 :
                    class'MMWebServerWaveTemp'.default.Monster20 = "";
                    class'MMWebServerWaveTemp'.default.Weight20 = 1;
                  case 21 :
                    class'MMWebServerWaveTemp'.default.Monster21 = "";
                    class'MMWebServerWaveTemp'.default.Weight21 = 1;
                  case 22 :
                    class'MMWebServerWaveTemp'.default.Monster22 = "";
                    class'MMWebServerWaveTemp'.default.Weight22 = 1;
                  case 23 :
                    class'MMWebServerWaveTemp'.default.Monster23 = "";
                    class'MMWebServerWaveTemp'.default.Weight23 = 1;
                  case 24 :
                    class'MMWebServerWaveTemp'.default.Monster24 = "";
                    class'MMWebServerWaveTemp'.default.Weight24 = 1;
                  case 25 :
                    class'MMWebServerWaveTemp'.default.Monster25 = "";
                    class'MMWebServerWaveTemp'.default.Weight25 = 1;
                  case 26 :
                    class'MMWebServerWaveTemp'.default.Monster26 = "";
                    class'MMWebServerWaveTemp'.default.Weight26 = 1;
                  case 27 :
                    class'MMWebServerWaveTemp'.default.Monster27 = "";
                    class'MMWebServerWaveTemp'.default.Weight27 = 1;
                  case 28 :
                    class'MMWebServerWaveTemp'.default.Monster28 = "";
                    class'MMWebServerWaveTemp'.default.Weight28 = 1;
                  case 29 :
                    class'MMWebServerWaveTemp'.default.Monster29 = "";
                    class'MMWebServerWaveTemp'.default.Weight29 = 1;
                  case 30 :
                    class'MMWebServerWaveTemp'.default.Monster30 = "";
                    class'MMWebServerWaveTemp'.default.Weight30 = 1;
                  case 31 :
                    class'MMWebServerWaveTemp'.default.Monster31 = "";
                    class'MMWebServerWaveTemp'.default.Weight31 = 1;
                  case 32 :
                    class'MMWebServerWaveTemp'.default.Monster32 = "";
                    class'MMWebServerWaveTemp'.default.Weight32 = 1;
                  case 33 :
                    class'MMWebServerWaveTemp'.default.Monster33 = "";
                    class'MMWebServerWaveTemp'.default.Weight33 = 1;
                  case 34 :
                    class'MMWebServerWaveTemp'.default.Monster34 = "";
                    class'MMWebServerWaveTemp'.default.Weight34 = 1;
                  case 35 :
                    class'MMWebServerWaveTemp'.default.Monster35 = "";
                    class'MMWebServerWaveTemp'.default.Weight35 = 1;
                  case 36 :
                    class'MMWebServerWaveTemp'.default.Monster36 = "";
                    class'MMWebServerWaveTemp'.default.Weight36 = 1;
                  case 37 :
                    class'MMWebServerWaveTemp'.default.Monster37 = "";
                    class'MMWebServerWaveTemp'.default.Weight37 = 1;
                  case 38 :
                    class'MMWebServerWaveTemp'.default.Monster38 = "";
                    class'MMWebServerWaveTemp'.default.Weight38 = 1;
                  case 39 :
                    class'MMWebServerWaveTemp'.default.Monster39 = "";
                    class'MMWebServerWaveTemp'.default.Weight39 = 1;
                  case 40 :
                    class'MMWebServerWaveTemp'.default.Monster40 = "";
                    class'MMWebServerWaveTemp'.default.Weight40 = 1;
                  case 41 :
                    class'MMWebServerWaveTemp'.default.Monster41 = "";
                    class'MMWebServerWaveTemp'.default.Weight41 = 1;
                  case 42 :
                    class'MMWebServerWaveTemp'.default.Monster42 = "";
                    class'MMWebServerWaveTemp'.default.Weight42 = 1;
                  case 43 :
                    class'MMWebServerWaveTemp'.default.Monster43 = "";
                    class'MMWebServerWaveTemp'.default.Weight43 = 1;
                  case 44 :
                    class'MMWebServerWaveTemp'.default.Monster44 = "";
                    class'MMWebServerWaveTemp'.default.Weight44 = 1;
                  case 45 :
                    class'MMWebServerWaveTemp'.default.Monster45 = "";
                    class'MMWebServerWaveTemp'.default.Weight45 = 1;
                  case 46 :
                    class'MMWebServerWaveTemp'.default.Monster46 = "";
                    class'MMWebServerWaveTemp'.default.Weight46 = 1;
                  case 47 :
                    class'MMWebServerWaveTemp'.default.Monster47 = "";
                    class'MMWebServerWaveTemp'.default.Weight47 = 1;
                  case 48 :
                    class'MMWebServerWaveTemp'.default.Monster48 = "";
                    class'MMWebServerWaveTemp'.default.Weight48 = 1;
                  case 49 :
                    class'MMWebServerWaveTemp'.default.Monster49 = "";
                    class'MMWebServerWaveTemp'.default.Weight49 = 1;
                }
              cnt++;
            }
          class'MMWebServerWaveTemp'.default.PrevWaveNum = Wave;
        }
      else
        {
          class'MMExtremeWaveConfig'.default.InitialWave = class'MMWebServerWaveTemp'.default.InitialWave;
          class'MMExtremeWaveConfig'.default.FinalWave = class'MMWebServerWaveTemp'.default.FinalWave;
          //remove old wave monsters
          i=0;
          while( i < class'MMExtremeWaveConfig'.default.ExtremeWaveMonster.Length )
            if( class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].WaveNum == wave )
              class'MMExtremeWaveConfig'.default.ExtremeWaveMonster.Remove(i,1);
            else
              i++;
          //remove old wave infos
          i=0;
          while( i < class'MMExtremeWaveConfig'.default.ExtremeWaveInfo.Length )
            if( class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[i].WaveNum == wave )
              class'MMExtremeWaveConfig'.default.ExtremeWaveInfo.Remove(i,1);
            else
              i++;

          class'MMExtremeWaveConfig'.default.ExtremeWaveInfo.Insert(0,1);
          class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[0].WaveNum = wave;
          class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[0].WaveMaxMonsters = class'MMWebServerWaveTemp'.default.WaveMaxMonsters;
          class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[0].WaveMonsterInitCount = class'MMWebServerWaveTemp'.default.WaveMonsterInitCount;
          class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[0].WaveMonstersPerPlayer = class'MMWebServerWaveTemp'.default.WaveMonstersPerPlayer;
          class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[0].WaveDuration = class'MMWebServerWaveTemp'.default.WaveDuration;
          class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[0].WaveDifficulty = class'MMWebServerWaveTemp'.default.WaveDifficulty;
          class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[0].WaveName = class'MMWebServerWaveTemp'.default.WaveName;

          class'MMExtremeWaveConfig'.default.ExtremeWaveMonster.Insert(0,1);
          class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[0].WaveNum = wave;
          class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[0].MonsterClass = class'MMWebServerWaveTemp'.default.Fallback;
          class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[0].Weight = -1;

          If (Class'mmwebserverwavetemp'.Default.Monster00 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster00;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight00;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster01 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster01;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight01;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster02 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster02;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight02;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster03 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster03;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight03;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster04 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster04;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight04;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster05 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster05;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight05;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster06 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster06;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight06;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster07 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster07;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight07;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster08 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster08;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight08;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster09 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster09;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight09;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster10 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster10;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight10;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster11 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster11;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight11;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster12 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster12;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight12;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster13 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster13;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight13;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster14 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster14;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight14;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster15 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster15;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight15;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster16 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster16;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight16;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster17 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster17;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight17;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster18 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster18;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight18;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster19 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster19;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight19;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster20 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster20;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight20;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster21 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster21;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight21;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster22 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster22;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight22;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster23 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster23;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight23;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster24 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster24;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight24;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster25 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster25;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight25;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster26 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster26;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight26;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster27 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster27;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight27;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster28 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster28;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight28;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster29 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster29;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight29;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster30 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster30;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight30;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster31 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster31;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight31;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster32 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster32;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight32;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster33 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster33;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight33;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster34 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster34;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight34;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster35 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster35;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight35;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster36 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster36;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight36;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster37 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster37;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight37;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster38 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster38;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight38;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster39 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster39;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight39;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster40 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster40;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight40;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster41 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster41;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight41;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster42 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster42;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight42;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster43 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster43;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight43;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster44 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster44;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight44;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster45 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster45;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight45;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster46 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster46;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight46;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster47 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster47;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight47;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster48 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster48;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight48;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster49 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster49;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight49;
            }

          class'MMExtremeWaveConfig'.static.StaticSaveConfig();
        }

      MonsterList = ";;";
      for(i=0;i<class'MMMonsters'.default.MonsterTable.length;i++)
        if( class'MMMonsters'.default.MonsterTable[i].bUseMonster )
          MonsterList $= class'MMMonsters'.default.MonsterTable[i].MonsterClassName $ ";" $ class'MMMonsters'.default.MonsterTable[i].MonsterClassName $";";

      PlayInfo.AddSetting("Monster Mgr Wave Select","WaveNum","Wave (press REFRESH after Accept!)",0,0,"Text","3;0:999");

      PlayInfo.AddSetting("Monster Mgr Waves","InitialWave","First Wave",0,0,"Text","3;0:999");
      PlayInfo.AddSetting("Monster Mgr Waves","FinalWave","Last Wave",0,1,"Text","3;0:999");

      PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"WaveName", "Wave Name", 0, 0, "Text","25",,True,True);
      PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"WaveMonsterInitCount", "Init Monster Count", 0, 1, "Text","3;1:99");
      PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"WaveMonstersPerPlayer", "Addl Monsters Per Player", 0, 2, "Text","3;1:99");
      PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"WaveMaxMonsters", "Wave Max Monster", 0, 3, "Text","3;1:99");
      PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"WaveDuration", "Wave Duration", 0, 4, "Text","3;1:255");
      PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"WaveDifficulty", "Wave Difficulty", 0, 5, "Text","8;0.0:7.0");
      PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"Fallback", "Fallback Monster", 0, 6, "Select",MonsterList);
      for(i=0;i<50;i++)
        {
          s=String(i);
          if( Len(s)<2 )
            s = "0" $ s;
          PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"Monster" $ s, "Monster " $ i+1, 0, i*2+7, "Select",MonsterList);
          PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"Weight" $ s, "Weight " $ i+1, 0, i*2+8, "Text","3;1:99");
    	}
    }

  PlayInfo.PopClass();

  CurrMonsterClass=class'MMWebServerMonsterOverrideTemp'.default.MonsterClass;
  PrevMonsterClass=class'MMWebServerMonsterOverrideTemp'.default.PrevMonsterClass;
  MonsterName="";

  if( PrevMonsterClass ~= "" )
    {
      class'MMWebServerMonsterOverrideTemp'.default.SaveSettings=False;
      class'MMWebServerMonsterOverrideTemp'.default.DeleteSettings=False;
      class'MMWebServerMonsterOverrideTemp'.static.StaticSaveConfig();
    }
  else
    for(i=0;i<class'MMMonsters'.default.MonsterTable.length;i++)
      if( CurrMonsterClass ~= class'MMMonsters'.default.MonsterTable[i].MonsterClassName )
        MonsterName = class'MMMonsters'.default.MonsterTable[i].MonsterName;

  moindex=-1;
  if( CurrMonsterClass != "" )
    for(i=0;i<class'MMMonsterOverride'.default.MonsterOverrides.Length;i++)
      if( class'MMMonsterOverride'.default.MonsterOverrides[i].MonsterClass ~= CurrMonsterClass )
        moindex = i;
  moindex1 = moindex;

  if( PrevMonsterClass != CurrMonsterClass )
    {
      if( moindex > -1 )
     {
          class'MMWebServerMonsterOverrideTemp'.default.MonsterName = class'MMMonsterOverride'.default.MonsterOverrides[moindex].MonsterName;
          class'MMWebServerMonsterOverrideTemp'.default.Size = class'MMMonsterOverride'.default.MonsterOverrides[moindex].Size;
          class'MMWebServerMonsterOverrideTemp'.default.SizeApply = class'MMMonsterOverride'.default.MonsterOverrides[moindex].SizeApply;
          class'MMWebServerMonsterOverrideTemp'.default.SizeRand = class'MMMonsterOverride'.default.MonsterOverrides[moindex].SizeRand;
          class'MMWebServerMonsterOverrideTemp'.default.Health = class'MMMonsterOverride'.default.MonsterOverrides[moindex].Health;
          class'MMWebServerMonsterOverrideTemp'.default.HealthApply = class'MMMonsterOverride'.default.MonsterOverrides[moindex].HealthApply;
          class'MMWebServerMonsterOverrideTemp'.default.HealthRand = class'MMMonsterOverride'.default.MonsterOverrides[moindex].HealthRand;
          class'MMWebServerMonsterOverrideTemp'.default.SpeedGround = class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedGround;
          class'MMWebServerMonsterOverrideTemp'.default.SpeedGroundApply = class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedGroundApply;
          class'MMWebServerMonsterOverrideTemp'.default.SpeedGroundRand = class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedGroundRand;
          class'MMWebServerMonsterOverrideTemp'.default.SpeedAir = class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedAir;
          class'MMWebServerMonsterOverrideTemp'.default.SpeedAirApply = class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedAirApply;
          class'MMWebServerMonsterOverrideTemp'.default.SpeedAirRand = class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedAirRand;
          class'MMWebServerMonsterOverrideTemp'.default.SpeedWater = class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedWater;
          class'MMWebServerMonsterOverrideTemp'.default.SpeedWaterApply = class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedWaterApply;
          class'MMWebServerMonsterOverrideTemp'.default.SpeedWaterRand = class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedWaterRand;
          class'MMWebServerMonsterOverrideTemp'.default.Score = class'MMMonsterOverride'.default.MonsterOverrides[moindex].Score;
          class'MMWebServerMonsterOverrideTemp'.default.ScoreApply = class'MMMonsterOverride'.default.MonsterOverrides[moindex].ScoreApply;
          class'MMWebServerMonsterOverrideTemp'.default.ScoreRand = class'MMMonsterOverride'.default.MonsterOverrides[moindex].ScoreRand;
          class'MMWebServerMonsterOverrideTemp'.default.MinWave = class'MMMonsterOverride'.default.MonsterOverrides[moindex].MinWave;
          class'MMWebServerMonsterOverrideTemp'.default.MaxWave = class'MMMonsterOverride'.default.MonsterOverrides[moindex].MaxWave;
        }
      else
        {
          class'MMWebServerMonsterOverrideTemp'.static.StaticClearConfig();
          class'MMWebServerMonsterOverrideTemp'.default.MonsterClass = CurrMonsterClass;
        }
      class'MMWebServerMonsterOverrideTemp'.default.PrevMonsterClass = class'MMWebServerMonsterOverrideTemp'.default.MonsterClass;
    }
  else if( class'MMWebServerMonsterOverrideTemp'.default.SaveSettings )
    {
      if( moindex == -1 )
        {
          class'MMMonsterOverride'.default.MonsterOverrides.Insert(class'MMMonsterOverride'.default.MonsterOverrides.Length,1);
          moindex = class'MMMonsterOverride'.default.MonsterOverrides.Length-1;
        }
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].MonsterName = MonsterName;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].MonsterClass = class'MMWebServerMonsterOverrideTemp'.default.MonsterClass;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].Size = class'MMWebServerMonsterOverrideTemp'.default.Size;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].SizeApply = class'MMWebServerMonsterOverrideTemp'.default.SizeApply;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].SizeRand = class'MMWebServerMonsterOverrideTemp'.default.SizeRand;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].Health = class'MMWebServerMonsterOverrideTemp'.default.Health;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].HealthApply = class'MMWebServerMonsterOverrideTemp'.default.HealthApply;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].HealthRand = class'MMWebServerMonsterOverrideTemp'.default.HealthRand;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedGround = class'MMWebServerMonsterOverrideTemp'.default.SpeedGround;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedGroundApply = class'MMWebServerMonsterOverrideTemp'.default.SpeedGroundApply;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedGroundRand = class'MMWebServerMonsterOverrideTemp'.default.SpeedGroundRand;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedAir = class'MMWebServerMonsterOverrideTemp'.default.SpeedAir;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedAirApply = class'MMWebServerMonsterOverrideTemp'.default.SpeedAirApply;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedAirRand = class'MMWebServerMonsterOverrideTemp'.default.SpeedAirRand;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedWater = class'MMWebServerMonsterOverrideTemp'.default.SpeedWater;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedWaterApply = class'MMWebServerMonsterOverrideTemp'.default.SpeedWaterApply;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedWaterRand = class'MMWebServerMonsterOverrideTemp'.default.SpeedWaterRand;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].Score = class'MMWebServerMonsterOverrideTemp'.default.Score;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].ScoreApply = class'MMWebServerMonsterOverrideTemp'.default.ScoreApply;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].ScoreRand = class'MMWebServerMonsterOverrideTemp'.default.ScoreRand;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].MinWave = class'MMWebServerMonsterOverrideTemp'.default.MinWave;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].MaxWave = class'MMWebServerMonsterOverrideTemp'.default.MaxWave;
      class'MMMonsterOverride'.static.StaticSaveConfig();
      class'MMWebServerMonsterOverrideTemp'.default.SaveSettings=False;
      class'MMWebServerMonsterOverrideTemp'.default.DeleteSettings=False;
      class'MMWebServerMonsterOverrideTemp'.static.StaticSaveConfig();
    }
  else if( class'MMWebServerMonsterOverrideTemp'.default.DeleteSettings && moindex1 > -1 )
    {
      class'MMMonsterOverride'.default.MonsterOverrides.Remove(moindex1,1);
      class'MMMonsterOverride'.static.StaticSaveConfig();
      class'MMWebServerMonsterOverrideTemp'.static.StaticClearConfig();
      class'MMWebServerMonsterOverrideTemp'.default.MonsterClass = CurrMonsterClass;
      moindex=-1;
    }

  ApplyList = "Add;Add;Multiply;Multiply;Replace;Replace";

  PlayInfo.AddClass(class'MMWebServerMonsterOverrideTemp');
  PlayInfo.AddSetting("Monster Override Select","MonsterClass", "Monster (Press REFRESH after Accept!)", 0, 1, "Select",MonsterList);

  if( class'MMWebServerMonsterOverrideTemp'.default.MonsterClass != "" )
    {
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"Size", "Size", 0, 1, "Text","8;-9999.0000:9999.0000");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SizeApply", "Size Application", 0, 2, "Select",ApplyList);
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SizeRand","Size Random",0,3,"Check");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"Health", "Health", 0, 4, "Text","8;-9999.0000:9999.0000");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"HealthApply", "Health Application", 0, 5, "Select",ApplyList);
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"HealthRand","Health Random",0,6,"Check");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SpeedGround", "Ground Speed", 0, 7, "Text","8;-9999.0000:9999.0000");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SpeedGroundApply", "Ground Speed Application", 0, 8, "Select",ApplyList);
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SpeedGroundRand","Ground Speed Random",0,9,"Check");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SpeedAir", "Air Speed", 0, 10, "Text","8;-9999.0000:9999.0000");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SpeedAirApply", "Air Speed Application", 0, 11, "Select",ApplyList);
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SpeedAirRand","Air Speed Random",0,12,"Check");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SpeedWater", "Water Speed", 0, 13, "Text","8;-9999.0000:9999.0000");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SpeedWaterApply", "Water Speed Application", 0, 14, "Select",ApplyList);
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SpeedWaterRand","Water Speed Random",0,15,"Check");

      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"Damage", "Damage", 0, 16, "Text","8;-9999.0000:9999.0000");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"DamageRand","Damage Random",0,17,"Check");

      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"Score", "Score", 0, 18, "Text","8;-9999.0000:9999.0000");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"ScoreApply", "Score Application", 0, 19, "Select",ApplyList);
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"ScoreRand","Score Random",0,20,"Check");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"MinWave", "Minimum Wave", 0, 21, "Text","3;0:15");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"MaxWave", "Maximum Wave", 0, 22, "Text","3;0:15");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SaveSettings", "Save Settings!!!!!!",0,23,"Check");
      if( moindex1 > -1 )
        PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"DeleteSettings", "Delete Settings!!!",0,24,"Check");
    }

  PlayInfo.PopClass();

  if( default.bUseClan )
    {
      PlayInfo.AddClass(class'MMClanConfig');

      PlayInfo.AddSetting("Monster Manager Clan", "bAllowPlayerRejoin", "Allow Players to Rejoin", 1, 10, "Check");
      PlayInfo.AddSetting("Monster Manager Clan", "bReplenishSuper", "Replenish Superweapons", 1, 10, "Check");
      PlayInfo.AddSetting("Monster Manager Clan", "ClanName0", "Clan Allow join", 0,1, "Text", "15",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "ClanName1", "Clan Allow join", 0,1, "Text", "15",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "ClanName2", "Clan Allow join", 0,1, "Text", "15",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "ClanName3", "Clan Allow join", 0,1, "Text", "15",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "ClanName4", "Clan Allow join", 0,1, "Text", "15",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "ClanName5", "Clan Allow join", 0,1, "Text", "15",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "ClanName6", "Clan Allow join", 0,1, "Text", "15",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "ClanName7", "Clan Allow join", 0,1, "Text", "15",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "ClanName8", "Clan Allow join", 0,1, "Text", "15",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "ClanName9", "Clan Allow join", 0,1, "Text", "15",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "Donator0",  "Player Allow join", 0,1, "Text", "30",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "Donator1",  "Player Allow join", 0,1, "Text", "30",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "Donator2",  "Player Allow join", 0,1, "Text", "30",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "Donator3",  "Player Allow join", 0,1, "Text", "30",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "Donator4",  "Player Allow join", 0,1, "Text", "30",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "Donator5",  "Player Allow join", 0,1, "Text", "30",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "Donator6",  "Player Allow join", 0,1, "Text", "30",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "Donator7",  "Player Allow join", 0,1, "Text", "30",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "Donator8",  "Player Allow join", 0,1, "Text", "30",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "Donator9",  "Player Allow join", 0,1, "Text", "30",, True,True);

      PlayInfo.PopClass();
    }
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
