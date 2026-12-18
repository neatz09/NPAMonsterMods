// Hears MonsterManager's kill event by name (its Tag is the event name; stock Actor.TriggerEvent calls Trigger), so
// this package doesn't import NPAMonsterManager. Other is MonsterManager's MMKillEvent; see MutMonsterDrop.
class LootListener extends Info;

var MutMonsterDrop Mut;

function PostBeginPlay()
{
	Super.PostBeginPlay();
	Mut = MutMonsterDrop(Owner);
}

function Trigger(Actor Other, Pawn EventInstigator)
{
	if (Mut == None || Other == None)
		return;
	if (Tag == 'NPAMonsterKilled')
		Mut.KillAnnounced(Other, EventInstigator);
	else if (Tag == 'NPAEncounterReward')
		Mut.RewardAnnounced(Other);
}

defaultproperties
{
	RemoteRole=ROLE_None
}
