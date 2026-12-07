//==============================================================================
// Q2Gunner - Quake II "monster_gunner". See game/m_gunner.c.
// Chaingun burst, or a volley of four grenades.
//==============================================================================
class Q2Gunner extends Q2Monster;

var vector GrenadeOffset;
var sound OpenSound, GrenadeSound;

function RangedAttack(Actor A)
{
	if ( bShotAnim )
		return;
	if ( Controller.InLatentExecution(501) ) // LATENT_MOVETO
		return;

	// gunner_attack: chaingun up close, otherwise either
	if ( InMeleeRange(A) || FRand() > 0.5 )
		StartAttack('AttackChain');
	else
		StartAttack('AttackGrenade');
}

// animation notifies
function OpenGun()
{
	PlaySound(OpenSound, SLOT_Misc);
}

function FireChain()
{
	if ( Controller == None )
		return;
	PlaySound(FireSound, SLOT_Interact);
	FireBullets(Q2Offset(MuzzleOffset), 3, 1, 300, 500, 2000, class'Q2DamTypeBullet');
}

function FireGrenade()
{
	if ( Controller == None )
		return;
	PlaySound(GrenadeSound, SLOT_Interact);
	SpawnProjectileFrom(Q2Offset(GrenadeOffset));
}

defaultproperties
{
	MuzzleOffset=(X=34.615000,Y=4.485000,Z=22.540000)
	GrenadeOffset=(X=5.290000,Y=-19.320000,Z=8.395000)
	OpenSound=Sound'NPAQ2Monsters.Q2.Q2GunnerOpen'
	FireSound=Sound'NPAQ2Monsters.Q2.Q2GunnerChain'
	GrenadeSound=Sound'NPAQ2Monsters.Q2.Q2GunnerGrenade'
	AmmunitionClass=Class'NPAQ2Monsters.Q2GrenadeAmmo'
	bMeleeFighter=False
	ScoringValue=6
	Health=175
	GroundSpeed=194.000000
	WaterSpeed=150.000000
	AirSpeed=194.000000
	Mass=200.000000
	HitSound(0)=Sound'NPAQ2Monsters.Q2.Q2GunnerPain1'
	HitSound(1)=Sound'NPAQ2Monsters.Q2.Q2GunnerPain2'
	HitSound(2)=Sound'NPAQ2Monsters.Q2.Q2GunnerPain1'
	HitSound(3)=Sound'NPAQ2Monsters.Q2.Q2GunnerPain2'
	DeathSound(0)=Sound'NPAQ2Monsters.Q2.Q2GunnerDeath'
	DeathSound(1)=Sound'NPAQ2Monsters.Q2.Q2GunnerDeath'
	DeathSound(2)=Sound'NPAQ2Monsters.Q2.Q2GunnerDeath'
	DeathSound(3)=Sound'NPAQ2Monsters.Q2.Q2GunnerDeath'
	ChallengeSound(0)=Sound'NPAQ2Monsters.Q2.Q2GunnerSight'
	ChallengeSound(1)=Sound'NPAQ2Monsters.Q2.Q2GunnerSight'
	ChallengeSound(2)=Sound'NPAQ2Monsters.Q2.Q2GunnerSearch'
	ChallengeSound(3)=Sound'NPAQ2Monsters.Q2.Q2GunnerIdle'
	Mesh=VertMesh'NPAQ2Monsters.Q2GunnerMesh'
	Skins(0)=Texture'NPAQ2Monsters.Skins.Q2Gunner'
	PainSkin=Texture'NPAQ2Monsters.Skins.Q2GunnerPain'
}
