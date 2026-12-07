class Tab_MonstersPage extends UT2K4TabPanel;

var Automated GUIListBox lstMonsters;
var Automated GUIVertScrollBar sbMonsters;
var Automated GUIImage imgMonsters;
var Automated GUISectionBackground gsbMonsters;
var Automated GUIButton btnAdd,btnDel,btnEdit;
var Automated moEditBox edName,edClass;
var Automated moCheckBox cbUseMonster,cbUseGibReduction;
var Automated GUILabel DialogText,MessageText;
var Automated MMMonsterPreview Preview;

var array<MMMonsters.MonsterInfo> MI;

var bool MonsterListChanged;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
  local int i;
  Super.InitComponent(MyController, MyOwner);

  gsbMonsters.ManageComponent(lstMonsters);
  lstMonsters.List.TextAlign=TXTA_Left;
  lstMonsters.List.OnDblClick=EditClick;

  MI=class'MMMonsters'.default.MonsterTable;

  for(i=0;i<mi.length;i++)
    lstMonsters.List.Add(FormatName(MI[i]),AddNewListItem(MI[i]),MI[i].MonsterClassName);

  MonsterChange(MyOwner);

  UpdatePreview();
}

//============================== monster preview ===============================

function UpdatePreview()
{
  if( lstMonsters.List.Index < 0 || lstMonsters.List.ItemCount == 0 )
    Preview.ShowClass("");
  else
    Preview.ShowClass(lstMonsters.List.GetExtra());
}

function ListChange(GUIComponent Sender)
{
  UpdatePreview();
}

function ShowPanel(bool bShow)
{
  Super.ShowPanel(bShow);
  Preview.SetActive(bShow);
}

function mListItem AddNewListItem(MMMonsters.MonsterInfo MonsterInfo)
{
  local mListItem li;
  li = new(None) class'mListItem';
  li.MonsterInfo = MonsterInfo;
  return li;
}

function string FormatName(MMMonsters.MonsterInfo tmpMI)
{
  local string s;

  s="";
  if( tmpMI.bUseMonster )
    s =  "*";

  s = s $ tmpMI.MonsterName;

  if( tmpMI.bUseGibReduction )
    s = s $ " [Reduce Gib]";

  return s;
}

function bool AddClick (GUIComponent Sender)
{
  local MMMonsters.MonsterInfo tmpMI;
  local int i;
  local string s;

  tmpMI.bUseMonster = cbUseMonster.IsChecked();
  tmpMI.bUseGibReduction = cbUseGibReduction.IsChecked();
  tmpMI.MonsterName = edName.GetText();
  tmpMI.MonsterClassName = edClass.GetText();

  i = lstMonsters.List.FindExtra(edClass.GetText());
  if( i > -1 )
    lstMonsters.List.Remove(i);
  s = FormatName(tmpMI);
  lstMonsters.List.Add(s,AddNewListItem(tmpMI),edClass.GetText());
  lstMonsters.List.Sort();
  lstMonsters.List.SetIndex(lstMonsters.List.FindIndex(s));

  UpdatePreview();
  MonsterChange(Sender);
  ValidateButtons();
  MonsterListChanged=true;
  return true;
}

function bool DelClick (GUIComponent Sender)
{
  lstMonsters.List.RemoveItem(lstMonsters.List.Get());
  UpdatePreview();
  MonsterChange(Sender);
  ValidateButtons();
  MonsterListChanged=true;
  return true;
}

function bool EditClick (GUIComponent Sender)
{
  edName.SetText(mListItem(lstMonsters.List.GetObject()).MonsterInfo.Monstername);
  edClass.SetText(lstMonsters.List.GetExtra());
  cbUseMonster.Checked(mListItem(lstMonsters.List.GetObject()).MonsterInfo.bUseMonster);
  cbUseGibReduction.Checked(mListItem(lstMonsters.List.GetObject()).MonsterInfo.bUseGibReduction);
  ValidateButtons();
  return true;
}

function bool MonsterNameFound(string MonsterName)
{
  if( lstMonsters.List.FindIndex(MonsterName) != -1 )
    return true;
  else
    return false;
}

function bool MonsterClassFound(string MonsterClassName)
{
  if( lstMonsters.List.FindIndex(MonsterClassName,False,True) != -1 )
    return true;
  else
    return false;
}

function SaveMIConfig()
{
  local int i;
  MI.Remove(0,MI.Length);
  MI.Insert(0,lstMonsters.List.ItemCount);
  for(i=0;i<lstMonsters.List.ItemCount;i++)
    {
      MI[i].MonsterName=mListItem(lstMonsters.List.GetObjectAtIndex(i)).MonsterInfo.MonsterName;
      MI[i].MonsterClassName=lstMonsters.List.GetExtraAtIndex(i);
      MI[i].bUseMonster=mListItem(lstMonsters.List.GetObjectAtIndex(i)).MonsterInfo.bUseMonster;
      MI[i].bUseGibReduction=mListItem(lstMonsters.List.GetObjectAtIndex(i)).MonsterInfo.bUseGibReduction;
    }

  class'MMMonsters'.default.MonsterTable=MI;
  class'MMMonsters'.static.staticsaveconfig();
}

function ValidateButtons()
{
  if( lstMonsters.List.Index == -1 || lstMonsters.List.ItemCount ==0 )
    {
      btnEdit.DisableMe();
      btnDel.DisableMe();
    }
  else
    {
      btnEdit.EnableMe();
      btnDel.EnableMe();
    }
}

function bool ListClick(GUIComponent Sender)
{
  ValidateButtons();
  return true;
}

function MonsterChange(GUIComponent Sender)
{
  if( MonsterClassFound(edClass.GetText()) )
    {
      btnAdd.Caption = "Overwrite";
      btnAdd.WinWidth = 0.170000;
      btnAdd.EnableMe();
    }
  else
    {
      btnAdd.Caption = "Add";
      btnAdd.WinWidth = 0.100000;
      if( edName.GetText() == "" || edClass.GetText() == "" )
        btnAdd.DisableMe();
      else
        btnAdd.EnableMe();
    }
}

defaultproperties
{
	Begin Object Class=GUIListBox Name=MonsterList
		SelectedStyleName="ListSelection"
		bVisibleWhenEmpty=True
		bSorted=True
		OnCreateComponent=MonsterList.InternalOnCreateComponent
		Hint="Your Monsters"
		WinTop=0.150000
		WinLeft=0.030000
		WinWidth=0.400000
		WinHeight=0.700000
		TabOrder=0
		OnClick=Tab_MonstersPage.ListClick
		OnChange=Tab_MonstersPage.ListChange
	End Object
	lstMonsters=GUIListBox'NPAMonsterManager.Tab_MonstersPage.MonsterList'

	Begin Object Class=GUISectionBackground Name=MonsterListBkg
		bFillClient=True
		Caption="Available Monsters"
		LeftPadding=0.002500
		RightPadding=0.002500
		TopPadding=0.002500
		BottomPadding=0.002500
		WinTop=0.100000
		WinLeft=0.010000
		WinWidth=0.450000
		WinHeight=0.800000
		OnPreDraw=MonsterListBkg.InternalPreDraw
	End Object
	gsbMonsters=GUISectionBackground'NPAMonsterManager.Tab_MonstersPage.MonsterListBkg'

	Begin Object Class=GUIButton Name=AddButton
		Caption="Add"
		Hint="Add Monster"
		WinTop=0.440000
		WinLeft=0.570000
		WinWidth=0.100000
		WinHeight=0.060000
		TabOrder=5
		OnClick=Tab_MonstersPage.AddClick
		OnKeyEvent=AddButton.InternalOnKeyEvent
	End Object
	btnAdd=GUIButton'NPAMonsterManager.Tab_MonstersPage.AddButton'

	Begin Object Class=GUIButton Name=DelButton
		Caption="Delete"
		Hint="Delete Monster"
		WinTop=0.560000
		WinLeft=0.480000
		WinWidth=0.100000
		WinHeight=0.060000
		TabOrder=7
		OnClick=Tab_MonstersPage.DelClick
		OnKeyEvent=DelButton.InternalOnKeyEvent
	End Object
	btnDel=GUIButton'NPAMonsterManager.Tab_MonstersPage.DelButton'

	Begin Object Class=GUIButton Name=EditButton
		Caption="Edit"
		Hint="Edit Monster"
		WinTop=0.500000
		WinLeft=0.480000
		WinWidth=0.100000
		WinHeight=0.060000
		TabOrder=6
		OnClick=Tab_MonstersPage.EditClick
		OnKeyEvent=EditButton.InternalOnKeyEvent
	End Object
	btnEdit=GUIButton'NPAMonsterManager.Tab_MonstersPage.EditButton'

	Begin Object Class=moEditBox Name=MonsterName
		CaptionWidth=0.150000
		Caption="Name"
		OnCreateComponent=MonsterName.InternalOnCreateComponent
		Hint="i.e. [UT] Skaarj Pupae"
		WinTop=0.200000
		WinLeft=0.500000
		WinHeight=0.060000
		TabOrder=3
		OnChange=Tab_MonstersPage.MonsterChange
	End Object
	edName=moEditBox'NPAMonsterManager.Tab_MonstersPage.MonsterName'

	Begin Object Class=moEditBox Name=MonsterClassName
		CaptionWidth=0.150000
		Caption="Class"
		OnCreateComponent=MonsterClassName.InternalOnCreateComponent
		Hint="SkaarjPack.SkaarjPupae"
		WinTop=0.260000
		WinLeft=0.500000
		WinHeight=0.060000
		TabOrder=4
		OnChange=Tab_MonstersPage.MonsterChange
	End Object
	edClass=moEditBox'NPAMonsterManager.Tab_MonstersPage.MonsterClassName'

	Begin Object Class=moCheckBox Name=mcbUseMonster
		ComponentJustification=TXTA_Left
		CaptionWidth=0.900000
		Caption="Use Monster"
		OnCreateComponent=mcbUseMonster.InternalOnCreateComponent
		Hint="Enable this monster for in-game use."
		WinTop=0.320000
		WinLeft=0.500000
		WinWidth=0.490000
		WinHeight=0.060000
		TabOrder=1
	End Object
	cbUseMonster=moCheckBox'NPAMonsterManager.Tab_MonstersPage.mcbUseMonster'

	Begin Object Class=moCheckBox Name=mcbUseGibReduction
		ComponentJustification=TXTA_Left
		CaptionWidth=0.900000
		Caption="Use Gib Reduction"
		OnCreateComponent=mcbUseGibReduction.InternalOnCreateComponent
		Hint="Spawn smaller gibs when this monster dies."
		WinTop=0.380000
		WinLeft=0.500000
		WinWidth=0.490000
		WinHeight=0.060000
		TabOrder=2
	End Object
	cbUseGibReduction=moCheckBox'NPAMonsterManager.Tab_MonstersPage.mcbUseGibReduction'

	Begin Object Class=GUILabel Name=lblDialogText
		Caption="Monster List Management"
		TextAlign=TXTA_Center
		TextColor=(B=0,G=220,R=220)
		TextFont="UT2LargeFont"
		WinTop=0.020000
		WinHeight=32.000000
	End Object
	DialogText=GUILabel'NPAMonsterManager.Tab_MonstersPage.lblDialogText'

	Begin Object Class=GUILabel Name=lblMessageText
		Caption="*Use Monster"
		TextColor=(B=0,G=220,R=220)
		TextFont="UT2SmallFont"
		WinTop=0.885000
		WinLeft=0.050000
		WinWidth=0.200000
		WinHeight=32.000000
	End Object
	MessageText=GUILabel'NPAMonsterManager.Tab_MonstersPage.lblMessageText'

	Begin Object Class=MMMonsterPreview Name=MonsterPreview
		WinTop=0.520000
		WinLeft=0.600000
		WinWidth=0.390000
		WinHeight=0.390000
	End Object
	Preview=MMMonsterPreview'NPAMonsterManager.Tab_MonstersPage.MonsterPreview'


}
