//==============================================================================
// Q2Widow - Quake II: Ground Zero "monster_widow", the Black Widow's first
// form (final boss). See m_rogue_widow.cpp in the Quake II rerelease source.
// Sweeps green blaster bolts (10 damage), fires a railgun (50 damage), kicks
// (50-56 damage) and calls in Stalkers. When she dies her second form
// (Q2Widow2) rises from the wreck.
//==============================================================================
class Q2Widow extends Q2Monster;

var vector RailOffset, KickOffset, SpawnOffsets[2];
var vector RailSpot;
var int SweepIndex;
var sound RailChargeSound, LaughSound, StepSounds[3];

function RangedAttack(Actor A)
{
	local float Luck;

	if ( bShotAnim )
		return;
	if ( Controller.InLatentExecution(501) ) // LATENT_MOVETO
		return;

	Luck = FRand();
	// widow_attack
	if ( VSize(A.Location - Location) < Q2Scale * 70 + CollisionRadius + A.CollisionRadius )
		StartAttack('AttackKick');
	else if ( MinionSlotsLeft() >= 2 && Luck < 0.3 )
		StartAttack('AttackSpawn');
	else if ( Luck < 0.6 )
	{
		SweepIndex = 0;
		StartAttack('AttackBlasterStart');
	}
	else if ( Luck < 0.75 )
		StartAttack('AttackRun');
	else
		StartAttack('AttackRailStart');
}

function bool ChainAttack(name Finished)
{
	switch ( Finished )
	{
		case 'AttackBlasterStart':
			ChainAnim('AttackBlaster');
			return true;
		case 'AttackBlaster':
			ChainAnim('AttackBlasterEnd');
			return true;
		case 'AttackRailStart':
			PlaySound(RailChargeSound, SLOT_Misc);
			ChainAnim('AttackRail');
			return true;
	}
	return false;
}

// WidowBlaster: the sweep turns from one side of the target to the other
function FireBlaster()
{
	local vector Start;
	local rotator R;

	if ( Controller == None || Controller.Target == None )
		return;
	PlaySound(FireSound, SLOT_Interact);
	Start = Q2Offset(MuzzleOffset);
	R = rotator(TargetEyes() - Start);
	if ( AttackAnim == 'AttackBlaster' )
		R.Yaw += (SweepIndex++ - 8) * 300;
	else
		R.Yaw += Rand(1200) - 600;
	SpawnBolt(Start, R);
}

function SpawnBolt(vector Start, rotator R)
{
	local Projectile P;

	P = Spawn(class'Q2GreenBolt',,, Start, R);
	if ( P != None )
	{
		P.Damage = 10;
		P.Speed = Q2Scale * 1000;
		P.MaxSpeed = P.Speed;
		P.Velocity = P.Speed * vector(R);
	}
}

function SaveLoc()
{
	RailSpot = TargetEyes();
}

function FireRail()
{
	if ( Controller == None )
		return;
	PlaySound(Sound'NPAQ2Sounds.Q2.Q2RailFire', SLOT_Interact);
	FireRailAt(Q2Offset(RailOffset), RailSpot, 50);
}

// widow_attack_kick
function Kick()
{
	local Pawn P;

	if ( Controller == None )
		return;
	P = Pawn(Controller.Target);
	if ( P == None || VSize(P.Location - Location) > Q2Scale * 100 + CollisionRadius + P.CollisionRadius )
		return;
	P.TakeDamage(50 + Rand(7), self, P.Location, 60000 * Normal(P.Location - Location) + 40000 * vect(0,0,1), class'MeleeDamage');
	PlaySound(Sound'NPAQ2Sounds.Q2.Q2TankThud', SLOT_Interact);
}

// widow_ready_spawn: two Stalkers at her sides
function SpawnMinions()
{
	if ( Controller == None )
		return;
	PlaySound(LaughSound, SLOT_Talk);
	SpawnMinion(class'Q2Stalker', Q2Offset(SpawnOffsets[0]));
	SpawnMinion(class'Q2Stalker', Q2Offset(SpawnOffsets[1]));
}

function Step()
{
	PlaySound(StepSounds[Rand(3)], SLOT_Misc);
}

// the second form rises once the death animation has played
function Died(Controller Killer, class<DamageType> DamageType, vector HitLocation)
{
	local Q2Widow2Spawner S;
	local vector V;

	if ( Health <= 0 && Role == ROLE_Authority && Level.Game != None )
	{
		V = Location;
		S = Spawn(class'Q2Widow2Spawner',,, V, Rotation);
		if ( S != None )
		{
			S.Wreck = self;
			if ( Killer != None )
				S.Victim = Killer.Pawn;
		}
	}
	Super.Died(Killer, DamageType, HitLocation);
}

defaultproperties
{
	RailOffset=(X=62.000000,Y=-20.000000,Z=84.000000)
	SpawnOffsets(0)=(X=30.000000,Y=100.000000,Z=16.000000)
	SpawnOffsets(1)=(X=30.000000,Y=-100.000000,Z=16.000000)
	MuzzleOffset=(X=56.000000,Y=32.000000,Z=32.000000)
	Q2Center=72.000000
	MaxMinions=3
	PainDebounce=5.000000
	RailChargeSound=Sound'NPAQ2Sounds.Q2.Q2GladiatorCharge'
	LaughSound=Sound'NPAQ2Sounds.Q2.Q2WidowLaugh'
	StepSounds(0)=Sound'NPAQ2Sounds.Q2.Q2WidowStep1'
	StepSounds(1)=Sound'NPAQ2Sounds.Q2.Q2WidowStep2'
	StepSounds(2)=Sound'NPAQ2Sounds.Q2.Q2WidowStep3'
	FireSound=Sound'NPAQ2Sounds.Q2.Q2SoldierBlaster'
	AmmunitionClass=Class'NPAQ2Monsters.Q2GreenBoltAmmo'
	bMeleeFighter=False
	bBoss=True
	ScoringValue=40
	Health=3000
	GroundSpeed=200.000000
	WaterSpeed=150.000000
	AirSpeed=200.000000
	Mass=1500.000000
	CollisionRadius=64.000000
	CollisionHeight=115.199997
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2WidowPain1'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2WidowPain2'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2WidowPain3'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2WidowPain1'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2WidowDeath'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2WidowDeath'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2WidowDeath'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2WidowDeath'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2WidowLaugh'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2WidowLaugh'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2WidowLaugh'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2WidowLaugh'
	Mesh=VertMesh'NPAQ2Models.Q2WidowMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Widow'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2WidowPain'
}
