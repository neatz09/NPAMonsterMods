//==============================================================================
// Q2Infantry - Quake II "monster_infantry" (the Enforcer). See game/m_infantry.c.
// Cocks its chaingun, holds a 1 to 2.5 second burst, or punches up close.
//==============================================================================
class Q2Infantry extends Q2Monster;

var int BurstLeft;
var sound CockSound, SwingSound, PunchSound;

function RangedAttack(Actor A)
{
	if ( bShotAnim )
		return;
	if ( Controller.InLatentExecution(501) ) // LATENT_MOVETO
		return;

	// infantry_attack: punch in melee range, otherwise the chaingun
	if ( InMeleeRange(A) )
		StartAttack('AttackMelee');
	else
		StartAttack('AttackStart');
}

// attack1: attak111 is held, firing every frame, until the pause runs out
function bool ChainAttack(name Finished)
{
	if ( Finished == 'AttackStart' )
	{
		BurstLeft = 10 + Rand(16);
		FireGun();
		ChainAnim('AttackHold');
		return true;
	}
	if ( Finished == 'AttackHold' )
	{
		if ( BurstLeft > 0 )
		{
			BurstLeft--;
			FireGun();
			ChainAnim('AttackHold');
		}
		else
			ChainAnim('AttackEnd');
		return true;
	}
	return false;
}

function FireGun()
{
	PlaySound(FireSound, SLOT_Interact);
	FireBullets(Q2Offset(MuzzleOffset), 3, 1, 300, 500, 400, class'Q2DamTypeBullet');
}

// animation notifies
function CockGun()
{
	PlaySound(CockSound, SLOT_Misc);
}

function Swing()
{
	PlaySound(SwingSound, SLOT_Misc);
}

function Smack()
{
	if ( Q2MeleeHit(5 + Rand(5), 5000) )
		PlaySound(PunchSound, SLOT_Interact);
}

defaultproperties
{
	MuzzleOffset=(X=26.600000,Y=7.100000,Z=13.100000)
	FireSound=Sound'NPAQ2Sounds.Q2.Q2InfantryGun'
	CockSound=Sound'NPAQ2Sounds.Q2.Q2InfantryCock'
	SwingSound=Sound'NPAQ2Sounds.Q2.Q2InfantrySwing'
	PunchSound=Sound'NPAQ2Sounds.Q2.Q2InfantryPunch'
	AmmunitionClass=Class'NPAQ2Monsters.Q2BulletAmmo'
	bMeleeFighter=False
	ScoringValue=4
	Health=100
	GroundSpeed=230.000000
	WaterSpeed=150.000000
	AirSpeed=230.000000
	Mass=200.000000
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2InfantryPain1'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2InfantryPain2'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2InfantryPain1'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2InfantryPain2'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2InfantryDeath1'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2InfantryDeath2'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2InfantryDeath1'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2InfantryDeath2'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2InfantrySight'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2InfantrySight'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2InfantrySearch'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2InfantryIdle'
	Mesh=VertMesh'NPAQ2Models.Q2InfantryMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Infantry'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2InfantryPain'
}
