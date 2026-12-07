class Tab_ClanConfigPage extends UT2K4TabPanel;

var Automated moEditBox edClan0,edClan1,edClan2,edClan3,edClan4,edClan5,edClan6,edClan7,edClan8,edClan9;
var Automated moEditBox edDonator0,edDonator1,edDonator2,edDonator3,edDonator4,edDonator5,edDonator6,edDonator7,edDonator8,edDonator9;
var Automated moCheckBox cbAllowPlayerRejoin,cbReplenishSuper;
var Automated GUILabel DialogText,MessageText;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
  Super.InitComponent(MyController, MyOwner);

  edClan0.SetText(class'MMClanConfig'.default.ClanName0);
  edClan1.SetText(class'MMClanConfig'.default.ClanName1);
  edClan2.SetText(class'MMClanConfig'.default.ClanName2);
  edClan3.SetText(class'MMClanConfig'.default.ClanName3);
  edClan4.SetText(class'MMClanConfig'.default.ClanName4);
  edClan5.SetText(class'MMClanConfig'.default.ClanName5);
  edClan6.SetText(class'MMClanConfig'.default.ClanName6);
  edClan7.SetText(class'MMClanConfig'.default.ClanName7);
  edClan8.SetText(class'MMClanConfig'.default.ClanName8);
  edClan9.SetText(class'MMClanConfig'.default.ClanName9);

  edDonator0.SetText(class'MMClanConfig'.default.Donator0);
  edDonator1.SetText(class'MMClanConfig'.default.Donator1);
  edDonator2.SetText(class'MMClanConfig'.default.Donator2);
  edDonator3.SetText(class'MMClanConfig'.default.Donator3);
  edDonator4.SetText(class'MMClanConfig'.default.Donator4);
  edDonator5.SetText(class'MMClanConfig'.default.Donator5);
  edDonator6.SetText(class'MMClanConfig'.default.Donator6);
  edDonator7.SetText(class'MMClanConfig'.default.Donator7);
  edDonator8.SetText(class'MMClanConfig'.default.Donator8);
  edDonator9.SetText(class'MMClanConfig'.default.Donator9);

  cbAllowPlayerRejoin.Checked(class'MMClanConfig'.default.bAllowPlayerRejoin);
  cbReplenishSuper.Checked(class'MMClanConfig'.default.bReplenishSuper);
}

function SaveClanConfig()
{
  class'MMClanConfig'.default.ClanName0=edClan0.GetText();
  class'MMClanConfig'.default.ClanName1=edClan1.GetText();
  class'MMClanConfig'.default.ClanName2=edClan2.GetText();
  class'MMClanConfig'.default.ClanName3=edClan3.GetText();
  class'MMClanConfig'.default.ClanName4=edClan4.GetText();
  class'MMClanConfig'.default.ClanName5=edClan5.GetText();
  class'MMClanConfig'.default.ClanName6=edClan6.GetText();
  class'MMClanConfig'.default.ClanName7=edClan7.GetText();
  class'MMClanConfig'.default.ClanName8=edClan8.GetText();
  class'MMClanConfig'.default.ClanName9=edClan9.GetText();

  class'MMClanConfig'.default.Donator0=edDonator0.GetText();
  class'MMClanConfig'.default.Donator1=edDonator1.GetText();
  class'MMClanConfig'.default.Donator2=edDonator2.GetText();
  class'MMClanConfig'.default.Donator3=edDonator3.GetText();
  class'MMClanConfig'.default.Donator4=edDonator4.GetText();
  class'MMClanConfig'.default.Donator5=edDonator5.GetText();
  class'MMClanConfig'.default.Donator6=edDonator6.GetText();
  class'MMClanConfig'.default.Donator7=edDonator7.GetText();
  class'MMClanConfig'.default.Donator8=edDonator8.GetText();
  class'MMClanConfig'.default.Donator9=edDonator9.GetText();

  class'MMClanConfig'.default.bAllowPlayerRejoin=cbAllowPlayerRejoin.ISChecked();
  class'MMClanConfig'.default.bReplenishSuper=cbReplenishSuper.ISChecked();

  class'MMClanConfig'.static.staticsaveconfig();
}

defaultproperties
{
	Begin Object Class=moEditBox Name=Clan0
		CaptionWidth=0.150000
		Caption="Clan Name"
		OnCreateComponent=Clan0.InternalOnCreateComponent
		Hint="Clan Allow to join wave in progress"
		WinTop=0.160000
		WinLeft=0.010000
		WinWidth=0.450000
		WinHeight=0.060000
		TabOrder=1
	End Object
	edClan0=moEditBox'NPAMonsterManager.Tab_ClanConfigPage.Clan0'

	Begin Object Class=moEditBox Name=Clan1
		CaptionWidth=0.150000
		Caption="Clan Name"
		OnCreateComponent=Clan1.InternalOnCreateComponent
		Hint="Clan Allow to join wave in progress"
		WinTop=0.220000
		WinLeft=0.010000
		WinWidth=0.450000
		WinHeight=0.060000
		TabOrder=2
	End Object
	edClan1=moEditBox'NPAMonsterManager.Tab_ClanConfigPage.Clan1'

	Begin Object Class=moEditBox Name=Clan2
		CaptionWidth=0.150000
		Caption="Clan Name"
		OnCreateComponent=Clan2.InternalOnCreateComponent
		Hint="Clan Allow to join wave in progress"
		WinTop=0.280000
		WinLeft=0.010000
		WinWidth=0.450000
		WinHeight=0.060000
		TabOrder=3
	End Object
	edClan2=moEditBox'NPAMonsterManager.Tab_ClanConfigPage.Clan2'

	Begin Object Class=moEditBox Name=Clan3
		CaptionWidth=0.150000
		Caption="Clan Name"
		OnCreateComponent=Clan3.InternalOnCreateComponent
		Hint="Clan Allow to join wave in progress"
		WinTop=0.340000
		WinLeft=0.010000
		WinWidth=0.450000
		WinHeight=0.060000
		TabOrder=4
	End Object
	edClan3=moEditBox'NPAMonsterManager.Tab_ClanConfigPage.Clan3'

	Begin Object Class=moEditBox Name=Clan4
		CaptionWidth=0.150000
		Caption="Clan Name"
		OnCreateComponent=Clan4.InternalOnCreateComponent
		Hint="Clan Allow to join wave in progress"
		WinTop=0.400000
		WinLeft=0.010000
		WinWidth=0.450000
		WinHeight=0.060000
		TabOrder=5
	End Object
	edClan4=moEditBox'NPAMonsterManager.Tab_ClanConfigPage.Clan4'

	Begin Object Class=moEditBox Name=Clan5
		CaptionWidth=0.150000
		Caption="Clan Name"
		OnCreateComponent=Clan5.InternalOnCreateComponent
		Hint="Clan Allow to join wave in progress"
		WinTop=0.460000
		WinLeft=0.010000
		WinWidth=0.450000
		WinHeight=0.060000
		TabOrder=6
	End Object
	edClan5=moEditBox'NPAMonsterManager.Tab_ClanConfigPage.Clan5'

	Begin Object Class=moEditBox Name=Clan6
		CaptionWidth=0.150000
		Caption="Clan Name"
		OnCreateComponent=Clan6.InternalOnCreateComponent
		Hint="Clan Allow to join wave in progress"
		WinTop=0.520000
		WinLeft=0.010000
		WinWidth=0.450000
		WinHeight=0.060000
		TabOrder=7
	End Object
	edClan6=moEditBox'NPAMonsterManager.Tab_ClanConfigPage.Clan6'

	Begin Object Class=moEditBox Name=Clan7
		CaptionWidth=0.150000
		Caption="Clan Name"
		OnCreateComponent=Clan7.InternalOnCreateComponent
		Hint="Clan Allow to join wave in progress"
		WinTop=0.580000
		WinLeft=0.010000
		WinWidth=0.450000
		WinHeight=0.060000
		TabOrder=8
	End Object
	edClan7=moEditBox'NPAMonsterManager.Tab_ClanConfigPage.Clan7'

	Begin Object Class=moEditBox Name=Clan8
		CaptionWidth=0.150000
		Caption="Clan Name"
		OnCreateComponent=Clan8.InternalOnCreateComponent
		Hint="Clan Allow to join wave in progress"
		WinTop=0.640000
		WinLeft=0.010000
		WinWidth=0.450000
		WinHeight=0.060000
		TabOrder=9
	End Object
	edClan8=moEditBox'NPAMonsterManager.Tab_ClanConfigPage.Clan8'

	Begin Object Class=moEditBox Name=Clan9
		CaptionWidth=0.150000
		Caption="Clan Name"
		OnCreateComponent=Clan9.InternalOnCreateComponent
		Hint="Clan Allow to join wave in progress"
		WinTop=0.700000
		WinLeft=0.010000
		WinWidth=0.450000
		WinHeight=0.060000
		TabOrder=10
	End Object
	edClan9=moEditBox'NPAMonsterManager.Tab_ClanConfigPage.Clan9'

	Begin Object Class=moEditBox Name=Donator0
		CaptionWidth=0.150000
		Caption="Donator Name"
		OnCreateComponent=Donator0.InternalOnCreateComponent
		Hint="Donator Allow to join wave in progress"
		WinTop=0.160000
		WinLeft=0.500000
		WinWidth=0.450000
		WinHeight=0.060000
		TabOrder=11
	End Object
	edDonator0=moEditBox'NPAMonsterManager.Tab_ClanConfigPage.Donator0'

	Begin Object Class=moEditBox Name=Donator1
		CaptionWidth=0.150000
		Caption="Donator Name"
		OnCreateComponent=Donator1.InternalOnCreateComponent
		Hint="Donator Allow to join wave in progress"
		WinTop=0.220000
		WinLeft=0.500000
		WinWidth=0.450000
		WinHeight=0.060000
		TabOrder=12
	End Object
	edDonator1=moEditBox'NPAMonsterManager.Tab_ClanConfigPage.Donator1'

	Begin Object Class=moEditBox Name=Donator2
		CaptionWidth=0.150000
		Caption="Donator Name"
		OnCreateComponent=Donator2.InternalOnCreateComponent
		Hint="Donator Allow to join wave in progress"
		WinTop=0.280000
		WinLeft=0.500000
		WinWidth=0.450000
		WinHeight=0.060000
		TabOrder=13
	End Object
	edDonator2=moEditBox'NPAMonsterManager.Tab_ClanConfigPage.Donator2'

	Begin Object Class=moEditBox Name=Donator3
		CaptionWidth=0.150000
		Caption="Donator Name"
		OnCreateComponent=Donator3.InternalOnCreateComponent
		Hint="Donator Allow to join wave in progress"
		WinTop=0.340000
		WinLeft=0.500000
		WinWidth=0.450000
		WinHeight=0.060000
		TabOrder=14
	End Object
	edDonator3=moEditBox'NPAMonsterManager.Tab_ClanConfigPage.Donator3'

	Begin Object Class=moEditBox Name=Donator4
		CaptionWidth=0.150000
		Caption="Donator Name"
		OnCreateComponent=Donator4.InternalOnCreateComponent
		Hint="Donator Allow to join wave in progress"
		WinTop=0.400000
		WinLeft=0.500000
		WinWidth=0.450000
		WinHeight=0.060000
		TabOrder=15
	End Object
	edDonator4=moEditBox'NPAMonsterManager.Tab_ClanConfigPage.Donator4'

	Begin Object Class=moEditBox Name=Donator5
		CaptionWidth=0.150000
		Caption="Donator Name"
		OnCreateComponent=Donator5.InternalOnCreateComponent
		Hint="Donator Allow to join wave in progress"
		WinTop=0.460000
		WinLeft=0.500000
		WinWidth=0.450000
		WinHeight=0.060000
		TabOrder=16
	End Object
	edDonator5=moEditBox'NPAMonsterManager.Tab_ClanConfigPage.Donator5'

	Begin Object Class=moEditBox Name=Donator6
		CaptionWidth=0.150000
		Caption="Donator Name"
		OnCreateComponent=Donator6.InternalOnCreateComponent
		Hint="Donator Allow to join wave in progress"
		WinTop=0.520000
		WinLeft=0.500000
		WinWidth=0.450000
		WinHeight=0.060000
		TabOrder=17
	End Object
	edDonator6=moEditBox'NPAMonsterManager.Tab_ClanConfigPage.Donator6'

	Begin Object Class=moEditBox Name=Donator7
		CaptionWidth=0.150000
		Caption="Donator Name"
		OnCreateComponent=Donator7.InternalOnCreateComponent
		Hint="Donator Allow to join wave in progress"
		WinTop=0.580000
		WinLeft=0.500000
		WinWidth=0.450000
		WinHeight=0.060000
		TabOrder=18
	End Object
	edDonator7=moEditBox'NPAMonsterManager.Tab_ClanConfigPage.Donator7'

	Begin Object Class=moEditBox Name=Donator8
		CaptionWidth=0.150000
		Caption="Donator Name"
		OnCreateComponent=Donator8.InternalOnCreateComponent
		Hint="Donator Allow to join wave in progress"
		WinTop=0.640000
		WinLeft=0.500000
		WinWidth=0.450000
		WinHeight=0.060000
		TabOrder=19
	End Object
	edDonator8=moEditBox'NPAMonsterManager.Tab_ClanConfigPage.Donator8'

	Begin Object Class=moEditBox Name=Donator9
		CaptionWidth=0.150000
		Caption="Donator Name"
		OnCreateComponent=Donator9.InternalOnCreateComponent
		Hint="Donator Allow to join wave in progress"
		WinTop=0.700000
		WinLeft=0.500000
		WinWidth=0.450000
		WinHeight=0.060000
		TabOrder=20
	End Object
	edDonator9=moEditBox'NPAMonsterManager.Tab_ClanConfigPage.Donator9'

	Begin Object Class=moCheckBox Name=moAllowPlayerRejoin
		ComponentJustification=TXTA_Left
		CaptionWidth=0.900000
		Caption="Allow Player Rejoin"
		OnCreateComponent=moAllowPlayerRejoin.InternalOnCreateComponent
		Hint="Allow player to rejoin during Waves"
		WinTop=0.780000
		WinLeft=0.250000
		WinWidth=0.220000
		WinHeight=0.060000
		TabOrder=21
	End Object
	cbAllowPlayerRejoin=moCheckBox'NPAMonsterManager.Tab_ClanConfigPage.moAllowPlayerRejoin'

	Begin Object Class=moCheckBox Name=moReplenishSuper
		ComponentJustification=TXTA_Left
		CaptionWidth=0.900000
		Caption="Super Weapon Replenish"
		OnCreateComponent=moReplenishSuper.InternalOnCreateComponent
		Hint="Allow Replenish of Superweapons"
		WinTop=0.780000
		WinLeft=0.500000
		WinWidth=0.280000
		WinHeight=0.060000
		TabOrder=22
	End Object
	cbReplenishSuper=moCheckBox'NPAMonsterManager.Tab_ClanConfigPage.moReplenishSuper'

	Begin Object Class=GUILabel Name=lblDialogText
		Caption="Clan Member Config"
		TextAlign=TXTA_Center
		TextColor=(B=0,G=220,R=220)
		TextFont="UT2LargeFont"
		WinTop=0.020000
		WinHeight=32.000000
	End Object
	DialogText=GUILabel'NPAMonsterManager.Tab_ClanConfigPage.lblDialogText'

}
