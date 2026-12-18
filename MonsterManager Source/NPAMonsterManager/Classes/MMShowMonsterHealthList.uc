//This holds and maintains the list of the local player's enemy pawns for use in AwarenessInteraction
//A seperate actor is used to prevent invalid pointer problems since Actor references
//in non-Actors don't get set to None automatically when the Actor is destroyed
class MMShowMonsterHealthList extends Actor;

const TraceInterval = 0.10;
const TraceMoveDistanceSquared = 4096.0;

struct HealthTarget
{
    var Pawn Target, TraceViewer;
    var string FriendName;
    var MMMonsterTag Tag;     // a line drawn above the bar (NPA Elites' tier and abilities), or None
    var vector LastTargetTop, LastViewerEye;
    var float NextTraceTime;
    var bool bClearTrace;
};

var array<HealthTarget> Enemies;
var array<HealthTarget> Friends;
var PlayerController PlayerOwner;

static simulated function CollectFriendMarkers(Actor Context, out array<FriendlyMonsterIdentify> Markers)
{
    local FriendlyMonsterIdentify Marker;

    foreach Context.DynamicActors(class'FriendlyMonsterIdentify', Marker)
        if (Marker.myowner != None)
            Markers[Markers.Length] = Marker;
}

static simulated function CollectTags(Actor Context, out array<MMMonsterTag> Tags)
{
    local MMMonsterTag Tag;

    foreach Context.DynamicActors(class'MMMonsterTag', Tag)
        if (Tag.Target != None)
            Tags[Tags.Length] = Tag;
}

static simulated function MMMonsterTag FindTag(Pawn Target, out array<MMMonsterTag> Tags)
{
    local int i;

    for (i = 0; i < Tags.Length; i++)
        if (Tags[i].Target == Target)
            return Tags[i];

    return None;
}

static simulated function FriendlyMonsterIdentify FindFriendMarker(Pawn Target, out array<FriendlyMonsterIdentify> Markers)
{
    local int i;

    for (i = 0; i < Markers.Length; i++)
        if (Markers[i].myowner == Target)
            return Markers[i];

    return None;
}

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();

    PlayerOwner = Level.GetLocalPlayerController();
    if (PlayerOwner != None)
        SetTimer(2, true);
    else
        Warn("MMShowMonsterHealth spawned with no local PlayerController!");
}

simulated function Timer()
{
    local Pawn P, PlayerDriver;
    local FriendlyMonsterIdentify Marker;
    local array<FriendlyMonsterIdentify> Markers;
    local array<MMMonsterTag> Tags;
    local HealthTarget Entry;

    Enemies.Length = 0;
    Friends.Length = 0;

    if (PlayerOwner == None || PlayerOwner.Pawn == None || PlayerOwner.Pawn.Health <= 0)
        return;

    if (Vehicle(PlayerOwner.Pawn) != None)
        PlayerDriver = Vehicle(PlayerOwner.Pawn).Driver;

    CollectFriendMarkers(self, Markers);
    CollectTags(self, Tags);
    foreach DynamicActors(class'Pawn', P)
    {
        if (P == PlayerOwner.Pawn || P == PlayerDriver
            || (!P.IsA('Monster') && P.GetTeamNum() != 255 && P.GetTeamNum() == PlayerOwner.GetTeamNum())
            || (Vehicle(P) != None && (!Vehicle(P).bDriving || P.GetVehicleBase() != None)))
            continue;

        Entry.Target = P;
        Marker = FindFriendMarker(P, Markers);
        if (Marker == None)
        {
            Entry.Tag = FindTag(P, Tags);
            Enemies[Enemies.Length] = Entry;
            Entry.Tag = None;
        }
        else
        {
            Entry.FriendName = Marker.playerowner;
            Friends[Friends.Length] = Entry;
            Entry.FriendName = "";
        }
    }
}

simulated function bool HasClearTrace(out HealthTarget Entry, Pawn Viewer, vector ViewerEye)
{
    local vector TargetTop, ViewerMove, TargetMove;
    local float Now;

    TargetTop = Entry.Target.Location + Entry.Target.CollisionHeight * vect(0,0,1);
    Now = Level.TimeSeconds;
    ViewerMove = ViewerEye - Entry.LastViewerEye;
    TargetMove = TargetTop - Entry.LastTargetTop;

    // Keep the result briefly unless the view pawn or either trace endpoint moves significantly.
    if (Entry.TraceViewer != Viewer || Now >= Entry.NextTraceTime
        || (ViewerMove dot ViewerMove) >= TraceMoveDistanceSquared
        || (TargetMove dot TargetMove) >= TraceMoveDistanceSquared)
    {
        Entry.bClearTrace = Entry.Target.FastTrace(TargetTop, ViewerEye);
        Entry.TraceViewer = Viewer;
        Entry.LastViewerEye = ViewerEye;
        Entry.LastTargetTop = TargetTop;
        Entry.NextTraceTime = Now + TraceInterval;
    }

    return Entry.bClearTrace;
}

defaultproperties
{
	bHidden=True
	RemoteRole=ROLE_None
	bGameRelevant=True
	bBlockZeroExtentTraces=False
	bBlockNonZeroExtentTraces=False
}
