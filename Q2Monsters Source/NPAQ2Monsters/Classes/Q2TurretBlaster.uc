//==============================================================================
// Q2TurretBlaster - the blaster turret: blaster bolts, 8 damage at 800 Quake II
// units a second.
//==============================================================================
class Q2TurretBlaster extends Q2Turret;

function FireWeapon()
{
	if ( Controller == None || Controller.Target == None )
		return;
	PlaySound(FireSound, SLOT_Interact);
	FireBolt(class'Q2BlasterBolt', Q2Offset(MuzzleOffset), 8, Q2Scale * 800);
}

defaultproperties
{
	FireSound=Sound'NPAQ2Sounds.Q2.Q2SoldierBlaster'
	AmmunitionClass=Class'NPAQ2Monsters.Q2BlasterAmmo'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2TurretBlaster'
}
