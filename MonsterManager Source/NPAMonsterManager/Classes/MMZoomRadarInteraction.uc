//This draws the monster health information
class MMZoomRadarInteraction extends Interaction;

var int ZoomLevel;
var float NextZoomTime,UnzoomTime;
var bool bUseDefaultKeys;

event Initialized()
{
  local EInputKey key;
  local string tmp;

  //detect if user made custom binds for our aliases
  NextZoomTime = ViewportOwner.Actor.Level.TimeSeconds;
  UnzoomTime = ViewportOwner.Actor.Level.TimeSeconds;
  for (key = IK_None; key < IK_OEMClear; key = EInputKey(key + 1))
    {
	  tmp = ViewportOwner.Actor.ConsoleCommand("KEYNAME"@Key);
	  tmp = ViewportOwner.Actor.ConsoleCommand("KEYBINDING"@tmp);
	  if (tmp ~= "radarzoom" )
	    {
		  bUseDefaultKeys = false;
		  break;
		}
	}
}

function bool KeyEvent(EInputKey Key, EInputAction Action, float Delta)
{
  local bool doit;
  local string tmp;
  local float timenow;
  local GameReplicationInfo GRI;

  if( ViewportOwner.Actor.GameReplicationInfo.GameClass != "NPAMonsterManager.MMInvasion")
    {
      Master.RemoveInteraction(self);
      return false;
    }

  if( ZoomLevel > 1 )
    if( ViewportOwner.Actor.Level.TimeSeconds > UnzoomTime )
      {
        ZoomLevel = 1;
        GRI = ViewportOwner.Actor.GameReplicationInfo;
        MMInvasionGameReplicationInfo(GRI).ZoomLevel = ZoomLevel;
      }

  doit = false;
  if( bUseDefaultKeys )
    {
      if( Key == IK_H )
        doit = true;
    }
  else
    {
      tmp = ViewportOwner.Actor.ConsoleCommand("KEYNAME"@Key);
      tmp = ViewportOwner.Actor.ConsoleCommand("KEYBINDING"@tmp);
      if( tmp ~= "radarzoom" )
        doit = true;
    }

  if( !doit )
    return false;
  if( Action == IST_Press )
    {
      timenow = ViewportOwner.Actor.Level.TimeSeconds;
      if( timenow > NextZoomTime )
        if( ZoomLevel < 10 )//10x thats probably too much???
          {
            ZoomLevel++;
            NextZoomTime = timenow+0.25;
            UnzoomTime = timenow+5.0;
            GRI = ViewportOwner.Actor.GameReplicationInfo;
            MMInvasionGameReplicationInfo(GRI).ZoomLevel = ZoomLevel;
          }
        else
          {
            ZoomLevel=1;
            NextZoomTime = timenow+0.25;
            UnzoomTime = timenow;
            GRI = ViewportOwner.Actor.GameReplicationInfo;
            MMInvasionGameReplicationInfo(GRI).ZoomLevel = ZoomLevel;
          }
	  return true;
    }

  return false;
}

defaultproperties
{
	ZoomLevel=1
	bUseDefaultKeys=True
}
