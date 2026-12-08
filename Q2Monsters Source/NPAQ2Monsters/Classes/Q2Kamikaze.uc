//==============================================================================
// Q2Kamikaze - Quake II: Ground Zero "monster_kamikaze", a Flyer with no guns
// that rolls straight at its target and blows up (50 damage) when it gets
// within 90 Quake II units or runs into something. See m_flyer.cpp in the
// Quake II rerelease source.
//==============================================================================
class Q2Kamikaze extends Q2Flyer;

var bool bExploded;

function RangedAttack(Actor A);

function bool PreferMelee()
{
	return true;
}

simulated function Tick(float DeltaTime)
{
	Super.Tick(DeltaTime);
	if ( Role < ROLE_Authority || bExploded || Health <= 0 || Controller == None || Controller.Enemy == None )
		return;
	// flyer_kamikaze_check
	if ( VSize(Controller.Enemy.Location - Location) < Q2Scale * 90 + CollisionRadius + Controller.Enemy.CollisionRadius )
		Explode();
}

event Bump(Actor Other)
{
	Super.Bump(Other);
	if ( Pawn(Other) != None && Role == ROLE_Authority && !bExploded && Health > 0 )
		Explode();
}

event HitWall(vector HitNormal, Actor Wall)
{
	Super.HitWall(HitNormal, Wall);
	if ( Controller != None && Controller.Enemy != None && Role == ROLE_Authority && !bExploded && Health > 0
		&& (Normal(Velocity) dot Normal(Controller.Enemy.Location - Location)) > 0.7
		&& VSize(Velocity) > 0.5 * AirSpeed )
		Explode();
}

// flyer_kamikaze_explode
function Explode()
{
	bExploded = true;
	if ( Controller != None && Controller.Enemy != None )
		Controller.Enemy.TakeDamage(50, self, Controller.Enemy.Location,
			50000 * Normal(Controller.Enemy.Location - Location), class'Q2DamTypeRocket');
	HurtRadius(25, 160, class'Q2DamTypeRocket', 20000, Location);
	TakeDamage(Health + 100, self, Location, vect(0,0,0), class'Q2DamTypeRocket');
}

simulated function PlayDying(class<DamageType> DamageType, vector HitLoc)
{
	Super.PlayDying(DamageType, HitLoc);
	PlaySound(Sound'NPAQ2Sounds.Q2.Q2RocketExplode', SLOT_Misc, 2.0);
}

defaultproperties
{
	AmbientSound=Sound'NPAQ2Sounds.Q2.Q2RocketFly'
	AmmunitionClass=None
	bMeleeFighter=True
	ScoringValue=3
	GroundSpeed=640.000000
	WaterSpeed=640.000000
	AirSpeed=640.000000
	MovementAnims(0)="Roll"
	MovementAnims(1)="Roll"
	MovementAnims(2)="Roll"
	MovementAnims(3)="Roll"
	AirAnims(0)="Roll"
	AirAnims(1)="Roll"
	AirAnims(2)="Roll"
	AirAnims(3)="Roll"
}
