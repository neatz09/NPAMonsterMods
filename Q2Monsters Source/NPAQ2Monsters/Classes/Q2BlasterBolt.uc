//==============================================================================
// Q2BlasterBolt - monster_fire_blaster: 5 damage at 600 Quake II units/s.
//==============================================================================
class Q2BlasterBolt extends KrallBolt;

simulated function Explode(vector HitLocation, vector HitNormal)
{
	if ( EffectIsRelevant(Location, false) )
		Spawn(class'LinkProjSparksYellow',,, HitLocation, rotator(HitNormal));
	PlaySound(Sound'NPAQ2Monsters.Q2.Q2LaserHit');
	Destroy();
}

defaultproperties
{
	Speed=960.000000
	MaxSpeed=960.000000
	Damage=5.000000
	MomentumTransfer=5000.000000
	MyDamageType=Class'NPAQ2Monsters.Q2DamTypeBlaster'
	DrawType=DT_Mesh
	Mesh=VertMesh'NPAQ2Monsters.Q2LaserMesh'
	Skins(0)=Texture'NPAQ2Monsters.Skins.Q2Laser'
	Style=STY_Normal
	bUnlit=True
	DrawScale3D=(X=1.000000,Y=1.000000,Z=1.000000)
	PrePivot=(X=0.000000)
	AmbientSound=Sound'NPAQ2Monsters.Q2.Q2LaserFly'
	LifeSpan=10.000000
}
