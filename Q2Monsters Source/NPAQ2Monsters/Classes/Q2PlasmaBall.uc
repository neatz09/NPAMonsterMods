//==============================================================================
// Q2PlasmaBall - fire_plasma (xatrix/g_xatrix_weapon.cpp), the Phalanx
// Gladiator's shot: 35 damage to what it hits and 45 over 45 Quake II units
// around it, at 725 units/s. Looks like a shock ball, but no combo.
//==============================================================================
class Q2PlasmaBall extends ShockProjectile;

var float RadiusDamage;

simulated function ProcessTouch(Actor Other, vector HitLocation)
{
	if ( Other == Instigator || Other == Owner )
		return;
	if ( Projectile(Other) != None && !Other.bProjTarget )
		return;
	if ( Role == ROLE_Authority )
		Other.TakeDamage(Damage, Instigator, HitLocation, MomentumTransfer * Normal(Velocity), MyDamageType);
	HurtWall = Other;    // the blast spares what the ball hit, as in Quake II
	Explode(HitLocation, -Normal(Velocity));
}

simulated function Explode(vector HitLocation, vector HitNormal)
{
	if ( Role == ROLE_Authority )
		HurtRadius(RadiusDamage, DamageRadius, MyDamageType, MomentumTransfer, HitLocation);
	PlaySound(Sound'NPAQ2Sounds.Q2.Q2PlasmaExplode', SLOT_Misc);
	if ( EffectIsRelevant(Location, false) )
		Spawn(class'ShockExplosionCore',,, Location);
	SetCollisionSize(0.0, 0.0);
	Destroy();
}

// no shock combo
event TakeDamage(int Damage, Pawn EventInstigator, vector HitLocation, vector Momentum, class<DamageType> DamageType);

defaultproperties
{
	RadiusDamage=45.000000
	Speed=1160.000000
	MaxSpeed=1160.000000
	Damage=35.000000
	DamageRadius=72.000000
	MomentumTransfer=20000.000000
	MyDamageType=Class'NPAQ2Monsters.Q2DamTypePhalanx'
	AmbientSound=Sound'NPAQ2Sounds.Q2.Q2RocketFly'
	LifeSpan=11.000000
}
