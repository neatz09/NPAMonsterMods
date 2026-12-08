//==============================================================================
// Q2SoldierRipper - Quake II: The Reckoning "monster_soldier_ripper": ion
// ripper boomerangs (5 damage) that bounce off walls.
//==============================================================================
class Q2SoldierRipper extends Q2SoldierX;

defaultproperties
{
	WeaponKind=3
	ScoringValue=3
	Health=50
	FireSound=Sound'NPAQ2Sounds.Q2.Q2RipperFire'
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2SoldierPain2'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2SoldierPain2'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2SoldierPain2'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2SoldierPain2'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2SoldierDeath2'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2SoldierDeath2'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2SoldierDeath2'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2SoldierDeath2'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2SoldierRipper'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2SoldierRipperPain'
}
