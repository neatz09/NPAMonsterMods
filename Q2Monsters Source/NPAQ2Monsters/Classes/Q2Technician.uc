//==============================================================================
// Q2Technician - Quake II "monster_floater" (the Technician). See game/m_float.c.
// A seven-shot blaster burst (1 damage a bolt) at range; up close, a claw
// that pulls the target in (5-10) or an electric zap (5-10).
//==============================================================================
class Q2Technician extends Q2FlyingMonster;

var sound WhamSound, ZapSound;

function RangedAttack(Actor A)
{
	if ( bShotAnim )
		return;

	// floater_melee / floater_attack
	if ( InMeleeRange(A) )
	{
		if ( FRand() < 0.5 )
			StartAttack('AttackZap');
		else
			StartAttack('AttackWham');
	}
	else
		StartAttack('AttackBlaster');
}

// animation notifies
function FireBlaster()
{
	PlaySound(FireSound, SLOT_Interact);
	SpawnProjectileFrom(Q2Offset(MuzzleOffset));
}

function Wham()
{
	PlaySound(WhamSound, SLOT_Interact);
	Q2MeleeHit(5 + Rand(6), -5000);
}

function Zap()
{
	local Actor T;

	if ( Controller == None || Controller.Target == None )
		return;
	T = Controller.Target;
	PlaySound(ZapSound, SLOT_Interact);
	if ( !InMeleeRange(T) )
		return;
	if ( EffectIsRelevant(T.Location, false) )
		Spawn(class'LinkProjSparksYellow',,, Q2Offset(vect(18.5, -0.9, 10)), rotator(T.Location - Location));
	T.TakeDamage(5 + Rand(6), self, T.Location, -1000 * Normal(T.Location - Location), class'Q2DamTypeZap');
}

defaultproperties
{
	MuzzleOffset=(X=32.500000,Y=-0.800000,Z=10.000000)
	FireSound=Sound'NPAQ2Sounds.Q2.Q2TechnicianBlaster'
	WhamSound=Sound'NPAQ2Sounds.Q2.Q2TechnicianWham'
	ZapSound=Sound'NPAQ2Sounds.Q2.Q2TechnicianZap'
	AmbientSound=Sound'NPAQ2Sounds.Q2.Q2TechnicianSearch'
	AmmunitionClass=Class'NPAQ2Monsters.Q2FastBlasterAmmo'
	bMeleeFighter=False
	ScoringValue=6
	Health=200
	GroundSpeed=208.000000
	WaterSpeed=208.000000
	AirSpeed=208.000000
	Mass=300.000000
	CollisionRadius=38.400002
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2TechnicianPain1'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2TechnicianPain2'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2TechnicianPain1'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2TechnicianPain2'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2TechnicianDeath'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2TechnicianDeath'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2TechnicianDeath'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2TechnicianDeath'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2TechnicianSight'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2TechnicianSight'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2TechnicianIdle'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2TechnicianIdle'
	Mesh=VertMesh'NPAQ2Models.Q2TechnicianMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Technician'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2TechnicianPain'
}
