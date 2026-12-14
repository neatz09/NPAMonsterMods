//==============================================================================
// Q2Carrier - Quake II: Ground Zero "monster_carrier" (boss). See
// m_rogue_carrier.cpp in the Quake II rerelease source. A huge flying gunship:
// twin machine guns (6 damage a bullet), a grenade barrage, a railgun
// (50 damage), rockets at targets behind or below it, and it launches Flyers
// and a Kamikaze. Blows apart when it dies.
//==============================================================================
class Q2Carrier extends Q2FlyingMonster;

var vector GunOffsetL, GunOffsetR, GrenadeOffset, RailOffset, SpawnOffset;
var vector RailSpot;
var int GrenadeCount;
var sound SpoolSound, GunSound, GrenadeSound, RailSound, RocketSound;

function RangedAttack(Actor A)
{
	local float Range, Luck;
	local vector Dir;

	if ( bShotAnim )
		return;

	Range = VSize(A.Location - Location) / Q2Scale;
	Dir = Normal(A.Location - Location);
	Luck = FRand();

	// carrier_attack
	if ( (Dir dot vector(Rotation)) < -0.1 || Dir.Z < -0.7 )
		StartAttack('AttackRocket');
	else if ( Range <= 125 )
	{
		if ( Luck < 0.8 )
			StartAttack('AttackMGStart');
		else
			StartAttack('AttackGrenadeStart');
	}
	else if ( Range < 600 )
	{
		if ( Luck < 0.3 )
			StartAttack('AttackMGStart');
		else if ( Luck < 0.6 )
			StartAttack('AttackGrenadeStart');
		else if ( Luck < 0.8 || MinionSlotsLeft() < 2 )
			StartAttack('AttackRail');
		else
			StartAttack('AttackSpawn');
	}
	else
	{
		if ( Luck < 0.5 )
			StartAttack('AttackMGStart');
		else if ( Luck < 0.8 || MinionSlotsLeft() < 2 )
			StartAttack('AttackRail');
		else
			StartAttack('AttackSpawn');
	}
	if ( AttackAnim == 'AttackGrenadeStart' )
		GrenadeCount = 0;
}

function bool ChainAttack(name Finished)
{
	switch ( Finished )
	{
		case 'AttackMGStart':
			ChainAnim('AttackMG');
			return true;
		case 'AttackMG':
			// carrier_reattack_mg
			if ( TargetStillValid() && FRand() < 0.6 )
				ChainAnim('AttackMG');
			else
				ChainAnim('AttackMGEnd');
			return true;
		case 'AttackGrenadeStart':
			ChainAnim('AttackGrenade');
			return true;
		case 'AttackGrenade':
			// carrier_reattack_gren: about four throws
			if ( ++GrenadeCount < 4 && TargetStillValid() )
				ChainAnim('AttackGrenade');
			else
				ChainAnim('AttackGrenadeEnd');
			return true;
	}
	return false;
}

// animation notifies
function Spool()
{
	PlaySound(SpoolSound, SLOT_Misc);
}

// CarrierMachineGun: both guns
function FireMG()
{
	if ( Controller == None )
		return;
	PlaySound(GunSound, SLOT_Interact);
	FireBullets(Q2Offset(GunOffsetL), 6, 1, 300, 500, 400, class'Q2DamTypeBullet');
	FireBullets(Q2Offset(GunOffsetR), 6, 1, 300, 500, 400, class'Q2DamTypeBullet');
}

// CarrierGrenade: lobbed at the target, a little off each time
function FireGrenade()
{
	local vector Start, Dir;

	if ( Controller == None || Controller.Target == None )
		return;
	PlaySound(GrenadeSound, SLOT_Interact);
	Start = Q2Offset(GrenadeOffset);
	Dir = Normal(TargetEyes() - Start) + 0.15 * VRand();
	Spawn(class'Q2Grenade',,, Start, rotator(Dir));
}

// CarrierRocket: four rockets at whatever is behind or below
function FireRockets()
{
	local int i;
	local vector Off;

	if ( Controller == None )
		return;
	PlaySound(RocketSound, SLOT_Interact);
	for ( i = 0; i < 4; i++ )
	{
		Off.X = 0;
		Off.Y = 24 * (i - 1.5);
		Off.Z = -20;
		SpawnProjectileAtTarget(class'Q2Rocket', Q2Offset(Off));
	}
}

function SaveLoc()
{
	RailSpot = TargetEyes();
	PlaySound(RailSound, SLOT_Misc);
}

function FireRail()
{
	if ( Controller == None )
		return;
	PlaySound(Sound'NPAQ2Sounds.Q2.Q2RailFire', SLOT_Interact);
	FireRailAt(Q2Offset(RailOffset), RailSpot, 50);
}

function StartSpawn()
{
	PlaySound(Sound'NPAQ2Sounds.Q2.Q2MonsterSpawn', SLOT_Misc);
}

// carrier_ready_spawn: two Flyers and a Kamikaze, as room allows
function SpawnMinions()
{
	local vector Y;

	if ( Controller == None )
		return;
	Y = vector(Rotation) cross vect(0,0,1);
	SpawnMinion(class'Q2Flyer', Q2Offset(SpawnOffset) + 80 * Y);
	SpawnMinion(class'Q2Flyer', Q2Offset(SpawnOffset) - 80 * Y);
	SpawnMinion(class'Q2Kamikaze', Q2Offset(SpawnOffset) - 60 * vect(0,0,1));
}

defaultproperties
{
	GunOffsetL=(X=56.000000,Y=-32.000000,Z=32.000000)
	GunOffsetR=(X=56.000000,Y=32.000000,Z=32.000000)
	GrenadeOffset=(X=42.000000,Y=24.000000,Z=50.000000)
	RailOffset=(X=32.000000,Y=0.000000,Z=6.000000)
	SpawnOffset=(X=105.000000,Y=0.000000,Z=-58.000000)
	MuzzleOffset=(X=56.000000,Y=32.000000,Z=32.000000)
	Q2Center=0.000000
	MaxMinions=3
	PainDebounce=5.000000
	BossExplodeDelay=1.600000
	SpoolSound=Sound'NPAQ2Sounds.Q2.Q2ChaingunSpinUp'
	GunSound=Sound'NPAQ2Sounds.Q2.Q2InfantryGun'
	GrenadeSound=Sound'NPAQ2Sounds.Q2.Q2GunnerGrenade'
	RailSound=Sound'NPAQ2Sounds.Q2.Q2GladiatorCharge'
	RocketSound=Sound'NPAQ2Sounds.Q2.Q2TankRocket'
	AmbientSound=Sound'NPAQ2Sounds.Q2.Q2HornetEngine'
	AmmunitionClass=Class'NPAQ2Monsters.Q2BulletAmmo'
	bMeleeFighter=False
	bBoss=True
	ScoringValue=40
	Health=2000
	GroundSpeed=200.000000
	WaterSpeed=200.000000
	AirSpeed=200.000000
	Mass=1000.000000
	CollisionRadius=89.599998
	CollisionHeight=70.400002
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2CarrierPainSmall'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2CarrierPainLarge'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2CarrierPainMedium'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2CarrierPainMedium'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2CarrierDeath'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2CarrierDeath'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2CarrierDeath'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2CarrierDeath'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2CarrierSight'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2CarrierSight'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2CarrierSight'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2CarrierSight'
	Mesh=VertMesh'NPAQ2Models.Q2CarrierMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Carrier'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2CarrierPain'
}
