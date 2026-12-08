//==============================================================================
// Q2Flyer - Quake II "monster_flyer". See game/m_flyer.c.
// Alternating blaster shots from both sides (1 damage each), or blade slashes
// up close (5 damage). Blows up when it dies.
//==============================================================================
class Q2Flyer extends Q2FlyingMonster;

var vector MuzzleOffset2;
var sound SproingSound, SlashSound;

function RangedAttack(Actor A)
{
	if ( bShotAnim )
		return;
	if ( InMeleeRange(A) )
		StartAttack('AttackMeleeStart');
	else
		StartAttack('AttackBlaster');
}

function bool ChainAttack(name Finished)
{
	switch ( Finished )
	{
		case 'AttackMeleeStart':
			ChainAnim('AttackMelee');
			return true;
		case 'AttackMelee':
			// flyer_check_melee
			if ( Controller.Target != None && InMeleeRange(Controller.Target) && FRand() <= 0.8 )
				ChainAnim('AttackMelee');
			else
				ChainAnim('AttackMeleeEnd');
			return true;
	}
	return false;
}

// animation notifies
function FireLeft()
{
	PlaySound(FireSound, SLOT_Interact);
	SpawnProjectileFrom(Q2Offset(MuzzleOffset));
}

function FireRight()
{
	PlaySound(FireSound, SLOT_Interact);
	SpawnProjectileFrom(Q2Offset(MuzzleOffset2));
}

function PopBlades()
{
	PlaySound(SproingSound, SLOT_Misc);
}

function SlashLeft()
{
	Q2MeleeHit(5, 0);
	PlaySound(SlashSound, SLOT_Interact);
}

function SlashRight()
{
	Q2MeleeHit(5, 0);
	PlaySound(SlashSound, SLOT_Interact);
}

// flyer_die: BecomeExplosion1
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
	MuzzleOffset=(X=12.100000,Y=13.400000,Z=-14.500000)
	MuzzleOffset2=(X=12.100000,Y=-7.400000,Z=-14.500000)
	Q2Center=-3.250000
	FireSound=Sound'NPAQ2Sounds.Q2.Q2FlyerBlaster'
	SproingSound=Sound'NPAQ2Sounds.Q2.Q2FlyerSproing'
	SlashSound=Sound'NPAQ2Sounds.Q2.Q2FlyerSlash'
	AmbientSound=Sound'NPAQ2Sounds.Q2.Q2FlyerIdle'
	AmmunitionClass=Class'NPAQ2Monsters.Q2FastBlasterAmmo'
	bMeleeFighter=False
	MeleeRange=50.000000
	ScoringValue=2
	Health=50
	GroundSpeed=300.000000
	WaterSpeed=300.000000
	AirSpeed=300.000000
	Mass=50.000000
	CollisionHeight=20.000000
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2FlyerPain1'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2FlyerPain2'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2FlyerPain1'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2FlyerPain2'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2FlyerDeath'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2FlyerDeath'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2FlyerDeath'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2FlyerDeath'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2FlyerSight'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2FlyerSight'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2FlyerSearch'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2FlyerSearch'
	Mesh=VertMesh'NPAQ2Models.Q2FlyerMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Flyer'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2FlyerPain'
}
