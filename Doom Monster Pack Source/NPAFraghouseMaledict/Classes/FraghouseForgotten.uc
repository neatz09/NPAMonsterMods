class FraghouseForgotten extends MaledictForgotten;

var FHI CountedMatch;

simulated function Destroyed()
{
    if (Role == ROLE_Authority && CountedMatch != None)
    {
        // FHI.Killed already accounts for combat deaths. A live removal
        // skips Pawn.Died, so it releases its own registration here.
        if (Health > 0 && CountedMatch == Level.Game && !Level.bLevelChange)
            --CountedMatch.NumMonsters;
        CountedMatch = None;
    }

    Super.Destroyed();
}
