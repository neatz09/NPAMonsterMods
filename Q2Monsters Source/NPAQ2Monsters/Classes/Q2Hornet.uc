//==============================================================================
// Q2Hornet - Quake II "monster_boss2" (the Hornet). See game/m_boss2.c.
// A flying boss: twin chainguns (6 damage a bullet) that keep firing while the
// target is in front, or four rockets at once (50 damage each).
//==============================================================================
class Q2Hornet extends Q2FlyingMonster;

var vector MuzzleOffset2;
var vector RocketOffsets[4];

function RangedAttack(Actor A)
{
	if ( bShotAnim )
		return;

	// boss2_attack
	if ( VSize(A.Location - Location) <= Q2Scale * 125 || FRand() <= 0.6 )
		StartAttack('AttackChainStart');
	else
		StartAttack('AttackRocket');
}

function bool ChainAttack(name Finished)
{
	switch ( Finished )
	{
		case 'AttackChainStart':
			ChainAnim('AttackChain');
			return true;
		case 'AttackChain':
			// boss2_reattack_mg
			if ( TargetStillValid() && (vector(Rotation) dot Normal(Controller.Target.Location - Location)) > 0.3
				&& FRand() <= 0.7 )
				ChainAnim('AttackChain');
			else
				ChainAnim('AttackChainEnd');
			return true;
	}
	return false;
}

// animation notifies

// Boss2MachineGun: both guns every frame
function FireChain()
{
	if ( Controller == None )
		return;
	PlaySound(FireSound, SLOT_Interact);
	FireBullets(Q2Offset(MuzzleOffset), 6, 1, 300, 500, 400, class'Q2DamTypeBullet');
	FireBullets(Q2Offset(MuzzleOffset2), 6, 1, 300, 500, 400, class'Q2DamTypeBullet');
}

// Boss2Rocket: all four at once
function FireRockets()
{
	local int i;

	if ( Controller == None )
		return;
	PlaySound(Sound'NPAQ2Sounds.Q2.Q2TankRocket', SLOT_Interact);
	for ( i = 0; i < 4; i++ )
		SpawnProjectileAtTarget(class'Q2Rocket', Q2Offset(RocketOffsets[i]));
}

defaultproperties
{
	MuzzleOffset=(X=32.000000,Y=-40.000000,Z=70.000000)
	MuzzleOffset2=(X=32.000000,Y=40.000000,Z=70.000000)
	RocketOffsets(0)=(X=22.000000,Y=16.000000,Z=10.000000)
	RocketOffsets(1)=(X=22.000000,Y=8.000000,Z=10.000000)
	RocketOffsets(2)=(X=22.000000,Y=-8.000000,Z=10.000000)
	RocketOffsets(3)=(X=22.000000,Y=-16.000000,Z=10.000000)
	Q2Center=40.000000
	BossExplodeDelay=4.900000
	FireSound=Sound'NPAQ2Sounds.Q2.Q2TankChain2'
	AmbientSound=Sound'NPAQ2Sounds.Q2.Q2HornetEngine'
	AmmunitionClass=Class'NPAQ2Monsters.Q2RocketAmmo'
	bMeleeFighter=False
	bBoss=True
	ScoringValue=30
	Health=2000
	GroundSpeed=128.000000
	WaterSpeed=128.000000
	AirSpeed=128.000000
	Mass=1000.000000
	CollisionRadius=72.000000
	CollisionHeight=64.000000
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2HornetPain1'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2HornetPain2'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2HornetPain3'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2HornetPain1'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2HornetDeath'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2HornetDeath'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2HornetDeath'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2HornetDeath'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2HornetSearch'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2HornetSearch'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2HornetSearch'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2HornetSearch'
	Mesh=VertMesh'NPAQ2Models.Q2HornetMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Hornet'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2HornetPain'
}
