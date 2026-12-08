//==============================================================================
// Q2Makron - Quake II "monster_makron" (final boss). See game/m_boss32.c.
// A BFG ball, a sweeping hyperblaster burst (17 bolts, 15 damage each), or a
// railgun shot (50 damage) at where the target stood a moment before.
// Q2Jorg releases him when it dies; he can also be spawned on his own.
//==============================================================================
class Q2Makron extends Q2Monster;

var vector BFGOffset, RailOffset, HyperOffsets[17];
var vector RailSpot;             // saved aim point (pos1 in Quake II)
var int HyperShot;
var sound BFGSound, PreRailSound, RailSound, PopupSound, HitSound2, BrainSound;
var sound TauntSounds[3], StepSounds[2];

function RangedAttack(Actor A)
{
	local float R;

	if ( bShotAnim )
		return;
	if ( Controller.InLatentExecution(501) ) // LATENT_MOVETO
		return;

	// makron_attack
	R = FRand();
	if ( R <= 0.3 )
		StartAttack('AttackBFG');
	else if ( R <= 0.6 )
	{
		HyperShot = 0;
		StartAttack('AttackHyper');
	}
	else
		StartAttack('AttackRail');
}

// makron_pain: a big hit can set off his pain-and-taunt animation
function PlayTakeHit(vector HitLocation, int Damage, class<DamageType> DamageType)
{
	if ( PainSkin != None && Health < default.Health / 2 )
		Skins[0] = PainSkin;
	if ( Level.TimeSeconds < NextPainTime || bShotAnim )
		return;
	if ( Damage <= 25 && FRand() < 0.2 )
		return;
	if ( Damage > 110 && FRand() <= 0.45 && Physics == PHYS_Walking && Controller != None )
	{
		NextPainTime = Level.TimeSeconds + PainDebounce;
		PlaySound(HitSound[0], SLOT_Pain);
		StartAttack('Taunt');
		return;
	}
	Super.PlayTakeHit(HitLocation, Damage, DamageType);
}

// animation notifies

function FireBFG()
{
	if ( Controller == None )
		return;
	PlaySound(BFGSound, SLOT_Interact);
	SpawnProjectileAtTarget(class'Q2BFGBall', Q2Offset(BFGOffset));
}

// MakronHyperblaster: aims up or down at the target, but sweeps the yaw from
// 80 degrees left to 80 right (frames attak405-421)
function FireHyper()
{
	local vector Start;
	local rotator Aim;
	local int Frame;

	if ( Controller == None || HyperShot > 16 )
		return;

	Frame = 405 + HyperShot;
	Start = Q2Offset(HyperOffsets[HyperShot]);
	HyperShot++;

	Aim = rotator(TargetEyes() - Start);
	Aim.Yaw = Rotation.Yaw;
	if ( Frame <= 413 )
		Aim.Yaw += 10 * (Frame - 413) * 65536 / 360;
	else
		Aim.Yaw -= 10 * (Frame - 421) * 65536 / 360;

	PlaySound(FireSound, SLOT_Interact);
	Spawn(class'Q2MakronBolt',,, Start, Aim);
}

function PreRail()
{
	PlaySound(PreRailSound, SLOT_Interact);
}

// MakronSaveloc
function SaveLoc()
{
	RailSpot = TargetEyes();
}

function FireRail()
{
	if ( Controller == None )
		return;
	PlaySound(RailSound, SLOT_Interact);
	FireRailAt(Q2Offset(RailOffset), RailSpot, 50);
}

function StepLeft()
{
	PlaySound(StepSounds[0], SLOT_Misc);
}

function StepRight()
{
	PlaySound(StepSounds[1], SLOT_Misc);
}

function Popup()
{
	PlaySound(PopupSound, SLOT_Misc);
}

function TauntVoice()
{
	PlaySound(TauntSounds[Rand(3)], SLOT_Talk, 2.0);
}

function DeathHit()
{
	PlaySound(HitSound2, SLOT_Misc);
}

function BrainSplorch()
{
	PlaySound(BrainSound, SLOT_Misc);
}

defaultproperties
{
	BFGOffset=(X=17.000000,Y=-19.500000,Z=62.900002)
	RailOffset=(X=-17.299999,Y=7.800000,Z=72.400002)
	HyperOffsets(0)=(X=-3.600000,Y=-24.100000,Z=59.500000)
	HyperOffsets(1)=(X=-1.600000,Y=-19.299999,Z=59.500000)
	HyperOffsets(2)=(X=-0.100000,Y=-14.400000,Z=59.500000)
	HyperOffsets(3)=(X=2.000000,Y=-7.600000,Z=59.500000)
	HyperOffsets(4)=(X=3.400000,Y=1.300000,Z=59.500000)
	HyperOffsets(5)=(X=3.700000,Y=11.100000,Z=59.500000)
	HyperOffsets(6)=(X=-0.300000,Y=22.299999,Z=59.500000)
	HyperOffsets(7)=(X=-6.000000,Y=33.000000,Z=59.500000)
	HyperOffsets(8)=(X=-9.300000,Y=36.400002,Z=59.500000)
	HyperOffsets(9)=(X=-7.000000,Y=35.000000,Z=59.500000)
	HyperOffsets(10)=(X=-2.100000,Y=29.000000,Z=59.500000)
	HyperOffsets(11)=(X=3.900000,Y=17.299999,Z=59.500000)
	HyperOffsets(12)=(X=6.100000,Y=5.800000,Z=59.500000)
	HyperOffsets(13)=(X=5.900000,Y=-4.400000,Z=59.500000)
	HyperOffsets(14)=(X=4.200000,Y=-14.100000,Z=59.500000)
	HyperOffsets(15)=(X=2.400000,Y=-18.799999,Z=59.500000)
	HyperOffsets(16)=(X=-1.800000,Y=-25.500000,Z=59.500000)
	Q2Center=45.000000
	FireSound=Sound'NPAQ2Sounds.Q2.Q2MakronBlaster'
	BFGSound=Sound'NPAQ2Sounds.Q2.Q2MakronBFG'
	PreRailSound=Sound'NPAQ2Sounds.Q2.Q2MakronPreRail'
	RailSound=Sound'NPAQ2Sounds.Q2.Q2RailFire'
	PopupSound=Sound'NPAQ2Sounds.Q2.Q2MakronPopup'
	HitSound2=Sound'NPAQ2Sounds.Q2.Q2MakronHit'
	BrainSound=Sound'NPAQ2Sounds.Q2.Q2MakronBrain'
	TauntSounds(0)=Sound'NPAQ2Sounds.Q2.Q2MakronTaunt1'
	TauntSounds(1)=Sound'NPAQ2Sounds.Q2.Q2MakronTaunt2'
	TauntSounds(2)=Sound'NPAQ2Sounds.Q2.Q2MakronTaunt3'
	StepSounds(0)=Sound'NPAQ2Sounds.Q2.Q2MakronStep1'
	StepSounds(1)=Sound'NPAQ2Sounds.Q2.Q2MakronStep2'
	AmmunitionClass=Class'NPAQ2Monsters.Q2FastBlasterAmmo'
	bMeleeFighter=False
	bBoss=True
	ScoringValue=40
	Health=3000
	GroundSpeed=134.000000
	WaterSpeed=100.000000
	AirSpeed=134.000000
	Mass=500.000000
	CollisionRadius=48.000000
	CollisionHeight=72.000000
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2MakronPain1'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2MakronPain2'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2MakronPain3'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2MakronPain3'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2MakronDeath'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2MakronDeath'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2MakronDeath'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2MakronDeath'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2MakronTaunt1'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2MakronTaunt2'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2MakronTaunt3'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2MakronTaunt1'
	Mesh=VertMesh'NPAQ2Models.Q2MakronMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Makron'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2MakronPain'
}
