class Tab_WaveConfigPage extends UT2K4TabPanel;

var Automated GUIListBox lstAvailMonsters,lstUsedMonsters;
var Automated GUIVertScrollBar sbAvailMonsters,sbUsedMonsters;
var Automated GUIImage imgAvailMonsters,imgUsedMonsters;
var Automated GUISectionBackground gsbAvailMonsters,gsbUsedMonsters;
var Automated GUIButton btnAdd,btnDel,btnFallback,btnClear,btnRandom,btnInc,btnDec;
var Automated GUILabel DialogText,MessageTxt;
var Automated moNumericEdit edWave;

var array<MMMonsters.MonsterInfo> MI;
var array<MMWaveConfig.WaveInfo> WI;
var array<MMWaveConfig.WaveExtra> WX;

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

  WI=class'MMWaveConfig'.default.Waves;
  WX=class'MMWaveConfig'.default.WavesX;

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
      lstUsedMonsters.List.SetItemAtIndex(i,FormatStr(i,mnstr,wght));

/*
      wght = 1;
      mnstr = mid(lstUsedMonsters.List.GetItemAtIndex(i),InStr(lstUsedMonsters.List.GetItemAtIndex(i),":")+2);
      n = InStr(mnstr,"#");
      if( n > -1 )
        {
          s = mid(mnstr,n+1);
          wght = int(s);
          mnstr = mid(mnstr,1,n-2);
        }
      lstUsedMonsters.List.SetItemAtIndex(i,FormatStr(i,mnstr,wght));
*/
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
  local int i,found;

  ClearClick(None);
  found = -1;
  for(i=0;i<WI.length;i++)
    if( WI[i].WaveNum == edWave.GetValue() ) //    && WI[i].Fallback != "" )
      {
        found = i;
        break;
      }

  if( found > -1 )
    {
      if( WI[i].Fallback != "" )
        lstUsedMonsters.List.Add(FormatStr(lstUsedMonsters.ItemCount(),FindMonster(WI[found].Fallback),1),,WI[found].Fallback);
      for(i=0;i<16;i++)
        if( WI[found].MonsterClass[i] != "" )
          {
            lstUsedMonsters.List.Add(FormatStr(lstUsedMonsters.ItemCount(),FindMonster(WI[found].MonsterClass[i]),WI[found].Weight[i]),,WI[found].MonsterClass[i]);
            lstAvailMonsters.List.Remove(lstAvailMonsters.List.FindExtra(WI[found].MonsterClass[i]),1);
          }
    }

  for(i=0;i<WX.Length;i++)
    if( WX[i].WaveNum ~= edWave.GetValue() )
      {
        lstUsedMonsters.List.Add(FormatStr(lstUsedMonsters.ItemCount(),FindMonster(WX[i].MonsterClass),WX[i].Weight),,WX[i].MonsterClass);
        lstAvailMonsters.List.Remove(lstAvailMonsters.List.FindExtra(WX[i].MonsterClass),1);
      }

  ValidateButtons();
  prevwave = edWave.GetValue();
}

function SaveWave(int wavenum)
{
  local int i,found;

  found = -1;
  for(i=0;i<WI.length;i++)
    if( WI[i].WaveNum == wavenum )
      {
        found = i;
        break;
      }
  //this shouldn't happen because it means a wave was missing, but the defaults shouldn't let that happen
  if( found == -1 && lstUsedMonsters.List.GetExtraAtIndex(0) != "" )
    {
      WI.Insert(WI.Length,1);
      found=WI.Length-1;
    }

  WI[found].WaveNum = wavenum;
  if( lstUsedMonsters.List.ItemCount > 0 )
    WI[found].Fallback = lstUsedMonsters.List.GetExtraAtIndex(0);
  for(i=0;i<16;i++)
    if( lstUsedMonsters.List.ItemCount >= i )
      {
        WI[found].MonsterClass[i] = lstUsedMonsters.List.GetExtraAtIndex(i+1);
        WI[found].Weight[i] = Get_Weight(lstUsedMonsters.List.GetItemAtIndex(i+1));
      }
    else
      {
        WI[found].MonsterClass[i] = "";
        WI[found].Weight[i] = 1;
      }

  i=0;
  while ( i < WX.Length  )
    {
      if( WX[i].WaveNum == wavenum )
        WX.Remove(i,1);
      else
        i++;
    }

  if( lstUsedMonsters.List.ItemCount > 17 )
    {
      WX.Insert(0,lstUsedMonsters.List.ItemCount-17);
      for(i=17;i<lstUsedMonsters.List.ItemCount;i++)
        {
          WX[i-17].WaveNum=wavenum;
          WX[i-17].MonsterClass=lstUsedMonsters.List.GetExtraAtIndex(i);
          WX[i-17].Weight=Get_Weight(lstUsedMonsters.List.GetItemAtIndex(i));
        }
     }

}

function SaveWIConfig()
{
  SaveWave(edWave.GetValue());

  class'MMWaveConfig'.default.Wavesx=WX;
  class'MMWaveConfig'.default.Waves=WI;
  class'MMWaveConfig'.static.staticsaveconfig();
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
		TabOrder=0
	End Object
	lstAvailMonsters=GUIListBox'NPAMonsterManager.Tab_WaveConfigPage.AvailMonsterList'

	Begin Object Class=GUIListBox Name=UsedMonsterList
		SelectedStyleName="ListSelection"
		bVisibleWhenEmpty=True
		OnCreateComponent=UsedMonsterList.InternalOnCreateComponent
		Hint="Used Monsters (right-click to preview)"
		WinTop=0.150000
		WinLeft=0.030000
		WinWidth=0.400000
		WinHeight=0.700000
		TabOrder=5
		OnClick=Tab_WaveConfigPage.UsedListClick
	End Object
	lstUsedMonsters=GUIListBox'NPAMonsterManager.Tab_WaveConfigPage.UsedMonsterList'

	Begin Object Class=GUISectionBackground Name=MonsterAvailListBkg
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
		OnPreDraw=MonsterAvailListBkg.InternalPreDraw
	End Object
	gsbAvailMonsters=GUISectionBackground'NPAMonsterManager.Tab_WaveConfigPage.MonsterAvailListBkg'

	Begin Object Class=GUISectionBackground Name=MonsterUsedListBkg
		bFillClient=True
		Caption="Used Monsters"
		LeftPadding=0.002500
		RightPadding=0.002500
		TopPadding=0.002500
		BottomPadding=0.002500
		WinTop=0.160000
		WinLeft=0.540000
		WinWidth=0.450000
		WinHeight=0.680000
		OnPreDraw=MonsterUsedListBkg.InternalPreDraw
	End Object
	gsbUsedMonsters=GUISectionBackground'NPAMonsterManager.Tab_WaveConfigPage.MonsterUsedListBkg'

	Begin Object Class=GUIButton Name=AddButton
		Caption="Add"
		Hint="Add Monster"
		WinTop=0.400000
		WinLeft=0.460000
		WinWidth=0.080000
		WinHeight=0.060000
		TabOrder=1
		OnClick=Tab_WaveConfigPage.AddClick
		OnKeyEvent=AddButton.InternalOnKeyEvent
	End Object
	btnAdd=GUIButton'NPAMonsterManager.Tab_WaveConfigPage.AddButton'

	Begin Object Class=GUIButton Name=DelButton
		Caption="Delete"
		Hint="Delete Monster"
		WinTop=0.480000
		WinLeft=0.460000
		WinWidth=0.080000
		WinHeight=0.060000
		TabOrder=6
		OnClick=Tab_WaveConfigPage.DelClick
		OnKeyEvent=DelButton.InternalOnKeyEvent
	End Object
	btnDel=GUIButton'NPAMonsterManager.Tab_WaveConfigPage.DelButton'

	Begin Object Class=GUIButton Name=FBButton
		Caption="Fallback"
		Hint="Make Monster Fallback"
		WinTop=0.090000
		WinLeft=0.657500
		WinWidth=0.120000
		WinHeight=0.060000
		TabOrder=3
		OnClick=Tab_WaveConfigPage.FallbackClick
		OnKeyEvent=FBButton.InternalOnKeyEvent
	End Object
	btnFallback=GUIButton'NPAMonsterManager.Tab_WaveConfigPage.FBButton'

	Begin Object Class=GUIButton Name=ClearButton
		Caption="Clear"
		Hint="Clear Settings"
		WinTop=0.090000
		WinLeft=0.910000
		WinWidth=0.080000
		WinHeight=0.060000
		TabOrder=5
		OnClick=Tab_WaveConfigPage.ClearClick
		OnKeyEvent=ClearButton.InternalOnKeyEvent
	End Object
	btnClear=GUIButton'NPAMonsterManager.Tab_WaveConfigPage.ClearButton'

	Begin Object Class=GUIButton Name=RandomButton
		Caption="Random"
		Hint="Clear Settings"
		WinTop=0.090000
		WinLeft=0.785000
		WinWidth=0.120000
		WinHeight=0.060000
		TabOrder=4
		OnClick=Tab_WaveConfigPage.RandomClick
		OnKeyEvent=RandomButton.InternalOnKeyEvent
	End Object
	btnRandom=GUIButton'NPAMonsterManager.Tab_WaveConfigPage.RandomButton'

	Begin Object Class=GUIButton Name=IncButton
		Caption="Frequency +"
		Hint="Increase Monster Frequency"
		WinTop=0.850000
		WinLeft=0.580000
		WinWidth=0.160000
		WinHeight=0.060000
		TabOrder=1
		OnClick=Tab_WaveConfigPage.IncClick
		OnKeyEvent=IncButton.InternalOnKeyEvent
	End Object
	btnInc=GUIButton'NPAMonsterManager.Tab_WaveConfigPage.IncButton'

	Begin Object Class=GUIButton Name=DecButton
		Caption="Frequency -"
		Hint="Decrease Monster Frequency"
		WinTop=0.850000
		WinLeft=0.780000
		WinWidth=0.160000
		WinHeight=0.060000
		TabOrder=1
		OnClick=Tab_WaveConfigPage.DecClick
		OnKeyEvent=DecButton.InternalOnKeyEvent
	End Object
	btnDec=GUIButton'NPAMonsterManager.Tab_WaveConfigPage.DecButton'

	Begin Object Class=GUILabel Name=lblDialogText
		Caption="Wave Management"
		TextAlign=TXTA_Center
		TextColor=(B=0,G=220,R=220)
		TextFont="UT2LargeFont"
		WinTop=0.020000
		WinHeight=32.000000
	End Object
	DialogText=GUILabel'NPAMonsterManager.Tab_WaveConfigPage.lblDialogText'

	Begin Object Class=moNumericEdit Name=neWave
		MinValue=0
		MaxValue=15
		CaptionWidth=0.400000
		Caption="Wave"
		OnCreateComponent=neWave.InternalOnCreateComponent
		Hint="Wave to stop using this monster configuration."
		WinTop=0.100000
		WinLeft=0.500000
		WinWidth=0.150000
		TabOrder=2
		OnChange=Tab_WaveConfigPage.WaveChange
	End Object
	edWave=moNumericEdit'NPAMonsterManager.Tab_WaveConfigPage.neWave'

}
