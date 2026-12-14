//==============================================================================
// Q2Daedalus - Quake II: Ground Zero "monster_daedalus", the red Icarus. See
// m_hover.cpp in the Quake II rerelease source. Tougher, with a 100-cell power
// screen in front, and fires green blaster2 bolts.
//==============================================================================
class Q2Daedalus extends Q2Icarus;

function FireBlaster()
{
	if ( Controller == None )
		return;
	PlaySound(FireSound, SLOT_Interact);
	FireBolt(class'Q2GreenBolt', Q2Offset(MuzzleOffset), 1, Q2Scale * 1000);
}

defaultproperties
{
	PowerArmor=100
	bPowerScreen=True
	FireSound=Sound'NPAQ2Sounds.Q2.Q2DaedalusBlaster'
	AmbientSound=Sound'NPAQ2Sounds.Q2.Q2DaedalusIdle'
	AmmunitionClass=Class'NPAQ2Monsters.Q2GreenBoltAmmo'
	ScoringValue=9
	Health=450
	Mass=225.000000
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2DaedalusPain1'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2DaedalusPain2'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2DaedalusPain1'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2DaedalusPain2'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2DaedalusDeath1'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2DaedalusDeath2'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2DaedalusDeath1'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2DaedalusDeath2'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2DaedalusSight'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2DaedalusSight'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2DaedalusSearch1'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2DaedalusSearch2'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Daedalus'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2DaedalusPain'
}
