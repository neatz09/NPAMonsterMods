//==============================================================================
// Q2SoldierLaser - Quake II: The Reckoning "monster_soldier_lasergun": holds a
// laser beam on the target (1 damage a tenth of a second).
//==============================================================================
class Q2SoldierLaser extends Q2SoldierX;

defaultproperties
{
	WeaponKind=5
	ScoringValue=4
	Health=70
	FireSound=Sound'NPAQ2Sounds.Q2.Q2SoldierMachinegun'
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2SoldierPain3'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2SoldierPain3'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2SoldierPain3'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2SoldierPain3'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2SoldierDeath3'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2SoldierDeath3'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2SoldierDeath3'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2SoldierDeath3'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2SoldierLaser'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2SoldierLaserPain'
}
