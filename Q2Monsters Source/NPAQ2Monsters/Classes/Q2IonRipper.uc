//==============================================================================
// Q2IonRipper - fire_ionripper: a boomerang (5 damage at 600 Quake II units/s)
// that bounces off walls for three seconds.
//==============================================================================
class Q2IonRipper extends Q2BlasterBolt;

simulated function HitWall(vector HitNormal, Actor Wall)
{
	if ( Wall != None && !Wall.bWorldGeometry && Mover(Wall) == None )
	{
		Super.HitWall(HitNormal, Wall);
		return;
	}
	Velocity = MirrorVectorByNormal(Velocity, HitNormal);
	SetRotation(rotator(Velocity));
	if ( EffectIsRelevant(Location, false) )
		Spawn(class'LinkProjSparksYellow',,, Location, rotator(HitNormal));
}

defaultproperties
{
	Damage=5.000000
	MyDamageType=Class'NPAQ2Monsters.Q2DamTypeRipper'
	Mesh=VertMesh'NPAQ2Models.Q2RipperMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Ripper'
	LifeSpan=3.000000
}
