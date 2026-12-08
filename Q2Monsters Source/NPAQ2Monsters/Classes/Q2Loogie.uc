//==============================================================================
// Q2Loogie - the Gekk's spit (fire_loogie): 5 damage at 550 Quake II units/s,
// gone after two seconds.
//==============================================================================
class Q2Loogie extends Q2BlasterBolt;

simulated function Explode(vector HitLocation, vector HitNormal)
{
	if ( EffectIsRelevant(Location, false) )
		Spawn(class'LinkProjSparks',,, HitLocation, rotator(HitNormal));
	Destroy();
}

defaultproperties
{
	Speed=880.000000
	MaxSpeed=880.000000
	Damage=5.000000
	MyDamageType=Class'NPAQ2Monsters.Q2DamTypeGekk'
	Mesh=VertMesh'NPAQ2Models.Q2LoogieMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Loogie'
	AmbientSound=None
	LifeSpan=2.000000
}
