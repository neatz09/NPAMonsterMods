//==============================================================================
// Q2Tracker - Ground Zero's disruptor shot (fire_tracker): 20 damage at 500
// Quake II units a second, homing in on its target if it was fired at one.
//==============================================================================
class Q2Tracker extends Q2PlasmaBall;

var Actor Seeking;

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();
	if ( Role == ROLE_Authority )
		SetTimer(0.1, true);
}

function Timer()
{
	local vector Dir;

	if ( Seeking == None || Seeking.bDeleteMe || (Pawn(Seeking) != None && Pawn(Seeking).Health <= 0) )
		return;
	Dir = Seeking.Location - Location;
	if ( Pawn(Seeking) != None )
		Dir.Z += 0.5 * Pawn(Seeking).BaseEyeHeight;
	Velocity = Speed * Normal(Dir);
	SetRotation(rotator(Velocity));
}

simulated function Explode(vector HitLocation, vector HitNormal)
{
	PlaySound(Sound'NPAQ2Sounds.Q2.Q2DisruptorHit', SLOT_Misc);
	if ( EffectIsRelevant(Location, false) )
		Spawn(class'ShockExplosionCore',,, Location);
	SetCollisionSize(0.0, 0.0);
	Destroy();
}

defaultproperties
{
	RadiusDamage=0.000000
	Speed=800.000000
	MaxSpeed=800.000000
	Damage=20.000000
	DamageRadius=0.000000
	MomentumTransfer=10000.000000
	MyDamageType=Class'NPAQ2Monsters.Q2DamTypeDisruptor'
	AmbientSound=None
	DrawType=DT_Mesh
	Mesh=VertMesh'NPAQ2Models.Q2DisruptorMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Disruptor'
	DrawScale=1.000000
	LifeSpan=10.000000
}
