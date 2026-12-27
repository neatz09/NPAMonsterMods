Class MonsterDropRules extends GameRules;

var MutMonsterDrop Mut;
var Pawn LastDeath;      // the last pawn to reach this rule's PreventDeath
var bool bLastCull;      // and whether that death was a cull

// A cull is the game or the monster's AI giving up on a stuck monster: Invasion's and MMInvasion's wave-timeout
// KilledBy(itself), or MonsterController's no-path Died. Both die by damage type Suicided with no killer but the
// monster itself; a monster's own splash or a fall has its own damage type. Owner decision (2026-12-18): a cull drops
// nothing, in legacy and context mode alike. PreventDeath runs for the whole chain before ScoreKill, so the rule
// order doesn't matter, and this rule never prevents a death itself.
function bool PreventDeath(Pawn Killed, Controller Killer, class<DamageType> damageType, vector HitLocation)
{
	LastDeath = Killed;
	bLastCull = Monster(Killed) != None && damageType != None && ClassIsChildOf(damageType, class'Suicided')
		&& (Killer == None || Killer == Killed.Controller);
	if ( NextGameRules != None )
		return NextGameRules.PreventDeath(Killed, Killer, damageType, HitLocation);
	return false;
}

function bool IsCull(Pawn P)
{
	return P != None && P == LastDeath && bLastCull;
}

function ScoreKill(Controller Killer, Controller Killed)
{
	local Inventory Inv;
	local Vector X,Y,Z;

	if( Killed == None )
	{
		// nothing to drop for
	}
	else if( Mut != None && Mut.NoLoot(Monster(Killed.Pawn)) )
	{
		Mut.CullSkipped(Monster(Killed.Pawn), "no-loot");
	}
	else if( Monster(Killed.Pawn) != None && IsCull(Killed.Pawn) )
	{
		if (Mut != None)
			Mut.CullSkipped(Monster(Killed.Pawn), "rules");
	}
	else if( Monster(Killed.Pawn) != None && Mut != None && Mut.LootRules.Length > 0)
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
