//==============================================================================
// Q2TurretMachineGun - the machine-gun turret: a two-second burst, a 2-damage
// bullet every tenth of a second.
//==============================================================================
class Q2TurretMachineGun extends Q2Turret;

var float BurstEnd, NextShot;

function FireWeapon()
{
	if ( Controller == None || Controller.Target == None )
		return;
	if ( BurstEnd < Level.TimeSeconds )
	{
		BurstEnd = Level.TimeSeconds + 2.0;
		NextShot = Level.TimeSeconds;
	}
}

// keep the attack going for the whole burst
function bool ChainAttack(name Finished)
{
	if ( Finished == 'AttackFire' && Level.TimeSeconds < BurstEnd && TargetStillValid() )
	{
		ChainAnim('AttackFire');
		return true;
	}
	BurstEnd = 0;
	return false;
}

simulated function Tick(float DeltaTime)
{
	Super.Tick(DeltaTime);
	if ( Role < ROLE_Authority || BurstEnd == 0 || Level.TimeSeconds < NextShot )
		return;
	if ( Health <= 0 || Controller == None || Controller.Target == None || Level.TimeSeconds >= BurstEnd )
	{
		BurstEnd = 0;
		return;
	}
	NextShot = Level.TimeSeconds + 0.1;
	PlaySound(FireSound, SLOT_Interact);
	FireBullets(Q2Offset(MuzzleOffset), 2, 1, 300, 500, 400, class'Q2DamTypeBullet');
}

defaultproperties
{
	FireSound=Sound'NPAQ2Sounds.Q2.Q2InfantryGun'
	AmmunitionClass=Class'NPAQ2Monsters.Q2BulletAmmo'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2TurretMachineGun'
}
