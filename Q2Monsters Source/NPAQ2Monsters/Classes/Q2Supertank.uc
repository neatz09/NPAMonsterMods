//==============================================================================
// Q2Supertank - Quake II "monster_supertank" (boss). See game/m_supertank.c.
// A chaingun burst (6 damage a bullet) that keeps going while it can see the
// target, or three rockets (50 damage). Blows apart when it dies.
//==============================================================================
class Q2Supertank extends Q2Monster;

var vector RocketOffsets[3];
var sound TreadSound;
var class<Projectile> RocketClass;

function RangedAttack(Actor A)
{
	if ( bShotAnim )
		return;
	if ( Controller.InLatentExecution(501) ) // LATENT_MOVETO
		return;

	// supertank_attack: the chaingun up close, mostly rockets further out
	if ( VSize(A.Location - Location) <= Q2Scale * 160 || FRand() < 0.3 )
		StartAttack('AttackChain');
	else
		StartAttack('AttackRocket');
}

function bool ChainAttack(name Finished)
{
	if ( Finished == 'AttackChain' )
	{
		// supertank_reattack1
		if ( TargetStillValid() && FRand() < 0.9 )
			ChainAnim('AttackChain');
		else
			ChainAnim('AttackChainEnd');
		return true;
	}
	return false;
}

function FireRocket(int i)
{
	if ( Controller == None )
		return;
	PlaySound(FireSound, SLOT_Interact);
	SpawnProjectileAtTarget(RocketClass, Q2Offset(RocketOffsets[i]));
}

// animation notifies
function RocketA() { FireRocket(0); }
function RocketB() { FireRocket(1); }
function RocketC() { FireRocket(2); }

function FireChain()
{
	if ( Controller == None )
		return;
	PlaySound(Sound'NPAQ2Sounds.Q2.Q2TankChain1', SLOT_Interact);
	FireBullets(Q2Offset(MuzzleOffset), 6, 1, 300, 500, 400, class'Q2DamTypeBullet');
}

function Tread()
{
	PlaySound(TreadSound, SLOT_Misc, 0.6);
}

defaultproperties
{
	RocketOffsets(0)=(X=16.000000,Y=-22.500000,Z=91.200000)
	RocketOffsets(1)=(X=16.000000,Y=-33.400000,Z=86.700000)
	RocketOffsets(2)=(X=16.000000,Y=-42.800000,Z=83.300000)
	MuzzleOffset=(X=30.000000,Y=30.000000,Z=88.500000)
	Q2Center=56.000000
	BossExplodeDelay=2.400000
	FireSound=Sound'NPAQ2Sounds.Q2.Q2TankRocket'
	RocketClass=Class'NPAQ2Monsters.Q2Rocket'
	TreadSound=Sound'NPAQ2Sounds.Q2.Q2SupertankTread'
	AmmunitionClass=Class'NPAQ2Monsters.Q2RocketAmmo'
	bMeleeFighter=False
	bBoss=True
	ScoringValue=30
	Health=1500
	GroundSpeed=192.000000
	WaterSpeed=150.000000
	AirSpeed=192.000000
	Mass=800.000000
	CollisionRadius=80.000000
	CollisionHeight=89.599998
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2SupertankPain1'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2SupertankPain2'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2SupertankPain3'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2SupertankPain1'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2SupertankDeath'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2SupertankDeath'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2SupertankDeath'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2SupertankDeath'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2SupertankSearch1'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2SupertankSearch2'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2SupertankSearch1'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2SupertankSearch2'
	Mesh=VertMesh'NPAQ2Models.Q2SupertankMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Supertank'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2SupertankPain'
}
