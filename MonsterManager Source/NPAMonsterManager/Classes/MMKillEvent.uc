// MonsterManager's kill event (handbook Rev12 p. 82): the context of each hostile monster kill, announced on the
// server so another mod can act on it without either package importing the other (DevKit docs/loot-kill-context.md).
//
// One per game, made by MMInvasion or MMGameRule at startup. For each kill it fills the properties below, then fires
// two stock events with itself as Other and the victim as the instigator:
//   NPAMonsterKillContext  providers (NPA Elites) write Tier, TierName and Modifiers with SetPropertyText;
//   NPAMonsterKilled       listeners (Artifact Drop) read the properties with GetPropertyText.
// Any actor whose Tag is the event name gets Trigger(Other, EventInstigator) (stock Actor.TriggerEvent). A listener
// can find this actor with IsA('MMKillEvent') to know the kills will be announced.
//
// Raid hook: a raid mod fires TriggerEvent('NPAEncounterEnd', Raid, None) with EncounterID, Difficulty, RewardTier and
// Eligible readable on Raid. This copies them and fires NPAEncounterReward once per EncounterID on a map.
class MMKillEvent extends Info;

var int Version;          // 1; raised when a property changes meaning
var int KillID;           // counts up from 1 on each map
var string MonsterClass;  // Package.Class
var string Pack;          // the class's package
var int Wave;             // one-based, as NPA Elites and Studio count; 0 when the game has no waves
var int Tier;             // 0 normal; a provider sets 1 (Champion) or 2 (Elite)
var string TierName;      // the tier's configured name
var string Modifiers;     // abilities or affixes, comma separated
var bool bBoss;
var int KillerID;         // the killer's PlayerID, -1 when no player or bot killed it
var bool bPlayerKill;     // a player or bot (not a monster) killed it
var string Credit;        // PlayerIDs credited, comma separated: the killer for now
var string Cause;         // player (a player or bot), monster, self (its own splash), none (a fall, lava), cull (see Announce)
var string DamageClass;   // the death's damage type, when the death source knew it

var string EncounterID;
var int Difficulty;
var string RewardTier;
var string Eligible;      // PlayerIDs, comma separated
var array<string> Rewarded;
var Pawn LastVictim;      // the last death announced

// Called once per hostile monster death, with or without a killer, from the mode's one death source.
// Cull: the game or the monster's AI giving up on a stuck monster (Invasion's and MMInvasion's wave-timeout KilledBy
// itself, MonsterController's no-path Died), damage type Suicided with no killer but itself. Owner decision
// (2026-12-18): a cull is not a kill to reward; End wave and FORCE (Destroy) are never announced at all.
function Announce(Controller Killer, Monster Victim, int WaveNum, optional class<DamageType> KillDamage)
{
    // One announcement per death, whichever source calls.
    if (Victim == None || Victim == LastVictim)
        return;
    LastVictim = Victim;
    KillID++;
    MonsterClass = string(Victim.Class);
    Pack = Left(MonsterClass, InStr(MonsterClass, "."));
    Wave = WaveNum + 1;
    Tier = 0;
    TierName = "";
    Modifiers = "";
    bBoss = Victim.bBoss;
    KillerID = -1;
    bPlayerKill = false;
    Credit = "";
    DamageClass = "";
    if (KillDamage != None)
        DamageClass = string(KillDamage);
    if (KillDamage != None && ClassIsChildOf(KillDamage, class'Suicided') && (Killer == None || Killer == Victim.Controller))
        Cause = "cull";
    else if (Killer == None)
        Cause = "none";
    else if (Killer == Victim.Controller)
        Cause = "self";
    else if (MonsterController(Killer) == None && Killer.PlayerReplicationInfo != None)
    {
        Cause = "player";
        KillerID = Killer.PlayerReplicationInfo.PlayerID;
        bPlayerKill = true;
        Credit = string(KillerID);
    }
    else
        Cause = "monster";
    TriggerEvent('NPAMonsterKillContext', self, Victim);
    if (class'MutMonsterManager'.default.bDebugLog)
        Log("MMKill|id=" $ KillID $ "|class=" $ MonsterClass $ "|wave=" $ Wave $ "|tier=" $ Tier $ "|modifiers="
            $ Modifiers $ "|boss=" $ bBoss $ "|killer=" $ KillerID $ "|cause=" $ Cause $ "|damage=" $ DamageClass, 'MonsterManager');
    TriggerEvent('NPAMonsterKilled', self, Victim);
}

// Pets, summons and WaveGuard friendlies, as MMInvasion.IsFriendlyMonster sees them, for stock Invasion.
function bool IsFriendly(Controller C, Pawn P)
{
    local FriendlyMonsterIdentify Marker;

    if (C != None && C.IsA('FriendlyMonsterController'))
        return true;
    foreach DynamicActors(class'FriendlyMonsterIdentify', Marker)
        if (!Marker.bDeleteMe && Marker.MyOwner == P)
            return true;
    return false;
}

// The raid hook (Tag NPAEncounterEnd).
function Trigger(Actor Other, Pawn EventInstigator)
{
    local string ID;
    local int i;

    if (Other == None)
        return;
    ID = Other.GetPropertyText("EncounterID");
    if (ID == "")
        return;
    for (i = 0; i < Rewarded.Length; i++)
        if (Rewarded[i] ~= ID)
        {
            Log("MMEncounter|repeat|id=" $ ID, 'MonsterManager');
            return;
        }
    Rewarded[Rewarded.Length] = ID;
    EncounterID = ID;
    Difficulty = int(Other.GetPropertyText("Difficulty"));
    RewardTier = Other.GetPropertyText("RewardTier");
    Eligible = Other.GetPropertyText("Eligible");
    Log("MMEncounter|reward|id=" $ ID $ "|difficulty=" $ Difficulty $ "|tier=" $ RewardTier $ "|eligible=" $ Eligible,
        'MonsterManager');
    TriggerEvent('NPAEncounterReward', self, EventInstigator);
}

// Spawn sets Tag to the spawn tag or the class name, whatever the default says (seen live: a Tag default never got the
// raid hook), so the tag is set here.
function PostBeginPlay()
{
    Super.PostBeginPlay();
    Tag = 'NPAEncounterEnd';
}

defaultproperties
{
    Version=1
    RemoteRole=ROLE_None
}
