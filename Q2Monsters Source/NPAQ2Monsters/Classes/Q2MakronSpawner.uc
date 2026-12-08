//==============================================================================
// Q2MakronSpawner - MakronToss/MakronSpawn from game/m_boss31.c and
// m_boss32.c: when Jorg dies, the Makron jumps out of the wreck at the player
// once Jorg's death animation has played (49 frames).
//==============================================================================
class Q2MakronSpawner extends Info;

var Pawn Victim;                 // who killed Jorg: the Makron jumps at them
var Pawn Wreck;                  // Jorg's body, which must not block him
var float Delay;

function PostBeginPlay()
{
	Super.PostBeginPlay();
	SetTimer(Delay, false);
}

function Timer()
{
	local Q2Makron M;
	local vector Dir;
	local int i;

	if ( Wreck != None && !Wreck.bDeleteMe )
		Wreck.SetCollision(false, false, false);
	for ( i = 0; i < 4 && M == None; i++ )
		M = Spawn(class'Q2Makron',,, Location + 40 * i * vect(0,0,1), Rotation);
	if ( M != None && Victim != None && Victim.Health > 0 )
	{
		// MakronSpawn: face the player and jump at them
		Dir = Victim.Location - M.Location;
		Dir.Z = 0;
		M.SetRotation(rotator(Dir));
		M.Velocity = 640 * Normal(Dir);         // 400 and 200 Quake II units/s
		M.Velocity.Z = 320;
		M.SetPhysics(PHYS_Falling);
		if ( MonsterController(M.Controller) != None )
			MonsterController(M.Controller).SetEnemy(Victim, true);
	}
	Destroy();
}

defaultproperties
{
	Delay=4.800000
}
