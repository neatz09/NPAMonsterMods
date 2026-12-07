class Tab_MonsterConfigPage extends UT2K4TabPanel;

var Automated moComboBox cbMonsters,cbSizeApply,cbHealthApply,cbSpeedGroundApply,cbSpeedAirApply,cbSpeedWaterApply,cbScoreApply;
var Automated GUIListBox lstMonsters;
var Automated GUIVertScrollBar sbMonsters;
var Automated GUIImage imgMonsters;
var Automated GUISectionBackground gsbMonsters;
var Automated GUIButton btnAdd,btnDel,btnEdit,btnClear;
var Automated GUILabel DialogText,MessageText;
var Automated MMMonsterPreview Preview;
var Automated moNumericEdit edMinWave,edMaxWave;
var Automated moFloatEdit edSize,edHealth,edSpeedGround,edSpeedAir,edSpeedWater,edScore,edDamage;
var Automated moCheckBox cbSizeRand,cbHealthRand,cbSpeedGroundRand,cbSpeedAirRand,cbSpeedWaterRand,cbScoreRand,cbDamageRand;

var array<MMMonsterOverride.MonsterOverride> MO;
var array<MMMonsters.MonsterInfo> MT;

var int MinMaxTag,EditNum;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
  local int i;

  Super.InitComponent(MyController, MyOwner);

  gsbMonsters.ManageComponent(lstMonsters);
  lstMonsters.List.TextAlign=TXTA_Left;
  lstMonsters.List.OnDblClick=EditClick;
  cbSizeApply.AddItem("Add");
  cbSizeApply.AddItem("Multiply");
  cbSizeApply.AddItem("Replace");
  for(i=0;i<=2;i++)
    {
       cbHealthApply.AddItem(cbSizeApply.GetItem(i));
       cbSpeedGroundApply.AddItem(cbSizeApply.GetItem(i));
       cbSpeedAirApply.AddItem(cbSizeApply.GetItem(i));
       cbSpeedWaterApply.AddItem(cbSizeApply.GetItem(i));
       cbScoreApply.AddItem(cbSizeApply.GetItem(i));
    }

  ClearClick(btnClear);

  MO=class'MMMonsterOverride'.default.MonsterOverrides;
  for(i=0;i<MO.length;i++)
    lstMonsters.List.Add(DisplayName(MO[i]),AddNewListItem(MO[i]),MO[i].MonsterClass );

  LoadMonsters();

  EditNum=-1;
  ValidateButtons();
  PreviewSelected();
}

//============================== monster preview ===============================

// Preview whatever is picked in the Monster combo (the monster being configured).
function PreviewSelected()
{
  if( cbMonsters.ItemCount() > 0 )
    Preview.ShowClass(cbMonsters.GetExtra());
  else
    Preview.ShowClass("");
}

function ShowPanel(bool bShow)
{
  Super.ShowPanel(bShow);
  Preview.SetActive(bShow);
}

function LoadMonsters()
{
  local int i;

  MT=class'MMMonsters'.default.MonsterTable;

  cbMonsters.RemoveItem(1,cbMonsters.ItemCount());

  for(i=0;i<MT.length;i++)
    cbMonsters.AddItem(MT[i].MonsterName,,MT[i].MonsterClassName );
}

function string DisplayName (MMMonsterOverride.MonsterOverride MonsterData)
{
  return MonsterData.MonsterName $ " {" $ MonsterData.MinWave $ "-" $ MonsterData.MaxWave $ "}";
}

function bool ClearClick (GUIComponent Sender)
{
  edSize.SetValue(0.0);
  cbSizeApply.SetIndex(0);
  cbSizeRand.Checked(True);
  edHealth.SetValue(0.0);
  cbHealthApply.SetIndex(0);
  cbHealthRand.Checked(True);
  edSpeedGround.SetValue(0.0);
  cbSpeedGroundApply.SetIndex(0);
  cbSpeedGroundRand.Checked(True);
  edSpeedAir.SetValue(0.0);
  cbSpeedAirApply.SetIndex(0);
  cbSpeedAirRand.Checked(True);
  edSpeedWater.SetValue(0.0);
  cbSpeedWaterApply.SetIndex(0);
  cbSpeedWaterRand.Checked(True);
  edScore.SetValue(0.0);
  cbScoreApply.SetIndex(0);
  cbScoreRand.Checked(True);
  edDamage.SetValue(1.0);
  cbDamageRand.Checked(True);
  edMinWave.SetValue(0);
  edMaxWave.SetValue(15);
  MessageText.Caption = "";
  EditNum = -1;
  return true;
}

function mListItem AddNewListItem(MMMonsterOverride.MonsterOverride MonsterData)
{
  local mListItem li;
  li = new(None) class'mListItem';
  li.MonsterData = MonsterData;
  return li;
}

function bool AddClick (GUIComponent Sender)
{
  local MMMonsterOverride.MonsterOverride MonsterData;
  local int i,lo,hi;
  local bool ok;

  ok = true;
  if( EditNum == -1 )
    for(i=0;i<lstMonsters.List.ItemCount;i++)
      {
        //do we match a monster?
        if( lstMonsters.List.GetExtraAtIndex(i) ~= cbMonsters.GetExtra() )
          {
            lo = mListItem(lstMonsters.List.GetObjectAtIndex(i)).MonsterData.MinWave;
            hi = mListItem(lstMonsters.List.GetObjectAtIndex(i)).MonsterData.MaxWave;
            if( !(edMaxWave.GetValue() < lo || edMinWave.GetValue() > hi) )
              ok = false;
          }
      }

  if( !ok )
    {
      MessageText.Caption = "Monster/Wave Conflict!";

      ValidateButtons();
      return false;
    }
  else
    {
      MonsterData.MonsterName = cbMonsters.GetText();
      MonsterData.MonsterClass = cbMonsters.GetExtra();
      MonsterData.Size = edSize.GetValue();
      MonsterData.SizeApply = cbSizeApply.GetText();
      MonsterData.SizeRand = cbSizeRand.IsChecked();
      MonsterData.Health = edHealth.GetValue();
      MonsterData.HealthApply = cbHealthApply.GetText();
      MonsterData.HealthRand = cbHealthRand.IsChecked();
      MonsterData.SpeedGround = edSpeedGround.GetValue();
      MonsterData.SpeedGroundApply = cbSpeedGroundApply.GetText();
      MonsterData.SpeedGroundRand = cbSpeedGroundRand.IsChecked();
      MonsterData.SpeedAir = edSpeedAir.GetValue();
      MonsterData.SpeedAirApply = cbSpeedAirApply.GetText();
      MonsterData.SpeedAirRand = cbSpeedAirRand.IsChecked();
      MonsterData.SpeedWater = edSpeedWater.GetValue();
      MonsterData.SpeedWaterApply = cbSpeedWaterApply.GetText();
      MonsterData.SpeedWaterRand = cbSpeedWaterRand.IsChecked();
      MonsterData.Score = edScore.GetValue();
      MonsterData.ScoreApply = cbScoreApply.GetText();
      MonsterData.ScoreRand = cbScoreRand.IsChecked();
      MonsterData.Damage = edDamage.GetValue();
      MonsterData.DamageRand = cbDamageRand.IsChecked();
      MonsterData.MinWave = edMinWave.GetValue();
      MonsterData.MaxWave = edMaxWave.GetValue();

      if( EditNum > -1 )
        lstMonsters.List.RemoveItem(lstMonsters.List.GetItemAtIndex(EditNum));
      lstMonsters.List.Add(DisplayName(MonsterData),AddNewListItem(MonsterData),cbMonsters.GetExtra());
      lstMonsters.List.Sort();
      ClearClick(Sender);
      ValidateButtons();
      return true;
    }
}

function bool DelClick (GUIComponent Sender)
{
  lstMonsters.List.RemoveItem(lstMonsters.List.Get());
  ClearClick(Sender);
  ValidateButtons();
  return true;
}

function LoadFields(mListItem li)
{
  MessageText.Caption = "";
  cbMonsters.SetIndex(cbMonsters.FindExtra(li.MonsterData.MonsterClass));
  edSize.SetValue(li.MonsterData.Size);
  cbSizeApply.SetText(li.MonsterData.SizeApply);
  cbSizeRand.Checked(li.MonsterData.SizeRand);
  edHealth.SetValue(li.MonsterData.Health);
  cbHealthApply.SetText(li.MonsterData.HealthApply);
  cbHealthRand.Checked(li.MonsterData.HealthRand);
  edSpeedGround.SetValue(li.MonsterData.SpeedGround);
  cbSpeedGroundApply.SetText(li.MonsterData.SpeedGroundApply);
  cbSpeedGroundRand.Checked(li.MonsterData.SpeedGroundRand);
  edSpeedAir.SetValue(li.MonsterData.SpeedAir);
  cbSpeedAirApply.SetText(li.MonsterData.SpeedAirApply);
  cbSpeedAirRand.Checked(li.MonsterData.SpeedAirRand);
  edSpeedWater.SetValue(li.MonsterData.SpeedWater);
  cbSpeedWaterApply.SetText(li.MonsterData.SpeedWaterApply);
  cbSpeedWaterRand.Checked(li.MonsterData.SpeedWaterRand);
  edScore.SetValue(li.MonsterData.Score);
  cbScoreApply.SetText(li.MonsterData.ScoreApply);
  cbScoreRand.Checked(li.MonsterData.ScoreRand);
  edDamage.SetValue(li.MonsterData.Damage);
  cbDamageRand.Checked(li.MonsterData.DamageRand);
  edMinWave.SetValue(li.MonsterData.MinWave);
  edMaxWave.SetValue(li.MonsterData.MaxWave);
}

function bool EditClick (GUIComponent Sender)
{
  local mListItem li;
  li = mListItem(lstMonsters.List.GetObject());
  LoadFields(li);
  EditNum=lstMonsters.List.Index;
  ValidateButtons();
  return true;
}

function MonsterChanged (GUIComponent Sender)
{
  ClearClick(Sender);
  PreviewSelected();
}

function MinMaxChange (GUIComponent Sender)
{
  MinMaxTag = moNumericEdit(Sender).tag;
  MessageText.Caption = "";
}

function MinMaxDeactivate()
{
  if( MinMaxTag == 100 )
    if( edMaxWave.GetValue() < edMinWave.GetValue() )
      edMaxWave.SetValue(edMinWave.GetValue());
  if( MinMaxTag == 200 )
    if( edMinWave.GetValue() > edMaxWave.GetValue() )
      edMinWave.SetValue(edMaxWave.GetValue());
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

function SaveMOConfig()
{
  local int i;

  MO.Remove(0,MO.Length);
  MO.Insert(0,lstMonsters.List.ItemCount);
  for(i=0;i<lstMonsters.List.ItemCount;i++)
    MO[i]=mListItem(lstMonsters.List.GetObjectAtIndex(i)).MonsterData;

  class'MMMonsterOverride'.default.MonsterOverrides=MO;
  class'MMMonsterOverride'.static.staticsaveconfig();
}

function ValidateButtons()
{
  if( cbMonsters.ItemCount() > 0 )
    {
      btnAdd.EnableMe();
      if( EditNum > -1 )
        btnAdd.Caption = "Save";
      else
        btnAdd.Caption = "Add";
    }
  else
    btnAdd.DisableMe();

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
  if( lstMonsters.List.Index > -1 && lstMonsters.List.ItemCount > 0 )
    Preview.ShowClass(lstMonsters.List.GetExtra());
  return true;
}

defaultproperties
{
	Begin Object Class=moComboBox Name=mcbMonsters
		bReadOnly=True
		ComponentJustification=TXTA_Left
		CaptionWidth=0.200000
		Caption="Monster"
		OnCreateComponent=mcbMonsters.InternalOnCreateComponent
		IniOption="@INTERNAL"
		WinTop=0.100000
		WinLeft=0.470000
		WinWidth=0.530000
		WinHeight=0.040000
		TabOrder=1
		OnChange=Tab_MonsterConfigPage.MonsterChanged
	End Object
	cbMonsters=moComboBox'NPAMonsterManager.Tab_MonsterConfigPage.mcbMonsters'

	Begin Object Class=moComboBox Name=mcbSizeApply
		bReadOnly=True
		ComponentJustification=TXTA_Left
		CaptionWidth=0.000000
		OnCreateComponent=mcbSizeApply.InternalOnCreateComponent
		IniOption="@INTERNAL"
		Hint="How this new Size value will be applied"
		WinTop=0.170000
		WinLeft=0.735000
		WinWidth=0.140000
		WinHeight=0.040000
		TabOrder=3
	End Object
	cbSizeApply=moComboBox'NPAMonsterManager.Tab_MonsterConfigPage.mcbSizeApply'

	Begin Object Class=moComboBox Name=mcbHealthApply
		bReadOnly=True
		ComponentJustification=TXTA_Left
		CaptionWidth=0.000000
		OnCreateComponent=mcbHealthApply.InternalOnCreateComponent
		IniOption="@INTERNAL"
		Hint="How this new Health value will be applied"
		WinTop=0.240000
		WinLeft=0.735000
		WinWidth=0.140000
		WinHeight=0.040000
		TabOrder=6
	End Object
	cbHealthApply=moComboBox'NPAMonsterManager.Tab_MonsterConfigPage.mcbHealthApply'

	Begin Object Class=moComboBox Name=mcbSpeedGroundApply
		bReadOnly=True
		ComponentJustification=TXTA_Left
		CaptionWidth=0.000000
		OnCreateComponent=mcbSpeedGroundApply.InternalOnCreateComponent
		IniOption="@INTERNAL"
		Hint="How this new Ground Speed value will be applied"
		WinTop=0.310000
		WinLeft=0.735000
		WinWidth=0.140000
		WinHeight=0.040000
		TabOrder=9
	End Object
	cbSpeedGroundApply=moComboBox'NPAMonsterManager.Tab_MonsterConfigPage.mcbSpeedGroundApply'

	Begin Object Class=moComboBox Name=mcbSpeedAirApply
		bReadOnly=True
		ComponentJustification=TXTA_Left
		CaptionWidth=0.000000
		OnCreateComponent=mcbSpeedAirApply.InternalOnCreateComponent
		IniOption="@INTERNAL"
		Hint="How this new Air Speed value will be applied"
		WinTop=0.380000
		WinLeft=0.735000
		WinWidth=0.140000
		WinHeight=0.040000
		TabOrder=12
	End Object
	cbSpeedAirApply=moComboBox'NPAMonsterManager.Tab_MonsterConfigPage.mcbSpeedAirApply'

	Begin Object Class=moComboBox Name=mcbSpeedWaterApply
		bReadOnly=True
		ComponentJustification=TXTA_Left
		CaptionWidth=0.000000
		OnCreateComponent=mcbSpeedWaterApply.InternalOnCreateComponent
		IniOption="@INTERNAL"
		Hint="How this new Water Speed value will be applied"
		WinTop=0.450000
		WinLeft=0.735000
		WinWidth=0.140000
		WinHeight=0.040000
		TabOrder=15
	End Object
	cbSpeedWaterApply=moComboBox'NPAMonsterManager.Tab_MonsterConfigPage.mcbSpeedWaterApply'

	Begin Object Class=moComboBox Name=mcbScoreApply
		bReadOnly=True
		ComponentJustification=TXTA_Left
		CaptionWidth=0.000000
		OnCreateComponent=mcbScoreApply.InternalOnCreateComponent
		IniOption="@INTERNAL"
		Hint="How this new Score value will be applied"
		WinTop=0.520000
		WinLeft=0.735000
		WinWidth=0.140000
		WinHeight=0.040000
		TabOrder=18
	End Object
	cbScoreApply=moComboBox'NPAMonsterManager.Tab_MonsterConfigPage.mcbScoreApply'

	Begin Object Class=GUIListBox Name=MonsterList
		SelectedStyleName="ListSelection"
		bVisibleWhenEmpty=True
		bSorted=True
		OnCreateComponent=MonsterList.InternalOnCreateComponent
		Hint="Configured Monsters"
		WinTop=0.150000
		WinLeft=0.030000
		WinWidth=0.400000
		WinHeight=0.340000
		TabOrder=0
		OnClick=Tab_MonsterConfigPage.ListClick
	End Object
	lstMonsters=GUIListBox'NPAMonsterManager.Tab_MonsterConfigPage.MonsterList'

	Begin Object Class=GUISectionBackground Name=MonsterListBkg
		bFillClient=True
		Caption="Configured Monsters"
		LeftPadding=0.002500
		RightPadding=0.002500
		TopPadding=0.002500
		BottomPadding=0.002500
		WinTop=0.100000
		WinLeft=0.010000
		WinWidth=0.450000
		WinHeight=0.420000
		OnPreDraw=MonsterListBkg.InternalPreDraw
	End Object
	gsbMonsters=GUISectionBackground'NPAMonsterManager.Tab_MonsterConfigPage.MonsterListBkg'

	Begin Object Class=MMMonsterPreview Name=MonsterPreview
		WinTop=0.530000
		WinLeft=0.010000
		WinWidth=0.450000
		WinHeight=0.355000
	End Object
	Preview=MMMonsterPreview'NPAMonsterManager.Tab_MonsterConfigPage.MonsterPreview'

	Begin Object Class=GUIButton Name=AddButton
		Caption="Add"
		Hint="Add Monster"
		WinTop=0.800000
		WinLeft=0.650000
		WinWidth=0.100000
		WinHeight=0.060000
		TabOrder=22
		OnClick=Tab_MonsterConfigPage.AddClick
		OnKeyEvent=AddButton.InternalOnKeyEvent
	End Object
	btnAdd=GUIButton'NPAMonsterManager.Tab_MonsterConfigPage.AddButton'

	Begin Object Class=GUIButton Name=DelButton
		Caption="Delete"
		Hint="Delete Monster"
		WinTop=0.895000
		WinLeft=0.120000
		WinWidth=0.100000
		WinHeight=0.060000
		TabOrder=24
		OnClick=Tab_MonsterConfigPage.DelClick
		OnKeyEvent=DelButton.InternalOnKeyEvent
	End Object
	btnDel=GUIButton'NPAMonsterManager.Tab_MonsterConfigPage.DelButton'

	Begin Object Class=GUIButton Name=EditButton
		Caption="Edit"
		Hint="Edit Monster"
		WinTop=0.895000
		WinLeft=0.250000
		WinWidth=0.100000
		WinHeight=0.060000
		TabOrder=25
		OnClick=Tab_MonsterConfigPage.EditClick
		OnKeyEvent=EditButton.InternalOnKeyEvent
	End Object
	btnEdit=GUIButton'NPAMonsterManager.Tab_MonsterConfigPage.EditButton'

	Begin Object Class=GUIButton Name=ClearButton
		Caption="Clear"
		Hint="Clear Settings"
		WinTop=0.800000
		WinLeft=0.800000
		WinWidth=0.100000
		WinHeight=0.060000
		TabOrder=23
		OnClick=Tab_MonsterConfigPage.ClearClick
		OnKeyEvent=ClearButton.InternalOnKeyEvent
	End Object
	btnClear=GUIButton'NPAMonsterManager.Tab_MonsterConfigPage.ClearButton'

	Begin Object Class=GUILabel Name=lblDialogText
		Caption="Configured Monster Management"
		TextAlign=TXTA_Center
		TextColor=(B=0,G=220,R=220)
		TextFont="UT2LargeFont"
		WinTop=0.020000
		WinHeight=32.000000
	End Object
	DialogText=GUILabel'NPAMonsterManager.Tab_MonsterConfigPage.lblDialogText'

	Begin Object Class=GUILabel Name=lblMessageText
		TextColor=(B=0,R=220)
		TextFont="UT2SmallFont"
		WinTop=0.790000
		WinLeft=0.650000
		WinWidth=0.500000
		WinHeight=32.000000
	End Object
	MessageText=GUILabel'NPAMonsterManager.Tab_MonsterConfigPage.lblMessageText'

	Begin Object Class=moNumericEdit Name=neMinWave
		MinValue=0
		MaxValue=15
		CaptionWidth=0.600000
		Caption="Min Wave"
		OnCreateComponent=neMinWave.InternalOnCreateComponent
		Hint="Wave to begin using this monster configuration."
		WinTop=0.660000
		WinLeft=0.470000
		WinWidth=0.260000
		TabOrder=20
		Tag=100
		OnDeActivate=Tab_MonsterConfigPage.MinMaxDeactivate
		OnChange=Tab_MonsterConfigPage.MinMaxChange
	End Object
	edMinWave=moNumericEdit'NPAMonsterManager.Tab_MonsterConfigPage.neMinWave'

	Begin Object Class=moNumericEdit Name=neMaxWave
		MinValue=0
		MaxValue=15
		CaptionWidth=0.600000
		Caption="Max Wave"
		OnCreateComponent=neMaxWave.InternalOnCreateComponent
		Hint="Wave to stop using this monster configuration."
		WinTop=0.660000
		WinLeft=0.750000
		WinWidth=0.260000
		TabOrder=21
		Tag=200
		OnDeActivate=Tab_MonsterConfigPage.MinMaxDeactivate
		OnChange=Tab_MonsterConfigPage.MinMaxChange
	End Object
	edMaxWave=moNumericEdit'NPAMonsterManager.Tab_MonsterConfigPage.neMaxWave'

	Begin Object Class=moFloatEdit Name=medSize
		CaptionWidth=0.600000
		Caption="Size"
		OnCreateComponent=medSize.InternalOnCreateComponent
		Hint="Change the Size"
		WinTop=0.170000
		WinLeft=0.470000
		WinWidth=0.260000
		TabOrder=2
	End Object
	edSize=moFloatEdit'NPAMonsterManager.Tab_MonsterConfigPage.medSize'

	Begin Object Class=moFloatEdit Name=medHealth
		CaptionWidth=0.600000
		Caption="Health"
		OnCreateComponent=medHealth.InternalOnCreateComponent
		Hint="Change the Health"
		WinTop=0.240000
		WinLeft=0.470000
		WinWidth=0.260000
		TabOrder=5
	End Object
	edHealth=moFloatEdit'NPAMonsterManager.Tab_MonsterConfigPage.medHealth'

	Begin Object Class=moFloatEdit Name=medSpeedGround
		CaptionWidth=0.600000
		Caption="Ground Spd"
		OnCreateComponent=medSpeedGround.InternalOnCreateComponent
		Hint="Change the Ground Speed"
		WinTop=0.310000
		WinLeft=0.470000
		WinWidth=0.260000
		TabOrder=8
	End Object
	edSpeedGround=moFloatEdit'NPAMonsterManager.Tab_MonsterConfigPage.medSpeedGround'

	Begin Object Class=moFloatEdit Name=medSpeedAir
		CaptionWidth=0.600000
		Caption="Air Speed"
		OnCreateComponent=medSpeedAir.InternalOnCreateComponent
		Hint="Change the Air Speed"
		WinTop=0.380000
		WinLeft=0.470000
		WinWidth=0.260000
		TabOrder=11
	End Object
	edSpeedAir=moFloatEdit'NPAMonsterManager.Tab_MonsterConfigPage.medSpeedAir'

	Begin Object Class=moFloatEdit Name=mSpeedWater
		CaptionWidth=0.600000
		Caption="Water Spd"
		OnCreateComponent=mSpeedWater.InternalOnCreateComponent
		Hint="Change the Water Speed"
		WinTop=0.450000
		WinLeft=0.470000
		WinWidth=0.260000
		TabOrder=14
	End Object
	edSpeedWater=moFloatEdit'NPAMonsterManager.Tab_MonsterConfigPage.mSpeedWater'

	Begin Object Class=moFloatEdit Name=medScore
		CaptionWidth=0.600000
		Caption="Score"
		OnCreateComponent=medScore.InternalOnCreateComponent
		Hint="Change the Score"
		WinTop=0.520000
		WinLeft=0.470000
		WinWidth=0.260000
		TabOrder=17
	End Object
	edScore=moFloatEdit'NPAMonsterManager.Tab_MonsterConfigPage.medScore'

	Begin Object Class=moFloatEdit Name=medDamage
		MinValue=0.000000
		CaptionWidth=0.600000
		Caption="Damage"
		OnCreateComponent=medDamage.InternalOnCreateComponent
		Hint="Change the Damage"
		WinTop=0.590000
		WinLeft=0.470000
		WinWidth=0.260000
		TabOrder=17
	End Object
	edDamage=moFloatEdit'NPAMonsterManager.Tab_MonsterConfigPage.medDamage'

	Begin Object Class=moCheckBox Name=mcbSizeRand
		ComponentJustification=TXTA_Left
		Caption="Random"
		OnCreateComponent=mcbSizeRand.InternalOnCreateComponent
		Hint="Allow random configuration changes to apply"
		WinTop=0.170000
		WinLeft=0.880000
		WinWidth=0.120000
		WinHeight=0.040000
		TabOrder=4
	End Object
	cbSizeRand=moCheckBox'NPAMonsterManager.Tab_MonsterConfigPage.mcbSizeRand'

	Begin Object Class=moCheckBox Name=mcbHealthRand
		ComponentJustification=TXTA_Left
		Caption="Random"
		OnCreateComponent=mcbHealthRand.InternalOnCreateComponent
		Hint="Allow random configuration changes to apply"
		WinTop=0.240000
		WinLeft=0.880000
		WinWidth=0.120000
		WinHeight=0.040000
		TabOrder=7
	End Object
	cbHealthRand=moCheckBox'NPAMonsterManager.Tab_MonsterConfigPage.mcbHealthRand'

	Begin Object Class=moCheckBox Name=mcbSpeedGroundRand
		ComponentJustification=TXTA_Left
		Caption="Random"
		OnCreateComponent=mcbSpeedGroundRand.InternalOnCreateComponent
		Hint="Allow random configuration changes to apply"
		WinTop=0.310000
		WinLeft=0.880000
		WinWidth=0.120000
		WinHeight=0.040000
		TabOrder=10
	End Object
	cbSpeedGroundRand=moCheckBox'NPAMonsterManager.Tab_MonsterConfigPage.mcbSpeedGroundRand'

	Begin Object Class=moCheckBox Name=mcbSpeedAirRand
		ComponentJustification=TXTA_Left
		Caption="Random"
		OnCreateComponent=mcbSpeedAirRand.InternalOnCreateComponent
		Hint="Allow random configuration changes to apply"
		WinTop=0.380000
		WinLeft=0.880000
		WinWidth=0.120000
		WinHeight=0.040000
		TabOrder=13
	End Object
	cbSpeedAirRand=moCheckBox'NPAMonsterManager.Tab_MonsterConfigPage.mcbSpeedAirRand'

	Begin Object Class=moCheckBox Name=mcbSpeedWaterRand
		ComponentJustification=TXTA_Left
		Caption="Random"
		OnCreateComponent=mcbSpeedWaterRand.InternalOnCreateComponent
		Hint="Allow random configuration changes to apply"
		WinTop=0.450000
		WinLeft=0.880000
		WinWidth=0.120000
		WinHeight=0.040000
		TabOrder=16
	End Object
	cbSpeedWaterRand=moCheckBox'NPAMonsterManager.Tab_MonsterConfigPage.mcbSpeedWaterRand'

	Begin Object Class=moCheckBox Name=mcbScoreRand
		ComponentJustification=TXTA_Left
		Caption="Random"
		OnCreateComponent=mcbScoreRand.InternalOnCreateComponent
		Hint="Allow random configuration changes to apply"
		WinTop=0.520000
		WinLeft=0.880000
		WinWidth=0.120000
		WinHeight=0.040000
		TabOrder=19
	End Object
	cbScoreRand=moCheckBox'NPAMonsterManager.Tab_MonsterConfigPage.mcbScoreRand'

	Begin Object Class=moCheckBox Name=mcbDamageRand
		ComponentJustification=TXTA_Left
		Caption="Random"
		OnCreateComponent=mcbDamageRand.InternalOnCreateComponent
		Hint="Allow random configuration changes to apply"
		WinTop=0.590000
		WinLeft=0.880000
		WinWidth=0.120000
		WinHeight=0.040000
		TabOrder=19
	End Object
	cbDamageRand=moCheckBox'NPAMonsterManager.Tab_MonsterConfigPage.mcbDamageRand'

}
