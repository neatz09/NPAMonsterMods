//==============================================================================
// Q2HeatRocket - fire_heat (xatrix/g_xatrix_weapon.cpp): a rocket that turns
// towards the player it most nearly faces within 1024 Quake II units, beeping
// when it locks on. Monsters are never its target.
//==============================================================================
class Q2HeatRocket extends Q2Rocket;

var float SeekRange;
var float TurnFraction;          // share of the turn made every 0.1 seconds
var vector MoveDir;
var Pawn Seeking;

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();
	MoveDir = vector(Rotation);
	SetTimer(0.1, true);
}

// heat_think
simulated function Timer()
{
	local Pawn P, Best;
	local vector Fwd, V;
	local float Dot, BestDot, D;

	Fwd = Normal(Velocity);
	BestDot = 1;
	foreach VisibleCollidingActors(class'Pawn', P, SeekRange)
	{
		if ( P == Instigator || P.Health <= 0 || Monster(P) != None )
			continue;
		if ( P.Controller == None || !P.Controller.bIsPlayer )
			continue;
		// prefer the target that needs the least turning
		Dot = Normal(Location - P.Location) dot Fwd;
		if ( Dot >= BestDot )
			continue;
		Best = P;
		BestDot = Dot;
	}

	if ( Best != None )
	{
		V = Normal(Best.Location - Location);
		D = MoveDir dot V;
		if ( D < 0.45 && D > -0.45 )
			V = -V;
		MoveDir = Normal(MoveDir + TurnFraction * (V - MoveDir));
		SetRotation(rotator(MoveDir));
		if ( Seeking == None )
			PlaySound(Sound'NPAQ2Sounds.Q2.Q2HeatLock', SLOT_Misc, 0.5);
		Seeking = Best;
	}
	else
		Seeking = None;

	Velocity = Speed * MoveDir;
}

defaultproperties
{
	SeekRange=1638.400024
	TurnFraction=0.480000
}
