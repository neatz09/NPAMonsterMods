//==============================================================================
// Q2Tank - Quake II "monster_tank". See game/m_tank.c.
// Three blaster bolts (30 damage), three rockets (50 damage) or a sweeping
// machinegun burst (20 damage a bullet). Q2TankCommander is the tougher
// red version.
//==============================================================================
class Q2Tank extends Q2Monster;

var vector BlasterOffsets[3], RocketOffsets[3], ChainOffsets[19];
var int ChainShot;
var sound BlasterSound, RocketSound, ChainSounds[3], StepSound, ThudSound;

function RangedAttack(Actor A)
{
	local float Range, R;

	if ( bShotAnim )
		return;
	if ( Controller.InLatentExecution(501) ) // LATENT_MOVETO
		return;

	// tank_attack
	Range = VSize(A.Location - Location) / Q2Scale;
	R = FRand();
	if ( Range <= 125 )
	{
		if ( R < 0.4 )
			StartChain();
		else
			StartAttack('AttackBlast');
	}
	else if ( Range <= 250 )
	{
		if ( R < 0.5 )
			StartChain();
		else
			StartAttack('AttackBlast');
	}
	else if ( R < 0.33 )
		StartChain();
	else if ( R < 0.66 )
	{
		NextPainTime = Level.TimeSeconds + 5.0;   // no pain for a while
		StartAttack('AttackRocketStart');
	}
	else
		StartAttack('AttackBlast');
}

function StartChain()
{
	ChainShot = 0;
	StartAttack('AttackChain');
}

function bool ChainAttack(name Finished)
{
	switch ( Finished )
	{
		case 'AttackBlast':
		case 'AttackReBlast':
			// tank_reattack_blaster
			if ( TargetStillValid() && FRand() <= 0.6 )
				ChainAnim('AttackReBlast');
			else
				ChainAnim('AttackBlastEnd');
			return true;
		case 'AttackRocketStart':
			ChainAnim('AttackRocket');
			return true;
		case 'AttackRocket':
			// tank_refire_rocket
			if ( TargetStillValid() && FRand() <= 0.4 )
				ChainAnim('AttackRocket');
			else
				ChainAnim('AttackRocketEnd');
			return true;
	}
	return false;
}

function FireBlaster(int i)
{
	if ( Controller == None )
		return;
	PlaySound(BlasterSound, SLOT_Interact);
	SpawnProjectileClass(class'Q2TankBolt', Q2Offset(BlasterOffsets[i]));
}

function FireRocket(int i)
{
	if ( Controller == None )
		return;
	PlaySound(RocketSound, SLOT_Interact);
	SpawnProjectileClass(class'Q2TankRocket', Q2Offset(RocketOffsets[i]));
}

// animation notifies
function BlastA() { FireBlaster(0); }
function BlastB() { FireBlaster(1); }
function BlastC() { FireBlaster(2); }
function RocketA() { FireRocket(0); }
function RocketB() { FireRocket(1); }
function RocketC() { FireRocket(2); }

// TankMachineGun: aims up or down at the target, but sweeps the yaw from
// 40 degrees left to 32 right and back (frames attak406-424)
function FireChain()
{
	local vector Start;
	local rotator Aim;
	local int Frame;

	if ( Controller == None || ChainShot > 18 )
		return;

	Frame = 406 + ChainShot;
	Start = Q2Offset(ChainOffsets[ChainShot]);
	ChainShot++;

	Aim = AimFrom(Start);
	Aim.Yaw = Rotation.Yaw;
	if ( Frame <= 415 )
		Aim.Yaw += 8 * (Frame - 411) * 65536 / 360;
	else
		Aim.Yaw -= 8 * (Frame - 419) * 65536 / 360;

	PlaySound(ChainSounds[Rand(3)], SLOT_Interact);
	FireBulletsDir(Start, Aim, 20, 1, 300, 500, 400, class'Q2DamTypeBullet');
}

function Footstep()
{
	PlaySound(StepSound, SLOT_Misc, 0.5);
}

function Thud()
{
	PlaySound(ThudSound, SLOT_Misc);
}

defaultproperties
{
	BlasterOffsets(0)=(X=20.700000,Y=-18.500000,Z=28.700000)
	BlasterOffsets(1)=(X=16.600000,Y=-21.500000,Z=30.100000)
	BlasterOffsets(2)=(X=11.800000,Y=-23.900000,Z=32.100000)
	RocketOffsets(0)=(X=6.200000,Y=29.100000,Z=49.100000)
	RocketOffsets(1)=(X=6.900000,Y=23.800000,Z=49.100000)
	RocketOffsets(2)=(X=8.300000,Y=17.800000,Z=49.500000)
	ChainOffsets(0)=(X=22.900000,Y=-0.700000,Z=25.300000)
	ChainOffsets(1)=(X=22.200000,Y=6.200000,Z=22.300000)
	ChainOffsets(2)=(X=19.400000,Y=13.100000,Z=18.600000)
	ChainOffsets(3)=(X=19.400000,Y=18.800000,Z=18.600000)
	ChainOffsets(4)=(X=17.900000,Y=25.000000,Z=18.600000)
	ChainOffsets(5)=(X=14.100000,Y=30.500000,Z=20.600000)
	ChainOffsets(6)=(X=9.300000,Y=35.300000,Z=22.100000)
	ChainOffsets(7)=(X=4.700000,Y=38.400000,Z=22.100000)
	ChainOffsets(8)=(X=-1.100000,Y=40.400000,Z=24.100000)
	ChainOffsets(9)=(X=-6.500000,Y=41.200000,Z=24.100000)
	ChainOffsets(10)=(X=3.200000,Y=40.100000,Z=24.700000)
	ChainOffsets(11)=(X=11.700000,Y=36.700000,Z=26.000000)
	ChainOffsets(12)=(X=18.900000,Y=31.300000,Z=26.000000)
	ChainOffsets(13)=(X=24.400000,Y=24.400000,Z=26.400000)
	ChainOffsets(14)=(X=27.100000,Y=17.100000,Z=27.200000)
	ChainOffsets(15)=(X=28.500000,Y=9.100000,Z=28.000000)
	ChainOffsets(16)=(X=27.100000,Y=2.200000,Z=28.000000)
	ChainOffsets(17)=(X=24.900000,Y=-2.800000,Z=28.000000)
	ChainOffsets(18)=(X=21.600000,Y=-7.000000,Z=26.400000)
	Q2Center=28.000000
	BlasterSound=Sound'NPAQ2Sounds.Q2.Q2TankBlaster'
	RocketSound=Sound'NPAQ2Sounds.Q2.Q2TankRocket'
	ChainSounds(0)=Sound'NPAQ2Sounds.Q2.Q2TankChain1'
	ChainSounds(1)=Sound'NPAQ2Sounds.Q2.Q2TankChain2'
	ChainSounds(2)=Sound'NPAQ2Sounds.Q2.Q2TankChain3'
	StepSound=Sound'NPAQ2Sounds.Q2.Q2TankStep'
	ThudSound=Sound'NPAQ2Sounds.Q2.Q2TankThud'
	AmmunitionClass=Class'NPAQ2Monsters.Q2RocketAmmo'
	bMeleeFighter=False
	ScoringValue=15
	Health=750
	GroundSpeed=100.000000
	WaterSpeed=100.000000
	AirSpeed=100.000000
	Mass=500.000000
	CollisionRadius=44.000000
	CollisionHeight=70.400000
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2TankPain'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2TankPain'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2TankPain'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2TankPain'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2TankDeath'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2TankDeath'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2TankDeath'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2TankDeath'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2TankSight'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2TankSight'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2TankIdle'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2TankIdle'
	Mesh=VertMesh'NPAQ2Models.Q2TankMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Tank'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2TankPain'
}
