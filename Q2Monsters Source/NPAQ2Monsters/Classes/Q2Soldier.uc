//==============================================================================
// Q2Soldier - Quake II "monster_soldier" (shotgun). See game/m_soldier.c.
// Q2SoldierLight (blaster) and Q2SoldierSS (machinegun) change the weapon.
//==============================================================================
class Q2Soldier extends Q2Monster;

var int WeaponKind;              // 0 blaster, 1 shotgun, 2 machinegun
var vector MuzzleOffset2;        // flash offset for the second attack pose

function RangedAttack(Actor A)
{
	if ( bShotAnim )
		return;
	if ( Controller.InLatentExecution(501) ) // LATENT_MOVETO
		return;

	// soldier_attack: SS uses attack4, the others pick attack1 or attack2
	if ( WeaponKind == 2 )
		StartAttack('Attack4');
	else if ( FRand() < 0.5 )
		StartAttack('Attack1');
	else
		StartAttack('Attack2');
}

// animation notify - soldier_fire()
function FireWeapon()
{
	local name Seq;
	local float Frame, Rate;
	local vector Start;

	if ( Controller == None )
		return;

	GetAnimParams(0, Seq, Frame, Rate);
	if ( Seq == 'Attack1' )
		Start = Q2Offset(MuzzleOffset);
	else
		Start = Q2Offset(MuzzleOffset2);

	PlaySound(FireSound, SLOT_Interact);
	switch ( WeaponKind )
	{
		case 0:
			SpawnProjectileFrom(Start);
			break;
		case 1:
			FireBullets(Start, 2, 12, 1000, 500, 1000, class'Q2DamTypeShotgun');
			break;
		default:
			FireBullets(Start, 2, 1, 300, 500, 2000, class'Q2DamTypeBullet');
	}
}

defaultproperties
{
	WeaponKind=1
	MuzzleOffset=(X=12.720000,Y=9.240000,Z=9.360000)
	MuzzleOffset2=(X=25.320000,Y=4.320000,Z=22.800000)
	bMeleeFighter=False
	ScoringValue=2
	Health=30
	GroundSpeed=195.000000
	WaterSpeed=150.000000
	AirSpeed=195.000000
	Mass=100.000000
	FireSound=Sound'NPAQ2Monsters.Q2.Q2SoldierShotgun'
	AmmunitionClass=Class'NPAQ2Monsters.Q2BulletAmmo'
	HitSound(0)=Sound'NPAQ2Monsters.Q2.Q2SoldierPain1'
	HitSound(1)=Sound'NPAQ2Monsters.Q2.Q2SoldierPain1'
	HitSound(2)=Sound'NPAQ2Monsters.Q2.Q2SoldierPain1'
	HitSound(3)=Sound'NPAQ2Monsters.Q2.Q2SoldierPain1'
	DeathSound(0)=Sound'NPAQ2Monsters.Q2.Q2SoldierDeath1'
	DeathSound(1)=Sound'NPAQ2Monsters.Q2.Q2SoldierDeath1'
	DeathSound(2)=Sound'NPAQ2Monsters.Q2.Q2SoldierDeath1'
	DeathSound(3)=Sound'NPAQ2Monsters.Q2.Q2SoldierDeath1'
	ChallengeSound(0)=Sound'NPAQ2Monsters.Q2.Q2SoldierSight1'
	ChallengeSound(1)=Sound'NPAQ2Monsters.Q2.Q2SoldierSight1'
	ChallengeSound(2)=Sound'NPAQ2Monsters.Q2.Q2SoldierSearch'
	ChallengeSound(3)=Sound'NPAQ2Monsters.Q2.Q2SoldierIdle'
	Mesh=VertMesh'NPAQ2Monsters.Q2SoldierMesh'
	Skins(0)=Texture'NPAQ2Monsters.Skins.Q2Soldier'
	PainSkin=Texture'NPAQ2Monsters.Skins.Q2SoldierPain'
}
