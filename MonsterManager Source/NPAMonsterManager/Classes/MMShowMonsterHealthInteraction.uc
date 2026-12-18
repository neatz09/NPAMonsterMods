//This draws the monster health information
class MMShowMonsterHealthInteraction extends Interaction
    config(NPAMonsterManager);

enum ShowHealthTypes
  {
    sht_Bar,
    sht_Number,
    sht_Percent,
    sht_None,
  };

// The settings file's version (DevKit docs/unrealscript-conventions.md): when it is below CURRENT_CONFIG_VERSION,
// the whole section is written, so a missing file is created in full and a release's new settings are added.
var config int ConfigVersion;
const CURRENT_CONFIG_VERSION = 1;

var MMShowMonsterHealthList MonsterList;
var Material HealthBarMaterial;
var float BarUSize, BarVSize, msgtime;
var config ShowHealthTypes ShowHealthType;
var config bool bHealthCustomColor;
var config byte FullHealth_R,FullHealth_G,FullHealth_B;
var config byte MidHealth_R,MidHealth_G,MidHealth_B;
var config byte LowHealth_R,LowHealth_G,LowHealth_B;
var config byte Friendly_R,Friendly_G,Friendly_B,Friendly_A;
var string msg;
var color YellowColor;
var bool bUseDefaultKeys;

event Initialized()
{
  local EInputKey key;
  local string tmp;

  // This player's NPAMonsterManager.ini, in full on the first run (DevKit docs/unrealscript-conventions.md).
  if (ConfigVersion < CURRENT_CONFIG_VERSION)
    {
      ConfigVersion = CURRENT_CONFIG_VERSION;
      SaveConfig();
    }
  //detect if user made custom binds for our aliases
  for (key = IK_None; key < IK_OEMClear; key = EInputKey(key + 1))
    {
	  tmp = ViewportOwner.Actor.ConsoleCommand("KEYNAME"@Key);
	  tmp = ViewportOwner.Actor.ConsoleCommand("KEYBINDING"@tmp);
	  if (tmp ~= "nexthealth" || tmp ~= "prevhealth")
	    {
		  bUseDefaultKeys = false;
		  break;
		}
	}
  BarUSize = HealthBarMaterial.MaterialUSize();
  BarVSize = HealthBarMaterial.MaterialVSize();
  MonsterList = ViewportOwner.Actor.Spawn(class'MMShowMonsterHealthList');
}

function bool KeyEvent(EInputKey Key, EInputAction Action, float Delta)
{
  local bool up,doit;
  local string tmp;

  if (Action != IST_Press)
 	return false;

  doit = false;
  if( bUseDefaultKeys )
    {
      if( Key == IK_LeftBracket || Key == IK_RightBracket )
        doit = true;
    }
  else
    {
      tmp = ViewportOwner.Actor.ConsoleCommand("KEYNAME"@Key);
      tmp = ViewportOwner.Actor.ConsoleCommand("KEYBINDING"@tmp);
      if( tmp ~= "nexthealth" || tmp ~= "prevhealth" )
        doit = true;
    }

  if( doit ) //(Key == IK_LeftBracket || Key == IK_RightBracket || tmp ~= "nexthealth" || tmp ~= "prevhealth")
    {
      if (Key == IK_LeftBracket || tmp ~= "prevhealth" )
  	    up = false;
  	  else
        up = true;

      if( ShowHealthType == sht_Bar )
      {
   	    if( up )
          ShowHealthType = sht_Number;
        else
          ShowHealthType = sht_None;
      }
  	  else if( ShowHealthType == sht_Number )
  	  {
   	    if( up )
          ShowHealthType = sht_Percent;
        else
          ShowHealthType = sht_Bar;
      }
   	  else if( ShowHealthType == sht_Percent )
   	  {
   	    if( up )
          ShowHealthType = sht_None;
        else
          ShowHealthType = sht_Number;
      }
   	  else if( ShowHealthType == sht_None )
   	  {
   	    if( up )
          ShowHealthType = sht_Bar;
        else
          ShowHealthType = sht_Percent;
      }

      if( ShowHealthType == sht_Bar)
        msg = "Bar Monster Health Indicator";
      if( ShowHealthType == sht_Number)
        msg = "Number Monster Health Indicator";
      if( ShowHealthType == sht_Percent)
        msg = "Percent Monster Health Indicator";
      if( ShowHealthType == sht_None)
        msg = "No Monster Health Indicator";

      msgtime = ViewportOwner.Actor.Level.TimeSeconds+2;

      SaveConfig();
      return true;
    }

	return false;
}

function int DiffColor(int ca, int cb, int cc, int hmax, int hlth)
{
  local int c;
  local float pct;

  pct = (1.f * hlth) / (1.f * hmax);

  if( pct >= 0.5 )
    {
      if( ca == cb )
        c = ca;
      else
        {
          c = abs(ca-cb) * ((1-pct) * 2);
          if( cb < ca )
            c = cb - c;
          else
            c = c + ca;
        }
    }
  else //less than 50%
    {
      if( cb == cc )
        c = cb;
      else
        {
           c = (abs(cb-cc) * pct) * 2;
           if( cb < cc )
             c = cb + c;
           else
             c = cc + c;
        }
    }

  return c;
}

function PostRender(Canvas Canvas)
//function PreRender(Canvas Canvas)
{
  	local int i,tx,ty;
	local float Dist, FScale, XScale, YScale, HealthScale, ScreenX;
	local vector BarLoc, CenterLoc, CameraLocation, CameraForward, ViewerEye, X, Y, Z;
	local rotator CameraRotation;
	local Pawn Enemy, Viewer;
	local string s;
    local float UL, VL, TagTop;

    Viewer = ViewportOwner.Actor.Pawn;
    if (Viewer == None || Viewer.Health <= 0 || MonsterList == None)
  	  return;

	if ( msgtime > ViewportOwner.Actor.Level.TimeSeconds )
	  {
        Canvas.Font = Class'XInterface.HudBase'.static.GetMediumFontFor(canvas);
        Canvas.DrawColor = YellowColor;
		Canvas.TextSize(msg, UL, VL);
		Canvas.SetPos(Canvas.ClipX*0.5 - UL/2 , Canvas.ClipY * 0.10);
		Canvas.DrawText(msg);
	  }

    if( ShowHealthType==sht_none )
      return;

	Canvas.GetCameraLocation(CameraLocation, CameraRotation);
	CameraForward = vector(CameraRotation);
	ViewerEye = Viewer.Location + Viewer.EyeHeight * vect(0,0,1);

	for (i = 0; i < MonsterList.Enemies.length; i++)
	{
		Enemy = MonsterList.Enemies[i].Target;
		if (Enemy == None || Enemy.bDeleteMe || Enemy.Health <= 0 || (xPawn(Enemy) != None && xPawn(Enemy).bInvis))
			continue;
		if ((Enemy.Location - CameraLocation) dot CameraForward < 0)
			continue;
		ScreenX = Canvas.WorldToScreen(Enemy.Location).X;
		if (ScreenX < 0 || ScreenX > Canvas.ClipX)
			continue;
 		Dist = VSize(Enemy.Location - CameraLocation);
 		if (Dist > ViewportOwner.Actor.TeamBeaconMaxDist * FClamp(0.04 * Enemy.CollisionRadius, 1.0, 3.0))
 			continue;
		if (!MonsterList.HasClearTrace(MonsterList.Enemies[i], Viewer, ViewerEye))
			continue;

		GetAxes(rotator(Enemy.Location - CameraLocation), X, Y, Z);
		if (Enemy.IsA('Monster'))
		{
  		  BarLoc = Canvas.WorldToScreen(Enemy.Location + (Enemy.CollisionHeight * 1.25 + BarVSize / 2) * vect(0,0,1) - Enemy.CollisionRadius * Y);
    	  CenterLoc = Canvas.WorldToScreen(Enemy.Location + (Enemy.CollisionHeight * 1.25 + BarVSize / 2) * vect(0,0,1));
		}
		else
		{
		  BarLoc = Canvas.WorldToScreen(Enemy.Location + (Enemy.CollisionHeight + BarVSize / 2) * vect(0,0,1) - Enemy.CollisionRadius * Y);
		}
		XScale = (Canvas.WorldToScreen(Enemy.Location + (Enemy.CollisionHeight + BarVSize / 2) * vect(0,0,1) + Enemy.CollisionRadius * Y).X - BarLoc.X) / BarUSize;
		YScale = FMin(0.15 * XScale, 0.50);

 		Canvas.SetPos(BarLoc.X, BarLoc.Y);
 		Canvas.Style = 1;
 		HealthScale = Enemy.Health / Enemy.HealthMax;

	    if( bHealthCustomColor )
	      {
            Canvas.DrawColor.R = DiffColor(FullHealth_R, MidHealth_R, LowHealth_R, Enemy.HealthMax, Enemy.Health);
            Canvas.DrawColor.G = DiffColor(FullHealth_G, MidHealth_G, LowHealth_G, Enemy.HealthMax, Enemy.Health);
            Canvas.DrawColor.B = DiffColor(FullHealth_B, MidHealth_B, LowHealth_B, Enemy.HealthMax, Enemy.Health);
 	  	    Canvas.DrawColor.A = 255;
 		  }
 		else if (HealthScale > 0.5)
		{
		  Canvas.DrawColor.R = Clamp(255 * (1.f - (Enemy.HealthMax - (Enemy.HealthMax - Enemy.Health) * 2)/Enemy.HealthMax), 0, 255);
		  Canvas.DrawColor.G = 255;
		  Canvas.DrawColor.B = 0;
 		  Canvas.DrawColor.A = 255;
 		}
	 	else
	 	{
		  Canvas.DrawColor.R = 255;
		  Canvas.DrawColor.G = Clamp(255 * (2.f * HealthScale), 0, 255);
 		  Canvas.DrawColor.B = 0;
 		  Canvas.DrawColor.A = 255;
        }

  	    if( ShowHealthType==sht_Bar )
  	      {
    		Canvas.DrawTile(HealthBarMaterial, BarUSize*XScale*HealthScale, BarVSize*YScale, 0, 0, BarUSize, BarVSize);
    		TagTop = BarLoc.Y;
    		if (Enemy.ShieldStrength > 0 && xPawn(Enemy) != None)
    		  {
    			Canvas.DrawColor = class'HUD'.default.GoldColor;
    			YScale /= 2;
    			Canvas.SetPos(BarLoc.X, BarLoc.Y - BarVSize * (YScale + 0.05));
    			Canvas.DrawTile(HealthBarMaterial, BarUSize*XScale*Enemy.ShieldStrength/xPawn(Enemy).ShieldStrengthMax, BarVSize*YScale, 0, 0, BarUSize, BarVSize);
    			TagTop = BarLoc.Y - BarVSize * (YScale + 0.05);
    		  }
     	  }
        else
          {
            if( ShowHealthType==sht_Number )
              s = string(Enemy.Health);
            else //ShowHealthType==sht_Percent
              s = string(int(Enemy.Health/Enemy.HealthMax*100)) $ "%";
            Canvas.Font = Class'XInterface.HudBase'.static.GetMediumFontFor(canvas);
            FScale = FMax(0.4 * XScale,0.20);
            FScale = FMin(FScale,0.5);
    		Canvas.FontScaleX = FScale;
     		Canvas.FontScaleY = FScale;
            Canvas.TextSize (s, UL, VL);
            tx = CenterLoc.X - UL / 2;
            ty = CenterLoc.Y - VL;
     		Canvas.SetPos(tx,ty);
     		Canvas.DrawText(s);
     		TagTop = ty;
     		Canvas.Font = Canvas.default.Font;
     		Canvas.FontScaleX = Canvas.default.FontScaleX;
     		Canvas.FontScaleY = Canvas.default.FontScaleY;
          }

        if (MonsterList.Enemies[i].Tag != None && MonsterList.Enemies[i].Tag.Target == Enemy)
          DrawTag(Canvas, MonsterList.Enemies[i].Tag, BarLoc.X + BarUSize * XScale / 2, TagTop, XScale);
	}

	for (i = 0; i < MonsterList.Friends.length; i++)
	  {
		Enemy = MonsterList.Friends[i].Target;
		if (Enemy == None || Enemy.bDeleteMe || Enemy.Health <= 0 || (xPawn(Enemy) != None && xPawn(Enemy).bInvis))
			continue;
		if ((Enemy.Location - CameraLocation) dot CameraForward < 0)
			continue;
		ScreenX = Canvas.WorldToScreen(Enemy.Location).X;
		if (ScreenX < 0 || ScreenX > Canvas.ClipX)
			continue;
 		Dist = VSize(Enemy.Location - CameraLocation);
 		if (Dist > ViewportOwner.Actor.TeamBeaconMaxDist * FClamp(0.04 * Enemy.CollisionRadius, 1.0, 3.0))
 			continue;
		if (!MonsterList.HasClearTrace(MonsterList.Friends[i], Viewer, ViewerEye))
			continue;

		GetAxes(rotator(Enemy.Location - CameraLocation), X, Y, Z);
        BarLoc = Canvas.WorldToScreen(Enemy.Location + (Enemy.CollisionHeight * 1.25 + BarVSize / 2) * vect(0,0,1) - Enemy.CollisionRadius * Y);
   	    CenterLoc = Canvas.WorldToScreen(Enemy.Location + (Enemy.CollisionHeight * 1.25 + BarVSize / 2) * vect(0,0,1));

		XScale = (Canvas.WorldToScreen(Enemy.Location + (Enemy.CollisionHeight + BarVSize / 2) * vect(0,0,1) + Enemy.CollisionRadius * Y).X - BarLoc.X) / BarUSize;
		YScale = FMin(0.15 * XScale, 0.50);

 		Canvas.SetPos(BarLoc.X, BarLoc.Y);
 		Canvas.Style = 3;
 		HealthScale = Enemy.Health / Enemy.HealthMax;

	    Canvas.DrawColor.R = Friendly_R;
		Canvas.DrawColor.G = Friendly_G;
 		Canvas.DrawColor.B = Friendly_B;
        Canvas.DrawColor.A = 255;

  	    if( ShowHealthType==sht_Bar )
  	      {
   		    Canvas.DrawColor.A = Friendly_A;
    		Canvas.DrawTile(HealthBarMaterial, BarUSize*XScale*HealthScale, BarVSize*YScale, 0, 0, BarUSize, BarVSize);
            if( Dist <=  ViewportOwner.Actor.TeamBeaconPlayerInfoMaxDist )
              {
         		Canvas.Style = 1;
	            Canvas.DrawColor.R = 255 - Friendly_R;
        		Canvas.DrawColor.G = 255 - Friendly_G;
 		        Canvas.DrawColor.B = 255 - Friendly_B;
 		        Canvas.DrawColor.A = 255;

                canvas.Font = Canvas.MedFont;
            	Canvas.FontScaleX = yscale+0.40;
        	    Canvas.FontScaleY = yscale+0.40;
                s = MonsterList.Friends[i].FriendName;
                Canvas.TextSize (s, UL, VL);
                tx = CenterLoc.X - UL/2;
                ty = BarLoc.Y;//CenterLoc.Y - BarVSize*YScale;
         		Canvas.SetPos(tx, ty);
         		Canvas.DrawText(s);
              }
    		if (Enemy.ShieldStrength > 0 && xPawn(Enemy) != None)
    		  {
    			Canvas.DrawColor = class'HUD'.default.GoldColor;
    			YScale /= 2;
    			Canvas.SetPos(BarLoc.X, BarLoc.Y - BarVSize * (YScale + 0.05));
    			Canvas.DrawTile(HealthBarMaterial, BarUSize*XScale*Enemy.ShieldStrength/xPawn(Enemy).ShieldStrengthMax, BarVSize*YScale, 0, 0, BarUSize, BarVSize);
    		  }
     	  }
        else
          {
            if( ShowHealthType==sht_Number )
              s = string(Enemy.Health);
            else //ShowHealthType==sht_Percent
              s = string(int(Enemy.Health/Enemy.HealthMax*100)) $ "%";
            Canvas.Font = Class'XInterface.HudBase'.static.GetMediumFontFor(canvas);
            FScale = FMax(0.4 * XScale,0.20);
            FScale = FMin(FScale,0.5);
    		Canvas.FontScaleX = FScale;
     		Canvas.FontScaleY = FScale;
            Canvas.TextSize (s, UL, VL);
            tx = CenterLoc.X - UL / 2;
            ty = CenterLoc.Y - VL;
     		Canvas.SetPos(tx,ty);
     		Canvas.DrawText(s);
            if( Dist <=  ViewportOwner.Actor.TeamBeaconPlayerInfoMaxDist )
              {
//                Canvas.DrawColor = class'HUD'.default.GoldColor;
                s = MonsterList.Friends[i].FriendName;
                Canvas.TextSize (s, UL, VL);
                tx = CenterLoc.X - UL / 2;
                ty = CenterLoc.Y;
         		Canvas.SetPos(tx,ty);
         		Canvas.DrawText(s);
              }
      		Canvas.Style = 1;
     		Canvas.Font = Canvas.default.Font;
     		Canvas.FontScaleX = Canvas.default.FontScaleX;
     		Canvas.FontScaleY = Canvas.default.FontScaleY;
          }

	}
}


// One line above the bar or number: the tag's title in its colour, then its detail in parentheses.
function DrawTag(Canvas Canvas, MMMonsterTag Tag, float CenterX, float Bottom, float XScale)
{
  local string Detail;
  local float TitleW, DetailW, H, Scale;

  if (Tag.Title == "" && Tag.Detail == "")
    return;
  if (Tag.Detail != "")
    Detail = " (" $ Tag.Detail $ ")";

  Canvas.Style = 1;
  Canvas.Font = Class'XInterface.HudBase'.static.GetMediumFontFor(Canvas);
  Scale = FClamp(0.35 * XScale, 0.20, 0.45);
  Canvas.FontScaleX = Scale;
  Canvas.FontScaleY = Scale;
  Canvas.TextSize(Tag.Title, TitleW, H);
  if (Detail != "")
    Canvas.TextSize(Detail, DetailW, H);

  Canvas.DrawColor = Tag.TitleColor;
  Canvas.DrawColor.A = 255;
  Canvas.SetPos(CenterX - (TitleW + DetailW) / 2, Bottom - H - 2);
  Canvas.DrawText(Tag.Title);
  if (Detail != "")
  {
    Canvas.DrawColor.R = 230;
    Canvas.DrawColor.G = 230;
    Canvas.DrawColor.B = 230;
    Canvas.SetPos(CenterX - (TitleW + DetailW) / 2 + TitleW, Bottom - H - 2);
    Canvas.DrawText(Detail);
  }
  Canvas.Font = Canvas.default.Font;
  Canvas.FontScaleX = Canvas.default.FontScaleX;
  Canvas.FontScaleY = Canvas.default.FontScaleY;
}

event NotifyLevelChange()
{
  if (MonsterList != None)
    MonsterList.Destroy();
  MonsterList = None;
  Master.RemoveInteraction(self);
}

defaultproperties
{
	HealthBarMaterial=Texture'Engine.WhiteSquareTexture'
	ShowHealthType=sht_Number
	FullHealth_G=255
	MidHealth_R=255
	MidHealth_G=255
	LowHealth_R=255
	Friendly_B=255
	Friendly_A=160
	YellowColor=(G=255,R=255,A=255)
	bUseDefaultKeys=True
	bVisible=True
}
