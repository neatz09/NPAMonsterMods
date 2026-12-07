//==============================================================================
// MMMonsterPreviewPopup
// Small window showing one monster in an MMMonsterPreview panel.
// Open with:
//   Controller.OpenMenu(string(class'MMMonsterPreviewPopup'), "Package.Class");
//==============================================================================
class MMMonsterPreviewPopup extends PopupPageBase;

var Automated GUILabel lblTitle;
var Automated MMMonsterPreview Preview;
var Automated GUIButton btnClose;

event HandleParameters(string Param1, string Param2)
{
  Super.HandleParameters(Param1, Param2);

  lblTitle.Caption = FindMonsterName(Param1);
  Preview.ShowClass(Param1);
  Preview.SetActive(true);
}

// Friendly name from the Monsters table, falling back to the class name.
function string FindMonsterName(string ClassName)
{
  local int i;

  for( i = 0; i < class'MMMonsters'.default.MonsterTable.Length; i++ )
    if( class'MMMonsters'.default.MonsterTable[i].MonsterClassName ~= ClassName )
      return class'MMMonsters'.default.MonsterTable[i].MonsterName;

  return ClassName;
}

function bool CloseClick(GUIComponent Sender)
{
  Controller.CloseMenu(false);
  return true;
}

defaultproperties
{
	Begin Object Class=GUILabel Name=TitleLabel
		TextAlign=TXTA_Center
		TextColor=(B=0,G=220,R=220)
		TextFont="UT2LargeFont"
		bBoundToParent=True
		bScaleToParent=True
		WinTop=0.050000
		WinLeft=0.050000
		WinWidth=0.900000
		WinHeight=0.080000
	End Object
	lblTitle=GUILabel'NPAMonsterManager.MMMonsterPreviewPopup.TitleLabel'

	Begin Object Class=MMMonsterPreview Name=PopupPreview
		bBoundToParent=True
		bScaleToParent=True
		WinTop=0.140000
		WinLeft=0.050000
		WinWidth=0.900000
		WinHeight=0.720000
	End Object
	Preview=MMMonsterPreview'NPAMonsterManager.MMMonsterPreviewPopup.PopupPreview'

	Begin Object Class=GUIButton Name=CloseButton
		Caption="Close"
		bBoundToParent=True
		bScaleToParent=True
		WinTop=0.885000
		WinLeft=0.375000
		WinWidth=0.250000
		WinHeight=0.075000
		OnClick=MMMonsterPreviewPopup.CloseClick
		OnKeyEvent=CloseButton.InternalOnKeyEvent
	End Object
	btnClose=GUIButton'NPAMonsterManager.MMMonsterPreviewPopup.CloseButton'

	WinTop=0.150000
	WinLeft=0.300000
	WinWidth=0.400000
	WinHeight=0.650000
}
