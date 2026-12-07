class FriendlyMonsterIdentify extends Actor;

var pawn myowner;
var string playerowner;

replication
{
	reliable if (Role == Role_Authority)
      myowner,playerowner;
}

/*
simulated function PostNetReceive()
{
	if (Base != None)
		Initialize();
}
*/

simulated function Initialize(string pname)
{
  myowner = pawn(base);
  playerowner = pname;
}

defaultproperties
{
	bHidden=True
	RemoteRole=ROLE_SimulatedProxy
	bHardAttach=True
	bBlockZeroExtentTraces=False
	bBlockNonZeroExtentTraces=False
	bNetNotify=True
}
