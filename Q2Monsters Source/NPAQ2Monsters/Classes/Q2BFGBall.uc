//==============================================================================
// Q2BFGBall - monster_fire_bfg (Jorg and the Makron). See game/g_weapon.c.
// A slow green ball (300 Quake II units/s) that lasers every player and
// monster within 256 units for 5 damage ten times a second, then hits for
// 200 and blasts 200 damage over 100 units around it.
//==============================================================================
class Q2BFGBall extends LinkProjectile;

var float LaserRange;
var int LaserDamage;

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();
	if ( Role == ROLE_Authority )
		SetTimer(0.1, true);
}

// bfg_think
function Timer()
{
	local Pawn P;
	local vector Dir, HitLocation, HitNormal;
	local Actor Other;

	foreach VisibleCollidingActors(class'Pawn', P, LaserRange)
	{
		if ( P == Instigator || P.Health <= 0 )
			continue;
		// the bosses' lasers spare the other monsters
		if ( Instigator != None && Monster(P) != None )
			continue;
		Dir = Normal(P.Location - Location);
		Other = Trace(HitLocation, HitNormal, Location + LaserRange * Dir, Location, true);
		if ( Other != P )
			continue;
		P.TakeDamage(LaserDamage, Instigator, HitLocation, 1000 * Dir, class'Q2DamTypeBFGLaser');
		if ( EffectIsRelevant(HitLocation, false) )
			Spawn(class'LinkProjSparks',,, HitLocation, rotator(-Dir));
	}
}

simulated function ProcessTouch(Actor Other, vector HitLocation)
{
	if ( Other == Instigator || Other == Owner )
		return;
	if ( Projectile(Other) != None && !Other.bProjTarget )
		return;
	// bfg_touch: the core hit
	if ( Role == ROLE_Authority )
		Other.TakeDamage(Damage, Instigator, HitLocation, MomentumTransfer * Normal(Velocity), MyDamageType);
	HurtWall = Other;    // the blast spares what the core hit, as in Quake II
	Explode(HitLocation, -Normal(Velocity));
}

simulated function HitWall(vector HitNormal, Actor Wall)
{
	Explode(Location, HitNormal);
}

simulated function Explode(vector HitLocation, vector HitNormal)
{
	local int i;

	SetTimer(0, false);
	PlaySound(Sound'NPAQ2Sounds.Q2.Q2BFGExplode',, 2.5 * TransientSoundVolume);
	if ( EffectIsRelevant(Location, false) )
	{
		for ( i = 0; i < 4; i++ )
			Spawn(class'LinkProjSparks',,, HitLocation + 30 * VRand(), rotator(HitNormal));
		if ( ExplosionDecal != None && Level.NetMode != NM_DedicatedServer )
			Spawn(ExplosionDecal, self,, Location, rotator(-HitNormal));
	}
	if ( Role == ROLE_Authority )
		HurtRadius(200, DamageRadius, MyDamageType, MomentumTransfer, HitLocation);
	Destroy();
}

defaultproperties
{
	LaserRange=409.600006
	LaserDamage=5
	Speed=480.000000
	MaxSpeed=480.000000
	Damage=200.000000
	DamageRadius=160.000000
	MomentumTransfer=60000.000000
	MyDamageType=Class'NPAQ2Monsters.Q2DamTypeBFG'
	AmbientSound=Sound'NPAQ2Sounds.Q2.Q2BFGFly'
	SoundRadius=200.000000
	DrawScale3D=(X=4.000000,Y=4.000000,Z=4.000000)
	LightRadius=8.000000
	LifeSpan=27.000000
}
