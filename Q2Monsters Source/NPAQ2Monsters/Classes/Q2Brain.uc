//==============================================================================
// Q2Brain - Quake II "monster_brain". See game/m_brain.c.
// Melee only: two claw swipes (15-19 damage each) or a chest tentacle that
// hits for 10-14 and pulls the target in. The power screen is not ported.
//==============================================================================
class Q2Brain extends Q2Monster;

var sound SwingSound, HitSound1, HitSound2, ChestOpenSound, TentacleSound, TentacleBackSound;

function RangedAttack(Actor A)
{
	if ( bShotAnim )
		return;
	if ( !InMeleeRange(A) )
		return;

	// brain_melee
	if ( FRand() <= 0.5 )
		StartAttack('AttackClaw');
	else
		StartAttack('AttackTentacle');
}

// animation notifies
function SwingRight()
{
	PlaySound(SwingSound, SLOT_Misc);
}

function HitRight()
{
	if ( Q2MeleeHit(15 + Rand(5), 4000) )
		PlaySound(HitSound1, SLOT_Interact);
}

function SwingLeft()
{
	PlaySound(SwingSound, SLOT_Misc);
}

function HitLeft()
{
	if ( Q2MeleeHit(15 + Rand(5), 4000) )
		PlaySound(HitSound1, SLOT_Interact);
}

function ChestOpen()
{
	PlaySound(ChestOpenSound, SLOT_Misc);
}

// brain_tentacle_attack: the negative kick pulls the target in
function TentacleAttack()
{
	if ( Q2MeleeHit(10 + Rand(5), -60000) )
		PlaySound(HitSound2, SLOT_Interact);
	PlaySound(TentacleSound, SLOT_Misc);
}

function ChestClosed()
{
	PlaySound(TentacleBackSound, SLOT_Misc);
}

defaultproperties
{
	SwingSound=Sound'NPAQ2Sounds.Q2.Q2BrainSwing'
	HitSound1=Sound'NPAQ2Sounds.Q2.Q2BrainHit1'
	HitSound2=Sound'NPAQ2Sounds.Q2.Q2BrainHit2'
	ChestOpenSound=Sound'NPAQ2Sounds.Q2.Q2BrainChestOpen'
	TentacleSound=Sound'NPAQ2Sounds.Q2.Q2BrainTentacles'
	TentacleBackSound=Sound'NPAQ2Sounds.Q2.Q2BrainTentaclesBack'
	bMeleeFighter=True
	ScoringValue=8
	Health=300
	GroundSpeed=110.000000
	WaterSpeed=110.000000
	AirSpeed=110.000000
	Mass=400.000000
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2BrainPain1'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2BrainPain2'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2BrainPain1'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2BrainPain2'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2BrainDeath'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2BrainDeath'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2BrainDeath'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2BrainDeath'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2BrainSight'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2BrainSight'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2BrainSearch'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2BrainIdle1'
	Mesh=VertMesh'NPAQ2Models.Q2BrainMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Brain'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2BrainPain'
}
