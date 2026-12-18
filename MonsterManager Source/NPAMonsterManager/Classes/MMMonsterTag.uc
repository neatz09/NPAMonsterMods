// A short line of text drawn above a monster's health bar by MMShowMonsterHealthInteraction, for another mod's
// state of that monster. NPA Elites spawns one per elite with Spawn(TagClass, Monster), the class found by name, and
// sets Title, Detail and TitleColor with SetPropertyText, so neither package imports the other.
// A ReplicationInfo is always relevant, so a client that joins later still gets every tag. The tag removes itself
// on the server once its monster has died or gone; the mod that spawned it can also destroy it sooner.
class MMMonsterTag extends ReplicationInfo;

var Pawn Target;          // the monster; the server sets it from the spawning Owner
var string Title;         // drawn in TitleColor, e.g. the elite tier
var string Detail;        // drawn after it in parentheses, e.g. the abilities
var color TitleColor;

replication
{
    reliable if (Role == ROLE_Authority)
        Target, Title, Detail, TitleColor;
}

function PostBeginPlay()
{
    Super.PostBeginPlay();
    Target = Pawn(Owner);
    SetTimer(1.0, true);
}

function Timer()
{
    if (Target == None || Target.bDeleteMe || Target.Health <= 0)
        Destroy();
}

defaultproperties
{
    TitleColor=(R=255,G=255,B=255,A=255)
    NetUpdateFrequency=1.000000
    NetPriority=1.000000
}
