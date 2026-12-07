class MMConfigMenu extends PopupPageBase;

var Automated GUIHeader TabHeader;
var Automated GUITabControl TabC;
var Automated GUIButton OkButton;

var Tab_MonsterManagerConfigPage tMMCP;
var Tab_RandomConfigPage tRCP;
var Tab_MonsterConfigPage tMCP;
var Tab_MonstersPage tMP;
var Tab_WaveConfigPage tWCP;
var Tab_ExtremeWaveConfigPage tEWCP;
var Tab_ClanConfigPage tCCP;

var() localized string MMCPLabel,MMCPHint;
var() localized string RCPLabel,RCPHint;
var() localized string MCPLabel,MCPHint;
var() localized string MPLabel,MPHint;
var() localized string WCPLabel,WCPHint;
var() localized string CCPLabel,CCPHint;

var bool MyInvasion;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
  Super.InitComponent(MyController, MyOwner);

  TabHeader.DockedTabs = TabC;


  tMMCP = Tab_MonsterManagerConfigPage(TabC.AddTab(MMCPLabel,string(class'Tab_MonsterManagerConfigPage'),,MMCPHint) );
  tMP = Tab_MonstersPage(TabC.AddTab(MPLabel,string(class'Tab_MonstersPage'),,MPHint) );
  tMCP = Tab_MonsterConfigPage(TabC.AddTab(MCPLabel,string(class'Tab_MonsterConfigPage'),,MCPHint) );
  tRCP = Tab_RandomConfigPage(TabC.AddTab(RCPLabel,string(class'Tab_RandomConfigPage'),,RCPHint) );

  MyInvasion = MyController.LastGameType == "NPAMonsterManager.MMInvasion";

  if( MyInvasion )
    {
      tEWCP = Tab_ExtremeWaveConfigPage(TabC.AddTab(WCPLabel,string(class'Tab_ExtremeWaveConfigPage'),,WCPHint) );
      tCCP = Tab_ClanConfigPage(TabC.AddTab(CCPLabel,string(class'Tab_ClanConfigPage'),,CCPHint) );
    }
  else
    tWCP = Tab_WaveConfigPage(TabC.AddTab(WCPLabel,string(class'Tab_WaveConfigPage'),,WCPHint) );

  tMMCP.MainMenu = self;

  ConfigChange(1, tMMCP.cbUseMonsterConfigs.IsChecked() );
  ConfigChange(2, tMMCP.cbUseRandom.IsChecked() );
  ConfigChange(3, tMMCP.cbUseWaves.IsChecked() );
  if( MyInvasion )
    ConfigChange(4, tMMCP.cbUseClan.IsChecked() );
}

function bool InternalOnClick(GUIComponent Sender)
{
  tMMCP.SaveMMIConfig();
  tRCP.SaveRMCconfig();
  tMP.SaveMIConfig();
  tMCP.SaveMOConfig();

  if( MyInvasion )
    {
      tEWCP.SaveWIConfig();
      tCCP.SaveClanConfig();
    }
  else
    tWCP.SaveWIConfig();

  Controller.CloseMenu(false);
  return true;
}

function ConfigChange(int What, bool turnon)
{
  local int i;

  if( what == 1 ) i = TabC.TabIndex(MCPLabel); //Monster Config
  if( what == 2 ) i = TabC.TabIndex(RCPLabel); //Random Config

  // Extreme Wave config (MMInvasion) and Wave config share WCPLabel
  if( what == 3 ) i = TabC.TabIndex(WCPLabel);

  if( what == 4 ) i = TabC.TabIndex(CCPLabel); //Clan Config

  if( i > 0 && i < TabC.TabStack.Length )
    if( turnon )
      EnableComponent(TabC.TabStack[i]);
    else
      DisableComponent(TabC.TabStack[i]);
}

function TabChange(GUIComponent Sender)
{

  if( tMP != none )
    if( tMP.MonsterListChanged )
      {
        tMP.SaveMIConfig();

        if( MyInvasion )
          {
            tEWCP.LoadMonsters();
          }
        else
          tWCP.LoadMonsters();

        tMCP.LoadMonsters();

        tMP.MonsterListChanged = false;
      }
}

defaultproperties
{
	Begin Object Class=GUIHeader Name=MyHeader
		Effect=FinalBlend'InterfaceContent.Menu.CO_Final'
		Caption="NPA Monster Manager v1.0"
		WinTop=0.100000
		WinLeft=0.080000
		WinWidth=0.840000
		WinHeight=46.000000
	End Object
	TabHeader=GUIHeader'NPAMonsterManager.MMConfigMenu.MyHeader'

	Begin Object Class=GUITabControl Name=MyPageTabs
		bDockPanels=True
		TabHeight=0.040000
		WinTop=0.100000
		WinLeft=0.100000
		WinWidth=0.800000
		WinHeight=48.000000
		bAcceptsInput=True
		OnActivate=MyPageTabs.InternalOnActivate
		OnChange=MMConfigMenu.TabChange
	End Object
	TabC=GUITabControl'NPAMonsterManager.MMConfigMenu.MyPageTabs'

	Begin Object Class=GUIButton Name=myokbutton
		Caption="OK"
		WinTop=0.820000
		WinLeft=0.475000
		WinWidth=0.050000
		WinHeight=0.050000
		OnClick=MMConfigMenu.InternalOnClick
		OnKeyEvent=myokbutton.InternalOnKeyEvent
	End Object
	OkButton=GUIButton'NPAMonsterManager.MMConfigMenu.myokbutton'

	MMCPLabel="Manager"
	MMCPHint="Configure which parts of this mutator to use"
	RCPLabel="Random Cfg"
	RCPHint="Configure Random Monster Attributes"
	MCPLabel="Monster Cfg"
	MCPHint="Configure Specific Monster Attributes"
	MPLabel="Monsters"
	MPHint="Add and delete monsters"
	WCPLabel="Waves"
	WCPHint="Configure Monsters to be used in waves"
	CCPLabel="Clan"
	CCPHint="Configure some Clan friendly specific settings"
	bRequire640x480=True
	WinTop=0.100000
	WinLeft=0.080000
	WinWidth=0.840000
	WinHeight=0.800000
}
