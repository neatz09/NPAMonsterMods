//==============================================================================
// Q2TurretRocket - the rocket turret: rockets, 40 damage at 650 Quake II units
// a second.
//==============================================================================
class Q2TurretRocket extends Q2Turret;

function FireWeapon()
{
	if ( Controller == None || Controller.Target == None )
		return;
	PlaySound(FireSound, SLOT_Interact);
	FireBolt(class'Q2Rocket', Q2Offset(MuzzleOffset), 40, Q2Scale * 650);
}

defaultproperties
{
	FireSound=Sound'NPAQ2Sounds.Q2.Q2TankRocket'
	AmmunitionClass=Class'NPAQ2Monsters.Q2RocketAmmo'
	ScoringValue=3
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2TurretRocket'
}
