class Tab_MonsterManagerConfigPage extends UT2K4TabPanel;

var MMConfigMenu MainMenu;

var Automated GUILabel DialogText;
var Automated moCheckBox cbShowMonsterHealth,cbUseClan,cbUseMonsterConfigs,cbUseRandom,cbUseWaves,cbUseGibReduction,cbUseKillSound,cbUseMonsterCountMgmt,cbDumpConfig,cbDebugLogging;
var bool bMMInvasion;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
  Super.InitComponent(MyController, MyOwner);

  cbUseMonsterConfigs.Checked(class'MutMonsterManager'.default.bUseMonsterConfigs);
  cbUseRandom.Checked(class'MutMonsterManager'.default.bUseRandomConfigs);
  cbUseWaves.Checked(class'MutMonsterManager'.default.bUseWaves);
  cbUseGibReduction.Checked(class'MutMonsterManager'.default.bUseGibReduction);
  cbUseKillSound.Checked(class'MutMonsterManager'.default.bUseKillSound);
  cbUseMonsterCountMgmt.Checked(class'MutMonsterManager'.default.bUseMonsterCountMgmt);
  cbDumpConfig.Checked(class'MutMonsterManager'.default.bDumpMonsterConfigs);
  cbDebugLogging.Checked(class'MutMonsterManager'.default.bDebugLog);
  cbShowMonsterHealth.Checked(class'MutMonsterManager'.default.bShowMonsterHealth);

  if( MyController.LastGameType == "NPAMonsterManager.MMInvasion" )
    {
      bMMInvasion = true;
      cbUseMonsterCountMgmt.DisableMe();
      cbUseClan.Checked(class'MutMonsterManager'.default.bUseClan);
    }
  else
    {
      bMMInvasion = false;
      cbUseClan.DisableMe();
    }
}

function UseConfigChange (GUIComponent Sender)
{
  if( MainMenu != none )
    MainMenu.ConfigChange(Sender.Tag, moCheckBox(sender).IsChecked() );
}

function SaveMMIConfig()
{
  class'MutMonsterManager'.default.bUseMonsterConfigs=cbUseMonsterConfigs.IsChecked();
  class'MutMonsterManager'.default.bUseRandomConfigs=cbUseRandom.IsChecked();
  class'MutMonsterManager'.default.bUseWaves=cbUseWaves.IsChecked();
  class'MutMonsterManager'.default.bUseGibReduction=cbUseGibReduction.IsChecked();
  class'MutMonsterManager'.default.bUseKillSound=cbUseKillSound.IsChecked();
  class'MutMonsterManager'.default.bDumpMonsterConfigs=cbDumpConfig.IsChecked();
  class'MutMonsterManager'.default.bDebugLog=cbDebugLogging.IsChecked();
  class'MutMonsterManager'.default.bShowMonsterHealth=cbShowMonsterHealth.IsChecked();

  if( bMMInvasion )
    class'MutMonsterManager'.default.bUseClan=cbUseClan.IsChecked();
  else
    class'MutMonsterManager'.default.bUseMonsterCountMgmt=cbUseMonsterCountMgmt.IsChecked();

  class'MutMonsterManager'.static.staticsaveconfig();
}

defaultproperties
{
	Begin Object Class=GUILabel Name=lblDialogText
		Caption="Monster Manager Configuration"
		TextAlign=TXTA_Center
		TextColor=(B=0,G=220,R=220)
		TextFont="UT2LargeFont"
		WinTop=0.020000
		WinHeight=32.000000
	End Object
	DialogText=GUILabel'NPAMonsterManager.Tab_MonsterManagerConfigPage.lblDialogText'

	Begin Object Class=moCheckBox Name=mcbShowMonsterHealth
		ComponentJustification=TXTA_Left
		CaptionWidth=0.900000
		Caption="Show Monster Health"
		OnCreateComponent=mcbShowMonsterHealth.InternalOnCreateComponent
		Hint="A bar or number will be displayed above the monster showing the amount of remaining life"
		WinTop=0.500000
		WinLeft=0.050000
		WinWidth=0.380000
		WinHeight=0.040000
		TabOrder=3
	End Object
	cbShowMonsterHealth=moCheckBox'NPAMonsterManager.Tab_MonsterManagerConfigPage.mcbShowMonsterHealth'

	Begin Object Class=moCheckBox Name=mcbUseClan
		ComponentJustification=TXTA_Left
		CaptionWidth=0.900000
		Caption="Use Clan Friendly Settings"
		OnCreateComponent=mcbUseClan.InternalOnCreateComponent
		Hint="Clan members and Donators that are configured can join a wave in progress"
		WinTop=0.600000
		WinLeft=0.050000
		WinWidth=0.380000
		WinHeight=0.040000
		TabOrder=4
		Tag=4
		OnChange=Tab_MonsterManagerConfigPage.UseConfigChange
	End Object
	cbUseClan=moCheckBox'NPAMonsterManager.Tab_MonsterManagerConfigPage.mcbUseClan'

	Begin Object Class=moCheckBox Name=mcbUseMonsterConfigs
		ComponentJustification=TXTA_Left
		CaptionWidth=0.900000
		Caption="Use Monster Configs"
		OnCreateComponent=mcbUseMonsterConfigs.InternalOnCreateComponent
		Hint="Edit the base settings for monsters"
		WinTop=0.200000
		WinLeft=0.050000
		WinWidth=0.380000
		WinHeight=0.040000
		TabOrder=0
		Tag=1
		OnChange=Tab_MonsterManagerConfigPage.UseConfigChange
	End Object
	cbUseMonsterConfigs=moCheckBox'NPAMonsterManager.Tab_MonsterManagerConfigPage.mcbUseMonsterConfigs'

	Begin Object Class=moCheckBox Name=mcbUseRandom
		ComponentJustification=TXTA_Left
		CaptionWidth=0.900000
		Caption="Use Random Configs"
		OnCreateComponent=mcbUseRandom.InternalOnCreateComponent
		Hint="Allow random changes to be applied to the monsters"
		WinTop=0.300000
		WinLeft=0.050000
		WinWidth=0.380000
		WinHeight=0.040000
		TabOrder=1
		Tag=2
		OnChange=Tab_MonsterManagerConfigPage.UseConfigChange
	End Object
	cbUseRandom=moCheckBox'NPAMonsterManager.Tab_MonsterManagerConfigPage.mcbUseRandom'

	Begin Object Class=moCheckBox Name=mcbUseWaves
		ComponentJustification=TXTA_Left
		CaptionWidth=0.900000
		Caption="Use Custom Waves"
		OnCreateComponent=mcbUseWaves.InternalOnCreateComponent
		Hint="Use the monsters in the Wave Config"
		WinTop=0.400000
		WinLeft=0.050000
		WinWidth=0.380000
		WinHeight=0.040000
		TabOrder=2
		Tag=3
		OnChange=Tab_MonsterManagerConfigPage.UseConfigChange
	End Object
	cbUseWaves=moCheckBox'NPAMonsterManager.Tab_MonsterManagerConfigPage.mcbUseWaves'

	Begin Object Class=moCheckBox Name=mcbUseGibReduction
		ComponentJustification=TXTA_Left
		CaptionWidth=0.900000
		Caption="Enable GIB Reduction"
		OnCreateComponent=mcbUseGibReduction.InternalOnCreateComponent
		Hint="Cap the size of the GIBs for monsters that have been flagged"
		WinTop=0.200000
		WinLeft=0.500000
		WinWidth=0.380000
		WinHeight=0.040000
		TabOrder=5
	End Object
	cbUseGibReduction=moCheckBox'NPAMonsterManager.Tab_MonsterManagerConfigPage.mcbUseGibReduction'

	Begin Object Class=moCheckBox Name=mcbUseKillSound
		ComponentJustification=TXTA_Left
		CaptionWidth=0.900000
		Caption="Use Kill Sound"
		OnCreateComponent=mcbUseKillSound.InternalOnCreateComponent
		Hint="A sound is heard when a monster is killed but only by the killer of the monster"
		WinTop=0.300000
		WinLeft=0.500000
		WinWidth=0.380000
		WinHeight=0.040000
		TabOrder=6
	End Object
	cbUseKillSound=moCheckBox'NPAMonsterManager.Tab_MonsterManagerConfigPage.mcbUseKillSound'

	Begin Object Class=moCheckBox Name=mcbUseMonsterCountMgmt
		ComponentJustification=TXTA_Left
		CaptionWidth=0.900000
		Caption="Ensure Monster Count"
		OnCreateComponent=mcbUseMonsterCountMgmt.InternalOnCreateComponent
		Hint="Make sure the next wave will start and that the proper number of monsters is being counted"
		WinTop=0.600000
		WinLeft=0.500000
		WinWidth=0.380000
		WinHeight=0.040000
		TabOrder=9
	End Object
	cbUseMonsterCountMgmt=moCheckBox'NPAMonsterManager.Tab_MonsterManagerConfigPage.mcbUseMonsterCountMgmt'

	Begin Object Class=moCheckBox Name=mcbDumpConfig
		ComponentJustification=TXTA_Left
		CaptionWidth=0.900000
		Caption="Dump Monster Data"
		OnCreateComponent=mcbDumpConfig.InternalOnCreateComponent
		Hint="Dump base monster data to the log file, this helps to understand what tweaks to make"
		WinTop=0.400000
		WinLeft=0.500000
		WinWidth=0.380000
		WinHeight=0.040000
		TabOrder=7
	End Object
	cbDumpConfig=moCheckBox'NPAMonsterManager.Tab_MonsterManagerConfigPage.mcbDumpConfig'

	Begin Object Class=moCheckBox Name=mcbDebugLogging
		ComponentJustification=TXTA_Left
		CaptionWidth=0.900000
		Caption="Debug Logging"
		OnCreateComponent=mcbDebugLogging.InternalOnCreateComponent
		Hint="Turn on debug logging to the log file"
		WinTop=0.500000
		WinLeft=0.500000
		WinWidth=0.380000
		WinHeight=0.040000
		TabOrder=8
	End Object
	cbDebugLogging=moCheckBox'NPAMonsterManager.Tab_MonsterManagerConfigPage.mcbDebugLogging'

}
