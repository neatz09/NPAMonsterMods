//==============================================================================
// Q2Jorg - Quake II "monster_jorg" (final boss, first stage). See
// game/m_boss31.c. The Makron rides the Jorg mech, which fires its twin
// chainguns (6 damage a bullet) for as long as it can see the target, or a
// BFG ball. When it dies the mech blows apart and the Makron jumps out.
// The mesh holds both models: the mech on skin 0, the Makron on skin 1.
//==============================================================================
class Q2Jorg extends Q2Monster;

var vector MuzzleOffset2, BFGOffset;
var Material RiderPainSkin;
var sound AttackSound, BFGSound, GunLoopSound, StepSounds[2];

function RangedAttack(Actor A)
{
	if ( bShotAnim )
		return;
	if ( Controller.InLatentExecution(501) ) // LATENT_MOVETO
		return;

	// jorg_attack
	if ( FRand() <= 0.75 )
	{
		PlaySound(AttackSound, SLOT_Talk);
		AmbientSound = GunLoopSound;
		StartAttack('AttackChainStart');
	}
	else
	{
		PlaySound(BFGSound, SLOT_Talk);
		StartAttack('AttackBFG');
	}
}

function bool ChainAttack(name Finished)
{
	switch ( Finished )
	{
		case 'AttackChainStart':
			ChainAnim('AttackChain');
			return true;
		case 'AttackChain':
			// jorg_reattack1
			if ( TargetStillValid() && FRand() < 0.9 )
				ChainAnim('AttackChain');
			else
			{
				AmbientSound = None;
				ChainAnim('AttackChainEnd');
			}
			return true;
	}
	return false;
}

function PlayTakeHit(vector HitLocation, int Damage, class<DamageType> DamageType)
{
	if ( RiderPainSkin != None && Health < default.Health / 2 )
		Skins[1] = RiderPainSkin;
	// jorg_pain: small hits rarely make it flinch, and never mid-attack
	if ( bShotAnim || (Damage <= 40 && FRand() <= 0.6) )
	{
		if ( PainSkin != None && Health < default.Health / 2 )
			Skins[0] = PainSkin;
		return;
	}
	AmbientSound = None;
	Super.PlayTakeHit(HitLocation, Damage, DamageType);
}

// animation notifies

// jorg_firebullet: both guns every frame
function FireChain()
{
	if ( Controller == None )
		return;
	PlaySound(FireSound, SLOT_Interact);
	FireBullets(Q2Offset(MuzzleOffset), 6, 1, 300, 500, 400, class'Q2DamTypeBullet');
	FireBullets(Q2Offset(MuzzleOffset2), 6, 1, 300, 500, 400, class'Q2DamTypeBullet');
}

function FireBFG()
{
	if ( Controller == None )
		return;
	PlaySound(BFGSound, SLOT_Interact);
	SpawnProjectileAtTarget(class'Q2BFGBall', Q2Offset(BFGOffset));
}

function StepLeft()
{
	PlaySound(StepSounds[0], SLOT_Misc);
}

function StepRight()
{
	PlaySound(StepSounds[1], SLOT_Misc);
}

// The Makron leaves the mech near the end of its death animation (MakronToss);
// a spawner does it, so it happens even if the mech was blown to bits.
function Died(Controller Killer, class<DamageType> DamageType, vector HitLocation)
{
	local Q2MakronSpawner S;
	local vector SpawnLoc;

	if ( Role == ROLE_Authority && Health <= 0 && !bDeleteMe )
	{
		SpawnLoc = Location;
		SpawnLoc.Z += class'Q2Makron'.default.CollisionHeight - CollisionHeight + 8;
		S = Spawn(class'Q2MakronSpawner',,, SpawnLoc, Rotation);
		if ( S != None )
		{
			S.Wreck = self;
			if ( Killer != None )
				S.Victim = Killer.Pawn;
		}
	}
	AmbientSound = None;
	Super.Died(Killer, DamageType, HitLocation);
}

defaultproperties
{
	MuzzleOffset=(X=78.500000,Y=-47.099998,Z=96.000000)
	MuzzleOffset2=(X=78.500000,Y=46.700001,Z=96.000000)
	BFGOffset=(X=6.300000,Y=-9.000000,Z=111.199997)
	Q2Center=70.000000
	BossExplodeDelay=5.000000
	FireSound=Sound'NPAQ2Sounds.Q2.Q2JorgFire'
	AttackSound=Sound'NPAQ2Sounds.Q2.Q2JorgAttack1'
	BFGSound=Sound'NPAQ2Sounds.Q2.Q2JorgAttack2'
	GunLoopSound=Sound'NPAQ2Sounds.Q2.Q2JorgGunLoop'
	StepSounds(0)=Sound'NPAQ2Sounds.Q2.Q2JorgStep1'
	StepSounds(1)=Sound'NPAQ2Sounds.Q2.Q2JorgStep2'
	AmmunitionClass=Class'NPAQ2Monsters.Q2BulletAmmo'
	bMeleeFighter=False
	bBoss=True
	ScoringValue=40
	Health=3000
	GroundSpeed=122.000000
	WaterSpeed=100.000000
	AirSpeed=122.000000
	Mass=1000.000000
	CollisionRadius=88.000000
	CollisionHeight=112.000000
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2JorgPain1'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2JorgPain2'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2JorgPain3'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2JorgPain1'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2JorgDeath'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2JorgDeath'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2JorgDeath'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2JorgDeath'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2JorgSearch1'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2JorgSearch2'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2JorgSearch3'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2JorgIdle'
	Mesh=VertMesh'NPAQ2Models.Q2JorgMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Jorg'
	Skins(1)=Texture'NPAQ2Textures.Skins.Q2Makron'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2JorgPain'
	RiderPainSkin=Texture'NPAQ2Textures.Skins.Q2MakronPain'
}
