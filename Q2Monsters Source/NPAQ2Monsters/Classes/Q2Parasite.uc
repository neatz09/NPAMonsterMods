//==============================================================================
// Q2Parasite - Quake II "monster_parasite". See game/m_parasite.c.
// Shoots its proboscis at a target within 256 Quake II units and drains it:
// 5 damage on impact, then 2 a frame for ten frames.
//==============================================================================
class Q2Parasite extends Q2Monster;

var vector DrainOffset;
var int DrainFrame;
var sound LaunchSound, ImpactSound, SuckSound, ReelInSound, ScratchSound;

function RangedAttack(Actor A)
{
	if ( bShotAnim )
		return;
	if ( !DrainReaches(A) )
		return;
	StartAttack('AttackDrain');
}

// parasite_drain_attack_ok: in range and no more than 30 degrees up or down
function bool DrainReaches(Actor A)
{
	local vector Dir;

	if ( A == None )
		return false;
	Dir = A.Location - Q2Offset(DrainOffset);
	if ( VSize(Dir) > Q2Scale * 256 + A.CollisionRadius )
		return false;
	return Abs(Normal(Dir).Z) <= 0.5;
}

// animation notifies
function Scratch()
{
	PlaySound(ScratchSound, SLOT_Talk);
}

function Launch()
{
	DrainFrame = 0;
	PlaySound(LaunchSound, SLOT_Interact);
}

function Drain()
{
	local vector Start, HitLocation, HitNormal;
	local Actor Target, Other;
	local int Damage;

	DrainFrame++;
	if ( Controller == None )
		return;
	Target = Controller.Target;
	if ( !DrainReaches(Target) )
		return;

	Start = Q2Offset(DrainOffset);
	Other = Trace(HitLocation, HitNormal, Target.Location, Start, true);
	if ( Other != Target )
		return;

	if ( DrainFrame == 1 )
	{
		Damage = 5;
		PlaySound(ImpactSound, SLOT_Interact);
	}
	else
	{
		if ( DrainFrame == 2 )
			PlaySound(SuckSound, SLOT_Misc);
		Damage = 2;
	}
	Target.TakeDamage(Damage, self, Target.Location, vect(0,0,0), class'Q2DamTypeDrain');
}

function ReelIn()
{
	PlaySound(ReelInSound, SLOT_Interact);
}

defaultproperties
{
	DrainOffset=(X=24.000000,Y=0.000000,Z=6.000000)
	Q2Center=0.000000
	LaunchSound=Sound'NPAQ2Sounds.Q2.Q2ParasiteLaunch'
	ImpactSound=Sound'NPAQ2Sounds.Q2.Q2ParasiteImpact'
	SuckSound=Sound'NPAQ2Sounds.Q2.Q2ParasiteSuck'
	ReelInSound=Sound'NPAQ2Sounds.Q2.Q2ParasiteReelIn'
	ScratchSound=Sound'NPAQ2Sounds.Q2.Q2ParasiteScratch'
	bMeleeFighter=True
	ScoringValue=6
	Health=175
	GroundSpeed=400.000000
	WaterSpeed=200.000000
	AirSpeed=400.000000
	Mass=250.000000
	CollisionHeight=38.400002
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2ParasitePain1'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2ParasitePain2'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2ParasitePain1'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2ParasitePain2'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2ParasiteDeath'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2ParasiteDeath'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2ParasiteDeath'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2ParasiteDeath'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2ParasiteSight'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2ParasiteSight'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2ParasiteSearch'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2ParasiteTap'
	Mesh=VertMesh'NPAQ2Models.Q2ParasiteMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Parasite'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2ParasitePain'
}
