//==============================================================================
// MMSpinnyMonster
// Client-side display actor for the monster preview in the Monsters tab.
// Spawned by Tab_MonstersPage, drawn only through Canvas.DrawActorClipped.
//
// Deliberately not a subclass of XInterface.SpinnyWeap: its PostBeginPlay
// walks AnimNames backwards with i++, which never ends if a subclass sets
// bPlayCrouches=False in its defaults.
//==============================================================================
class MMSpinnyMonster extends Actor;

var float SpinRate;        // yaw units per second, 0 = only turn when dragged
var float TargetHeight;    // collision half-height every monster is scaled to

function Tick(float Delta)
{
  local rotator R;

  if( SpinRate == 0 || bHidden )
    return;

  R = Rotation;
  R.Yaw += Delta * SpinRate / Level.TimeDilation;
  SetRotation(R);
}

// Copy the look of a monster class onto this actor. Returns false if there is nothing to show.
function bool ShowMonster(class<Pawn> MC)
{
  local int i;
  local float Scale;

  if( MC == None || MC.default.Mesh == None )
    {
      ClearMonster();
      return false;
    }

  LinkMesh(MC.default.Mesh);

  Skins.Length = 0;
  for( i = 0; i < MC.default.Skins.Length; i++ )
    Skins[i] = MC.default.Skins[i];

  // Scale every monster to the same on-screen height so tiny and huge ones both fit the box.
  Scale = MC.default.DrawScale;
  if( MC.default.CollisionHeight > 0 )
    Scale = Scale * TargetHeight / MC.default.CollisionHeight;
  SetDrawScale(FClamp(Scale, 0.01, 20.0));
  SetDrawScale3D(MC.default.DrawScale3D);
  PrePivot = MC.default.PrePivot * (DrawScale / FMax(MC.default.DrawScale, 0.01));

  PlayIdle(MC);
  bHidden = false;
  return true;
}

function PlayIdle(class<Pawn> MC)
{
  local int i;

  if( MC.default.IdleRestAnim != '' && HasAnim(MC.default.IdleRestAnim) )
    {
      LoopAnim(MC.default.IdleRestAnim, 1.0 / Level.TimeDilation);
      return;
    }
  if( MC.default.IdleWeaponAnim != '' && HasAnim(MC.default.IdleWeaponAnim) )
    {
      LoopAnim(MC.default.IdleWeaponAnim, 1.0 / Level.TimeDilation);
      return;
    }
  for( i = 0; i < 4; i++ )
    if( MC.default.MovementAnims[i] != '' && HasAnim(MC.default.MovementAnims[i]) )
      {
        LoopAnim(MC.default.MovementAnims[i], 1.0 / Level.TimeDilation);
        return;
      }
  // No known anim: leave the mesh in its reference pose.
}

function ClearMonster()
{
  LinkMesh(None);
  Skins.Length = 0;
  bHidden = true;
}

defaultproperties
{
	SpinRate=4096.000000
	TargetHeight=44.000000
	DrawType=DT_Mesh
	RemoteRole=ROLE_None
	LODBias=100000.000000
	bUnlit=True
	bAlwaysTick=True
	bHidden=True
}
