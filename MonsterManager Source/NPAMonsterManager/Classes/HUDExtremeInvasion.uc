class HUDExtremeInvasion extends HudCTeamDeathMatch
	config(User);

// The settings file's version (DevKit docs/unrealscript-conventions.md): when it is below CURRENT_CONFIG_VERSION,
// the whole section is written, so a missing file is created in full and a release's new settings are added.
var config int ConfigVersion;
const CURRENT_CONFIG_VERSION = 1;

var GameReplicationInfo GRI;
var float MinEnemyDist, WaveStartTime, LastDrawRadar, RadarPulse, RadarScale;
var config float RadarPosX, RadarPosY;
var config bool bNoRadarSound,bRadarShowFriendlyMonster,bShowWaveTimer,bShowWaveName;
var int LastShowWave;

const RadarContactInterval = 0.10;

struct RadarContact
{
    var Pawn Target;
    var FriendlyMonsterIdentify Marker;
};

var array<RadarContact> RadarContacts;
var float NextRadarContactUpdate;
var bool bCachedRadarShowFriendlyMonster;

struct pos
{
  var float x;
  var float y;
};

#EXEC OBJ LOAD FILE=InterfaceContent.utx
#EXEC OBJ LOAD FILE=AS_FX_TX.utx

function PostBeginPlay()
{
  Super.PostBeginPlay();
  WriteConfig();  // this player's User.ini (DevKit docs/unrealscript-conventions.md)

  GRI = PlayerOwner.GameReplicationInfo;

  TimerBackground.TextureScale = 0.65;
  TimerBackground.OffsetX = -20;
  TimerBackground.OffsetY = 0;
  TimerBackgroundDisc.OffsetY = default.TimerBackgroundDisc.OffsetY;
  TimerIcon.OffsetY = default.TimerIcon.OffsetY;

}

simulated function UpdatePrecacheMaterials()
{
	Level.AddPrecacheMaterial(Material'InterfaceContent.HUD.SkinA');
	Level.AddPrecacheMaterial(Material'AS_FX_TX.AssaultRadar');
	Super.UpdatePrecacheMaterials();
}

simulated function ShowTeamScorePassA(Canvas C)
{
	local float RadarWidth, PulseWidth, PulseBrightness;

	RadarScale = Default.RadarScale * HUDScale;
	RadarWidth = 0.5 * RadarScale * C.ClipX;
	PulseWidth = RadarScale * C.ClipX;
	C.DrawColor = RedColor;
	C.Style = ERenderStyle.STY_Translucent;

	PulseBrightness = FMax(0,(1 - 2*RadarPulse) * 255.0);
	C.DrawColor.R = PulseBrightness;
	C.SetPos(RadarPosX*C.ClipX - 0.5*PulseWidth,RadarPosY*C.ClipY+RadarWidth-0.5*PulseWidth);
	C.DrawTile( Material'InterfaceContent.SkinA', PulseWidth, PulseWidth, 0, 880, 142, 142);

	PulseWidth = RadarPulse * RadarScale * C.ClipX;
	C.DrawColor = RedColor;
	C.SetPos(RadarPosX*C.ClipX - 0.5*PulseWidth,RadarPosY*C.ClipY+RadarWidth-0.5*PulseWidth);
	C.DrawTile( Material'InterfaceContent.SkinA', PulseWidth, PulseWidth, 0, 880, 142, 142);

	C.Style = ERenderStyle.STY_Alpha;
	C.DrawColor = GetTeamColor(0);
	C.SetPos(RadarPosX*C.ClipX - RadarWidth,RadarPosY*C.ClipY+RadarWidth);
	C.DrawTile( Material'AS_FX_TX.AssaultRadar', RadarWidth, RadarWidth, 0, 512, 512, -512);
	C.SetPos(RadarPosX*C.ClipX,RadarPosY*C.ClipY+RadarWidth);
	C.DrawTile( Material'AS_FX_TX.AssaultRadar', RadarWidth, RadarWidth, 512, 512, -512, -512);
	C.SetPos(RadarPosX*C.ClipX - RadarWidth,RadarPosY*C.ClipY);
	C.DrawTile( Material'AS_FX_TX.AssaultRadar', RadarWidth, RadarWidth, 0, 0, 512, 512);
	C.SetPos(RadarPosX*C.ClipX,RadarPosY*C.ClipY);
	C.DrawTile( Material'AS_FX_TX.AssaultRadar', RadarWidth, RadarWidth, 512, 0, -512, 512);
}

simulated function DrawMonstersRemainingAndPlayerHealth(Canvas C, bool Spectating)
{
  local int i,radarboost;
  local float XL, YL, RadarWidth, Full, Height, Top, TextTop, Left, TextLeft, MedH, SmallH, scale, hlthpos, monpos;
  local string s,s1,s2,s3;
  local bool dohealth;

  if( GRI == none )
    GRI = PlayerOwner.GameReplicationInfo;

  if( GRI == none )
    return;

  RadarWidth = 0.5 * RadarScale * C.ClipX;
  i = MMInvasionGameReplicationInfo(GRI).NumMonsters;
  radarboost = MMInvasionGameReplicationInfo(GRI).ZoomLevel;
  if( RadarBoost < 1 )
    RadarBoost = 1;

  if (i > 0 )
    {
      if ( i == 1 )
        s = "1 Monster";
      else
        s = i $ " Monsters";
    }
  else
    return;

  if( !Spectating )
    {
      C.Font = GetConsoleFont(c);
      C.Style = ERenderStyle.STY_Alpha;
	  C.SetDrawColor(255,255,255,255);
      C.StrLen(s,XL,YL);
      C.SetPos(RadarPosX*C.ClipX-XL/2,RadarPosY*C.ClipY+RadarWidth*2);
      C.DrawText(s, False);

      if( radarboost > 1 )
        {
          s = radarboost $ "x Zoom";
          C.StrLen(s,XL,YL);
          C.SetPos(RadarPosX*C.ClipX-XL/2,RadarPosY*C.ClipY-YL);
          C.DrawText(s, False);
        }
    }
  else //spectating
    {
      if( Pawn(PlayerOwner.ViewTarget) != none && !UnrealPlayer(Owner).bDisplayWinner && !UnrealPlayer(Owner).bDisplayLoser )
        dohealth = true;
      else
        dohealth = false;

      s1 = "Monsters Remaining";
      s2 = "";
      s3 = "";
      if( dohealth )
        {
          s2 = "  ";
          s3 = "Player Health";
        }

      s = s1 $ s2 $ s3;
      C.Font = GetMediumFontFor(C);
      C.StrLen("W",XL,MedH);
      Height = MedH;
      C.Font = GetConsoleFont(C);
      C.StrLen(s,XL,SmallH);
      Height += SmallH;

      Full = Height;
      Top = C.ClipY-8-(Full*2);
      Left = C.ClipX-8-XL;
      scale = (Full+16)/128;
      TextLeft = Left + 4;

      C.StrLen(s1,XL,YL);
      monpos = TextLeft + XL;
      if( dohealth )
        {
          s = s1 $ s2 $ s3;
          C.StrLen(s,XL,YL);
          hlthpos = TextLeft + XL;
        }

      C.SetPos(Left,Top);
      C.SetDrawColor(200,200,0,192);
      C.DrawTileStretched(material'InterfaceContent.Menu.ScoreBoxA',C.ClipX-Left,Full);

      TextTop = Top + 4;

      C.SetDrawColor(255,255,255,255);
      C.SetPos(TextLeft,TextTop);
      C.DrawText(s1 $ s2 $ s3, False);

      C.SetDrawColor(255,255,0,255);
      C.Font = GetMediumFontFor(C);

      s = string(i);
      C.StrLen(s,XL,YL);
      C.SetPos(monpos-XL,TextTop+smallH);
      C.DrawText(s, False);

      if( dohealth )
        {
          s = string(Pawn(PlayerOwner.ViewTarget).Health);
          C.StrLen(s,XL,YL);
          C.SetPos(hlthpos-XL,TextTop+smallH);
          C.DrawText(s, False);
        }

    }
}

simulated function DrawSpectatingHud (Canvas C)
{
  super.DrawSpectatingHud(c);

  DrawMonstersRemainingAndPlayerHealth(c,true);

  if( bShowWaveTimer && MMInvasionGameReplicationInfo(GRI)!= none)
    DrawTimer(c);

}

simulated function UpdateRadarContacts()
{
  local Pawn P;
  local array<FriendlyMonsterIdentify> Markers;
  local RadarContact Contact;

  NextRadarContactUpdate = Level.TimeSeconds + RadarContactInterval;
  bCachedRadarShowFriendlyMonster = bRadarShowFriendlyMonster;
  RadarContacts.Length = 0;

  if (bRadarShowFriendlyMonster)
    class'MMShowMonsterHealthList'.static.CollectFriendMarkers(self, Markers);

  foreach DynamicActors(class'Pawn', P)
  {
    Contact.Target = P;
    Contact.Marker = None;
    if (bRadarShowFriendlyMonster && Monster(P) != None)
      Contact.Marker = class'MMShowMonsterHealthList'.static.FindFriendMarker(P, Markers);
    RadarContacts[RadarContacts.Length] = Contact;
  }
}

simulated function ShowTeamScorePassC(Canvas C)
{
  local Pawn P;
  local float Dist, MaxDist, RadarWidth, PulseBrightness,Angle,DotSize,OffsetY,OffsetScale,xl,yl,farfact;
  local rotator Dir;
  local vector Start;
  local int RadarBoost, i;
  local string s;
  local byte alpha;
  local bool friendly;
  local FriendlyMonsterIdentify Marker;

  // A client that has just joined (a spectator, say) draws before the GameReplicationInfo has arrived.
  if( GRI == none )
    GRI = PlayerOwner.GameReplicationInfo;
  if( MMInvasionGameReplicationInfo(GRI) == none )
    return;

  if( bShowWaveName && MMInvasionGameReplicationInfo(GRI).bShowWaveMessage &&
               LastShowWave < MMInvasionGameReplicationInfo(GRI).WaveNumber)
    {
      if( WaveStartTime < Level.TimeSeconds )
        WaveStartTime = Level.TimeSeconds + 13;

      alpha = 255 * ((WaveStartTime - Level.TimeSeconds)/13);
      if( MMInvasionGameReplicationInfo(GRI).WaveName != "" )
        s = "Prepare for Extreme Invasion Wave: " $ MMInvasionGameReplicationInfo(GRI).WaveName;
      else
        s = "Prepare for Extreme Invasion Wave #" $ MMInvasionGameReplicationInfo(GRI).WaveNumber+1;
      C.Font = GetMediumFontFor(C);
      C.Style = ERenderStyle.STY_Alpha;
	  C.SetDrawColor(255,255,0,alpha);
      C.StrLen(s,XL,YL);
      C.SetPos(C.ClipX/2-XL/2,C.ClipY/3);
      C.DrawText(s, False);

      if( alpha < 5 )
        LastShowWave = MMInvasionGameReplicationInfo(GRI).WaveNumber;

    }

  RadarBoost = MMInvasionGameReplicationInfo(GRI).ZoomLevel;
  if( RadarBoost < 1 )
    RadarBoost = 1;

  LastDrawRadar = Level.TimeSeconds;
  RadarWidth = 0.5 * RadarScale * C.ClipX;
  DotSize = 24*C.ClipX*HUDScale/1600;

  if ( PawnOwner == None )
    Start = PlayerOwner.Location;
  else
    Start = PawnOwner.Location;

  DrawMonstersRemainingAndPlayerHealth(c,false);

  MaxDist = 3000 * RadarBoost * RadarPulse;
  C.Style = ERenderStyle.STY_Translucent;
  OffsetY = RadarPosY + RadarWidth/C.ClipY;
  MinEnemyDist = 3000 * RadarBoost;

  if (Level.TimeSeconds >= NextRadarContactUpdate || bRadarShowFriendlyMonster != bCachedRadarShowFriendlyMonster)
    UpdateRadarContacts();

  for (i = 0; i < RadarContacts.Length; i++)
  {
          P = RadarContacts[i].Target;
          if (P == None || P.bDeleteMe || P.Health <= 0)
            continue;

          Marker = RadarContacts[i].Marker;
          friendly = Marker != None && !Marker.bDeleteMe && Marker.myowner == P;
	  	  Dist = VSize(Start - P.Location);
	  	  if( Dist < 3000*RadarBoost )
	  	    farfact = 1.0;
	  	  else
            {
              farfact = 0.8;
  		      Dist = 3000*RadarBoost;
  		    }
		  if ( Dist < MaxDist )
			PulseBrightness = 255 - 255*Abs(Dist/RadarBoost*0.00033 - RadarPulse);
		  else
			PulseBrightness = 255 - 255*Abs(Dist/RadarBoost*0.00033 - RadarPulse - 1);

		  Dir = rotator(P.Location - Start);
		  OffsetScale = RadarScale*Dist/RadarBoost*0.000167;
		  Angle = ((Dir.Yaw - PlayerOwner.Rotation.Yaw) & 65535) * 6.2832/65536;
		  xl = RadarPosX * C.ClipX + OffsetScale * C.ClipX * sin(Angle) - 0.5*(DotSize*farfact);
		  yl = OffsetY * C.ClipY - OffsetScale * C.ClipX * cos(Angle) - 0.5*(DotSize*farfact);

		  if ( Monster(P) != None )
			{
  		      MinEnemyDist = FMin(MinEnemyDist, Dist);
		      C.DrawColor.R = PulseBrightness;
		      C.DrawColor.G = PulseBrightness;
			  C.DrawColor.B = 0;
  			  if ( friendly )
                {
			      C.DrawColor.R = PulseBrightness;
				  C.DrawColor.G = 0;
				  C.DrawColor.B = PulseBrightness;
				}
			}
		  else
			{
		  	  C.DrawColor.R = 0;
			  C.DrawColor.G = 0;
			  C.DrawColor.B = PulseBrightness;
			}

	      C.SetPos(xl,yl);
  		  C.DrawTile(Material'InterfaceContent.Hud.SkinA',DotSize*farfact,DotSize*farfact,838,238,144,144);
        }
}

simulated function DrawTimer(Canvas C)
{
	local int Minutes, Hours, Seconds;

    // HudCDeathmatch.DrawTimer reads PlayerOwner.GameReplicationInfo unchecked; a player who joins mid-match
    // draws a few frames before it arrives.
    if( PlayerOwner == none || PlayerOwner.GameReplicationInfo == none )
      return;

    if( !bShowWaveTimer )
      {
        super.DrawTimer(C);
        return;
      }

    TimerSeconds.OffsetY = default.TimerSeconds.OffsetY-22;
    TimerMinutes.OffsetY = default.TimerMinutes.OffsetY-22;
    TimerHours.OffsetY = default.TimerHours.OffsetY-22;
    TimerDigitSpacer[0].OffsetY = default.TimerDigitSpacer[0].OffsetY-17;
    TimerDigitSpacer[1].OffsetY = default.TimerDigitSpacer[1].OffsetY-17;
    TimerSeconds.Tints[0] = default.TimerSeconds.Tints[0];
    TimerSeconds.Tints[1] = default.TimerSeconds.Tints[1];
    TimerMinutes.Tints[0] = default.TimerMinutes.Tints[0];
    TimerMinutes.Tints[1] = default.TimerMinutes.Tints[1];
    TimerHours.Tints[0] = default.TimerHours.Tints[0];
    TimerHours.Tints[1] = default.TimerHours.Tints[1];
    TimerDigitSpacer[0].Tints[0] = default.TimerDigitSpacer[0].Tints[0];
    TimerDigitSpacer[0].Tints[1] = default.TimerDigitSpacer[0].Tints[1];
    TimerDigitSpacer[1].Tints[0] = default.TimerDigitSpacer[1].Tints[0];
    TimerDigitSpacer[1].Tints[1] = default.TimerDigitSpacer[1].Tints[1];

    super.DrawTimer(C);

    TimerSeconds.OffsetY = default.TimerSeconds.OffsetY+25;
    TimerMinutes.OffsetY = default.TimerMinutes.OffsetY+25;
    TimerHours.OffsetY = default.TimerHours.OffsetY+25;
    TimerDigitSpacer[0].OffsetY = default.TimerDigitSpacer[0].OffsetY+20;
    TimerDigitSpacer[1].OffsetY = default.TimerDigitSpacer[1].OffsetY+20;
    TimerSeconds.Tints[0] = GoldColor;
    TimerSeconds.Tints[0] = GoldColor;
    TimerSeconds.Tints[1] = GoldColor;
    TimerMinutes.Tints[0] = GoldColor;
    TimerMinutes.Tints[1] = GoldColor;
    TimerHours.Tints[0] = GoldColor;
    TimerHours.Tints[1] = GoldColor;
    TimerDigitSpacer[0].Tints[0] = GoldColor;
    TimerDigitSpacer[0].Tints[1] = GoldColor;
    TimerDigitSpacer[1].Tints[0] = GoldColor;
    TimerDigitSpacer[1].Tints[1] = GoldColor;

	if( MMInvasionGameReplicationInfo(GRI) != none )
	  Seconds = MMInvasionGameReplicationInfo(GRI).WaveTimer;
	if( Seconds < 0 )
	  Seconds = 0;

	if( Seconds > 3600 )
    {
        Hours = Seconds / 3600;
        Seconds -= Hours * 3600;

		DrawNumericWidget( C, TimerHours, DigitsBig);
        TimerHours.Value = Hours;

		if(Hours>9)
		{
			TimerMinutes.OffsetX = default.TimerMinutes.OffsetX;
			TimerSeconds.OffsetX = default.TimerSeconds.OffsetX;
		}
		else
		{
			TimerMinutes.OffsetX = default.TimerMinutes.OffsetX -40;
			TimerSeconds.OffsetX = default.TimerSeconds.OffsetX -40;
			TimerDigitSpacer[0].OffsetX = Default.TimerDigitSpacer[0].OffsetX - 32;
			TimerDigitSpacer[1].OffsetX = Default.TimerDigitSpacer[1].OffsetX - 32;
		}
		DrawSpriteWidget( C, TimerDigitSpacer[0]);
	}
	DrawSpriteWidget( C, TimerDigitSpacer[1]);

	Minutes = Seconds / 60;
    Seconds -= Minutes * 60;

    TimerMinutes.Value = Min(Minutes, 60);
	TimerSeconds.Value = Min(Seconds, 60);

	DrawNumericWidget( C, TimerMinutes, DigitsBig);
	DrawNumericWidget( C, TimerSeconds, DigitsBig);
}

simulated function Tick(float DeltaTime)
{
	Super.Tick(DeltaTime);
	RadarPulse = RadarPulse + 0.5 * DeltaTime;
	if ( RadarPulse >= 1 )
	{
		if ( !bNoRadarSound && (Level.TimeSeconds - LastDrawRadar < 0.2) )
			PlayerOwner.ClientPlaySound(Sound'RadarPulseSound',true,FMin(1.0,300/MinEnemyDist));
		RadarPulse = RadarPulse - 1;
	}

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
	RadarScale=0.200000
	RadarPosX=0.900000
	RadarPosY=0.250000
	bRadarShowFriendlyMonster=True
	bShowWaveTimer=True
	bShowWaveName=True
	LastShowWave=-1
	YouveLostTheMatch="Ouch! That's gonna leave a mark!"
}
