//==============================================================================
// Q2Gladiator - Quake II "monster_gladiator". See game/m_gladiator.c.
// Two cleaver swings up close (20-24 damage each), or a railgun shot (50
// damage) aimed where the target stood when the gun started charging.
//==============================================================================
class Q2Gladiator extends Q2Monster;

var vector RailSpot;             // saved aim point (pos1 in Quake II)
var sound ChargeSound, SwingSound, CleaverHitSound, CleaverMissSound;

function RangedAttack(Actor A)
{
	if ( bShotAnim )
		return;
	if ( Controller.InLatentExecution(501) ) // LATENT_MOVETO
		return;

	if ( InMeleeRange(A) )
	{
		StartAttack('AttackMelee');
		return;
	}

	// gladiator_attack: a small safe zone, then charge up the railgun
	if ( VSize(A.Location - Location) <= Q2Scale * (80 + 32) + A.CollisionRadius )
		return;
	PlaySound(ChargeSound, SLOT_Misc);
	RailSpot = A.Location;
	if ( Pawn(A) != None )
		RailSpot.Z += Pawn(A).BaseEyeHeight;
	StartAttack('AttackGun');
}

// animation notifies
function Swing()
{
	PlaySound(SwingSound, SLOT_Misc);
}

function Cleave()
{
	if ( Q2MeleeHit(20 + Rand(5), 30000) )
		PlaySound(CleaverHitSound, SLOT_Interact);
	else
		PlaySound(CleaverMissSound, SLOT_Interact);
}

function FireRail()
{
	local vector Start, Dir, End, HitLocation, HitNormal;
	local Actor Other;
	local ShockBeamEffect Beam;

	if ( Controller == None )
		return;

	Start = Q2Offset(MuzzleOffset);
	Dir = Normal(RailSpot - Start);
	End = Start + 10000 * Dir;
	Other = Trace(HitLocation, HitNormal, End, Start, true);
	if ( Other == None )
	{
		HitLocation = End;
		HitNormal = -Dir;
	}
	else if ( !Other.bWorldGeometry && Other != self )
		Other.TakeDamage(50, self, HitLocation, 10000 * Dir, class'Q2DamTypeRail');

	PlaySound(FireSound, SLOT_Interact);
	Beam = Spawn(class'ShockBeamEffect',,, Start, rotator(Dir));
	if ( Beam != None )
	{
		Beam.Instigator = None;   // start the beam at the muzzle, not at the eyes
		Beam.AimAt(HitLocation, HitNormal);
	}
}

defaultproperties
{
	MuzzleOffset=(X=30.000000,Y=18.000000,Z=28.000000)
	Q2Center=20.000000
	FireSound=Sound'NPAQ2Sounds.Q2.Q2RailFire'
	ChargeSound=Sound'NPAQ2Sounds.Q2.Q2GladiatorCharge'
	SwingSound=Sound'NPAQ2Sounds.Q2.Q2GladiatorSwing'
	CleaverHitSound=Sound'NPAQ2Sounds.Q2.Q2GladiatorHit'
	CleaverMissSound=Sound'NPAQ2Sounds.Q2.Q2GladiatorMiss'
	AmmunitionClass=Class'NPAQ2Monsters.Q2BulletAmmo'
	bMeleeFighter=False
	MeleeRange=70.000000
	ScoringValue=10
	Health=400
	GroundSpeed=259.000000
	WaterSpeed=150.000000
	AirSpeed=259.000000
	Mass=400.000000
	CollisionRadius=44.000000
	CollisionHeight=70.400000
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2GladiatorPain1'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2GladiatorPain2'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2GladiatorPain1'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2GladiatorPain2'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2GladiatorDeath'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2GladiatorDeath'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2GladiatorDeath'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2GladiatorDeath'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2GladiatorSight'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2GladiatorSight'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2GladiatorSearch'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2GladiatorIdle'
	Mesh=VertMesh'NPAQ2Models.Q2GladiatorMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Gladiator'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2GladiatorPain'
}
