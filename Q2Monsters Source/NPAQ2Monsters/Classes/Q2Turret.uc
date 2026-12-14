//==============================================================================
// Q2Turret - Quake II: Ground Zero "monster_turret". See m_rogue_turret.cpp in
// the Quake II rerelease source. A small gun that cannot move; in Ground Zero
// it is bolted to a wall or ceiling, here it sits where it is placed. The
// subclasses are its three weapons (blaster, machine gun, rocket launcher).
//==============================================================================
class Q2Turret extends Q2Monster
	abstract;

function RangedAttack(Actor A)
{
	// no LATENT_MOVETO check: the turret never gets anywhere
	if ( bShotAnim )
		return;
	StartAttack('AttackFire');
}

function FireWeapon();

simulated function PlayDying(class<DamageType> DamageType, vector HitLoc)
{
	Super.PlayDying(DamageType, HitLoc);
	if ( EffectIsRelevant(Location, false) )
		Spawn(class'NewExplosionA',,, Location);
	bHidden = true;
	LifeSpan = 1.0;
}

defaultproperties
{
	MuzzleOffset=(X=20.000000,Y=0.000000,Z=0.000000)
	Q2Center=0.000000
	bMeleeFighter=False
	bCanJump=False
	bStationary=True
	ScoringValue=2
	Health=50
	GroundSpeed=0.000000
	WaterSpeed=0.000000
	AirSpeed=0.000000
	JumpZ=0.000000
	Mass=250.000000
	CollisionRadius=19.200001
	CollisionHeight=19.200001
	RotationRate=(Yaw=60000,Roll=0)
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2LaserHit'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2LaserHit'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2LaserHit'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2LaserHit'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2RocketExplode'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2RocketExplode'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2RocketExplode'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2RocketExplode'
	Mesh=VertMesh'NPAQ2Models.Q2TurretMesh'
}
