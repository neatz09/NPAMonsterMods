//==============================================================================
// Q2Grenade - monster_fire_grenade: 50 damage, 600 Quake II units/s, 2.5s fuse.
//==============================================================================
class Q2Grenade extends Grenade;

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();

	// fire_grenade adds 200 units/s of upward throw
	if ( Role == ROLE_Authority )
		Velocity.Z += 320;
}

simulated function Explode(vector HitLocation, vector HitNormal)
{
	BlowUp(HitLocation);
	PlaySound(Sound'NPAQ2Monsters.Q2.Q2GrenadeExplode',, 2.5 * TransientSoundVolume);
	if ( EffectIsRelevant(Location, false) )
	{
		Spawn(class'NewExplosionB',,, HitLocation, rotator(vect(0,0,1)));
		Spawn(ExplosionDecal, self,, HitLocation, rotator(-HitNormal));
	}
	Destroy();
}

defaultproperties
{
	ExplodeTimer=2.500000
	Speed=960.000000
	MaxSpeed=1500.000000
	Damage=50.000000
	DamageRadius=144.000000
	MomentumTransfer=50000.000000
	MyDamageType=Class'NPAQ2Monsters.Q2DamTypeGrenade'
	ImpactSound=Sound'NPAQ2Monsters.Q2.Q2GrenadeBounce1'
	DrawType=DT_Mesh
	Mesh=VertMesh'NPAQ2Monsters.Q2GrenadeMesh'
	Skins(0)=Texture'NPAQ2Monsters.Skins.Q2Grenade'
	DrawScale=1.000000
}
