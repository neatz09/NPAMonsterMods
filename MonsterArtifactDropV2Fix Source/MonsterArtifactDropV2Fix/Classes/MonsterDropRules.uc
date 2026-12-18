Class MonsterDropRules extends GameRules;

var MutMonsterDrop Mut;

function ScoreKill(Controller Killer, Controller Killed)
{
	local Inventory Inv;
	local Vector X,Y,Z;

	if( Monster(Killed.Pawn) != None && Mut != None && Mut.LootRules.Length > 0)
	{
		// Context loot rolls at death: from MonsterManager's kill event when it announces kills, else here.
		Mut.UnannouncedKill(Killed, Monster(Killed.Pawn));
	}
	else if( Monster(Killed.Pawn) != None)
	{
		Inv = Killed.Pawn.FindInventoryType(class'MonsterArtifactDropV2Fix.ItemDropInv');
		if(Inv != None)
		{
			GetAxes(Killed.Pawn.GetViewRotation(), X, Y, Z);
			Inv.DropFrom(Killed.Pawn.Location + 0.8 * Killed.Pawn.CollisionRadius * X - 0.5 * Killed.Pawn.CollisionRadius * Y);
		}
	}

    if ( NextGameRules != None )
        NextGameRules.ScoreKill(Killer,Killed);
}

defaultproperties
{
}
