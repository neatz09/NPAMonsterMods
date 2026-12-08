//==============================================================================
// Q2Monster
// Base class for the Quake II monsters. Ported from the GPL Quake II game
// source (game/m_*.c); the models, skins and sounds are imported from the
// player's own Quake II install by Tools/q2monsters_assets.py.
//
// Quake II units are scaled by Q2Scale (1.6, the map converter's default).
// Muzzle offsets are given in Quake II units relative to the Quake II origin,
// which is Q2Center units below the centre of the collision cylinder (the
// centre of the monster's Quake II bounding box).
//
// Quake II chains attack animations (start, loop, end). Subclasses do the same
// by overriding ChainAttack(), which runs when an attack animation ends.
//==============================================================================
class Q2Monster extends Monster
	abstract;

const Q2Scale = 1.6;

var Material PainSkin;           // skin used once health drops below half
var float PainDebounce;          // minimum seconds between pain animations
var float NextPainTime;
var vector MuzzleOffset;         // Quake II flash offset (forward, right, up)
var sound IdleSound, SearchSound;
var float Q2Center;              // Quake II z of the bounding box centre
var float BossExplodeDelay;      // bosses: seconds from death to BossExplode
var name AttackAnim;             // the attack animation now playing
var int PowerArmor;              // power armor cells (mission-pack monsters)
var bool bPowerScreen;           // a power screen (front only) rather than a shield
var array<Pawn> Minions;         // monsters this one has called in
var int MaxMinions;              // how many of them may be alive at once

// --- helpers -----------------------------------------------------------------

// World position of a Quake II offset from this monster's Quake II origin.
function vector Q2Offset(vector Off)
{
	local vector X, Y, Z;

	GetAxes(Rotation, X, Y, Z);
	return Location + Q2Scale * (Off.X * X + Off.Y * Y + (Off.Z - Q2Center) * Z);
}

function vector GetFireStart(vector X, vector Y, vector Z)
{
	return Q2Offset(MuzzleOffset);
}

function InitFireProperties()
{
	if ( SavedFireProperties.bInitialized || MyAmmo == None )
		return;

	SavedFireProperties.AmmoClass = MyAmmo.Class;
	SavedFireProperties.ProjectileClass = MyAmmo.ProjectileClass;
	SavedFireProperties.WarnTargetPct = MyAmmo.WarnTargetPct;
	SavedFireProperties.MaxRange = MyAmmo.MaxRange;
	SavedFireProperties.bTossed = MyAmmo.bTossed;
	SavedFireProperties.bTrySplash = MyAmmo.bTrySplash;
	SavedFireProperties.bLeadTarget = MyAmmo.bLeadTarget;
	SavedFireProperties.bInstantHit = MyAmmo.bInstantHit;
	SavedFireProperties.bInitialized = true;
}

function rotator AimFrom(vector Start)
{
	InitFireProperties();
	if ( Controller == None )
		return Rotation;
	return Controller.AdjustAim(SavedFireProperties, Start, 600);
}

// monster_fire_bullet / monster_fire_shotgun: Count traces spread over
// +/-HSpread and +/-VSpread Quake II units at a distance of 8192.
function FireBullets(vector Start, int Damage, int Count, float HSpread, float VSpread, float Kick, class<DamageType> DamType)
{
	FireBulletsDir(Start, AimFrom(Start), Damage, Count, HSpread, VSpread, Kick, DamType);
}

function FireBulletsDir(vector Start, rotator Aim, int Damage, int Count, float HSpread, float VSpread, float Kick, class<DamageType> DamType)
{
	local vector X, Y, Z, Dir, End, HitLocation, HitNormal;
	local Actor Other;
	local int i;

	GetAxes(Aim, X, Y, Z);

	for ( i = 0; i < Count; i++ )
	{
		Dir = Normal(8192 * X + (2 * FRand() - 1) * HSpread * Y + (2 * FRand() - 1) * VSpread * Z);
		End = Start + 10000 * Dir;
		Other = Trace(HitLocation, HitNormal, End, Start, true);
		if ( Other == None || Other == self )
			continue;

		if ( Other.bWorldGeometry || Mover(Other) != None )
		{
			if ( EffectIsRelevant(HitLocation, false) )
				Spawn(class'WallSparks',,, HitLocation + 2 * HitNormal, rotator(HitNormal));
		}
		if ( !Other.bWorldGeometry )
			Other.TakeDamage(Damage, self, HitLocation, Kick * Dir, DamType);
	}
}

function SpawnProjectileFrom(vector Start)
{
	if ( Controller == None || MyAmmo == None || MyAmmo.ProjectileClass == None )
		return;
	Spawn(MyAmmo.ProjectileClass,,, Start, AimFrom(Start));
}

// For monsters with more than one projectile weapon.
function SpawnProjectileClass(class<Projectile> ProjClass, vector Start)
{
	if ( Controller == None || ProjClass == None )
		return;
	Spawn(ProjClass,,, Start, AimFrom(Start));
}

// monster_fire_railgun: an instant beam from Start through Spot.
function FireRailAt(vector Start, vector Spot, int Damage)
{
	local vector Dir, End, HitLocation, HitNormal;
	local Actor Other;
	local ShockBeamEffect Beam;

	Dir = Normal(Spot - Start);
	End = Start + 10000 * Dir;
	Other = Trace(HitLocation, HitNormal, End, Start, true);
	if ( Other == None )
	{
		HitLocation = End;
		HitNormal = -Dir;
	}
	else if ( !Other.bWorldGeometry && Other != self )
		Other.TakeDamage(Damage, self, HitLocation, 10000 * Dir, class'Q2DamTypeRail');

	Beam = Spawn(class'ShockBeamEffect',,, Start, rotator(Dir));
	if ( Beam != None )
	{
		Beam.Instigator = None;   // start the beam at the muzzle, not at the eyes
		Beam.AimAt(HitLocation, HitNormal);
	}
}

// Where the target's eyes are (Quake II aims at origin + viewheight).
function vector TargetEyes()
{
	local Actor T;

	if ( Controller == None || Controller.Target == None )
		return Location + 1000 * vector(Rotation);
	T = Controller.Target;
	if ( Pawn(T) != None )
		return T.Location + Pawn(T).BaseEyeHeight * vect(0,0,1);
	return T.Location;
}

// Fire a projectile from Start straight at the target's eyes (Quake II's
// boss rockets and BFG do not lead the target).
function SpawnProjectileAtTarget(class<Projectile> ProjClass, vector Start)
{
	if ( Controller == None || ProjClass == None )
		return;
	Spawn(ProjClass,,, Start, rotator(TargetEyes() - Start));
}

// Bosses blow apart (BossExplode) when their death animation ends, after
// BossExplodeDelay seconds; a timer, since a notify on the last frame of the
// animation does not fire.
simulated function PlayDying(class<DamageType> DamageType, vector HitLoc)
{
	local Q2BossExploder E;

	Super.PlayDying(DamageType, HitLoc);
	if ( BossExplodeDelay > 0 && !bGibbed )
	{
		E = Spawn(class'Q2BossExploder', self);
		if ( E != None )
			E.SetTimer(BossExplodeDelay, false);
	}
}

// BossExplode: a string of explosions over the body, then it is gone.
simulated function BossExplode()
{
	local int i;
	local vector V;

	if ( bHidden )
		return;
	for ( i = 0; i < 6; i++ )
	{
		V = Location + CollisionRadius * (2 * FRand() - 1) * vect(1,0,0)
			+ CollisionRadius * (2 * FRand() - 1) * vect(0,1,0)
			+ CollisionHeight * (2 * FRand() - 1) * vect(0,0,1);
		Spawn(class'NewExplosionA',,, V);
	}
	PlaySound(Sound'NPAQ2Sounds.Q2.Q2RocketExplode', SLOT_Misc, 2.0);
	bHidden = true;
	LifeSpan = 0.5;
}

// Fire ProjClass at the target with the given damage and speed (the Quake II
// monster_fire_* calls pass both).
function Projectile FireBolt(class<Projectile> ProjClass, vector Start, float Damage, float Speed)
{
	local Projectile P;

	if ( Controller == None || ProjClass == None )
		return None;
	P = Spawn(ProjClass,,, Start, AimFrom(Start));
	if ( P != None )
	{
		P.Damage = Damage;
		P.Speed = Speed;
		P.MaxSpeed = Speed;
		P.Velocity = Speed * vector(P.Rotation);
	}
	return P;
}

// --- power armor -------------------------------------------------------------

// CheckPowerArmor: a power shield takes two thirds of the damage, two points
// a cell; a power screen a third, a point a cell, and only from the front.
function int PowerArmorSave(int Damage, vector HitLocation)
{
	local int Save, PerCell;
	local vector Dir;

	if ( bPowerScreen )
	{
		Dir = HitLocation - Location;
		Dir.Z = 0;
		if ( (Normal(Dir) dot vector(Rotation)) <= 0.3 )
			return 0;
		PerCell = 1;
		Damage = Damage / 3;
	}
	else
	{
		PerCell = 2;
		Damage = 2 * Damage / 3;
	}
	Save = Min(PowerArmor * PerCell, Damage);
	if ( Save <= 0 )
		return 0;
	PowerArmor = Max(0, PowerArmor - Max(1, Save / PerCell));
	if ( EffectIsRelevant(HitLocation, false) )
		Spawn(class'LinkProjSparks',,, HitLocation, rotator(HitLocation - Location));
	return Save;
}

function TakeDamage(int Damage, Pawn InstigatedBy, vector HitLocation, vector Momentum, class<DamageType> DamageType)
{
	if ( PowerArmor > 0 && Health > 0 && Damage > 0 )
		Damage -= PowerArmorSave(Damage, HitLocation);
	Super.TakeDamage(Damage, InstigatedBy, HitLocation, Momentum, DamageType);
}

// --- minions -----------------------------------------------------------------

function int MinionSlotsLeft()
{
	local int i;

	for ( i = Minions.Length - 1; i >= 0; i-- )
		if ( Minions[i] == None || Minions[i].bDeleteMe || Minions[i].Health <= 0 )
			Minions.Remove(i, 1);
	return MaxMinions - Minions.Length;
}

// Call in a monster at Spot (or close to it) and set it on our enemy.
function Monster SpawnMinion(class<Monster> MinionClass, vector Spot)
{
	local Monster M;
	local int i;
	local rotator R;

	if ( MinionClass == None || MinionSlotsLeft() <= 0 )
		return None;
	R = Rotation;
	R.Pitch = 0;
	for ( i = 0; i < 4 && M == None; i++ )
		M = Spawn(MinionClass,,, Spot + 40 * i * vect(0,0,1), R);
	if ( M == None )
		return None;
	Minions[Minions.Length] = M;
	// Invasion counts down every monster killed
	if ( Invasion(Level.Game) != None )
		Invasion(Level.Game).NumMonsters++;
	if ( Controller != None && Controller.Enemy != None && MonsterController(M.Controller) != None )
		MonsterController(M.Controller).SetEnemy(Controller.Enemy, true);
	if ( EffectIsRelevant(M.Location, false) )
		Spawn(class'xEffects.TransEffectRed',,, M.Location);
	M.PlaySound(Sound'NPAQ2Sounds.Q2.Q2MonsterSpawn', SLOT_Misc, 1.5);
	return M;
}

// fire_hit: melee hit for Damage if the target is still in reach.
function bool Q2MeleeHit(int Damage, float Kick)
{
	if ( Controller == None || Controller.Target == None )
		return false;
	return MeleeDamageTarget(Damage, Kick * Normal(Controller.Target.Location - Location));
}

// Start an attack animation and hold still while it plays.
function StartAttack(name Anim)
{
	AttackAnim = Anim;
	SetAnimAction(Anim);
	Controller.bPreparingMove = true;
	Acceleration = vect(0,0,0);
	bShotAnim = true;
}

function bool InMeleeRange(Actor A)
{
	return VSize(A.Location - Location) < MeleeRange + CollisionRadius + A.CollisionRadius;
}

// --- attack chains -----------------------------------------------------------

// Called when an attack animation ends; return true after starting the next
// animation of the attack with ChainAnim(), false to finish the attack.
function bool ChainAttack(name Finished)
{
	return false;
}

function ChainAnim(name Anim)
{
	AttackAnim = Anim;
	bWaitForAnim = false;
	SetAnimAction(Anim);
}

// The target is still worth shooting at.
function bool TargetStillValid()
{
	local Pawn P;

	if ( Controller == None || Controller.Target == None )
		return false;
	P = Pawn(Controller.Target);
	if ( P != None && P.Health <= 0 )
		return false;
	return Controller.LineOfSightTo(Controller.Target);
}

simulated function AnimEnd(int Channel)
{
	local name Seq;
	local float Frame, Rate;

	if ( Channel == 0 && bShotAnim && Role == ROLE_Authority && Health > 0 && Controller != None )
	{
		// Use the attack animation we started: when a rendered monster turns
		// on the spot, the engine can report another sequence on channel 0
		// here, and the attack would then restart instead of going on.
		Seq = AttackAnim;
		if ( Seq == '' )
			GetAnimParams(0, Seq, Frame, Rate);
		if ( ChainAttack(Seq) )
			return;
	}
	if ( Channel == 0 )
		AttackAnim = '';
	Super.AnimEnd(Channel);
}

// --- pain and death ----------------------------------------------------------

function PlayTakeHit(vector HitLocation, int Damage, class<DamageType> DamageType)
{
	if ( PainSkin != None && Health < default.Health / 2 )
		Skins[0] = PainSkin;

	// Quake II only flinches every few seconds
	if ( Level.TimeSeconds < NextPainTime )
		return;
	NextPainTime = Level.TimeSeconds + PainDebounce;

	Super.PlayTakeHit(HitLocation, Damage, DamageType);
}

function PlayVictory()
{
	Controller.bPreparingMove = true;
	Acceleration = vect(0,0,0);
	bShotAnim = true;
	Controller.Destination = Location;
	Controller.GotoState('TacticalMove', 'WaitForAnim');
	SetAnimAction('StillLook');
}

defaultproperties
{
	PainDebounce=3.000000
	Q2Center=4.000000
	bCanDodge=False
	bCanStrafe=False
	DodgeSkillAdjust=0.000000
	MeleeRange=60.000000
	WalkingPct=0.450000
	JumpZ=300.000000
	RotationRate=(Yaw=40000,Roll=0)
	MovementAnims(0)="RunF"
	MovementAnims(1)="RunF"
	MovementAnims(2)="RunF"
	MovementAnims(3)="RunF"
	WalkAnims(0)="WalkF"
	WalkAnims(1)="WalkF"
	WalkAnims(2)="WalkF"
	WalkAnims(3)="WalkF"
	SwimAnims(0)="RunF"
	SwimAnims(1)="RunF"
	SwimAnims(2)="RunF"
	SwimAnims(3)="RunF"
	IdleSwimAnim="Idle_Rest"
	IdleWeaponAnim="Idle_Rest"
	IdleHeavyAnim="Idle_Rest"
	IdleRifleAnim="Idle_Rest"
	CollisionRadius=25.600000
	CollisionHeight=44.800000
	AmbientGlow=40
	TransientSoundVolume=1.000000
	TransientSoundRadius=800.000000
}
