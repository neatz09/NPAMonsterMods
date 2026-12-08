//==============================================================================
// Q2Icarus - Quake II "monster_hover" (the Icarus). See game/m_hover.c.
// Pairs of blaster shots (1 damage each), repeated while it can see the target.
//==============================================================================
class Q2Icarus extends Q2FlyingMonster;

function RangedAttack(Actor A)
{
	if ( bShotAnim )
		return;
	StartAttack('AttackStart');
}

function bool ChainAttack(name Finished)
{
	switch ( Finished )
	{
		case 'AttackStart':
			ChainAnim('Attack');
			return true;
		case 'Attack':
			// hover_reattack
			if ( TargetStillValid() && FRand() <= 0.6 )
				ChainAnim('Attack');
			else
				ChainAnim('AttackEnd');
			return true;
	}
	return false;
}

// animation notify
function FireBlaster()
{
	PlaySound(FireSound, SLOT_Interact);
	SpawnProjectileFrom(Q2Offset(MuzzleOffset));
}

defaultproperties
{
	MuzzleOffset=(X=32.500000,Y=-0.800000,Z=10.000000)
	FireSound=Sound'NPAQ2Sounds.Q2.Q2IcarusBlaster'
	AmbientSound=Sound'NPAQ2Sounds.Q2.Q2IcarusIdle'
	AmmunitionClass=Class'NPAQ2Monsters.Q2FastBlasterAmmo'
	bMeleeFighter=False
	ScoringValue=7
	Health=240
	GroundSpeed=220.000000
	WaterSpeed=220.000000
	AirSpeed=220.000000
	Mass=150.000000
	CollisionRadius=38.400002
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2IcarusPain1'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2IcarusPain2'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2IcarusPain1'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2IcarusPain2'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2IcarusDeath1'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2IcarusDeath2'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2IcarusDeath1'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2IcarusDeath2'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2IcarusSight'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2IcarusSight'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2IcarusSearch1'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2IcarusSearch2'
	Mesh=VertMesh'NPAQ2Models.Q2IcarusMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Icarus'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2IcarusPain'
}
