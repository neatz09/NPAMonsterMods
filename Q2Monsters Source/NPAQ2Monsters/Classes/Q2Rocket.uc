//==============================================================================
// Q2Rocket - monster_fire_rocket: 50 damage over a 70 Quake II unit radius.
// The Iron Maiden fires them at 500 units/s; Q2TankRocket at 550.
//==============================================================================
class Q2Rocket extends RocketProj;

simulated function Explode(vector HitLocation, vector HitNormal)
{
	PlaySound(Sound'NPAQ2Sounds.Q2.Q2RocketExplode',, 2.5 * TransientSoundVolume);
	if ( EffectIsRelevant(Location, false) )
	{
		Spawn(class'NewExplosionA',,, HitLocation + HitNormal * 20, rotator(HitNormal));
		if ( (ExplosionDecal != None) && (Level.NetMode != NM_DedicatedServer) )
			Spawn(ExplosionDecal, self,, Location, rotator(-HitNormal));
	}
	BlowUp(HitLocation);
	Destroy();
}

defaultproperties
{
	Speed=800.000000
	MaxSpeed=800.000000
	Damage=50.000000
	DamageRadius=112.000000
	MomentumTransfer=40000.000000
	MyDamageType=Class'NPAQ2Monsters.Q2DamTypeRocket'
	DrawType=DT_Mesh
	Mesh=VertMesh'NPAQ2Models.Q2RocketMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Rocket'
	AmbientSound=Sound'NPAQ2Sounds.Q2.Q2RocketFly'
	bFixedRotationDir=False
	RotationRate=(Roll=0)
	DesiredRotation=(Roll=0)
}
