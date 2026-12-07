//==============================================================================
// Q2SoldierLight - Quake II "monster_soldier_light" (blaster).
//==============================================================================
class Q2SoldierLight extends Q2Soldier;

defaultproperties
{
	WeaponKind=0
	ScoringValue=1
	Health=20
	FireSound=Sound'NPAQ2Monsters.Q2.Q2SoldierBlaster'
	AmmunitionClass=Class'NPAQ2Monsters.Q2BlasterAmmo'
	HitSound(0)=Sound'NPAQ2Monsters.Q2.Q2SoldierPain2'
	HitSound(1)=Sound'NPAQ2Monsters.Q2.Q2SoldierPain2'
	HitSound(2)=Sound'NPAQ2Monsters.Q2.Q2SoldierPain2'
	HitSound(3)=Sound'NPAQ2Monsters.Q2.Q2SoldierPain2'
	DeathSound(0)=Sound'NPAQ2Monsters.Q2.Q2SoldierDeath2'
	DeathSound(1)=Sound'NPAQ2Monsters.Q2.Q2SoldierDeath2'
	DeathSound(2)=Sound'NPAQ2Monsters.Q2.Q2SoldierDeath2'
	DeathSound(3)=Sound'NPAQ2Monsters.Q2.Q2SoldierDeath2'
	Skins(0)=Texture'NPAQ2Monsters.Skins.Q2SoldierLight'
	PainSkin=Texture'NPAQ2Monsters.Skins.Q2SoldierLightPain'
}
