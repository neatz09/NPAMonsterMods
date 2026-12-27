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

// Raid rewards (Loot 1.3): MonsterManager's NPAEncounterReward pays each eligible player one item, from the LootItems
// table named by its RewardTier, or from ItemsToDrop when there is no such table. A dead player's waits until they are
// back in the game; a player who left loses it.
struct PendingReward
{
	var int PlayerID;
	var string Table;
	var int Tries;              // spawns that found no room
};

var array<PendingReward> PendingRewards;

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

	if (NoLoot(Monster(Other)))
		return true;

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

// A monster can opt out of ordinary loot with a bNPANoLoot variable (NPA Golem Raid's boss, whose raid pays instead).
function bool NoLoot(Monster M)
{
	return M != None && M.GetPropertyText("bNPANoLoot") ~= "True";
}

// MonsterManager announced a kill (LootListener, event NPAMonsterKilled; Other is its MMKillEvent).
function KillAnnounced(Actor Event, Pawn Victim)
{
	if (LootRules.Length == 0 || Monster(Victim) == None || int(Event.GetPropertyText("Version")) < 1)
		return;
	KillEvent = Event;
	if (NoLoot(Monster(Victim)))
	{
		CullSkipped(Monster(Victim), "no-loot");
		return;
	}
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

// MonsterManager's raid hook (event NPAEncounterReward), once per encounter: one item for every eligible player.
function RewardAnnounced(Actor Event)
{
	local array<string> IDs;
	local int i, n;

	Log("NPALoot|encounter|id=" $ Event.GetPropertyText("EncounterID") $ "|difficulty=" $ Event.GetPropertyText("Difficulty")
		$ "|tier=" $ Event.GetPropertyText("RewardTier") $ "|eligible=" $ Event.GetPropertyText("Eligible"), 'MonsterArtifactDrop');
	Split(Event.GetPropertyText("Eligible"), ",", IDs);
	for (i = 0; i < IDs.Length; i++)
	{
		if (IDs[i] == "")
			continue;
		n = PendingRewards.Length;
		PendingRewards.Length = n + 1;
		PendingRewards[n].PlayerID = int(IDs[i]);
		PendingRewards[n].Table = Event.GetPropertyText("RewardTier");
	}
	if (PendingRewards.Length > 0)
		SetTimer(1.0, true);
}

function Timer()
{
	local int i;
	local Controller C;
	local string Result;

	for (i = PendingRewards.Length - 1; i >= 0; i--)
	{
		C = FindPlayer(PendingRewards[i].PlayerID);
		if (C == None)
			Result = "left";
		else if (C.Pawn == None || C.Pawn.Health <= 0)
			continue;       // dead: they get it when they are back
		else
			Result = GiveReward(C, PendingRewards[i].Table);
		if (Result == "nospawn" && PendingRewards[i].Tries < 30)
		{
			PendingRewards[i].Tries++;
			continue;
		}
		Log("NPALoot|reward|player=" $ PendingRewards[i].PlayerID $ "|table=" $ PendingRewards[i].Table $ "|result=" $ Result,
			'MonsterArtifactDrop');
		PendingRewards.Remove(i, 1);
	}
	if (PendingRewards.Length == 0)
		SetTimer(0, false);
}

function Controller FindPlayer(int PlayerID)
{
	local Controller C;

	for (C = Level.ControllerList; C != None; C = C.NextController)
		if (C.PlayerReplicationInfo != None && C.PlayerReplicationInfo.PlayerID == PlayerID)
			return C;
	return None;
}

function class<Pickup> RewardClass(string Item)
{
	local class<Actor> ItemClass;

	ItemClass = class<Actor>(DynamicLoadObject(Item, class'class', true));
	if (class<Pickup>(ItemClass) != None)
		return class<Pickup>(ItemClass);
	if (class<Inventory>(ItemClass) != None)
		return class<Inventory>(ItemClass).default.PickupClass;
	return None;
}

// One item, always: the same luck roll as a drop, but when nothing beats the roll the likeliest item is given.
function string GiveReward(Controller C, string Table)
{
	local array< class<Pickup> > Items;
	local array<float> Chances;
	local array<int> Lucky;
	local class<Pickup> PickupClass;
	local Pickup P;
	local float LuckFactor;
	local int i, Pick;
	local bool bCouldPickup;

	for (i = 0; i < LootItems.Length; i++)
		if (LootItems[i].Table ~= Table)
		{
			PickupClass = RewardClass(LootItems[i].Item);
			if (PickupClass != None)
			{
				Items[Items.Length] = PickupClass;
				Chances[Chances.Length] = LootItems[i].DropChance;
			}
		}
	if (Items.Length == 0)
		for (i = 0; i < ItemsToDrop.Length; i++)
		{
			PickupClass = RewardClass(ItemsToDrop[i].Item);
			if (PickupClass != None)
			{
				Items[Items.Length] = PickupClass;
				Chances[Chances.Length] = ItemsToDrop[i].DropChance;
			}
		}
	if (Items.Length == 0)
		return "empty";
	LuckFactor = FRand();
	for (i = 0; i < Items.Length; i++)
	{
		if (Chances[i] >= LuckFactor)
			Lucky[Lucky.Length] = i;
		if (Chances[i] > Chances[Pick])
			Pick = i;
	}
	if (Lucky.Length > 0)
		Pick = Lucky[Rand(Lucky.Length)];

	// Not touchable until it is set up as a dropped item, or it could be picked up twice.
	bCouldPickup = C.Pawn.bCanPickupInventory;
	C.Pawn.bCanPickupInventory = false;
	P = Spawn(Items[Pick],,, C.Pawn.Location);
	C.Pawn.bCanPickupInventory = bCouldPickup;
	if (P == None)
		return "nospawn";
	// The same dropped state as ItemDropInv.DropFrom, then straight into the player's hands. An item they can't use now
	// (full health) stays at their feet.
	P.InitDroppedPickupFor(None);
	P.GotoState('Pickup');
	P.SetTimer(0, false);
	P.LifeSpan = 60;
	P.Touch(C.Pawn);
	if (PlayerController(C) != None)
		PlayerController(C).ClientMessage("Raid reward:" @ Items[Pick].Name);
	if (P != None && !P.bDeleteMe && P.IsInState('Pickup'))
		return "at-feet:" $ Items[Pick];
	return "given:" $ Items[Pick];
}

defaultproperties
{
	OverallMonsterDropChance=0.250000
	ItemMessage="special item"
	FriendlyName="Monster Artifact Drop v2 Fix"
	Description="Makes monsters drop artifacts and other items."
}
