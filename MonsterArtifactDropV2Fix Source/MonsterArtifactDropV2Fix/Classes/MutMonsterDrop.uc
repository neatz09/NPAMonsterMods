//---------------------------------------------------------------
//MutMonsterDrop by Shaun Goeppinger 2011
//Me@ShaunGoeppinger.com
//www.ShaunGoeppinger.com | www.Uneal.ShaunGoeppinger.com
//---------------------------------------------------------------
//Warning: MiniHealthPack DM-1on1-Idoma.MiniHealthPack (Function Engine.Pickup.SpawnCopy:0048) Accessed None 'Copy'
class MutMonsterDrop extends Mutator config(MonsterDropSettings);

struct ItemInfo
{
	var() string Item;
	var() float DropChance;
	var() float DropLifeSpan;
	var() bool bShowMessage;
	var() color MessageColour;
	var() color ItemNameColour;
};

var() config Array<ItemInfo> ItemsToDrop;
var() config float OverallMonsterDropChance;
var() string ItemMessage;

// Context loot (Loot 1.2, DevKit docs/loot-kill-context.md). With no LootRules the mutator works exactly as before:
// one roll as a monster spawns, dropped at its death. With at least one, nothing is rolled at spawn and each kill rolls
// once at death, with its context: MonsterManager's kill event (wave, pack, NPA Elites tier), or without MonsterManager
// what MonsterDropRules knows (pack, stock Invasion's wave; tier 0).
// The base table is ItemsToDrop with OverallMonsterDropChance. The first matching rule with bBonus=False replaces it;
// every matching bonus rule rolls as well. Each table rolls the legacy way: OverallChance >= FRand(), then one shared
// LuckFactor and a uniform pick among the items whose DropChance >= LuckFactor.
struct LootRule
{
	var() string Table;
	var() int FirstWave;        // one-based; 0 = from the first wave
	var() int LastWave;         // one-based; 0 = to the last wave
	var() int MinTier;          // 0 any monster, 1 a Champion or Elite, 2 an Elite (NPA Elites, through MonsterManager)
	var() string Packs;         // monster packages, comma separated; empty = any
	var() float OverallChance;  // this table's roll, like OverallMonsterDropChance
	var() bool bBonus;          // False: replaces the base table; True: rolls as well
};

struct LootItem
{
	var() string Table;
	var() string Item;
	var() float DropChance;
	var() float DropLifeSpan;
	var() bool bShowMessage;
	var() color MessageColour;
	var() color ItemNameColour;
};

var() config array<LootRule> LootRules;
var() config array<LootItem> LootItems;
var() config bool bLogLoot;     // one NPALoot|roll line per table rolled, for tests

var LootListener KillListener, RewardListener;
var Actor KillEvent;            // MonsterManager's MMKillEvent, once seen
var Pawn LastVictim;            // one roll per death
var MonsterDropRules MDR;       // the rule that saw the death, for its cull test

function PostBeginPlay()
{
	MDR = Spawn(class'MonsterDropRules');
	if(MDR != None)
	{
		if ( Level.Game.GameRulesModifiers == None )
		{
			Level.Game.GameRulesModifiers = MDR;
		}
		else
		{
			Level.Game.GameRulesModifiers.AddGameRules(MDR);
		}
		MDR.Mut = self;
	}
	KillListener = Spawn(class'LootListener', self, 'NPAMonsterKilled');
	RewardListener = Spawn(class'LootListener', self, 'NPAEncounterReward');

	Super.PostBeginPlay();
}

function NotifyItem(string ItemName, color MessageColour, color ItemColour)
{
	local Controller C;
	local string AnOrA, TestLetter;

	for(C=Level.ControllerList;C!=None;C=C.NextController)
	{
		if(PlayerController(C) != None)
		{
			AnOrA = "a";
			TestLetter = Left(ItemName, 1);
			if(TestLetter ~= "a" || TestLetter ~= "e" || TestLetter ~= "i" || TestLetter ~= "o" || TestLetter ~= "u")
			{
				AnOrA = "an";
			}

			PlayerController(C).ClientMessage(Level.Game.MakeColorCode(MessageColour)$"A monster dropped"@AnOrA@Level.Game.MakeColorCode(ItemColour)$ItemName);
		}
	}
}

function bool CheckReplacement(Actor Other, out byte bSuperRelevant)
{
	local int RandInv, i, LuckyItemCount;
	local Actor A;
	local float LuckFactor;
	local array< class<Actor> > ItemClasses;
	local array<float> DropLifeSpans;
	local class<Actor> MessageItemClass;
	local class<Inventory> InvClass;
	local array<string> ItemParts;

	// Context loot rolls at death, not here, and sends its own messages.
	if (LootRules.Length > 0)
		return true;

	if(Other != None && Other.Owner != None && Monster(Other.Owner) != None)
	{
		for(i=0;i<ItemsToDrop.Length;i++)
		{
			if(ItemsToDrop[i].bShowMessage)
			{
				InvClass = class<Inventory>(DynamicLoadObject(ItemsToDrop[i].Item, class'class', true));

				if(InvClass != None)
				{
					if(InvClass.default.PickupClass == Other.Class)
					{
						Split(Other.Class, ".", ItemParts);
						ItemMessage = ItemParts[1];
						if(ItemMessage ~= "" || ItemMessage ~= "None")
						{
							ItemMessage = default.ItemMessage;
						}

						NotifyItem(ItemMessage, ItemsToDrop[i].MessageColour, ItemsToDrop[i].ItemNameColour);
						break;
					}
				}
				else
				{
					MessageItemClass = class<Actor>(DynamicLoadObject(ItemsToDrop[i].Item, class'class', true));
				}

				if( Other.Class == MessageItemClass )
				{
					Split(Other.Class, ".", ItemParts);
					ItemMessage = ItemParts[1];
					if(ItemMessage ~= "" || ItemMessage ~= "None")
					{
						ItemMessage = default.ItemMessage;
					}

					NotifyItem(ItemMessage, ItemsToDrop[i].MessageColour, ItemsToDrop[i].ItemNameColour);
					break;
				}
			}
		}
	}

	if(OverallMonsterDropChance >= fRand() && Monster(Other)!= None && ItemsToDrop.Length > 0)
	{
		i = 0;
		LuckyItemCount = 0;
		LuckFactor = fRand();

		ItemClasses.Remove(0, ItemClasses.Length);
		DropLifeSpans.Remove(0, DropLifeSpans.Length);

		for(i=0;i<ItemsToDrop.Length;i++)
		{
			if(ItemsToDrop[i].DropChance >= LuckFactor)
			{
				ItemClasses.Insert(LuckyItemCount, 1);
				ItemClasses[LuckyItemCount] = class<Actor>(DynamicLoadObject(ItemsToDrop[i].Item, class'class', true));

				DropLifeSpans.Insert(LuckyItemCount, 1);
				DropLifeSpans[LuckyItemCount] = ItemsToDrop[i].DropLifeSpan;
				LuckyItemCount++;
			}
		}

		if(LuckyItemCount == 0)
		{
			return true;
		}

		i = 0;
		RandInv = Rand(ItemClasses.Length);

		if(ClassIsChildOf(ItemClasses[RandInv], class'Inventory'))
		{
			A = Spawn(ItemClasses[RandInv], Monster(Other),,,);
		}
		else
		{
			A = Spawn(class'ItemDropInv', Monster(Other),,,);
			if(ItemDropInv(A) != None)
			{
				ItemDropInv(A).ItemToDrop = ItemClasses[RandInv];
				ItemDropInv(A).DropLifeSpan = DropLifeSpans[RandInv];
			}
		}

		if(Inventory(A) != None)
		{
			Inventory(A).GiveTo(Monster(Other));
		}
	}

    return true;
}

// MonsterManager announced a kill (LootListener, event NPAMonsterKilled; Other is its MMKillEvent).
function KillAnnounced(Actor Event, Pawn Victim)
{
	if (LootRules.Length == 0 || Monster(Victim) == None || int(Event.GetPropertyText("Version")) < 1)
		return;
	KillEvent = Event;
	if (MDR != None && MDR.IsCull(Victim))
	{
		CullSkipped(Monster(Victim), "event " $ Event.GetPropertyText("KillID"));
		return;
	}
	RollForKill(Monster(Victim), Event.GetPropertyText("Pack"), int(Event.GetPropertyText("Wave")),
		int(Event.GetPropertyText("Tier")), "event " $ Event.GetPropertyText("KillID"));
}

// MonsterDropRules saw a monster die. MonsterManager's kill event, when there is one, is the only death source.
function UnannouncedKill(Controller Killed, Monster Victim)
{
	local string S, Pack;
	local int Wave;

	if (FindKillEvent() != None || Killed.IsA('FriendlyMonsterController'))
		return;
	S = Level.Game.GetPropertyText("WaveNum");
	if (S != "")
		Wave = int(S) + 1;
	S = string(Victim.Class);
	Pack = Left(S, InStr(S, "."));
	RollForKill(Victim, Pack, Wave, 0, "rules");
}

// A cull drops nothing (MonsterDropRules.PreventDeath): logged once per death with bLogLoot.
function CullSkipped(Monster Victim, string Source)
{
	if (Victim == None || Victim == LastVictim)
		return;
	LastVictim = Victim;
	if (bLogLoot)
		Log("NPALoot|cull|victim=" $ Victim.Name $ "|class=" $ Victim.Class $ "|source=" $ Source, 'MonsterArtifactDropV2Fix');
}

function Actor FindKillEvent()
{
	local Info I;

	if (KillEvent != None && !KillEvent.bDeleteMe)
		return KillEvent;
	KillEvent = None;
	foreach DynamicActors(class'Info', I)
		if (I.IsA('MMKillEvent'))
		{
			KillEvent = I;
			break;
		}
	return KillEvent;
}

function bool RuleMatches(int i, string Pack, int Wave, int Tier)
{
	local array<string> Parts;
	local int j;

	if (LootRules[i].FirstWave > 0 && Wave < LootRules[i].FirstWave)
		return false;
	if (LootRules[i].LastWave > 0 && (Wave == 0 || Wave > LootRules[i].LastWave))
		return false;
	if (Tier < LootRules[i].MinTier)
		return false;
	if (LootRules[i].Packs == "")
		return true;
	Split(LootRules[i].Packs, ",", Parts);
	for (j = 0; j < Parts.Length; j++)
		if (Parts[j] ~= Pack)
			return true;
	return false;
}

function RollForKill(Monster Victim, string Pack, int Wave, int Tier, string Source)
{
	local int i, Replacing;

	if (Victim == None || Victim == LastVictim)
		return;
	LastVictim = Victim;
	Replacing = -1;
	for (i = 0; i < LootRules.Length; i++)
		if (!LootRules[i].bBonus && RuleMatches(i, Pack, Wave, Tier))
		{
			Replacing = i;
			break;
		}
	if (Replacing < 0)
		RollTable(Victim, "", OverallMonsterDropChance, true, Pack, Wave, Tier, Source);
	else
		RollTable(Victim, LootRules[Replacing].Table, LootRules[Replacing].OverallChance, false, Pack, Wave, Tier, Source);
	for (i = 0; i < LootRules.Length; i++)
		if (LootRules[i].bBonus && RuleMatches(i, Pack, Wave, Tier))
			RollTable(Victim, LootRules[i].Table, LootRules[i].OverallChance, false, Pack, Wave, Tier, Source);
}

// One table, the legacy way. bBase: ItemsToDrop; else the LootItems of Table.
function RollTable(Monster Victim, string Table, float Overall, bool bBase, string Pack, int Wave, int Tier, string Source)
{
	local array<int> Lucky;
	local float LuckFactor;
	local int i, Pick, Count;
	local string Result;

	if (bBase)
		Count = ItemsToDrop.Length;
	else
		for (i = 0; i < LootItems.Length; i++)
			if (LootItems[i].Table ~= Table)
				Count++;
	Pick = -1;
	if (Count == 0)
		Result = "empty";
	else if (!(Overall >= FRand()))
		Result = "none";
	else
	{
		LuckFactor = FRand();
		if (bBase)
		{
			for (i = 0; i < ItemsToDrop.Length; i++)
				if (ItemsToDrop[i].DropChance >= LuckFactor)
					Lucky[Lucky.Length] = i;
		}
		else
			for (i = 0; i < LootItems.Length; i++)
				if (LootItems[i].Table ~= Table && LootItems[i].DropChance >= LuckFactor)
					Lucky[Lucky.Length] = i;
		if (Lucky.Length == 0)
			Result = "missed";
		else
		{
			Pick = Lucky[Rand(Lucky.Length)];
			if (bBase)
				Result = DropItem(Victim, ItemsToDrop[Pick].Item, ItemsToDrop[Pick].DropLifeSpan, ItemsToDrop[Pick].bShowMessage,
					ItemsToDrop[Pick].MessageColour, ItemsToDrop[Pick].ItemNameColour);
			else
				Result = DropItem(Victim, LootItems[Pick].Item, LootItems[Pick].DropLifeSpan, LootItems[Pick].bShowMessage,
					LootItems[Pick].MessageColour, LootItems[Pick].ItemNameColour);
		}
	}
	if (bLogLoot)
	{
		if (bBase)
			Table = "(base)";
		Log("NPALoot|roll|victim=" $ Victim.Name $ "|class=" $ Victim.Class $ "|pack=" $ Pack $ "|wave=" $ Wave $ "|tier=" $ Tier
			$ "|table=" $ Table $ "|result=" $ Result $ "|source=" $ Source, 'MonsterArtifactDrop');
	}
}

// Drops Item at the victim through the same ItemDropInv.DropFrom a legacy drop uses. Returns the log result.
function string DropItem(Monster Victim, string Item, float LifeSpan_, bool bMessage, color MessageColour, color ItemColour)
{
	local class<Actor> ItemClass;
	local ItemDropInv Wrapper;
	local Vector X, Y, Z;
	local array<string> ItemParts;

	ItemClass = class<Actor>(DynamicLoadObject(Item, class'class', true));
	if (ItemClass == None)
		return "noclass:" $ Item;
	// A legacy roll gives an Inventory class to the monster at spawn, and it never drops; keep that.
	if (ClassIsChildOf(ItemClass, class'Inventory'))
		return "inventory:" $ Item;
	Wrapper = Spawn(class'ItemDropInv', Victim);
	if (Wrapper == None)
		return "nowrapper:" $ Item;
	Wrapper.Instigator = Victim;
	Wrapper.ItemToDrop = ItemClass;
	Wrapper.DropLifeSpan = LifeSpan_;
	GetAxes(Victim.GetViewRotation(), X, Y, Z);
	Wrapper.DropFrom(Victim.Location + 0.8 * Victim.CollisionRadius * X - 0.5 * Victim.CollisionRadius * Y);
	if (Wrapper.Dropped == None)
	{
		// The legacy drop fails the same way, silently: the item won but had no room to spawn.
		Wrapper.Destroy();
		return "nospawn:" $ ItemClass;
	}
	Wrapper.Destroy();
	if (bMessage)
	{
		Split(string(ItemClass), ".", ItemParts);
		if (ItemParts.Length > 1 && ItemParts[1] != "")
			NotifyItem(ItemParts[1], MessageColour, ItemColour);
		else
			NotifyItem(default.ItemMessage, MessageColour, ItemColour);
	}
	return "drop:" $ ItemClass;
}

// MonsterManager's raid hook (event NPAEncounterReward): logged here; the guaranteed raid reward is raid work.
function RewardAnnounced(Actor Event)
{
	Log("NPALoot|encounter|id=" $ Event.GetPropertyText("EncounterID") $ "|difficulty=" $ Event.GetPropertyText("Difficulty")
		$ "|tier=" $ Event.GetPropertyText("RewardTier") $ "|eligible=" $ Event.GetPropertyText("Eligible"), 'MonsterArtifactDrop');
}

defaultproperties
{
	OverallMonsterDropChance=0.250000
	ItemMessage="special item"
	FriendlyName="Monster Artifact Drop v2 Fix"
	Description="Makes monsters drop artifacts and other items."
}
