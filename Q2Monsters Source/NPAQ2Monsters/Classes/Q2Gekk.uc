//==============================================================================
// Q2Gekk - Quake II: The Reckoning "monster_gekk". See xatrix/m_xatrix_gekk.cpp
// in the Quake II rerelease source. Claws up close (5-10 damage a swipe), spits
// slime (5 damage) from a distance and leaps at the target, hitting for 10-20.
// Swims, and heals itself while it has nobody to fight.
//==============================================================================
class Q2Gekk extends Q2Monster;

var bool bLeaping;               // in the air from JumpTakeoff
var bool bLeapHit;               // the leap already did its damage
var float NextMeleeTime;         // a missed swipe holds the claws back
var Material PainSkin2;          // below a quarter health
var sound SwingSound, ClawSound, ClawSound2, ThudSound;
var sound StepSounds[3];

function RangedAttack(Actor A)
{
	local float Dist;

	if ( bShotAnim )
		return;
	if ( InMeleeRange(A) && Level.TimeSeconds >= NextMeleeTime )
	{
		// gekk_melee
		if ( Physics == PHYS_Swimming )
			StartAttack('AttackWater');
		else if ( FRand() > 0.66 )
			StartAttack('AttackClaw1');
		else
			StartAttack('AttackClaw2');
		return;
	}
	if ( Physics != PHYS_Walking )
		return;

	// gekk_attack: spit from afar, leap from closer in
	Dist = VSize(A.Location - Location);
	if ( Dist >= Q2Scale * 940 )
	{
		if ( FRand() > 0.5 )
			StartAttack('AttackSpit');
	}
	else if ( FRand() > 0.7 )
		StartAttack('AttackSpit');
	else if ( FRand() <= 0.7 && CanLeapAt(A) )
		StartAttack('AttackLeap');
}

// gekk_check_jump_close: not when the target stands far above us
function bool CanLeapAt(Actor A)
{
	local vector V;

	if ( Location.Z - CollisionHeight + Q2Scale * 125 < A.Location.Z - A.CollisionHeight )
		return false;
	V = A.Location - Location;
	V.Z = 0;
	return VSize(V) >= Q2Scale * 100;
}

function bool ChainAttack(name Finished)
{
	local Pawn P;

	switch ( Finished )
	{
		case 'AttackClaw1':
		case 'AttackClaw2':
			// gekk_check_refire: swap claws while the target is in reach
			P = Pawn(Controller.Target);
			if ( P != None && P.Health > 0 && InMeleeRange(P) && Level.TimeSeconds >= NextMeleeTime )
			{
				if ( Finished == 'AttackClaw1' )
					ChainAnim('AttackClaw2');
				else
					ChainAnim('AttackClaw1');
				return true;
			}
			return false;
		case 'AttackSpit':
			// reloogie
			if ( TargetStillValid() && FRand() > 0.7
				&& VSize(Controller.Target.Location - Location) <= Q2Scale * 440 )
			{
				ChainAnim('AttackSpit');
				return true;
			}
			return false;
		case 'AttackLeap':
		case 'AttackLeapAir':
			if ( Physics == PHYS_Falling )
				ChainAnim('AttackLeapAir');
			else
				ChainAnim('AttackLeapLand');
			return true;
	}
	return false;
}

function PlayTakeHit(vector HitLocation, int Damage, class<DamageType> DamageType)
{
	Super.PlayTakeHit(HitLocation, Damage, DamageType);
	if ( Health < default.Health / 4 )
		Skins[0] = PainSkin2;
}

// --- animation notifies ------------------------------------------------------

function Step()
{
	PlaySound(StepSounds[Rand(3)], SLOT_Misc, 0.5);
}

function Swipe(sound HitSnd)
{
	if ( Controller == None )
		return;
	if ( Q2MeleeHit(5 + Rand(6), 10000) )
		PlaySound(HitSnd, SLOT_Interact);
	else
	{
		PlaySound(SwingSound, SLOT_Interact);
		NextMeleeTime = Level.TimeSeconds + 1.5;
	}
}

function HitLeft()
{
	Swipe(ClawSound);
}

function HitRight()
{
	Swipe(ClawSound2);
}

function Bite()
{
	Q2MeleeHit(5, 0);
}

// loogie: straight at the target's eyes
function Loogie()
{
	if ( Controller == None || Controller.Target == None )
		return;
	PlaySound(SwingSound, SLOT_Interact);
	SpawnProjectileAtTarget(class'Q2Loogie', Q2Offset(MuzzleOffset));
}

// gekk_idle: heal 10-20 while idle
function Heal()
{
	if ( Health <= 0 || Health >= default.Health || FRand() > 0.75 )
		return;
	Health = Min(default.Health, Health + 10 + Rand(11));
	if ( Health >= default.Health / 2 )
		Skins[0] = default.Skins[0];
	else if ( Health >= default.Health / 4 )
		Skins[0] = PainSkin;
}

// gekk_jump_takeoff: mostly a short high hop, now and then a long one
function JumpTakeoff()
{
	local vector X, Y, Z;

	if ( Controller == None )
		return;
	PlaySound(ChallengeSound[0], SLOT_Talk);
	GetAxes(Rotation, X, Y, Z);
	if ( FRand() < 0.1 )
	{
		Velocity = Q2Scale * 700 * X;
		Velocity.Z = Q2Scale * 250;
	}
	else
	{
		Velocity = Q2Scale * 250 * X;
		Velocity.Z = Q2Scale * 400;
	}
	SetPhysics(PHYS_Falling);
	bLeaping = true;
	bLeapHit = false;
	Enable('Bump');
}

// gekk_jump_touch
singular function Bump(Actor Other)
{
	local int Damage;

	if ( bLeaping && !bLeapHit && Health > 0 && Pawn(Other) != None
		&& VSize(Velocity) > Q2Scale * 200 )
	{
		bLeapHit = true;
		Damage = 10 + Rand(11);
		Other.TakeDamage(Damage, self, Other.Location, Velocity * Mass / 10, class'MeleeDamage');
	}
	Super.Bump(Other);
}

event Landed(vector HitNormal)
{
	if ( bLeaping )
	{
		bLeaping = false;
		PlaySound(ThudSound, SLOT_Interact);
	}
	Super.Landed(HitNormal);
}

defaultproperties
{
	MuzzleOffset=(X=-18.000000,Y=-0.800000,Z=26.000000)
	Q2Center=0.000000
	PainSkin2=Texture'NPAQ2Textures.Skins.Q2GekkPain2'
	SwingSound=Sound'NPAQ2Sounds.Q2.Q2GekkSwing'
	ClawSound=Sound'NPAQ2Sounds.Q2.Q2GekkHit1'
	ClawSound2=Sound'NPAQ2Sounds.Q2.Q2GekkHit2'
	ThudSound=Sound'NPAQ2Sounds.Q2.Q2MutantThud'
	StepSounds(0)=Sound'NPAQ2Sounds.Q2.Q2GekkStep1'
	StepSounds(1)=Sound'NPAQ2Sounds.Q2.Q2GekkStep2'
	StepSounds(2)=Sound'NPAQ2Sounds.Q2.Q2GekkStep3'
	bMeleeFighter=True
	bCanSwim=True
	UnderWaterTime=-1.000000
	ScoringValue=5
	Health=125
	GroundSpeed=372.000000
	WaterSpeed=240.000000
	AirSpeed=372.000000
	Mass=300.000000
	CollisionRadius=28.799999
	CollisionHeight=38.400002
	SwimAnims(0)="Swim"
	SwimAnims(1)="Swim"
	SwimAnims(2)="Swim"
	SwimAnims(3)="Swim"
	IdleSwimAnim="Swim"
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2GekkPain1'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2GekkPain2'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2GekkPain1'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2GekkPain2'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2GekkDeath'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2GekkDeath'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2GekkDeath'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2GekkDeath'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2GekkSight'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2GekkSight'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2GekkIdle'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2GekkIdle'
	Mesh=VertMesh'NPAQ2Models.Q2GekkMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Gekk'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2GekkPain'
}
