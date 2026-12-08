//==============================================================================
// Q2BossExploder - calls BossExplode on its owner (a dead boss) when its
// timer runs out. Spawned on each machine by Q2Monster.PlayDying.
//==============================================================================
class Q2BossExploder extends Info;

simulated function Timer()
{
	if ( Q2Monster(Owner) != None && !Owner.bDeleteMe )
		Q2Monster(Owner).BossExplode();
	Destroy();
}

defaultproperties
{
	RemoteRole=ROLE_None
	LifeSpan=30.000000
}
