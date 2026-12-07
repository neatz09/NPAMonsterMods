//==============================================================================
// Q2Berserker - Quake II "monster_berserk". See game/m_berserk.c.
// Melee only: a fast spike (15-20 damage) or a slow club (5-10 damage).
//==============================================================================
class Q2Berserker extends Q2Monster;

var sound HitWallSound;

function RangedAttack(Actor A)
{
	if ( bShotAnim )
		return;
	if ( !InMeleeRange(A) )
		return;

	// berserk_melee: spike or club, 50/50
	if ( FRand() < 0.5 )
		StartAttack('AttackSpike');
	else
		StartAttack('AttackClub');
}

// animation notifies
function Swing()
{
	PlaySound(FireSound, SLOT_Interact);
}

function SpikeHit()
{
	if ( Q2MeleeHit(15 + Rand(6), 40000) )
		PlaySound(HitWallSound, SLOT_Misc);
}

function ClubHit()
{
	if ( Q2MeleeHit(5 + Rand(6), 40000) )
		PlaySound(HitWallSound, SLOT_Misc);
}

defaultproperties
{
	FireSound=Sound'NPAQ2Monsters.Q2.Q2BerserkerPunch'
	HitWallSound=Sound'NPAQ2Monsters.Q2.Q2BerserkerHit'
	bMeleeFighter=True
	MeleeRange=75.000000
	ScoringValue=7
	Health=240
	GroundSpeed=307.000000
	WaterSpeed=200.000000
	AirSpeed=307.000000
	Mass=250.000000
	HitSound(0)=Sound'NPAQ2Monsters.Q2.Q2BerserkerPain'
	HitSound(1)=Sound'NPAQ2Monsters.Q2.Q2BerserkerPain'
	HitSound(2)=Sound'NPAQ2Monsters.Q2.Q2BerserkerPain'
	HitSound(3)=Sound'NPAQ2Monsters.Q2.Q2BerserkerPain'
	DeathSound(0)=Sound'NPAQ2Monsters.Q2.Q2BerserkerDeath'
	DeathSound(1)=Sound'NPAQ2Monsters.Q2.Q2BerserkerDeath'
	DeathSound(2)=Sound'NPAQ2Monsters.Q2.Q2BerserkerDeath'
	DeathSound(3)=Sound'NPAQ2Monsters.Q2.Q2BerserkerDeath'
	ChallengeSound(0)=Sound'NPAQ2Monsters.Q2.Q2BerserkerSight'
	ChallengeSound(1)=Sound'NPAQ2Monsters.Q2.Q2BerserkerSight'
	ChallengeSound(2)=Sound'NPAQ2Monsters.Q2.Q2BerserkerSearch'
	ChallengeSound(3)=Sound'NPAQ2Monsters.Q2.Q2BerserkerIdle'
	Mesh=VertMesh'NPAQ2Monsters.Q2BerserkerMesh'
	Skins(0)=Texture'NPAQ2Monsters.Skins.Q2Berserker'
	PainSkin=Texture'NPAQ2Monsters.Skins.Q2BerserkerPain'
}
