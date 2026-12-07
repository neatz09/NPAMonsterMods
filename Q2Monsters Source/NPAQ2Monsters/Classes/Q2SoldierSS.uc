//==============================================================================
// Q2SoldierSS - Quake II "monster_soldier_ss" (machinegun).
//==============================================================================
class Q2SoldierSS extends Q2Soldier;

defaultproperties
{
	WeaponKind=2
	ScoringValue=3
	Health=40
	FireSound=Sound'NPAQ2Monsters.Q2.Q2SoldierMachinegun'
	HitSound(0)=Sound'NPAQ2Monsters.Q2.Q2SoldierPain3'
	HitSound(1)=Sound'NPAQ2Monsters.Q2.Q2SoldierPain3'
	HitSound(2)=Sound'NPAQ2Monsters.Q2.Q2SoldierPain3'
	HitSound(3)=Sound'NPAQ2Monsters.Q2.Q2SoldierPain3'
	DeathSound(0)=Sound'NPAQ2Monsters.Q2.Q2SoldierDeath3'
	DeathSound(1)=Sound'NPAQ2Monsters.Q2.Q2SoldierDeath3'
	DeathSound(2)=Sound'NPAQ2Monsters.Q2.Q2SoldierDeath3'
	DeathSound(3)=Sound'NPAQ2Monsters.Q2.Q2SoldierDeath3'
	Skins(0)=Texture'NPAQ2Monsters.Skins.Q2SoldierSS'
	PainSkin=Texture'NPAQ2Monsters.Skins.Q2SoldierSSPain'
}
