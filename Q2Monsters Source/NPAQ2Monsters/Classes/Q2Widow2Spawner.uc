//==============================================================================
// Q2Widow2Spawner - widow_die / spawn_out_do in m_rogue_widow.cpp: once the
// first form's death animation has played, her body vanishes and the second
// form (Q2Widow2) appears in its place, already after her killer.
//==============================================================================
class Q2Widow2Spawner extends Info;

var Pawn Victim;                 // who killed the first form
var Pawn Wreck;                  // the first form's body
var float Delay;

function PostBeginPlay()
{
	Super.PostBeginPlay();
	SetTimer(Delay, false);
}

function Timer()
{
	local Q2Widow2 W;
	local int i;

	if ( Wreck != None && !Wreck.bDeleteMe )
	{
		Wreck.SetCollision(false, false, false);
		Wreck.bHidden = true;
		Wreck.LifeSpan = 0.5;
	}
	PlaySound(Sound'NPAQ2Sounds.Q2.Q2WidowBeamOut', SLOT_Misc, 2.0);
	Spawn(class'NewExplosionA',,, Location);
	for ( i = 0; i < 4 && W == None; i++ )
		W = Spawn(class'Q2Widow2',,, Location + 40 * i * vect(0,0,1), Rotation);
	if ( W != None )
	{
		if ( Invasion(Level.Game) != None )
			Invasion(Level.Game).NumMonsters++;
		if ( Victim != None && Victim.Health > 0 && MonsterController(W.Controller) != None )
			MonsterController(W.Controller).SetEnemy(Victim, true);
	}
	Destroy();
}

defaultproperties
{
	Delay=3.100000
}
