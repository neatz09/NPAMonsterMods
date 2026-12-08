//==============================================================================
// Q2GreenBolt - Ground Zero's blaster2 bolt (monster_fire_blaster2): a green
// blaster bolt. 5 damage at 800 Quake II units a second; monsters that fire it
// harder or faster set that with FireBolt().
//==============================================================================
class Q2GreenBolt extends Q2BlasterBolt;

simulated function Explode(vector HitLocation, vector HitNormal)
{
	if ( EffectIsRelevant(Location, false) )
		Spawn(class'LinkProjSparks',,, HitLocation, rotator(HitNormal));
	PlaySound(Sound'NPAQ2Sounds.Q2.Q2LaserHit');
	Destroy();
}

defaultproperties
{
	Speed=1280.000000
	MaxSpeed=1280.000000
	Damage=5.000000
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2LaserGreen'
}
