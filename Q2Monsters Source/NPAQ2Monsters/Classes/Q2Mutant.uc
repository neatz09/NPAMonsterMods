//==============================================================================
// Q2Mutant - Quake II "monster_mutant". See game/m_mutant.c.
// Claws left and right (10-14 damage each, repeated while in reach), or leaps
// at the target from a distance, hitting for 40-50 if it lands on it.
//==============================================================================
class Q2Mutant extends Q2Monster;

var bool bLeaping;               // in the air from JumpTakeoff
var bool bLeapHit;               // the leap already did its damage
var sound SwingSound, ClawSound, ClawSound2, ThudSound;
var sound StepSounds[3];

function RangedAttack(Actor A)
{
	local vector V;
	local float Dist;

	if ( bShotAnim )
		return;

	if ( InMeleeRange(A) )
	{
		StartAttack('AttackMelee');
		return;
	}

	// mutant_check_jump: about level with the target and not too close
	if ( Physics != PHYS_Walking )
		return;
	if ( Location.Z - CollisionHeight > A.Location.Z + 0.5 * A.CollisionHeight )
		return;
	if ( Location.Z + CollisionHeight < A.Location.Z - 0.5 * A.CollisionHeight )
		return;
	V = A.Location - Location;
	V.Z = 0;
	Dist = VSize(V);
	if ( Dist < Q2Scale * 100 || Dist > 700 || FRand() < 0.5 )
		return;

	StartAttack('AttackJump');
}

function bool ChainAttack(name Finished)
{
	switch ( Finished )
	{
		case 'AttackMelee':
			// mutant_check_refire: keep clawing while the target is in reach
			if ( Controller.Target != None && Pawn(Controller.Target) != None
				&& Pawn(Controller.Target).Health > 0 && InMeleeRange(Controller.Target) )
			{
				ChainAnim('AttackMelee');
				return true;
			}
			return false;
		case 'AttackJump':
		case 'AttackJumpAir':
			if ( Physics == PHYS_Falling )
				ChainAnim('AttackJumpAir');
			else
				ChainAnim('AttackJumpLand');
			return true;
	}
	return false;
}

// animation notifies
function Step()
{
	PlaySound(StepSounds[Rand(3)], SLOT_Misc, 0.5);
}

function HitLeft()
{
	PlaySound(SwingSound, SLOT_Misc);
	if ( Q2MeleeHit(10 + Rand(5), 10000) )
		PlaySound(ClawSound, SLOT_Interact);
}

function HitRight()
{
	PlaySound(SwingSound, SLOT_Misc);
	if ( Q2MeleeHit(10 + Rand(5), 10000) )
		PlaySound(ClawSound2, SLOT_Interact);
}

// mutant_jump_takeoff
function JumpTakeoff()
{
	local vector X, Y, Z;

	if ( Controller == None )
		return;
	PlaySound(ChallengeSound[0], SLOT_Talk);
	GetAxes(Rotation, X, Y, Z);
	Velocity = Q2Scale * 600 * X;
	Velocity.Z = Q2Scale * 250;
	SetPhysics(PHYS_Falling);
	bLeaping = true;
	bLeapHit = false;
	Enable('Bump');
}

// mutant_jump_touch
singular function Bump(Actor Other)
{
	if ( bLeaping && !bLeapHit && Health > 0 && Pawn(Other) != None
		&& VSize(Velocity) > Q2Scale * 400 )
	{
		bLeapHit = true;
		Other.TakeDamage(40 + Rand(11), self, Other.Location, Velocity * Mass / 10, class'MeleeDamage');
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
	Q2Center=12.000000
	SwingSound=Sound'NPAQ2Sounds.Q2.Q2MutantSwing'
	ClawSound=Sound'NPAQ2Sounds.Q2.Q2MutantHit1'
	ClawSound2=Sound'NPAQ2Sounds.Q2.Q2MutantHit2'
	ThudSound=Sound'NPAQ2Sounds.Q2.Q2MutantThud'
	StepSounds(0)=Sound'NPAQ2Sounds.Q2.Q2MutantStep1'
	StepSounds(1)=Sound'NPAQ2Sounds.Q2.Q2MutantStep2'
	StepSounds(2)=Sound'NPAQ2Sounds.Q2.Q2MutantStep3'
	bMeleeFighter=True
	MeleeRange=70.000000
	ScoringValue=8
	Health=300
	GroundSpeed=363.000000
	WaterSpeed=200.000000
	AirSpeed=363.000000
	Mass=300.000000
	CollisionRadius=44.000000
	CollisionHeight=57.600000
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2MutantPain1'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2MutantPain2'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2MutantPain1'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2MutantPain2'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2MutantDeath'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2MutantDeath'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2MutantDeath'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2MutantDeath'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2MutantSight'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2MutantSight'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2MutantSearch'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2MutantIdle'
	Mesh=VertMesh'NPAQ2Models.Q2MutantMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Mutant'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2MutantPain'
}
