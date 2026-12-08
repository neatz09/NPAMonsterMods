//==============================================================================
// Q2RepairBot - Quake II: The Reckoning "monster_fixbot". See
// m_xatrix_fixbot.cpp in the Quake II rerelease source. A small flying droid
// that charges up and fires a heavy blaster bolt (15 damage). In Quake II it
// also welds and heals other monsters; that is not ported.
//==============================================================================
class Q2RepairBot extends Q2FlyingMonster;

function RangedAttack(Actor A)
{
	if ( bShotAnim )
		return;
	StartAttack('AttackBlaster');
}

// fixbot_fire_blaster: 15 damage at 1000 Quake II units a second
function FireBlaster()
{
	if ( Controller == None )
		return;
	PlaySound(FireSound, SLOT_Interact);
	FireBolt(class'Q2BlasterBolt', Q2Offset(MuzzleOffset), 15, Q2Scale * 1000);
}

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
	MuzzleOffset=(X=1.700000,Y=7.000000,Z=11.300000)
	Q2Center=0.000000
	FireSound=Sound'NPAQ2Sounds.Q2.Q2SoldierBlaster'
	AmbientSound=Sound'NPAQ2Sounds.Q2.Q2FlyerIdle'
	AmmunitionClass=Class'NPAQ2Monsters.Q2BlasterAmmo'
	bMeleeFighter=False
	ScoringValue=4
	Health=150
	GroundSpeed=280.000000
	WaterSpeed=280.000000
	AirSpeed=280.000000
	Mass=150.000000
	CollisionRadius=51.200001
	CollisionHeight=38.400002
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2FlyerPain1'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2RepairBotWeld1'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2FlyerPain1'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2RepairBotWeld2'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2FlyerDeath'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2FlyerDeath'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2FlyerDeath'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2FlyerDeath'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2RepairBotWeld3'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2RepairBotWeld1'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2RepairBotWeld2'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2RepairBotWeld3'
	Mesh=VertMesh'NPAQ2Models.Q2RepairBotMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2RepairBot'
}
