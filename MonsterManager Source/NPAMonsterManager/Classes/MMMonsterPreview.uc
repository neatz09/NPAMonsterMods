//==============================================================================
// MMMonsterPreview
// Self-contained monster preview: framed 3D view, zoom slider, +/- buttons and a
// stats line. Drop it into any tab panel and call ShowClass("Package.Class").
// Child positions below are relative to this panel (GUIPanel binds them).
//
// Owners should call SetActive(bShow) from their ShowPanel() so the display
// actor is hidden while the tab is not visible.
//==============================================================================
class MMMonsterPreview extends GUIPanel;

var Automated GUISectionBackground gsbPreview;
var Automated GUIButton btnPreview;
var Automated GUIButton btnZoomIn,btnZoomOut;
var Automated moSlider slZoom;
var Automated GUILabel lblStats;

var MMSpinnyMonster SpinnyMonster;   // MUST be destroyed in Free()
var vector SpinnyOffset;             // camera-space offset of the preview actor
var int PreviewFOV;
var float PreviewZoom;               // 1.0 = auto-fit; larger = closer
var float MinZoom, MaxZoom;
var string PreviewClassName;         // class currently shown, to skip reloading
var localized string NoSelectionText;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
  Super.InitComponent(MyController, MyOwner);

  slZoom.Setup(MinZoom, MaxZoom);
  SetZoom(PreviewZoom);
  lblStats.Caption = NoSelectionText;

  if( SpinnyMonster == None && PlayerOwner() != None )
    SpinnyMonster = PlayerOwner().Spawn(class'MMSpinnyMonster');

  ResetPreviewRotation();
}

// Show a monster by "Package.Class"; "" clears the preview.
function ShowClass(string ClassName)
{
  local class<Pawn> MC;

  if( ClassName == PreviewClassName )
    return;
  PreviewClassName = ClassName;

  if( ClassName == "" )
    {
      lblStats.Caption = NoSelectionText;
      if( SpinnyMonster != None )
        SpinnyMonster.ClearMonster();
      return;
    }

  MC = class'MMMonsters'.static.LoadMonsterClass(ClassName);
  lblStats.Caption = class'MMMonsters'.static.GetMonsterStats(MC);

  if( SpinnyMonster != None && !SpinnyMonster.ShowMonster(MC) && MC != None )
    lblStats.Caption = lblStats.Caption $ " (no model)";
}

// Call from the owning tab's ShowPanel().
function SetActive(bool bShow)
{
  local string ClassName;

  if( SpinnyMonster == None )
    return;

  if( bShow )
    {
      ResetPreviewRotation();
      ClassName = PreviewClassName;
      PreviewClassName = "-";   // force a reload of the current monster
      ShowClass(ClassName);
    }
  else
    SpinnyMonster.bHidden = true;
}

function bool PreviewDraw(Canvas Canvas)
{
  local vector CamPos, X, Y, Z;
  local rotator CamRot;
  local float oOrgX, oOrgY, oClipX, oClipY;

  if( SpinnyMonster == None || SpinnyMonster.bHidden )
    return false;

  oOrgX = Canvas.OrgX;
  oOrgY = Canvas.OrgY;
  oClipX = Canvas.ClipX;
  oClipY = Canvas.ClipY;

  Canvas.OrgX = btnPreview.ActualLeft();
  Canvas.OrgY = btnPreview.ActualTop();
  Canvas.ClipX = btnPreview.ActualWidth();
  Canvas.ClipY = btnPreview.ActualHeight();

  Canvas.GetCameraLocation(CamPos, CamRot);
  GetAxes(CamRot, X, Y, Z);
  SpinnyMonster.SetLocation(CamPos + ((SpinnyOffset.X / PreviewZoom) * X) + (SpinnyOffset.Y * Y) + (SpinnyOffset.Z * Z));
  Canvas.DrawActorClipped(SpinnyMonster, false, btnPreview.ActualLeft(), btnPreview.ActualTop(),
                          btnPreview.ActualWidth(), btnPreview.ActualHeight(), true, PreviewFOV);

  Canvas.OrgX = oOrgX;
  Canvas.OrgY = oOrgY;
  Canvas.ClipX = oClipX;
  Canvas.ClipY = oClipY;

  return false;
}

// Dragging in the preview: left/right turns the monster (and stops the auto-spin),
// up/down zooms.
function bool PreviewMouseMove(float DeltaX, float DeltaY)
{
  local rotator R;

  if( SpinnyMonster == None )
    return true;

  if( Abs(DeltaX) >= Abs(DeltaY) )
    {
      SpinnyMonster.SpinRate = 0;
      R = SpinnyMonster.Rotation;
      R.Yaw -= 256 * DeltaX;
      SpinnyMonster.SetRotation(R);
    }
  else
    SetZoom(PreviewZoom * (1.0 - 0.02 * DeltaY));

  return true;
}

function SetZoom(float NewZoom)
{
  PreviewZoom = FClamp(NewZoom, MinZoom, MaxZoom);
  // keep the slider in step without firing its OnChange
  if( slZoom != None )
    slZoom.SetComponentValue(PreviewZoom, true);
}

function ZoomSliderChange(GUIComponent Sender)
{
  PreviewZoom = FClamp(slZoom.GetValue(), MinZoom, MaxZoom);
}

function bool ZoomClick(GUIComponent Sender)
{
  if( Sender == btnZoomIn )
    SetZoom(PreviewZoom * 1.25);
  else
    SetZoom(PreviewZoom / 1.25);
  return true;
}

function ResetPreviewRotation()
{
  local rotator R;

  if( SpinnyMonster == None || PlayerOwner() == None )
    return;

  R.Yaw = 32768;
  R.Pitch = -1024;
  SpinnyMonster.SetRotation(R + PlayerOwner().Rotation);
  SpinnyMonster.SpinRate = SpinnyMonster.default.SpinRate;
}

event Closed(GUIComponent Sender, bool bCancelled)
{
  Super.Closed(Sender, bCancelled);

  if( SpinnyMonster != None )
    SpinnyMonster.bHidden = true;
}

event Free()
{
  if( SpinnyMonster != None )
    SpinnyMonster.Destroy();
  SpinnyMonster = None;

  Super.Free();
}

defaultproperties
{
	Begin Object Class=GUISectionBackground Name=PreviewBkg
		Caption="Preview"
		WinTop=0.000000
		WinLeft=0.000000
		WinWidth=1.000000
		WinHeight=1.000000
		OnPreDraw=PreviewBkg.InternalPreDraw
	End Object
	gsbPreview=GUISectionBackground'NPAMonsterManager.MMMonsterPreview.PreviewBkg'

	Begin Object Class=GUIButton Name=PreviewTarget
		StyleName="NoBackground"
		Hint="Drag left/right to turn, up/down to zoom"
		WinTop=0.130000
		WinLeft=0.025000
		WinWidth=0.950000
		WinHeight=0.600000
		MouseCursorIndex=5
		bTabStop=False
		bNeverFocus=True
		bDropTarget=True
		OnDraw=MMMonsterPreview.PreviewDraw
		OnKeyEvent=PreviewTarget.InternalOnKeyEvent
		OnCapturedMouseMove=MMMonsterPreview.PreviewMouseMove
	End Object
	btnPreview=GUIButton'NPAMonsterManager.MMMonsterPreview.PreviewTarget'

	Begin Object Class=GUIButton Name=ZoomInButton
		Caption="+"
		Hint="Zoom in"
		WinTop=0.130000
		WinLeft=0.800000
		WinWidth=0.090000
		WinHeight=0.120000
		bTabStop=False
		OnClick=MMMonsterPreview.ZoomClick
		OnKeyEvent=ZoomInButton.InternalOnKeyEvent
	End Object
	btnZoomIn=GUIButton'NPAMonsterManager.MMMonsterPreview.ZoomInButton'

	Begin Object Class=GUIButton Name=ZoomOutButton
		Caption="-"
		Hint="Zoom out"
		WinTop=0.130000
		WinLeft=0.895000
		WinWidth=0.090000
		WinHeight=0.120000
		bTabStop=False
		OnClick=MMMonsterPreview.ZoomClick
		OnKeyEvent=ZoomOutButton.InternalOnKeyEvent
	End Object
	btnZoomOut=GUIButton'NPAMonsterManager.MMMonsterPreview.ZoomOutButton'

	Begin Object Class=moSlider Name=ZoomSlider
		MinValue=0.300000
		MaxValue=4.000000
		Value=1.000000
		Caption="Zoom"
		CaptionWidth=0.200000
		OnCreateComponent=ZoomSlider.InternalOnCreateComponent
		Hint="Zoom the preview"
		WinTop=0.740000
		WinLeft=0.025000
		WinWidth=0.950000
		WinHeight=0.110000
		bTabStop=False
		OnChange=MMMonsterPreview.ZoomSliderChange
	End Object
	slZoom=moSlider'NPAMonsterManager.MMMonsterPreview.ZoomSlider'

	Begin Object Class=GUILabel Name=lblPreview
		TextAlign=TXTA_Center
		TextColor=(B=0,G=220,R=220)
		TextFont="UT2SmallFont"
		WinTop=0.860000
		WinLeft=0.025000
		WinWidth=0.950000
		WinHeight=0.120000
	End Object
	lblStats=GUILabel'NPAMonsterManager.MMMonsterPreview.lblPreview'

	SpinnyOffset=(X=200.000000)
	PreviewFOV=65
	PreviewZoom=1.000000
	MinZoom=0.300000
	MaxZoom=4.000000
	NoSelectionText="Select a monster to preview it"
}
