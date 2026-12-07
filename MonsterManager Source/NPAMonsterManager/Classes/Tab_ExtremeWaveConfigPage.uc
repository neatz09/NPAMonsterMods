class Tab_ExtremeWaveConfigPage extends UT2K4TabPanel;

var Automated GUIListBox lstAvailMonsters,lstUsedMonsters;
var Automated GUIVertScrollBar sbAvailMonsters,sbUsedMonsters;
var Automated GUIImage imgAvailMonsters,imgUsedMonsters;
var Automated GUISectionBackground gsbAvailMonsters,gsbUsedMonsters;
var Automated GUIButton btnAdd,btnDel,btnFallback,btnClear,btnRandom,btnInc,btnDec;
var Automated GUILabel DialogText,FrequencyTxt;
var Automated moNumericEdit edWave,edMaxMonsters,edDuration,edInitialWave,edFinalWave,edMonsterInitCount,edMonstersPerPlayer;
var Automated moSlider sDifficulty;
var Automated moEditBox edWaveName;

var array<MMMonsters.MonsterInfo> MI;
var array<MMExtremeWaveConfig.ExtremeWaveMonsters> EWM;
var array<MMExtremeWaveConfig.ExtremeWaveInfos> EWI;
var int InitialWave;
var int FinalWave;

var int prevwave;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
  Super.InitComponent(MyController, MyOwner);

  gsbAvailMonsters.ManageComponent(lstAvailMonsters);
  gsbUsedMonsters.ManageComponent(lstUsedMonsters);
  lstAvailMonsters.List.TextAlign=TXTA_Left;
  lstUsedMonsters.List.TextAlign=TXTA_Left;
  lstAvailMonsters.List.OnDblClick=AddClick;
  lstUsedMonsters.List.OnDblClick=DelClick;
  lstAvailMonsters.List.OnRightClick=PreviewRightClick;
  lstUsedMonsters.List.OnRightClick=PreviewRightClick;

  InitialWave = class'MMExtremeWaveConfig'.default.InitialWave;
  FinalWave = class'MMExtremeWaveConfig'.default.FinalWave;
  edInitialWave.SetValue(InitialWave);
  edFinalWave.SetValue(FinalWave);

  LoadMonsters();
  LoadWave();
  ValidateButtons();
}

//========================= right-click monster preview ========================

// Right-click a monster in either list to open a preview window for it.
// The selection is left alone; the row under the mouse is previewed.
function bool PreviewRightClick(GUIComponent Sender)
{
  local GUIList L;
  local int i;
  local string ClassName;

  if( GUIList(Sender) != None )
    GUIList(Sender).InternalOnRightClick(Sender);   // keep the stock drag/multi-select handling

  // The right-click is routed to the focused list, not necessarily the one under
  // the mouse, so hit-test both lists ourselves.
  if( lstAvailMonsters.List.IsInClientBounds() )
    L = lstAvailMonsters.List;
  else if( lstUsedMonsters.List.IsInClientBounds() )
    L = lstUsedMonsters.List;
  else
    return true;

  i = L.CalculateIndex(true);
  if( i < 0 )
    return true;

  ClassName = L.GetExtraAtIndex(i);
  if( ClassName == "" || InStr(ClassName, ".") < 0 )
    return true;

  Controller.OpenMenu(string(class'MMMonsterPreviewPopup'), ClassName);
  return true;
}

function LoadMonsters()
{
  local int i;

  MI.Remove(0,MI.Length);

  for(i=0;i<class'MMMonsters'.default.MonsterTable.Length;i++)
    if( class'MMMonsters'.default.MonsterTable[i].bUseMonster )
      {
        MI.Insert(MI.Length,1);
        MI[MI.Length] = class'MMMonsters'.default.MonsterTable[i];
      }

  EWM=class'MMExtremeWaveConfig'.default.ExtremeWaveMonster;
  EWI=class'MMExtremeWaveConfig'.default.ExtremeWaveInfo;

  LoadWave();
}

function bool RandomClick (GUIComponent Sender)
{
  local int i;

  ClearClick(none);

  i = rand(lstAvailMonsters.ItemCount());
  lstUsedMonsters.List.Add(FormatStr(lstUsedMonsters.ItemCount(),lstAvailMonsters.List.GetItemAtIndex(i),1),,lstAvailMonsters.List.GetExtraAtIndex(i));

  if( lstAvailMonsters.ItemCount() <= 16 )
    for(i=1;i<=lstAvailMonsters.ItemCount();i++)
      lstUsedMonsters.List.Add(FormatStr(lstUsedMonsters.ItemCount(),lstAvailMonsters.List.GetItemAtIndex(i),1),,lstAvailMonsters.List.GetExtraAtIndex(i));
  else
    {
      while( lstUsedMonsters.ItemCount() < 17 )
        {
          i = rand(lstAvailMonsters.ItemCount());
          lstUsedMonsters.List.Add(FormatStr(lstUsedMonsters.ItemCount(),lstAvailMonsters.List.GetItemAtIndex(i),1),,lstAvailMonsters.List.GetExtraAtIndex(i));
          lstAvailMonsters.List.Remove(i,1);
        }
    }

  ValidateButtons();
  return true;
}

function bool ClearClick (GUIComponent Sender)
{
  local int i;

  lstUsedMonsters.List.Clear();

  lstAvailMonsters.List.Clear();
  for(i=0;i<MI.length;i++)
    lstAvailMonsters.List.Add(MI[i].MonsterName,,MI[i].MonsterClassName );

  ValidateButtons();
  return true;
}

function string FormatStr(int num, string mnstr, int wght)
{
  local string s;

  s = string(num);

  if( num == 0 )
    return "Fallback: " $ mnstr;
  else
    if( Len(s) < 2 )
      return "0" $ s $ ": " $ mnstr $ " #" $ string(wght);
    else
      return s $ ": " $ mnstr $ " #" $ string(wght);
}

function int Get_Weight(string s)
{
  local int i;

  i = InStr(s,"#");
  if( i > -1 )
    return int(mid(s,i+1));
  else
    return 0;
}

function string Get_Monster(string s)
{
  local string mnstr;
  local int i;

  mnstr = mid(s,InStr(s,":")+1);
  i = InStr(mnstr,"#");
  if( i > -1 )
    mnstr = mid(mnstr,1,i-2);

  while( Left(mnstr,1) == " " )
    mnstr = Right(mnstr,len(mnstr)-1);

  return mnstr;
}

function bool AddClick (GUIComponent Sender)
{
  lstUsedMonsters.List.Add(FormatStr(lstUsedMonsters.ItemCount(),lstAvailMonsters.List.Get(),1),,lstAvailMonsters.List.GetExtra());
  if ( lstUsedMonsters.List.ItemCount > 1 )
    lstAvailMonsters.List.Remove(lstAvailMonsters.List.Index,1);
  ValidateButtons();
  return true;
}

function bool DelClick (GUIComponent Sender)
{
  local int cur;

  cur = lstUsedMonsters.List.Index;
  lstUsedMonsters.List.RemoveItem(lstUsedMonsters.List.Get());
  if( cur>0 )
    cur-=1;
  RefreshAvail();
  RenumberUsed(cur);
  ValidateButtons();
  return true;
}

function bool IncClick (GUIComponent Sender)
{
  local string mnstr;
  local int i,wght;

  mnstr = Get_Monster(lstUsedMonsters.List.Get());
  wght = Get_Weight(lstUsedMonsters.List.Get());
  i = lstUsedMonsters.List.Index;

  if( wght > 0 )
    {
      wght++;
      lstUsedMonsters.List.SetItemAtIndex(i,FormatStr(i,mnstr,wght));
    }

  return true;
}

function bool DecClick (GUIComponent Sender)
{
  local string mnstr;
  local int i,wght;

  mnstr = Get_Monster(lstUsedMonsters.List.Get());
  wght = Get_Weight(lstUsedMonsters.List.Get());
  i = lstUsedMonsters.List.Index;

  if( wght > 1 )
    {
      wght--;
      lstUsedMonsters.List.SetItemAtIndex(i,FormatStr(i,mnstr,wght));
    }

  return true;
}

function RenumberUsed(int start)
{
  local int i,wght;
  local string mnstr;

  for(i=start;i<lstUsedMonsters.List.ItemCount;i++)
    {
      mnstr = Get_Monster(lstUsedMonsters.List.GetItemAtIndex(i));
      wght = Get_Weight(lstUsedMonsters.List.GetItemAtIndex(i));
      if( wght == 0 )
        wght = 1;
      lstUsedMonsters.List.SetItemAtIndex(i,FormatStr(i,mnstr,wght));
    }
}

function bool FallbackClick (GUIComponent Sender)
{
  local int cur,i;
  local string s,mnstr;

  cur = lstUsedMonsters.List.Index;
  mnstr = Get_Monster(lstUsedMonsters.List.Get());
  lstUsedMonsters.List.Insert(0,"Fallback: " $ mnstr,,lstUsedMonsters.List.GetExtra());
  lstUsedMonsters.List.Remove(cur+1);

  //just in case the previous fallback monster is already in the list somewhere...
  s = lstUsedMonsters.List.GetExtraAtIndex(1);
  for(i=2;i<lstUsedMonsters.List.ItemCount;i++)
    if( lstUsedMonsters.List.GetExtraAtIndex(i) == s )
      {
        lstUsedMonsters.List.Remove(i);
        break;
      }

  RefreshAvail();
  RenumberUsed(1);

  ValidateButtons();
  return true;
}

function bool UsedListClick (GUIComponent Sender)
{
  ValidateButtons();
  return true;
}

function WaveCountChange (GUIComponent Sender)
{
  InitialWave = edInitialWave.GetValue();
  FinalWave = edFinalWave.GetValue();
  if( InitialWave > FinalWave )
    {
      FinalWave = InitialWave;
      edInitialWave.SetValue(InitialWave);
      edFinalWave.SetValue(FinalWave);
    }

}

function WaveChange (GUIComponent Sender)
{
  if( prevwave > -1 )
    SaveWave(prevwave);

  LoadWave();
  ValidateButtons();
}

function string FindMonster(string classname)
{
  return lstAvailMonsters.List.GetItemAtIndex(lstAvailMonsters.List.FindExtra(classname));
}

function RefreshAvail()
{
  local int i,i2,remv;
  local bool fnd;

  for(i=0;i<MI.Length;i++)
    {
      fnd = false;
      i2=1;
      while( i2 < lstUsedMonsters.List.ItemCount && !fnd )
        {
          if( lstUsedMonsters.List.GetExtraAtIndex(i2) == MI[i].MonsterClassName )
            fnd=true;
          i2++;
        }

      if( fnd )
        {
          remv = lstAvailMonsters.List.FindExtra(MI[i].MonsterClassName);
          while( remv > -1 )
            {
              lstAvailMonsters.List.Remove(remv);
              remv = lstAvailMonsters.List.FindExtra(MI[i].MonsterClassName);
            }
        }
      else
        if( lstAvailMonsters.List.FindExtra(MI[i].MonsterClassName) == -1 )
          lstAvailMonsters.List.Add(MI[i].MonsterName,,MI[i].MonsterClassName );
    }
}

function LoadWave()
{
  local int i;

  ClearClick(None);

  for( i=0; i<EWM.length; i++ )
    if( EWM[i].WaveNum == edWave.GetValue() )
      if( EWM[i].Weight == -1 ) //fallback!
        lstUsedMonsters.List.add(FormatStr(0,FindMonster(EWM[i].MonsterClass),0),,EWM[i].MonsterClass);

  for( i=0; i<EWM.length; i++ )
    if( EWM[i].WaveNum == edWave.GetValue() )
      if( EWM[i].Weight > -1 ) //fallback!
        {
          lstUsedMonsters.List.add(FormatStr(lstUsedMonsters.ItemCount(),FindMonster(EWM[i].MonsterClass),EWM[i].Weight),,EWM[i].MonsterClass);
          lstAvailMonsters.List.Remove(lstAvailMonsters.List.FindExtra(EWM[i].MonsterClass),1);
        }

  RenumberUsed(1);

  edMaxMonsters.SetValue(40);
  edMonsterInitCount.SetValue(15);
  edMonstersPerPlayer.SetValue(5);
  edDuration.SetValue(60);
  sDifficulty.SetValue(1.0);
  edWaveName.SetText("");

  for( i=0; i<EWI.length; i++ )
{
    if( EWI[i].WaveNum == edWave.GetValue() )
      {
        edMaxMonsters.SetValue(EWI[i].WaveMaxMonsters);
        edMonsterInitCount.SetValue(EWI[i].WaveMonsterInitCount);
        edMonstersPerPlayer.SetValue(EWI[i].WaveMonstersPerPlayer);
        edDuration.SetValue(EWI[i].WaveDuration);
        sDifficulty.SetValue(EWI[i].WaveDifficulty);
        edWaveName.SetText(EWI[i].WaveName);
        break;
      }
}

  ValidateButtons();
  prevwave = edWave.GetValue();
}

function SaveWave(int wavenum)
{
  local int i;
  local bool fnd;

  fnd = false;
  for( i=0; i<EWI.length; i++ )
    if( EWI[i].WaveNum == wavenum )
      {
        EWI[i].WaveMaxMonsters = edMaxMonsters.GetValue();
        EWI[i].WaveMonsterInitCount = edMonsterInitCount.GetValue();
        EWI[i].WaveMonstersPerPlayer = edMonstersPerPlayer.GetValue();
        EWI[i].WaveDuration = edDuration.GetValue();
        EWI[i].WaveDifficulty = sDifficulty.GetValue();
        EWI[i].WaveName = edWaveName.GetText();
        fnd = true;
        break;
      }
  if( !fnd )
    {
      EWI.Insert(0,1);
      EWI[0].WaveNum = wavenum;
      EWI[0].WaveMaxMonsters = edMaxMonsters.GetValue();
      EWI[0].WaveMonsterInitCount = edMonsterInitCount.GetValue();
      EWI[0].WaveMonstersPerPlayer = edMonstersPerPlayer.GetValue();
      EWI[0].WaveDuration = edDuration.GetValue();
      EWI[0].WaveDifficulty = sDifficulty.GetValue();
      EWI[0].WaveName = edWaveName.GetText();
    }

  i=0;
  while ( i < EWM.Length  )
    if( EWM[i].WaveNum == wavenum )
      EWM.Remove(i,1);
    else
      i++;

  for( i=0; i<lstUsedMonsters.List.ItemCount; i++)
    {
      EWM.Insert(0,1);
      EWM[0].WaveNum = wavenum;
      EWM[0].MonsterClass = lstUsedMonsters.List.GetExtraAtIndex(i);
      if( i == 0 ) //fallback
        EWM[0].Weight = -1; //fallback!
      else
        EWM[0].Weight = Get_Weight(lstUsedMonsters.List.GetItemAtIndex(i));
    }
}

function SaveWIConfig()
{
  SaveWave(edWave.GetValue());

  class'MMExtremeWaveConfig'.default.InitialWave=InitialWave;
  class'MMExtremeWaveConfig'.default.FinalWave=FinalWave;
  class'MMExtremeWaveConfig'.default.ExtremeWaveMonster=EWM;
  class'MMExtremeWaveConfig'.default.ExtremeWaveInfo=EWI;
  class'MMExtremeWaveConfig'.static.staticsaveconfig();
}

function ValidateButtons()
{

  if( lstUsedMonsters.ItemCount() == 0 )
    {
      btnFallback.DisableMe();
      btnClear.DisableMe();
      btnDel.DisableMe();
      btnInc.DisableMe();
      btnDec.DisableMe();
    }
  else
    {
      if( lstUsedMonsters.List.Index > -1 )
        {
          btnFallback.EnableMe();
          btnDel.EnableMe();
          if( lstUsedMonsters.List.Index > 0 )
            {
              btnInc.EnableMe();
              btnDec.EnableMe();
            }
          else
            {
              btnInc.DisableMe();
              btnDec.DisableMe();
            }
        }
      else
        {
          btnFallback.DisableMe();
          btnDel.DisableMe();
          btnInc.DisableMe();
          btnDec.DisableMe();
        }
      btnClear.EnableMe();
    }
  if( lstAvailMonsters.ItemCount() == 0 || lstAvailMonsters.List.Index == -1 )
    btnAdd.DisableMe();
  else
    btnAdd.EnableMe();
}

defaultproperties
{
	Begin Object Class=GUIListBox Name=AvailMonsterList
		SelectedStyleName="ListSelection"
		bVisibleWhenEmpty=True
		bSorted=True
		OnCreateComponent=AvailMonsterList.InternalOnCreateComponent
		Hint="Available Monsters (right-click to preview)"
		WinTop=0.150000
		WinLeft=0.030000
		WinWidth=0.400000
		WinHeight=0.700000
		TabOrder=9
	End Object
	lstAvailMonsters=GUIListBox'NPAMonsterManager.Tab_ExtremeWaveConfigPage.AvailMonsterList'

	Begin Object Class=GUIListBox Name=UsedMonsterList
		SelectedStyleName="ListSelection"
		bVisibleWhenEmpty=True
		OnCreateComponent=UsedMonsterList.InternalOnCreateComponent
		Hint="Used Monsters (right-click to preview)"
		WinTop=0.150000
		WinLeft=0.030000
		WinWidth=0.400000
		WinHeight=0.700000
		TabOrder=15
		OnClick=Tab_ExtremeWaveConfigPage.UsedListClick
	End Object
	lstUsedMonsters=GUIListBox'NPAMonsterManager.Tab_ExtremeWaveConfigPage.UsedMonsterList'

	Begin Object Class=GUISectionBackground Name=MonsterAvailListBkg
		bFillClient=True
		Caption="Available Monsters"
		LeftPadding=0.002500
		RightPadding=0.002500
		TopPadding=0.002500
		BottomPadding=0.002500
		WinTop=0.260000
		WinLeft=0.010000
		WinWidth=0.450000
		WinHeight=0.580000
		OnPreDraw=MonsterAvailListBkg.InternalPreDraw
	End Object
	gsbAvailMonsters=GUISectionBackground'NPAMonsterManager.Tab_ExtremeWaveConfigPage.MonsterAvailListBkg'

	Begin Object Class=GUISectionBackground Name=MonsterUsedListBkg
		bFillClient=True
		Caption="Used Monsters"
		LeftPadding=0.002500
		RightPadding=0.002500
		TopPadding=0.002500
		BottomPadding=0.002500
		WinTop=0.260000
		WinLeft=0.540000
		WinWidth=0.450000
		WinHeight=0.580000
		OnPreDraw=MonsterUsedListBkg.InternalPreDraw
	End Object
	gsbUsedMonsters=GUISectionBackground'NPAMonsterManager.Tab_ExtremeWaveConfigPage.MonsterUsedListBkg'

	Begin Object Class=GUIButton Name=AddButton
		Caption="Add"
		Hint="Add Monster"
		WinTop=0.440000
		WinLeft=0.460000
		WinWidth=0.080000
		WinHeight=0.060000
		TabOrder=11
		OnClick=Tab_ExtremeWaveConfigPage.AddClick
		OnKeyEvent=AddButton.InternalOnKeyEvent
	End Object
	btnAdd=GUIButton'NPAMonsterManager.Tab_ExtremeWaveConfigPage.AddButton'

	Begin Object Class=GUIButton Name=DelButton
		Caption="Del"
		Hint="Delete Monster"
		WinTop=0.520000
		WinLeft=0.460000
		WinWidth=0.080000
		WinHeight=0.060000
		TabOrder=12
		OnClick=Tab_ExtremeWaveConfigPage.DelClick
		OnKeyEvent=DelButton.InternalOnKeyEvent
	End Object
	btnDel=GUIButton'NPAMonsterManager.Tab_ExtremeWaveConfigPage.DelButton'

	Begin Object Class=GUIButton Name=FBButton
		Caption="Fall"
		Hint="Make Monster Fallback"
		WinTop=0.320000
		WinLeft=0.460000
		WinWidth=0.080000
		WinHeight=0.060000
		TabOrder=10
		OnClick=Tab_ExtremeWaveConfigPage.FallbackClick
		OnKeyEvent=FBButton.InternalOnKeyEvent
	End Object
	btnFallback=GUIButton'NPAMonsterManager.Tab_ExtremeWaveConfigPage.FBButton'

	Begin Object Class=GUIButton Name=ClearButton
		Caption="Clr"
		Hint="Clear wave - remove all monsters"
		WinTop=0.680000
		WinLeft=0.460000
		WinWidth=0.080000
		WinHeight=0.060000
		TabOrder=14
		OnClick=Tab_ExtremeWaveConfigPage.ClearClick
		OnKeyEvent=ClearButton.InternalOnKeyEvent
	End Object
	btnClear=GUIButton'NPAMonsterManager.Tab_ExtremeWaveConfigPage.ClearButton'

	Begin Object Class=GUIButton Name=RandomButton
		Caption="Rand"
		Hint="Popluate wave with random monsters"
		WinTop=0.600000
		WinLeft=0.460000
		WinWidth=0.080000
		WinHeight=0.060000
		TabOrder=13
		OnClick=Tab_ExtremeWaveConfigPage.RandomClick
		OnKeyEvent=RandomButton.InternalOnKeyEvent
	End Object
	btnRandom=GUIButton'NPAMonsterManager.Tab_ExtremeWaveConfigPage.RandomButton'

	Begin Object Class=GUIButton Name=IncButton
		Caption="+"
		Hint="Increase Monster Frequency"
		WinTop=0.850000
		WinLeft=0.670000
		WinWidth=0.050000
		WinHeight=0.060000
		TabOrder=16
		OnClick=Tab_ExtremeWaveConfigPage.IncClick
		OnKeyEvent=IncButton.InternalOnKeyEvent
	End Object
	btnInc=GUIButton'NPAMonsterManager.Tab_ExtremeWaveConfigPage.IncButton'

	Begin Object Class=GUIButton Name=DecButton
		Caption="-"
		Hint="Decrease Monster Frequency"
		WinTop=0.850000
		WinLeft=0.720000
		WinWidth=0.050000
		WinHeight=0.060000
		TabOrder=17
		OnClick=Tab_ExtremeWaveConfigPage.DecClick
		OnKeyEvent=DecButton.InternalOnKeyEvent
	End Object
	btnDec=GUIButton'NPAMonsterManager.Tab_ExtremeWaveConfigPage.DecButton'

	Begin Object Class=GUILabel Name=lblDialogText
		Caption="Wave Management"
		TextAlign=TXTA_Center
		TextColor=(B=0,G=220,R=220)
		TextFont="UT2LargeFont"
		WinTop=0.020000
		WinHeight=32.000000
	End Object
	DialogText=GUILabel'NPAMonsterManager.Tab_ExtremeWaveConfigPage.lblDialogText'

	Begin Object Class=GUILabel Name=lblFrequencyTxt
		Caption="Frequency"
		TextColor=(B=220,G=220,R=220)
		TextFont="UT2SmallFont"
		WinTop=0.850000
		WinLeft=0.550000
		WinWidth=0.200000
		WinHeight=32.000000
	End Object
	FrequencyTxt=GUILabel'NPAMonsterManager.Tab_ExtremeWaveConfigPage.lblFrequencyTxt'

	Begin Object Class=moNumericEdit Name=neWave
		MinValue=0
		MaxValue=1000
		CaptionWidth=0.700000
		Caption="Wave"
		OnCreateComponent=neWave.InternalOnCreateComponent
		Hint="Wave to stop using this monster configuration"
		WinTop=0.090000
		WinLeft=0.030000
		WinWidth=0.300000
		TabOrder=1
		OnChange=Tab_ExtremeWaveConfigPage.WaveChange
	End Object
	edWave=moNumericEdit'NPAMonsterManager.Tab_ExtremeWaveConfigPage.neWave'

	Begin Object Class=moNumericEdit Name=neMaxMonsters
		MinValue=1
		MaxValue=100
		CaptionWidth=0.700000
		Caption="Max Monsters"
		OnCreateComponent=neMaxMonsters.InternalOnCreateComponent
		Hint="Maximum number simultaneous monsters (override previous numbers"
		WinTop=0.210000
		WinLeft=0.350000
		WinWidth=0.300000
		TabOrder=6
	End Object
	edMaxMonsters=moNumericEdit'NPAMonsterManager.Tab_ExtremeWaveConfigPage.neMaxMonsters'

	Begin Object Class=moNumericEdit Name=neDuration
		MinValue=10
		MaxValue=255
		CaptionWidth=0.700000
		Caption="Duration"
		OnCreateComponent=neDuration.InternalOnCreateComponent
		Hint="Wave Duration"
		WinTop=0.150000
		WinLeft=0.030000
		WinWidth=0.300000
		TabOrder=2
	End Object
	edDuration=moNumericEdit'NPAMonsterManager.Tab_ExtremeWaveConfigPage.neDuration'

	Begin Object Class=moNumericEdit Name=neInitialWave
		MinValue=0
		MaxValue=1000
		CaptionWidth=0.650000
		Caption="Initial Wave"
		OnCreateComponent=neInitialWave.InternalOnCreateComponent
		Hint="First wave in the game"
		WinTop=0.090000
		WinLeft=0.730000
		WinWidth=0.220000
		TabOrder=7
		OnChange=Tab_ExtremeWaveConfigPage.WaveCountChange
	End Object
	edInitialWave=moNumericEdit'NPAMonsterManager.Tab_ExtremeWaveConfigPage.neInitialWave'

	Begin Object Class=moNumericEdit Name=neFinalWave
		MinValue=0
		MaxValue=1000
		CaptionWidth=0.650000
		Caption="Final Wave"
		OnCreateComponent=neFinalWave.InternalOnCreateComponent
		Hint="Last wave in the game"
		WinTop=0.150000
		WinLeft=0.730000
		WinWidth=0.220000
		TabOrder=8
		OnChange=Tab_ExtremeWaveConfigPage.WaveCountChange
	End Object
	edFinalWave=moNumericEdit'NPAMonsterManager.Tab_ExtremeWaveConfigPage.neFinalWave'

	Begin Object Class=moNumericEdit Name=neMonsterInitCount
		MinValue=1
		MaxValue=100
		CaptionWidth=0.700000
		Caption="Init Monster Count"
		OnCreateComponent=neMonsterInitCount.InternalOnCreateComponent
		Hint="Initial number of simultaneous monsters (1 person)"
		WinTop=0.090000
		WinLeft=0.350000
		WinWidth=0.300000
		TabOrder=4
	End Object
	edMonsterInitCount=moNumericEdit'NPAMonsterManager.Tab_ExtremeWaveConfigPage.neMonsterInitCount'

	Begin Object Class=moNumericEdit Name=neMonstersPerPlayer
		MinValue=1
		MaxValue=100
		CaptionWidth=0.700000
		Caption="Add'l Monsters"
		OnCreateComponent=neMonstersPerPlayer.InternalOnCreateComponent
		Hint="Additional simultaneous monsters per player"
		WinTop=0.150000
		WinLeft=0.350000
		WinWidth=0.300000
		TabOrder=5
	End Object
	edMonstersPerPlayer=moNumericEdit'NPAMonsterManager.Tab_ExtremeWaveConfigPage.neMonstersPerPlayer'

	Begin Object Class=moSlider Name=s_Difficulty
		MaxValue=7.000000
		CaptionWidth=0.370000
		Caption="Difficulty"
		OnCreateComponent=s_Difficulty.InternalOnCreateComponent
		Hint="Wave Difficulty"
		WinTop=0.210000
		WinLeft=0.030000
		WinWidth=0.300000
		TabOrder=3
	End Object
	sDifficulty=moSlider'NPAMonsterManager.Tab_ExtremeWaveConfigPage.s_Difficulty'

	Begin Object Class=moEditBox Name=WaveName
		CaptionWidth=0.150000
		Caption="Wave Name"
		OnCreateComponent=WaveName.InternalOnCreateComponent
		Hint="Give this wave a name."
		WinTop=0.030000
		WinLeft=0.030000
		WinWidth=0.300000
		WinHeight=0.060000
		TabOrder=0
	End Object
	edWaveName=moEditBox'NPAMonsterManager.Tab_ExtremeWaveConfigPage.WaveName'

}
