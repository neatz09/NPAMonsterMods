//==============================================================================
// Q2Widow2 - Quake II: Ground Zero "monster_widow2", the Black Widow's second
// form. See m_rogue_widow2.cpp in the Quake II rerelease source. A heat beam
// (10 damage a frame), homing disruptor shots (20 damage), Stalkers, and a
// tongue that pulls the target in to be crunched (20-26 damage). Blows apart
// when she dies.
//==============================================================================
class Q2Widow2 extends Q2Monster;

var vector BeamOffset, TongueOffset, SpawnOffsets[2];
var vector DisruptSpot;
var float TongsReady;
var sound DisruptSound, TongueSound, StepSounds[3];

function RangedAttack(Actor A)
{
	local float Luck;

	if ( bShotAnim )
		return;
	if ( Controller.InLatentExecution(501) ) // LATENT_MOVETO
		return;

	Luck = FRand();
	// widow2_attack
	if ( Level.TimeSeconds >= TongsReady && TongueReaches(A) )
		StartAttack('AttackTongs');
	else if ( MinionSlotsLeft() >= 2 && Luck < 0.25 )
		StartAttack('AttackSpawn');
	else if ( Luck < 0.65 )
		StartAttack('AttackBeamStart');
	else
		StartAttack('AttackDisrupt');
}

function bool ChainAttack(name Finished)
{
	switch ( Finished )
	{
		case 'AttackBeamStart':
			ChainAnim('AttackBeam');
			return true;
		case 'AttackBeam':
			// widow2_reattack_beam
			if ( TargetStillValid() && FRand() < 0.5 )
				ChainAnim('AttackBeam');
			else
				ChainAnim('AttackBeamEnd');
			return true;
	}
	return false;
}

// widow2_tongue_attack_ok: within 256 Quake II units and nothing in the way
function bool TongueReaches(Actor A)
{
	local vector Start;

	if ( A == None )
		return false;
	Start = Q2Offset(TongueOffset);
	return VSize(A.Location - Start) < Q2Scale * 256 && FastTrace(A.Location, Start);
}

// Widow2Beam: an instant heat beam, 10 damage a frame
function FireBeam()
{
	local vector Start, Dir, End, HitLocation, HitNormal;
	local Actor Other;
	local ShockBeamEffect Beam;

	if ( Controller == None || Controller.Target == None )
		return;
	Start = Q2Offset(BeamOffset);
	Dir = Normal(TargetEyes() - Start);
	End = Start + 10000 * Dir;
	Other = Trace(HitLocation, HitNormal, End, Start, true);
	if ( Other == None )
	{
		HitLocation = End;
		HitNormal = -Dir;
	}
	else if ( !Other.bWorldGeometry && Other != self )
		Other.TakeDamage(10, self, HitLocation, 2000 * Dir, class'Q2DamTypeLaser');

	Beam = Spawn(class'SuperShockBeamEffect',,, Start, rotator(Dir));
	if ( Beam != None )
	{
		Beam.Instigator = None;
		Beam.LifeSpan = 0.15;
		Beam.AimAt(HitLocation, HitNormal);
	}
	if ( AmbientSound == None )
		PlaySound(FireSound, SLOT_Interact);
}

function SaveLoc()
{
	DisruptSpot = TargetEyes();
}

// WidowDisrupt: a tracker that homes in on the target if she can see it
function FireDisrupt()
{
	local vector Start;
	local Q2Tracker T;

	if ( Controller == None )
		return;
	PlaySound(DisruptSound, SLOT_Interact);
	Start = Q2Offset(BeamOffset);
	T = Spawn(class'Q2Tracker',,, Start, rotator(DisruptSpot - Start));
	if ( T != None && Controller.Target != None && Controller.LineOfSightTo(Controller.Target) )
		T.Seeking = Controller.Target;
}

// Widow2Tongue: 2 damage while the tongue reaches
function Tongue()
{
	local Actor T;

	if ( Controller == None )
		return;
	T = Controller.Target;
	if ( !TongueReaches(T) )
		return;
	PlaySound(TongueSound, SLOT_Interact);
	T.TakeDamage(2, self, T.Location, vect(0,0,0), class'MeleeDamage');
	DrawTongue(T);
}

// Widow2TonguePull: drag the target in
function TonguePull()
{
	local Pawn P;

	if ( Controller == None )
		return;
	P = Pawn(Controller.Target);
	if ( P == None || !TongueReaches(P) )
		return;
	if ( P.Physics == PHYS_Walking )
		P.SetPhysics(PHYS_Falling);
	P.Velocity += Q2Scale * 500 * Normal(Location - P.Location) + vect(0,0,80);
	DrawTongue(P);
}

// Widow2Crunch: the bite, with a toss
function Crunch()
{
	local Pawn P;

	if ( Controller == None )
		return;
	TonguePull();
	P = Pawn(Controller.Target);
	if ( P == None || VSize(P.Location - Location) > Q2Scale * 150 + CollisionRadius + P.CollisionRadius )
		return;
	P.TakeDamage(20 + Rand(7), self, P.Location, 50000 * Normal(P.Location - Location) + 30000 * vect(0,0,1), class'MeleeDamage');
	TongsReady = Level.TimeSeconds + 3;
}

function DrawTongue(Actor T)
{
	local vector Start;
	local ShockBeamEffect Beam;

	Start = Q2Offset(TongueOffset);
	Beam = Spawn(class'ShockBeamEffect',,, Start, rotator(T.Location - Start));
	if ( Beam != None )
	{
		Beam.Instigator = None;
		Beam.LifeSpan = 0.12;
		Beam.AimAt(T.Location, Normal(Start - T.Location));
	}
}

// widow2_ready_spawn
function SpawnMinions()
{
	if ( Controller == None )
		return;
	SpawnMinion(class'Q2Stalker', Q2Offset(SpawnOffsets[0]));
	SpawnMinion(class'Q2Stalker', Q2Offset(SpawnOffsets[1]));
}

function Step()
{
	PlaySound(StepSounds[Rand(3)], SLOT_Misc);
}

// WidowExplosion1-7: explosions over the body while she dies
simulated function DeathBlast()
{
	local vector V;

	V = Location + CollisionRadius * (2 * FRand() - 1) * vect(1,0,0)
		+ CollisionRadius * (2 * FRand() - 1) * vect(0,1,0)
		+ CollisionHeight * (2 * FRand() - 1) * vect(0,0,1);
	if ( EffectIsRelevant(V, false) )
		Spawn(class'NewExplosionA',,, V);
	PlaySound(Sound'NPAQ2Sounds.Q2.Q2RocketExplode', SLOT_Misc);
}

defaultproperties
{
	BeamOffset=(X=45.040001,Y=-59.020000,Z=92.239998)
	TongueOffset=(X=70.000000,Y=0.000000,Z=72.000000)
	SpawnOffsets(0)=(X=40.000000,Y=120.000000,Z=16.000000)
	SpawnOffsets(1)=(X=40.000000,Y=-120.000000,Z=16.000000)
	MuzzleOffset=(X=45.040001,Y=-59.020000,Z=92.239998)
	Q2Center=72.000000
	MaxMinions=3
	PainDebounce=5.000000
	BossExplodeDelay=4.400000
	FireSound=Sound'NPAQ2Sounds.Q2.Q2LaserFly'
	DisruptSound=Sound'NPAQ2Sounds.Q2.Q2DisruptorFire'
	TongueSound=Sound'NPAQ2Sounds.Q2.Q2BrainTentaclesBack'
	StepSounds(0)=Sound'NPAQ2Sounds.Q2.Q2WidowStep1'
	StepSounds(1)=Sound'NPAQ2Sounds.Q2.Q2WidowStep2'
	StepSounds(2)=Sound'NPAQ2Sounds.Q2.Q2WidowStep3'
	AmmunitionClass=Class'NPAQ2Monsters.Q2GreenBoltAmmo'
	bMeleeFighter=False
	bBoss=True
	ScoringValue=50
	Health=3800
	GroundSpeed=160.000000
	WaterSpeed=150.000000
	AirSpeed=160.000000
	Mass=2500.000000
	CollisionRadius=112.000000
	CollisionHeight=115.199997
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2Widow2Pain1'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2Widow2Pain2'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2Widow2Pain3'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2Widow2Pain1'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2WidowDeath'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2WidowDeath'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2WidowDeath'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2WidowDeath'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2HornetSearch'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2HornetSearch'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2WidowLaugh'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2HornetSearch'
	Mesh=VertMesh'NPAQ2Models.Q2Widow2Mesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Widow2'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2Widow2Pain'
}
