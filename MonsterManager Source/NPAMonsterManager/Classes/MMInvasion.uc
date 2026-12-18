class MMInvasion extends xTeamGame
    config(NPAMonsterManager);

#exec OBJ LOAD FILE=SkaarjPackSkins.utx
#exec OBJ LOAD FILE=AnnouncerEvil.uax

struct NewMonsterClasses
{
  var class<Monster> MonsterClass;
};
// The settings file's version (DevKit docs/unrealscript-conventions.md): when it is below CURRENT_CONFIG_VERSION,
// the whole section is written, so a missing file is created in full and a release's new settings are added.
var config int ConfigVersion;
const CURRENT_CONFIG_VERSION = 1;

var array<NewMonsterClasses> WaveMonsterClass;

var class<Monster> LastKilledMonsterClass;
var class<Monster> FallbackMonster;
var string	FallbackMonsterClass;

var float NextMonsterTime;
var float WaveEndTime;

var int InitialWave;
var int FinalWave;
var int NumMonsters, MaxMonsters;
var int WaveNum;
var int WaveNumClasses;
var int SecondBot;
var int WaveCountDown;
var int PlayerCount;

var bool bWaveInProgress;
var bool bTeamWin;

var string InvasionBotNames[9];

var sound NewRoundSound;  // OBSOLETE
var sound InvasionEndSound[6];  // OBSOLETE
var name InvasionEnd[6];

var string ClanName[10];
var string Donator[10];

struct ExtremeWaveInfos
{
  var byte WaveMaxMonsters;
  var byte WaveDuration;
  var float WaveDifficulty;
  var string WaveName;
  var byte WaveMonsterInitCount;
  var byte WaveMonstersPerPlayer;
};

var array<ExtremeWaveInfos> Waves;

var MMKillEvent KillAnnouncer; // the kill event (MMKillEvent), found or made on the first kill
var Pawn KillPawn;                  // the pawn Killed last saw die
var class<DamageType> KillDamage;   // and its damage type, for the kill event's cause

function GetServerInfo( out ServerResponseLine ServerState )
{
    ServerState.ServerName = GameReplicationInfo.ServerName;
    ServerState.MapName = Left(string(Level), InStr(string(Level), "."));
    ServerState.GameType = "Invasion";
    ServerState.CurrentPlayers = NumPlayers;
    ServerState.MaxPlayers = MaxPlayers;
    ServerState.IP = "";
    ServerState.Port = GetServerPort();
    ServerState.ServerInfo.Length = 0;
    ServerState.PlayerInfo.Length = 0;

    Super.GetServerDetails(ServerState);
}

static function PrecacheGameTextures(LevelInfo myLevel)
{
	class'xTeamGame'.static.PrecacheGameTextures(myLevel);

	myLevel.AddPrecacheMaterial(Material'SkaarjPackSkins.jBrute2');
	myLevel.AddPrecacheMaterial(Material'SkaarjPackSkins.jBrute1');
	myLevel.AddPrecacheMaterial(Material'SkaarjPackSkins.eKrall');
	myLevel.AddPrecacheMaterial(Material'SkaarjPackSkins.Skaarjw3');
	myLevel.AddPrecacheMaterial(Material'SkaarjPackSkins.Gasbag1');
	myLevel.AddPrecacheMaterial(Material'SkaarjPackSkins.Gasbag2');
	myLevel.AddPrecacheMaterial(Material'SkaarjPackSkins.Skaarjw2');
	myLevel.AddPrecacheMaterial(Material'SkaarjPackSkins.JManta1');
	myLevel.AddPrecacheMaterial(Material'SkaarjPackSkins.JFly1');
	myLevel.AddPrecacheMaterial(Material'SkaarjPackSkins.Skaarjw1');
	myLevel.AddPrecacheMaterial(Material'SkaarjPackSkins.JPupae1');
	myLevel.AddPrecacheMaterial(Material'SkaarjPackSkins.JWarlord1');
	myLevel.AddPrecacheMaterial(Material'SkaarjPackSkins.jkrall');
}

static function PrecacheGameAnnouncements(AnnouncerVoice V, bool bRewardSounds)
{
	Super.PrecacheGameAnnouncements(V,bRewardSounds);
	if ( bRewardSounds )
	{
		V.PrecacheSound('SKAARJtermination');
		V.PrecacheSound('SKAARJslaughter');
		V.PrecacheSound('SKAARJextermination');
		V.PrecacheSound('SKAARJerradication');
		V.PrecacheSound('SKAARJbloodbath');
		V.PrecacheSound('SKAARJannihilation');
	}
	else
		V.PrecacheSound('Next_wave_in');
}

/* OBSOLETE UpdateAnnouncements() - preload all announcer phrases used by this actor */
simulated function UpdateAnnouncements() {}

event InitGame( string Options, out string Error )
{
  local int i,wave,SavedNetWait;
  local bool bSavedMustBeReady;

  // Write NPAMonsterManager.ini before the URL's options change anything (DevKit docs/unrealscript-conventions.md).
  class'MutMonsterManager'.static.WriteConfigFiles();
  WriteConfig();
  SavedNetWait = NetWait;
  bSavedMustBeReady = bPlayersMustBeReady;
  Super.InitGame(Options, Error);
  DisableUTCompWarmup(Options, SavedNetWait, bSavedMustBeReady);

  class'MutMonsterManager'.default.bIsMMInvasion = true;
  FinalWave = class'MMExtremeWaveConfig'.default.FinalWave+1;
  InitialWave = class'MMExtremeWaveConfig'.default.InitialWave;
  bTeamWin = class'MutMonsterManager'.default.bTeamWin;

  if( Waves.Length > 0 )
    Waves.Remove(0,Waves.Length);
  Waves.Insert(0,FinalWave);

  for( i=0; i<class'MMExtremeWaveConfig'.default.ExtremeWaveInfo.Length; i++ )
    {
      wave = class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[i].WaveNum;

      if( wave < FinalWave && wave != -1 )
        {
          Waves[wave].WaveDifficulty = class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[i].WaveDifficulty;
          Waves[wave].WaveDuration = class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[i].WaveDuration;
          Waves[wave].WaveMaxMonsters = class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[i].WaveMaxMonsters;
          Waves[wave].WaveName = class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[i].WaveName;
          Waves[wave].WaveMonsterInitCount = class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[i].WaveMonsterInitCount;
          Waves[wave].WaveMonstersPerPlayer = class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[i].WaveMonstersPerPlayer;
        }
    }

  //waves that have no wave info, what to do?
  for( i=0; i<Waves.Length; i++ )
    {
      if( waves[i].WaveDifficulty == 0 )
        waves[i].WaveDifficulty = 2.0;
      if( waves[i].WaveDuration == 0 )
        waves[i].WaveDuration = 60;
      if( waves[i].WaveMaxMonsters == 0 )
        waves[i].WaveMaxMonsters = 40;
      if( waves[i].WaveMonsterInitCount == 0 )
        waves[i].WaveMonsterInitCount = 12;
      if( waves[i].WaveMonstersPerPlayer == 0 )
        waves[i].WaveMonstersPerPlayer = 5;
      if( waves[i].WaveName == "" )
        waves[i].WaveName = string(i+1);
    }

  MaxLives = 1;
  bForceRespawn = true;
}

// WSUTComp's MutUTComp (any version) skips its warmup only when the game IsA('Invasion'), and MMInvasion extends
// xTeamGame: its warmup would run all match, zero every score, kill and life each second, and end only when every
// human types ready, with a full match restart. Super.InitGame has spawned the URL's mutators, so put MutUTComp in
// the state its own Invasion branch leaves it in: warmup off, no warmup actor. Instance values only, nothing saved
// (MutUTComp saves its class defaults itself). If its warmup already started (its PostBeginPlay ran inside
// AddMutator), the warmup actor goes and the two DeathMatch settings its InitializeWarmup changed come back.
// One log line when it acts; nothing at all without MutUTComp.
function DisableUTCompWarmup(string Options, int SavedNetWait, bool bSavedMustBeReady)
{
  local Mutator M;
  local Actor A;
  local int NumSet, NumRemoved;

  for( M = BaseMutator; M != None; M = M.NextMutator )
    if( M.IsA('MutUTComp') )
      break;
  if( M == None )
    return;

  if( M.SetPropertyText("bEnableWarmup", "False") )
    NumSet++;
  if( M.SetPropertyText("bWarmupDisabled", "True") )
    NumSet++;
  if( M.SetPropertyText("WarmupInfo", "None") )
    NumSet++;

  foreach DynamicActors(class'Actor', A)
  {
    if( A.IsA('UTComp_Warmup') || A.IsA('UTComp_PSVisDummy') )
    {
      A.Destroy();
      NumRemoved++;
    }
    else if( A.IsA('UTComp_ServerReplicationInfo') && A.SetPropertyText("bEnableWarmup", "False") )
      NumSet++;
  }

  if( NumRemoved > 0 )
  {
    NetWait = SavedNetWait;
    if( !HasOption(Options, "PlayersMustBeReady") )
      bPlayersMustBeReady = bSavedMustBeReady;
  }

  Log("MMUTComp|warmup=off|mutator=" $ M.Class $ "|set=" $ NumSet $ "|removed=" $ NumRemoved $ "|netwait=" $ NetWait
    $ "|mustbeready=" $ bPlayersMustBeReady, 'MonsterManager');
}

event PreBeginPlay()
{
  Super.PreBeginPlay();

  WaveNum = InitialWave;
  MMInvasionGameReplicationInfo(GameReplicationInfo).bShowMonsterHealth = class'MutMonsterManager'.default.bShowMonsterHealth;
  MMInvasionGameReplicationInfo(GameReplicationInfo).WaveNumber = WaveNum;
  MMInvasionGameReplicationInfo(GameReplicationInfo).WaveDifficulty = Waves[WaveNum].WaveDifficulty;
  MMInvasionGameReplicationInfo(GameReplicationInfo).WaveName = Waves[WaveNum].WaveName;
  GameReplicationInfo.bNoTeamSkins = true;
  GameReplicationInfo.bForceNoPlayerLights = true;
  GameReplicationInfo.bNoTeamChanges = true;
}

/* Return the 'best' player start for this player to start from.  */
function NavigationPoint FindPlayerStart( Controller Player, optional byte InTeam, optional string incomingName )
{
    local NavigationPoint N, BestStart;
    local Teleporter Tel;
    local float BestRating, NewRating;
    local byte Team;

    // always pick StartSpot at start of match
    if ( (Player != None) && (Player.StartSpot != None) && (Level.NetMode == NM_Standalone)
        && (bWaitingToStartMatch || ((Player.PlayerReplicationInfo != None) && Player.PlayerReplicationInfo.bWaitingPlayer))  )
    {
        return Player.StartSpot;
    }

    if ( GameRulesModifiers != None )
    {
        N = GameRulesModifiers.FindPlayerStart(Player,InTeam,incomingName);
        if ( N != None )
            return N;
    }

    // if incoming start is specified, then just use it
    if( incomingName!="" )
        foreach AllActors( class 'Teleporter', Tel )
            if( string(Tel.Tag)~=incomingName )
                return Tel;

    // use InTeam if player doesn't have a team yet
    if ( (Player != None) && (Player.PlayerReplicationInfo != None) )
    {
        if ( Player.PlayerReplicationInfo.Team != None )
            Team = Player.PlayerReplicationInfo.Team.TeamIndex;
        else
            Team = InTeam;
    }
    else
        Team = InTeam;

    for ( N=Level.NavigationPointList; N!=None; N=N.NextNavigationPoint )
    {
        NewRating = RatePlayerStart(N,Team,Player);
        if ( NewRating > BestRating )
        {
            BestRating = NewRating;
            BestStart = N;
        }
    }

    if ( PlayerStart(BestStart) == None )
    {
        //log("Warning - PATHS NOT DEFINED or NO PLAYERSTART with positive rating");
		BestRating = -100000000;
        ForEach AllActors( class 'NavigationPoint', N )
        {
            NewRating = RatePlayerStart(N,0,Player);
            if ( InventorySpot(N) != None )
				NewRating -= 50;
			NewRating += 20 * FRand();
            if ( NewRating > BestRating )
            {
                BestRating = NewRating;
                BestStart = N;
            }
        }
    }

    return BestStart;
}

function ReplenishWeapons(Pawn P)
{
  local Inventory Inv;

  for (Inv = P.Inventory; Inv != None; Inv = Inv.Inventory)
    if (Weapon(Inv) != None && class'MMClanConfig'.default.bReplenishSuper)
      {
        Weapon(Inv).FillToInitialAmmo();
        Inv.NetUpdateTime = Level.TimeSeconds - 1;
      }
    else
      {
        if (Weapon(Inv) != None && !Inv.IsA('Painter') && !Inv.IsA('Redeemer'))
          {
            Weapon(Inv).FillToInitialAmmo();
            Inv.NetUpdateTime = Level.TimeSeconds - 1;
          }
      }
}

function bool CanSpectate( PlayerController Viewer, bool bOnlySpectator, actor ViewTarget )
{
	if ( (ViewTarget == None) )
		return false;
	if ( Controller(ViewTarget) != None )
	{
		if ( Controller(ViewTarget).Pawn == None )
			return false;
		return ( (Controller(ViewTarget).PlayerReplicationInfo != None) && (ViewTarget != Viewer)
				&& (Controller(ViewTarget).PlayerReplicationInfo.Team == Viewer.PlayerReplicationInfo.Team) );
	}
	return ( (Pawn(ViewTarget) != None) && Pawn(ViewTarget).IsPlayerPawn()
		&& (Pawn(ViewTarget).PlayerReplicationInfo.Team == Viewer.PlayerReplicationInfo.Team) );
}

function bool CheckEndGame(PlayerReplicationInfo Winner, string Reason)
{
   local Controller P, NextController;
   local PlayerController player;

   EndTime = Level.TimeSeconds + EndTimeDelay;

   if ( bTeamWin && WaveNum >= FinalWave )
  	 GameReplicationInfo.Winner = Teams[0];

   for ( P=Level.ControllerList; P!=None; P=P.nextController )
   {
      player = PlayerController(P);
      if ( Player != None )
      {
         if ( !Player.PlayerReplicationInfo.bOnlySpectator )
            PlayWinMessage(Player, (Player.PlayerReplicationInfo.Team == GameReplicationInfo.Winner));
         player.ClientSetBehindView(true);
         player.ClientGameEnded();
      }
      P.GameHasEnded();
   }


   if ( !bTeamWin && Winner == None )
   {
      for ( P=Level.ControllerList; P!=None; P=P.nextController )
          if ( P.bIsPlayer && !P.PlayerReplicationInfo.bOutOfLives
	       && ((Winner == None) || (P.PlayerReplicationInfo.Score >= Winner.Score)) )
          {
             Winner = P.PlayerReplicationInfo;
          }
   }

   if ( !bTeamWin && Winner != None )
   {
      GameReplicationInfo.Winner = Winner;
      if ( CurrentGameProfile != None )
         CurrentGameProfile.bWonMatch = (PlayerController(Winner.Owner) != None);

      EndGameFocus = Controller(Winner.Owner).Pawn;
      if ( EndGameFocus != None )
         EndGameFocus.bAlwaysRelevant = true;
      for ( P=Level.ControllerList; P!=None; P=NextController )
      {
          Player = PlayerController(P);
          if ( Player != None )
          {
             if ( !Player.PlayerReplicationInfo.bOnlySpectator )
           PlayWinMessage(Player, (Player.PlayerReplicationInfo == Winner));
             Player.ClientSetBehindView(true);
             if ( EndGameFocus != None )
             {
                Player.ClientSetViewTarget(EndGameFocus);
                Player.SetViewTarget(EndGameFocus);
             }
             Player.ClientGameEnded();
          }
          NextController = P.NextController;
          P.GameHasEnded();
      }
      return true;
   }

   if ( CurrentGameProfile != None )
      CurrentGameProfile.bWonMatch = false;

   return True;
}

// check if all other players are out
function bool CheckMaxLives(PlayerReplicationInfo Scorer)
{
    local Controller C;
    local PlayerReplicationInfo Living;
    local bool bNoneLeft;

    if ( MaxLives > 0 )
    {
        bNoneLeft = true;
        for ( C=Level.ControllerList; C!=None; C=C.NextController )
            if ( (C.PlayerReplicationInfo != None) && C.bIsPlayer
                && !C.PlayerReplicationInfo.bOutOfLives
                && !C.PlayerReplicationInfo.bOnlySpectator )
            {
   	        	bNoneLeft = false;
            	break;
            }
        if ( bNoneLeft )
        {
			if ( Living != None )
				EndGame(Living,"LastMan");
			else
				EndGame(Scorer,"LastMan");
			return true;
		}
    }
    return false;
}

function ScoreKill(Controller Killer, Controller Other)
{
	local PlayerReplicationInfo OtherPRI;
	local float KillScore;
	local Monster Victim;
	local bool bFriendly;

	if (Other == None)
		return;

	// A summon can carry a server-only PRI on its owner's team.
	Victim = Monster(Other.Pawn);
	bFriendly = IsFriendlyMonster(Other, Other.Pawn);
	OtherPRI = Other.PlayerReplicationInfo;
    if ( Other.bIsPlayer && OtherPRI != None && !bFriendly )
    {
        OtherPRI.NumLives++;
		OtherPRI.Score -= 10;
		OtherPRI.Team.Score -= 10;
		OtherPRI.Team.NetUpdateTime = Level.TimeSeconds - 1;
		//if I want to add lives increase this check.
		if( OtherPRI.NumLives > 0 )
          OtherPRI.bOutOfLives = true;
        BroadcastLocalizedMessage(class'InvasionMessage', 1, OtherPRI);
        CheckScore(None);
    }

	// The kill event's death source under MMInvasion: before the GameRules chain, so every rule order sees the same,
	// and before the no-killer return, so a fall or lava death is announced too (with no killer).
	if (Victim != None && !bFriendly)
		AnnounceKill(Killer, Victim);

    if (Killer == None)
      return;

	// Capture the configured value before another rule can detach the pawn.
	if (Victim != None)
		KillScore = Victim.ScoringValue;
	else if (LastKilledMonsterClass != None)
		KillScore = LastKilledMonsterClass.Default.ScoringValue;
	else
		KillScore = 1;

	if ( GameRulesModifiers != None )
		GameRulesModifiers.ScoreKill(Killer, Other);

	if ( bFriendly || MonsterController(Killer) != None )
		return;

    if( (killer == Other) || (killer == None) )
	{
		if ( Other.PlayerReplicationInfo != None )
		{
			Other.PlayerReplicationInfo.Score -= 1;
			Other.PlayerReplicationInfo.NetUpdateTime = Level.TimeSeconds - 1;
			Killer.PlayerReplicationInfo.Team.Score -= 1;
			Killer.PlayerReplicationInfo.Team.NetUpdateTime = Level.TimeSeconds - 1;
			ScoreEvent(Other.PlayerReplicationInfo,-1,"self_frag");
		}
	}

	if ( (Killer == None) || !Killer.bIsPlayer || (Killer == Other) )
		return;

	if ( Other.bIsPlayer )
	{
		Killer.PlayerReplicationInfo.Score -= 10;
		Killer.PlayerReplicationInfo.NetUpdateTime = Level.TimeSeconds - 1;
		Killer.PlayerReplicationInfo.Team.Score -= 10;
		Killer.PlayerReplicationInfo.Team.NetUpdateTime = Level.TimeSeconds - 1;
		ScoreEvent(Killer.PlayerReplicationInfo, -10, "team_frag");
		return;
	}
	Killer.PlayerReplicationInfo.Kills++;
	Killer.PlayerReplicationInfo.Score += KillScore;
	Killer.PlayerReplicationInfo.Team.Score += KillScore;
	Killer.PlayerReplicationInfo.Team.NetUpdateTime = Level.TimeSeconds - 1;
	Killer.AwardAdrenaline(KillScore);
	Killer.PlayerReplicationInfo.NetUpdateTime = Level.TimeSeconds - 1;
	TeamScoreEvent(Killer.PlayerReplicationInfo.Team.TeamIndex, 1, "tdm_frag");
}

// MMGameRule usually makes the kill event at startup; MMInvasion alone makes it here on the first kill.
function AnnounceKill(Controller Killer, Monster Victim)
{
    if (KillAnnouncer == None)
    {
        foreach DynamicActors(class'MMKillEvent', KillAnnouncer)
            break;
        if (KillAnnouncer == None)
            KillAnnouncer = Spawn(class'MMKillEvent');
    }
    if (KillAnnouncer != None && KillPawn == Victim)
        KillAnnouncer.Announce(Killer, Victim, WaveNum, KillDamage);
    else if (KillAnnouncer != None)
        KillAnnouncer.Announce(Killer, Victim, WaveNum);
}

function NotifyKilled(Controller Killer, Controller Killed, Pawn KilledPawn)
{
    local Controller C;

    for ( C=Level.ControllerList; C!=None; C=C.nextController )
		if ( MonsterController(C) != None )
			C.NotifyKilled(Killer, Killed, KilledPawn);

	Super.NotifyKilled(Killer,Killed,KilledPawn);
}

function RestartPlayer( Controller aPlayer )
{
    if ( aPlayer.PlayerReplicationInfo.bOutOfLives )
        return;

	Super(GameInfo).RestartPlayer(aPlayer);
	// A mod that revives an out-of-lives player mid-wave (Necromancy, for one)
	// clears bOutOfLives and restarts it here; the cap follows the living roster.
	if ( bWaveInProgress && aPlayer.bIsPlayer && aPlayer.Pawn != None )
		RecountPlayers();
}

// Living, non-spectating players on a team, the same rule as the former
// NPANecroWaveGuard adapter (E-974). Repeated calls give the same count.
function RecountPlayers()
{
    local Controller C;
    local array<Pawn> Friendlies;
    local int Count;

    GetFriendlyPawns(Friendlies);
    for ( C = Level.ControllerList; C != None; C = C.NextController )
        if ( C.bIsPlayer && C.PlayerReplicationInfo != None && C.PlayerReplicationInfo.Team != None
            && !C.PlayerReplicationInfo.bOnlySpectator && !C.PlayerReplicationInfo.bOutOfLives
            && C.Pawn != None && !C.Pawn.bDeleteMe && C.Pawn.Health > 0
            && !IsWaveFriendly(C, C.Pawn, Friendlies) )
            Count++;

    if ( Count != PlayerCount )
    {
        PlayerCount = Count;
        SetMaxMonsters();
    }
}

function UnrealTeamInfo GetBotTeam(optional int TeamBots)
{
	return Teams[0];
}

function byte PickTeam(byte num, Controller C)
{
	return 0;
}

event PlayerController Login
(
    string Portal,
    string Options,
    out string Error
)
{
   local PlayerController NewPlayer;
   local PlayerReplicationInfo JoiningPRI;
   local Controller C;

   NewPlayer = Super.Login(Portal, Options, Error);
   if (NewPlayer == None)
      return None;
   JoiningPRI = NewPlayer.PlayerReplicationInfo;
   if (JoiningPRI == None || JoiningPRI.bOnlySpectator)
      return NewPlayer;

   for (C = Level.ControllerList; C != None; C = C.NextController)
   {
      if (C == NewPlayer || C.PlayerReplicationInfo == None || !C.PlayerReplicationInfo.bOutOfLives
          || C.PlayerReplicationInfo.bOnlySpectator)
         continue;

      if (class'MMClanConfig'.default.bAllowPlayerRejoin && MatchesRejoinName(JoiningPRI.PlayerName))
      {
         JoiningPRI.bOutOfLives = false;
         JoiningPRI.NumLives = 0;
         PlayerCount++;
         SetMaxMonsters();
      }
      else
      {
         JoiningPRI.bOutOfLives = true;
         JoiningPRI.NumLives = 1;
      }
      break;
   }
   return NewPlayer;
}

function bool MatchesRejoinName(string PlayerName)
{
   local int i;
   local string Clan, Donor;

   ClanName[0] = class'MMClanConfig'.default.ClanName0;
   ClanName[1] = class'MMClanConfig'.default.ClanName1;
   ClanName[2] = class'MMClanConfig'.default.ClanName2;
   ClanName[3] = class'MMClanConfig'.default.ClanName3;
   ClanName[4] = class'MMClanConfig'.default.ClanName4;
   ClanName[5] = class'MMClanConfig'.default.ClanName5;
   ClanName[6] = class'MMClanConfig'.default.ClanName6;
   ClanName[7] = class'MMClanConfig'.default.ClanName7;
   ClanName[8] = class'MMClanConfig'.default.ClanName8;
   ClanName[9] = class'MMClanConfig'.default.ClanName9;
   Donator[0] = class'MMClanConfig'.default.Donator0;
   Donator[1] = class'MMClanConfig'.default.Donator1;
   Donator[2] = class'MMClanConfig'.default.Donator2;
   Donator[3] = class'MMClanConfig'.default.Donator3;
   Donator[4] = class'MMClanConfig'.default.Donator4;
   Donator[5] = class'MMClanConfig'.default.Donator5;
   Donator[6] = class'MMClanConfig'.default.Donator6;
   Donator[7] = class'MMClanConfig'.default.Donator7;
   Donator[8] = class'MMClanConfig'.default.Donator8;
   Donator[9] = class'MMClanConfig'.default.Donator9;

   PlayerName = Caps(PlayerName);
   for (i = 0; i < 10; i++)
   {
      Clan = Caps(ClanName[i]);
      Donor = Caps(Donator[i]);
      if ((Clan != "" && InStr(PlayerName, Clan) != -1) || (Donor != "" && InStr(PlayerName, Donor) != -1))
         return true;
   }
   return false;
}

/* Spawn and initialize a bot
*/
function Bot SpawnBot(optional string botName)
{
    local Bot NewBot;
    local RosterEntry Chosen;
	local UnrealTeamInfo BotTeam;

    if( Teams[0].Roster.Length < InitialBots )
      Teams[0].AddRandomPlayer();

	BotTeam = GetBotTeam();

   if( numbots < BotTeam.Roster.Length )
     botName = BotTeam.Roster[numbots].PlayerName;

   Chosen = class'xRosterEntry'.static.CreateRosterEntryCharacter(botName);

	if (Chosen.PawnClass == None)
		Chosen.Init();
    NewBot = Spawn(class'MMInvasionBot');

    if ( NewBot != None )
    {
		AdjustedDifficulty = AdjustedDifficulty + 2;
        InitializeBot(NewBot,BotTeam,Chosen);
		AdjustedDifficulty = AdjustedDifficulty - 2;
		NewBot.bInitLifeMessage = true;
    }
    return NewBot;
}

function int ReduceDamage( int Damage, pawn injured, pawn instigatedBy, vector HitLocation, out vector Momentum, class<DamageType> DamageType )
{
	local float InstigatorSkill, result;
	local int InjuredTeam, InstigatorTeam;
	local int OrigDamage;
    local armor FirstArmor, NextArmor;
	local controller InstigatorController;

    if (injured == none)
       return 0;

    if ( injured.InGodMode() ) // God mode
        return 0;

	if ( InstigatedBy != None )
		InstigatorController = InstigatedBy.Controller;

	if ( InstigatorController == None )
	{
		if ( DamageType.default.bDelayedDamage )
			InstigatorController = injured.DelayedDamageInstigatorController;
		if ( InstigatorController == None )
			return Super.ReduceDamage( Damage,injured,instigatedBy,HitLocation,Momentum,DamageType );
	}

	if ( instigatedBy == None )
		return Super.ReduceDamage( Damage,injured,instigatedBy,HitLocation,Momentum,DamageType );

	if ( Monster(Injured) != None )
	{
		if ( Monster(Injured).SameSpeciesAs(InstigatedBy) )
			return 0;
		return Damage;
	}

	if ( (instigatedBy != None) && (InstigatedBy != Injured) && (Level.TimeSeconds - injured.SpawnTime < SpawnProtectionTime)
		&& (class<WeaponDamageType>(DamageType) != None || class<VehicleDamageType>(DamageType) != None) )
		return 0;

	OrigDamage = Damage;
	InjuredTeam = Injured.GetTeamNum();
	InstigatorTeam = InstigatorController.GetTeamNum();
	if ( InstigatorController != injured.Controller )
	{
		if ( (InjuredTeam != 255) && (InstigatorTeam != 255) )
		{
			if ( InjuredTeam == InstigatorTeam )
			{
				if ( class<WeaponDamageType>(DamageType) != None || class<VehicleDamageType>(DamageType) != None )
					Momentum *= TeammateBoost;
				if ( (Bot(injured.Controller) != None) && (InstigatorController.Pawn != None) )
					Bot(Injured.Controller).YellAt(InstigatorController.Pawn);
				else if ( (PlayerController(Injured.Controller) != None)
						&& Injured.Controller.AutoTaunt() )
					Injured.Controller.SendMessage(InstigatorController.PlayerReplicationInfo, 'FRIENDLYFIRE', Rand(3), 5, 'TEAM');

				if ( FriendlyFireScale==0.0 || (Vehicle(injured) != None && Vehicle(injured).bNoFriendlyFire) )
				{
					if ( GameRulesModifiers != None )
						return GameRulesModifiers.NetDamage( Damage, 0,injured,instigatedBy,HitLocation,Momentum,DamageType );
					else
						return 0;
				}
				Damage *= FriendlyFireScale;
			}
			else if ( !injured.IsHumanControlled() && (injured.Controller != None)
					&& (injured.PlayerReplicationInfo != None) && (injured.PlayerReplicationInfo.HasFlag != None) )
				injured.Controller.SendMessage(None, 'OTHER', injured.Controller.GetMessageIndex('INJURED'), 15, 'TEAM');
		}
	}

	if ( InvasionBot(injured.Controller) != None )
	{
		if ( !InvasionBot(injured.controller).bDamagedMessage && (injured.Health - Damage < 50) )
		{
			InvasionBot(injured.controller).bDamagedMessage = true;
			if ( FRand() < 0.5 )
				injured.Controller.SendMessage(None, 'OTHER', 4, 12, 'TEAM');
			else
				injured.Controller.SendMessage(None, 'OTHER', 13, 12, 'TEAM');
		}
	}

	if ( MonsterController(InstigatedBy.Controller) != None )
	{
		InstigatorSkill = MonsterController(instigatedBy.Controller).Skill;
		if ( NumPlayers > 4 )
			InstigatorSkill += 1.0;

        if( InstigatorSkill < 3 )
          Damage = Damage * ( ((InstigatorSkill+1) * 5 + 10) / 100 );
        else if( InstigatorSkill < 6)
          Damage = Damage * ( ((InstigatorSkill-2) * 10 + 25) / 100 );
        else
          Damage = Damage * ( ((InstigatorSkill-5) * 15 + 55) / 100 );

	}
	else if ( injured == instigatedBy )
		Damage = Damage * 0.5;

    if( injured.PhysicsVolume.bNeutralZone )
        Damage = 0;
    else if ( (injured.Inventory != None) && (damage > 0) ) //then check if carrying armor
    {
        FirstArmor = injured.inventory.PrioritizeArmor(Damage, DamageType, HitLocation);
        while( (FirstArmor != None) && (Damage > 0) )
        {
			NextArmor = FirstArmor.nextArmor;
            Damage = FirstArmor.ArmorAbsorbDamage(Damage, DamageType, HitLocation);
            FirstArmor = NextArmor;
        }
    }

    if ( GameRulesModifiers != None )
        Damage = GameRulesModifiers.NetDamage( OrigDamage, Damage,injured,instigatedBy,HitLocation,Momentum,DamageType );

    Result = Damage * instigatedBy.DamageScaling;

	return result;
}

// The HUD also recognizes summons that retain an ordinary monster controller.
// Snapshot markers once per recount so a conversion is visible on the next timer.
function GetFriendlyPawns(out array<Pawn> Friendlies)
{
    local FriendlyMonsterIdentify Marker;

    foreach DynamicActors(class'FriendlyMonsterIdentify', Marker)
        if (!Marker.bDeleteMe && Marker.MyOwner != None)
            Friendlies[Friendlies.Length] = Marker.MyOwner;
}

function bool IsWaveFriendly(Controller C, Pawn P, out array<Pawn> Friendlies)
{
    local int i;

    if (C != None && C.IsA('FriendlyMonsterController'))
        return true;
    for (i = 0; i < Friendlies.Length; i++)
        if (Friendlies[i] == P)
            return true;
    return false;
}

function bool IsFriendlyMonster(Controller C, Pawn P)
{
    local array<Pawn> Friendlies;

    if (MonsterController(C) == None && Monster(P) == None)
        return false;
    GetFriendlyPawns(Friendlies);
    return IsWaveFriendly(C, P, Friendlies);
}

function Killed( Controller Killer, Controller Killed, Pawn KilledPawn, class<DamageType> damageType )
{
	local TeamPlayerReplicationInfo TPRI;

    if (MonsterController(Killed) != None || Monster(KilledPawn) != None)
    {
        if (!IsFriendlyMonster(Killed, KilledPawn))
        {
            NumMonsters = Max(0, NumMonsters - 1);
            MMInvasionGameReplicationInfo(GameReplicationInfo).NumMonsters = NumMonsters;
            if (Killer != None && Killer.bIsPlayer)
            {
                TPRI = TeamPlayerReplicationInfo(Killer.PlayerReplicationInfo);
                if (TPRI != None)
                    TPRI.AddWeaponKill(DamageType);
            }
        }
    }

	LastKilledMonsterClass = class<Monster>(KilledPawn.class);
	KillPawn = KilledPawn;
	KillDamage = DamageType;
	Super.Killed(Killer,Killed,KilledPawn,DamageType);

	if( Killed != none && Killed.bIsPlayer )
	  {
	    PlayerCount--;
   	    SetMaxMonsters();
  	  }
}

function AddMonster(int NewMonsters)
{
    local NavigationPoint StartSpot;
    local Pawn NewMonster;
    local class<Monster> NewMonsterClass;
    local int RetryCount, RetryMax, MonsterCount;

    RetryMax = NewMonsters * 3;
    while (RetryCount < RetryMax && MonsterCount < NewMonsters)
    {
        RetryCount++;
        StartSpot = FindPlayerStart(None, 1);
        if (StartSpot == None)
            continue;

        NewMonster = None;
        NewMonsterClass = None;
        if (WaveNumClasses > 0)
            NewMonsterClass = WaveMonsterClass[Rand(WaveNumClasses)].MonsterClass;
        if (NewMonsterClass != None)
            NewMonster = Spawn(NewMonsterClass,,, StartSpot.Location + (NewMonsterClass.Default.CollisionHeight - StartSpot.CollisionHeight) * vect(0,0,1), StartSpot.Rotation);
        if (NewMonster == None && FallbackMonster != None)
            NewMonster = Spawn(FallbackMonster,,, StartSpot.Location + (FallbackMonster.Default.CollisionHeight - StartSpot.CollisionHeight) * vect(0,0,1), StartSpot.Rotation);

        if (NewMonster != None)
        {
            if (NewMonster.HealthMax < NewMonster.Health)
                NewMonster.HealthMax = NewMonster.Health;
            NumMonsters++;
            MMInvasionGameReplicationInfo(GameReplicationInfo).NumMonsters = NumMonsters;
            MonsterCount++;
        }
    }
}

function SetMaxMonsters()
{
  if( !bWaveInProgress )
    return;
  MaxMonsters = Min(Waves[WaveNum].WaveMonsterInitCount + (Waves[WaveNum].WaveMonstersPerPlayer * (PlayerCount-1)),Waves[WaveNum].WaveMaxMonsters);
}

function SetupWave()
{
    local int i, j, Weight;
    local bool bHasConfiguredRoster;
    local class<Monster> MonsterClass;

    WaveEndTime = Level.TimeSeconds + Waves[WaveNum].WaveDuration;
    AdjustedDifficulty = Waves[WaveNum].WaveDifficulty;
    PlayerCount = NumPlayers + NumBots;
    SetMaxMonsters();

    WaveMonsterClass.Remove(0, WaveMonsterClass.Length);
    FallbackMonster = None;
    for (i = 0; i < class'MMExtremeWaveConfig'.default.ExtremeWaveMonster.Length; i++)
    {
        if (class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].WaveNum != WaveNum)
            continue;

        Weight = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
        if (Weight == -1)
        {
            FallbackMonster = class<Monster>(DynamicLoadObject(class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass, class'Class'));
            continue;
        }

        // An explicitly configured wave uses its fallback if its roster resolves to no monsters.
        bHasConfiguredRoster = true;
        if (Weight <= 0)
            continue;
        MonsterClass = class<Monster>(DynamicLoadObject(class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass, class'Class'));
        if (MonsterClass == None)
            continue;

        for (j = 0; j < Weight; j++)
        {
            WaveMonsterClass.Insert(0, 1);
            WaveMonsterClass[0].MonsterClass = MonsterClass;
        }
    }

    if (!bHasConfiguredRoster)
    {
        for (i = 0; i < class'MMMonsters'.default.MonsterTable.Length; i++)
        {
            if (!class'MMMonsters'.default.MonsterTable[i].bUseMonster)
                continue;
            MonsterClass = class<Monster>(DynamicLoadObject(class'MMMonsters'.default.MonsterTable[i].MonsterClassName, class'Class'));
            if (MonsterClass == None)
                continue;

            if (FallbackMonster == None)
                FallbackMonster = MonsterClass;
            // A class listed in more than one row joins the roster once.
            for (j = 0; j < WaveMonsterClass.Length; j++)
                if (WaveMonsterClass[j].MonsterClass == MonsterClass)
                    break;
            if (j < WaveMonsterClass.Length)
                continue;
            WaveMonsterClass.Insert(0, 1);
            WaveMonsterClass[0].MonsterClass = MonsterClass;
        }
    }

    WaveNumClasses = WaveMonsterClass.Length;
    if (FallbackMonster == None)
        FallbackMonster = class<Monster>(DynamicLoadObject(class'MMExtremeWaveConfig'.default.FallbackMonsterClass, class'Class'));
    if (FallbackMonster == None)
        FallbackMonster = class<Monster>(DynamicLoadObject(FallbackMonsterClass, class'Class'));
}

function PlayEndOfMatchMessage()
{
	local controller C;
	local name EndSound;

	if ( WaveNum >= FinalWave )
		EndSound = EndGameSoundName[0];
	else if ( WaveNum - InitialWave == 0 )
		EndSound = AltEndGameSoundName[1];
	else
		EndSound = InvasionEnd[Min(5,(WaveNum - InitialWave)/3)];
	for ( C = Level.ControllerList; C != None; C = C.NextController )
		if ( C.IsA('PlayerController') )
			PlayerController(C).PlayRewardAnnouncement(EndSound,1,true);
}

/* Rate whether player/monster should choose this NavigationPoint as its start
*/
function float RatePlayerStart(NavigationPoint N, byte Team, Controller Player)
{
    local float Score, NextDist;
    local Controller OtherPlayer;

	if ( (Team == 0) || ((Player !=None) && Player.bIsPlayer) )
		return Super.RatePlayerStart(N,Team,Player);

    if ( N.PhysicsVolume.bWaterVolume )
        return -10000000;

    //assess candidate
    if ( (SmallNavigationPoint(N) != None) && (PlayerStart(N) == None) )
		return -1;

	Score = 10000000;

    Score += 3000 * FRand(); //randomize

    for ( OtherPlayer=Level.ControllerList; OtherPlayer!=None; OtherPlayer=OtherPlayer.NextController)
        if ( (PlayerController(OtherPlayer) != None) && (OtherPlayer.Pawn != None) )
        {
            NextDist = VSize(OtherPlayer.Pawn.Location - N.Location);
            if ( NextDist < OtherPlayer.Pawn.CollisionRadius + OtherPlayer.Pawn.CollisionHeight )
                Score -= 1000000.0;
            else if ( NextDist > 5000 )
				Score -= 20000;
            else if ( NextDist < 3000 )
            {
				if ( (NextDist > 1200) && (Vector(OtherPlayer.Rotation) Dot (N.Location - OtherPlayer.Pawn.Location)) <= 0 )
					Score = Score + 5000 - NextDist;
				else if ( FastTrace(N.Location, OtherPlayer.Pawn.Location) )
					Score -= (10000.0 - NextDist);
				if ( (Location.Z > OtherPlayer.Pawn.Location.Z) && (NextDist > 1000) )
					Score += 1000;
			}
        }
    return FMax(Score, 5);
}

// Limit intermission cleanup to ordinary stock monsters. Custom actors may own
// scripted phase changes or rewards even when they use the stock controller.
function bool CanRetireIntermissionMonster(Controller C)
{
    local Monster M;

    M = Monster(C.Pawn);
    if (M == None || C.Class != class'MonsterController'
        || M.Class.Outer != class'Monster'.Outer || M.bBoss || M.bHidden
        || !M.bCanBeDamaged || M.bInvulnerableBody || M.bNoDelete
        || M.Event != '' || M.AIScriptTag != '' || M.Tag != M.Class.Name
        || M.Health <= 0 || M.bDeleteMe)
        return false;

    return Level.TimeSeconds - FMax(M.SpawnTime, C.LastSeenTime) > 60 && !M.PlayerCanSeeMe();
}

// Count and select at most one timeout candidate from the same hostile set.
// Disposal happens after the walk because it can unlink the pawn's controller.
function Monster RecountWaveMonsters()
{
    local Controller C;
    local Monster M, StuckMonster;
    local array<Pawn> Friendlies;
    local int MonstersFound;
    local bool bCheckTimeout;

    GetFriendlyPawns(Friendlies);
    bCheckTimeout = WaveEndTime > 0 && Level.TimeSeconds > WaveEndTime + 120;
    for (C = Level.ControllerList; C != None; C = C.NextController)
    {
        M = Monster(C.Pawn);
        if (M == None || IsWaveFriendly(C, M, Friendlies))
            continue;
        MonstersFound++;
        if (!bCheckTimeout || StuckMonster != None)
            continue;

        if (bWaveInProgress)
        {
            if (MonsterController(C) != None && Level.TimeSeconds - C.LastSeenTime > 60 && !M.PlayerCanSeeMe())
                StuckMonster = M;
        }
        else if (CanRetireIntermissionMonster(C))
            StuckMonster = M;
    }
    NumMonsters = MonstersFound;
    MMInvasionGameReplicationInfo(GameReplicationInfo).NumMonsters = NumMonsters;
    return StuckMonster;
}

State MatchInProgress
{
	function Timer()
	{
		local Controller C;
		local bool bOneMessage;
		local Bot B;
        local Monster StuckMonster;

		Super.Timer();
		if ( bWaveInProgress )
		{
          MMInvasionGameReplicationInfo(GameReplicationInfo).WaveTimer = WaveEndTime - Level.TimeSeconds;

			if ( (Level.TimeSeconds > WaveEndTime) )
			  {
                StuckMonster = RecountWaveMonsters();
                if (StuckMonster != None)
                {
                    StuckMonster.KilledBy(StuckMonster);
                    return;
                }

                if ( NumMonsters <= 0 )
				{
					bWaveInProgress = false;
					WaveCountDown = 15;
					WaveNum++;
                    MMInvasionGameReplicationInfo(GameReplicationInfo).WaveNumber = WaveNum;
				}
			}
			else if ( Level.TimeSeconds > NextMonsterTime )
			{
                // Gate on the living hostiles, not the running tally: a monster that
                // spawns its own (Maledict Forgotten, Archvile, HunterHellTime) fills a
                // slot without telling the game. Before WaveEndTime this only recounts.
                RecountWaveMonsters();
                if ( NumMonsters < MaxMonsters )
                {
                    if( MaxMonsters-NumMonsters < 3 )
                      AddMonster(MaxMonsters-NumMonsters);
                    else
                      AddMonster(3);

                    if ( MaxMonsters-NumMonsters < MaxMonsters * 0.75 ) //> 2 )
                      NextMonsterTime = Level.TimeSeconds + 0.5;
                    else
                      NextMonsterTime = Level.TimeSeconds + 2.0;
                }
			}
		}
		else
		{
            // A later change in ownership can pause or resume this same countdown.
            StuckMonster = RecountWaveMonsters();
            if (NumMonsters > 0)
            {
                // Bypass scored death and loot hooks for intermission cleanup.
                if (StuckMonster != None)
                    StuckMonster.Destroy();
                return;
            }

			if ( WaveNum == FinalWave )
			{
				EndGame(None,"TimeLimit");
				return;
			}
			WaveCountDown--;
			if ( WaveCountDown == 14 )
			{
				for ( C = Level.ControllerList; C != None; C = C.NextController )
				{
					if ( C.PlayerReplicationInfo != None )
					{
						C.PlayerReplicationInfo.bOutOfLives = false;
						C.PlayerReplicationInfo.NumLives = 0;
						if ( C.Pawn != None )
							ReplenishWeapons(C.Pawn);
						else if ( !C.PlayerReplicationInfo.bOnlySpectator && (PlayerController(C) != None) )
							C.GotoState('PlayerWaiting');
					}
				}
			}
            if ( WaveCountDown == 13 )
            {
				MMInvasionGameReplicationInfo(GameReplicationInfo).WaveNumber = WaveNum;
            	MMInvasionGameReplicationInfo(GameReplicationInfo).WaveDifficulty = Waves[WaveNum].WaveDifficulty;
                MMInvasionGameReplicationInfo(GameReplicationInfo).WaveName = Waves[WaveNum].WaveName;
				MMInvasionGameReplicationInfo(GameReplicationInfo).bShowWaveMessage = true;
				for ( C = Level.ControllerList; C != None; C = C.NextController )
				{
                    if ( PlayerController(C) != None )
                    {
						PlayerController(C).PlayStatusAnnouncement('Next_wave_in',1,true);
						if ( (C.Pawn == None) && !C.PlayerReplicationInfo.bOnlySpectator )
							PlayerController(C).SetViewTarget(C);
					}
					if ( C.PlayerReplicationInfo != None )
					{
						C.PlayerReplicationInfo.bOutOfLives = false;
						C.PlayerReplicationInfo.NumLives = 0;
						if ( (C.Pawn == None) && !C.PlayerReplicationInfo.bOnlySpectator )
							C.ServerReStartPlayer();
					}
				}
			}
	        else if ( (WaveCountDown > 1) && (WaveCountDown < 12) )
  			  BroadcastLocalizedMessage(class'TimerMessage', WaveCountDown-1);
			else if ( WaveCountDown <= 1 )
			{
				MMInvasionGameReplicationInfo(GameReplicationInfo).bShowWaveMessage = False;
				bWaveInProgress = true;
				SetupWave();
				for ( C = Level.ControllerList; C != None; C = C.NextController )
					if ( PlayerController(C) != None )
						PlayerController(C).LastPlaySpeech = 0;
				for ( C = Level.ControllerList; C != None; C = C.NextController )
					if ( Bot(C) != None )
					{
						B = Bot(C);
						InvasionBot(B).bDamagedMessage = false;
						B.bInitLifeMessage = false;
						if ( !bOneMessage && (FRand() < 0.65) )
						{
							bOneMessage = true;
							if ( (B.Squad.SquadLeader != None) && B.Squad.CloseToLeader(C.Pawn) )
							{
								B.SendMessage(B.Squad.SquadLeader.PlayerReplicationInfo, 'OTHER', B.GetMessageIndex('INPOSITION'), 20, 'TEAM');
								B.bInitLifeMessage = false;
							}
						}
					}
 			}
		}
	}

	function BeginState()
	{
		Super.BeginState();
		WaveNum = InitialWave;
		MMInvasionGameReplicationInfo(GameReplicationInfo).WaveNumber = WaveNum;
    	MMInvasionGameReplicationInfo(GameReplicationInfo).WaveDifficulty = Waves[WaveNum].WaveDifficulty;
   	    MMInvasionGameReplicationInfo(GameReplicationInfo).WaveName = Waves[WaveNum].WaveName;
	}
}

function GetServerDetails( out ServerResponseLine ServerState )
{
	Super.GetServerDetails(ServerState);
	AddServerDetail( ServerState, "InitialWave", InitialWave );
	AddServerDetail( ServerState, "FinalWave", FinalWave );
}

static event bool AcceptPlayInfoProperty(string PropertyName)
{
	if ( (PropertyName == "bBalanceTeams")
		|| (PropertyName == "bPlayersBalanceTeams")
		|| (PropertyName == "GoalScore") )
		return false;

	return Super.AcceptPlayInfoProperty(PropertyName);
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
	FallbackMonsterClass="SkaarjPack.EliteKrall"
	InitialWave=1
	FinalWave=16
	WaveCountDown=15
	InvasionBotNames(1)="Gorge"
	InvasionBotNames(2)="Cannonball"
	InvasionBotNames(3)="Annika"
	InvasionBotNames(4)="Riker"
	InvasionBotNames(5)="BlackJack"
	InvasionBotNames(6)="Sapphire"
	InvasionBotNames(7)="Jakob"
	InvasionBotNames(8)="Othello"
	InvasionEnd(0)="SKAARJtermination"
	InvasionEnd(1)="SKAARJslaughter"
	InvasionEnd(2)="SKAARJextermination"
	InvasionEnd(3)="SKAARJerradication"
	InvasionEnd(4)="SKAARJbloodbath"
	InvasionEnd(5)="SKAARJannihilation"
	TeamAIType(0)=Class'SkaarjPack.InvasionTeamAI'
	TeamAIType(1)=Class'SkaarjPack.InvasionTeamAI'
	bPlayersMustBeReady=True
	bAllowTrans=True
	bForceNoPlayerLights=True
	DefaultMaxLives=1
	InitialBots=2
	EndGameSoundName(0)="You_Have_Won_the_Match"
	EndGameSoundName(1)="You_Have_Lost_the_Match"
	LoginMenuClass="GUI2K4.UT2K4InvasionLoginMenu"
	SPBotDesc="Specify the number of bots (max 2 for invasion) that should join."
	ScoreBoardType="NPAMonsterManager.ScoreboardMMInvasion"
	HUDType="NPAMonsterManager.HudExtremeInvasion"
	MapListType="NPAMonsterManager.MapListMMInvasion"
	GoalScore=0
	MaxLives=1
	TimeLimit=0
	DeathMessageClass=Class'SkaarjPack.InvasionDeathMessage'
	MutatorClass="Skaarjpack.InvasionMutator"
	GameReplicationInfoClass=Class'NPAMonsterManager.MMInvasionGameReplicationInfo'
	GameName="NPA Extreme Invasion"
	Description="Along side the other players, you must hold out as long as possible against the waves of attacking monsters."
	ScreenShotName="UT2004Thumbnails.InvasionShots"
	Acronym="INV"
	GIPropDescText(0)="Set the skill of the Bots."
}
