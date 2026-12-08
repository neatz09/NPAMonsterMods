//==============================================================================
// Q2SoldierX - the Quake II: The Reckoning soldiers ("monster_soldier_ripper",
// "_hypergun" and "_lasergun"). See soldier_fire_xatrix in m_soldier.cpp of
// the Quake II rerelease source. WeaponKind: 3 ion ripper, 4 hyperblaster,
// 5 laser. The ripper and hyperblaster fire three shots an attack (the
// hyperblaster keeps going while it can see the target); the laser holds a
// beam on the target for 0.3 to 1.1 seconds.
//==============================================================================
class Q2SoldierX extends Q2Soldier
	abstract;

var float LaserEnd, NextLaserTick;
var sound LaserSound;

function bool ChainAttack(name Finished)
{
	// soldierh_hyper_refire1/2
	if ( WeaponKind == 4 && (Finished == 'Attack1' || Finished == 'Attack2' || Finished == 'AttackBurst')
		&& TargetStillValid() && FRand() < 0.7 )
	{
		ChainAnim('AttackBurst');
		return true;
	}
	return false;
}

// animation notify - soldier_fire_xatrix
function FireWeapon()
{
	local name Seq;
	local float Frame, Rate;
	local vector Start;

	if ( Controller == None || Controller.Target == None )
		return;

	GetAnimParams(0, Seq, Frame, Rate);
	if ( Seq == 'Attack2' )
		Start = Q2Offset(MuzzleOffset2);
	else
		Start = Q2Offset(MuzzleOffset);

	switch ( WeaponKind )
	{
		case 3:
			PlaySound(FireSound, SLOT_Interact);
			SpawnSpread(class'Q2IonRipper', Start);
			break;
		case 4:
			PlaySound(FireSound, SLOT_Interact);
			SpawnSpread(class'Q2BlueBolt', Start);
			break;
		default:
			StartLaser();
	}
}

// Aimed at the target's eyes, spread over +/-100 and +/-50 at 8192 units.
function SpawnSpread(class<Projectile> ProjClass, vector Start)
{
	local vector X, Y, Z, Dir;

	GetAxes(rotator(TargetEyes() - Start), X, Y, Z);
	Dir = Normal(8192 * X + (2 * FRand() - 1) * 100 * Y + (2 * FRand() - 1) * 50 * Z);
	Spawn(ProjClass,,, Start, rotator(Dir));
}

// --- laser (monster_fire_dabeam) ----------------------------------------------

function StartLaser()
{
	if ( Level.TimeSeconds < LaserEnd )
		return;
	PlaySound(FireSound, SLOT_Interact);
	LaserEnd = Level.TimeSeconds + 0.3 + 0.8 * FRand();
	AmbientSound = LaserSound;
	NextLaserTick = Level.TimeSeconds;
}

function StopLaser()
{
	LaserEnd = 0;
	AmbientSound = None;
}

simulated function Tick(float DeltaTime)
{
	Super.Tick(DeltaTime);
	if ( Role < ROLE_Authority || LaserEnd == 0 )
		return;
	if ( Health <= 0 || Controller == None || Controller.Target == None || Level.TimeSeconds >= LaserEnd )
		StopLaser();
	else if ( Level.TimeSeconds >= NextLaserTick )
	{
		NextLaserTick = Level.TimeSeconds + 0.1;
		LaserTick();
	}
}

// dabeam_update: 1 damage a tenth of a second to what the beam touches
function LaserTick()
{
	local vector Start, Dir, End, HitLocation, HitNormal;
	local Actor Other;
	local ShockBeamEffect Beam;

	Start = Q2Offset(MuzzleOffset);
	Dir = Normal(TargetEyes() - Start);
	// only while the target is within about 60 degrees of the gun
	if ( (Dir dot vector(Rotation)) < 0.5 )
		return;
	End = Start + Q2Scale * 2048 * Dir;
	Other = Trace(HitLocation, HitNormal, End, Start, true);
	if ( Other == None )
	{
		HitLocation = End;
		HitNormal = -Dir;
	}
	else if ( !Other.bWorldGeometry && Other != self )
		Other.TakeDamage(1, self, HitLocation, 1000 * Dir, class'Q2DamTypeLaser');

	Beam = Spawn(class'SuperShockBeamEffect',,, Start, rotator(Dir));
	if ( Beam != None )
	{
		Beam.Instigator = None;
		Beam.LifeSpan = 0.15;
		Beam.AimAt(HitLocation, HitNormal);
	}
}

defaultproperties
{
	LaserSound=Sound'NPAQ2Sounds.Q2.Q2LaserFly'
	Mesh=VertMesh'NPAQ2Models.Q2SoldierXMesh'
}
