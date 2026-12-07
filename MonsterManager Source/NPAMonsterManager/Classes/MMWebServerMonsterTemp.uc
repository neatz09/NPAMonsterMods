class MMWebServerMonsterTemp extends Info config(NPAMonsterManager);

var config string MonsterName;
var config string MonsterClassName;
var config bool bUseMonster;
var config bool bUseGibReduction;
var config string SelectMonsterClassName;
var config bool SaveSettings;
var config bool DeleteSettings;
var config string MonsterStats;   // read-only, rebuilt every time the page is drawn

static event string GetDescriptionText (string PropName)
{
  switch (PropName)
  {
    case "MonsterName" : return "The Monsters Name (what ever you call it)";
	case "MonsterClassName" : return "The technical name (Package.Class) of the monster";
	case "bUseMonster" : return "Make this monster available in other menus";
	case "bUseGibReduction" : return "Use smaller GIBs for this monster";
	case "SelectMonsterClassName" : return "Select a monster to edit";
    case "SaveSettings" : return "Save This Config! (THIS MUST BE CHECKED TO SAVE)";
    case "DeleteSettings" : return "Delete This Config! (save will override this!)";
    case "MonsterStats" : return "Default stats of the selected monster class (read only, edits are ignored)";
    default : return "";
  }
  return Super.GetDescriptionText(PropName);
}

defaultproperties
{
}
