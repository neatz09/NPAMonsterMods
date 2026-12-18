class MMClanConfig extends Info config(NPAMonsterManager);

// The settings file's version (DevKit docs/unrealscript-conventions.md): when it is below CURRENT_CONFIG_VERSION,
// the whole section is written, so a missing file is created in full and a release's new settings are added.
var config int ConfigVersion;
const CURRENT_CONFIG_VERSION = 1;

var config bool bAllowPlayerRejoin;
var config bool bReplenishSuper;
var config string ClanName0;
var config string ClanName1;
var config string ClanName2;
var config string ClanName3;
var config string ClanName4;
var config string ClanName5;
var config string ClanName6;
var config string ClanName7;
var config string ClanName8;
var config string ClanName9;
var config string Donator0;
var config string Donator1;
var config string Donator2;
var config string Donator3;
var config string Donator4;
var config string Donator5;
var config string Donator6;
var config string Donator7;
var config string Donator8;
var config string Donator9;

static event string GetDescriptionText(string PropName)
{
   switch (PropName)
   {
      case "bAllowPlayerRejoin":  return "Allow player to rejoin during Waves";
      case "bReplenishSuper":  return "Allow Replenish of Superweapons";
      case "ClanName0":	return "Clan Allow to join wave in progress";
      case "ClanName1":	return "Clan Allow to join wave in progress";
      case "ClanName2":	return "Clan Allow to join wave in progress";
      case "ClanName3":	return "Clan Allow to join wave in progress";
      case "ClanName4":	return "Clan Allow to join wave in progress";
      case "ClanName5":	return "Clan Allow to join wave in progress";
      case "ClanName6":	return "Clan Allow to join wave in progress";
      case "ClanName7":	return "Clan Allow to join wave in progress";
      case "ClanName8":	return "Clan Allow to join wave in progress";
      case "ClanName9":	return "Clan Allow to join wave in progress";
      case "Donator0":	return "Donator Allow to join wave in progress";
      case "Donator1":	return "Donator Allow to join wave in progress";
      case "Donator2":	return "Donator Allow to join wave in progress";
      case "Donator3":	return "Donator Allow to join wave in progress";
      case "Donator4":	return "Donator Allow to join wave in progress";
      case "Donator5":	return "Donator Allow to join wave in progress";
      case "Donator6":	return "Donator Allow to join wave in progress";
      case "Donator7":	return "Donator Allow to join wave in progress";
      case "Donator8":	return "Donator Allow to join wave in progress";
      case "Donator9":	return "Donator Allow to join wave in progress";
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
}
