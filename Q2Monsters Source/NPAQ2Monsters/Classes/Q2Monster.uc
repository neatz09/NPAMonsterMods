//==============================================================================
// Q2Monster
// Base class for the Quake II monsters. Ported from the GPL Quake II game
// source (game/m_*.c); the models, skins and sounds are imported from the
// player's own Quake II install by Tools/q2monsters_assets.py.
//
// Quake II units are scaled by Q2Scale (1.6, the map converter's default).
// Muzzle offsets are given in Quake II units relative to the Quake II origin
// (4 units below the centre of the collision cylinder).
//==============================================================================
class Q2Monster extends Monster
	abstract;

const Q2Scale = 1.6;

var Material PainSkin;           // skin used once health drops below half
var float PainDebounce;          // minimum seconds between pain animations
var float NextPainTime;
var vector MuzzleOffset;         // Quake II flash offset (forward, right, up)
var sound IdleSound, SearchSound;

// --- helpers -----------------------------------------------------------------

// World position of a Quake II offset from this monster's Quake II origin.
function vector Q2Offset(vector Off)
{
	local vector X, Y, Z;

	GetAxes(Rotation, X, Y, Z);
	return Location + Q2Scale * (Off.X * X + Off.Y * Y + (Off.Z - 4.0) * Z);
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
	local vector X, Y, Z, Dir, End, HitLocation, HitNormal;
	local Actor Other;
	local int i;

	GetAxes(AimFrom(Start), X, Y, Z);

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
	SetAnimAction(Anim);
	Controller.bPreparingMove = true;
	Acceleration = vect(0,0,0);
	bShotAnim = true;
}

function bool InMeleeRange(Actor A)
{
	return VSize(A.Location - Location) < MeleeRange + CollisionRadius + A.CollisionRadius;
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
