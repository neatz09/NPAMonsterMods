class MaledictFraghouse extends MaledictFixed;

function SummonSouls()
{
    local FHI Match;
    local FraghouseForgotten Add;
    local vector Forward, Side, Up, SpawnLocation;
    local int Attempt;

    if (Role != ROLE_Authority || Controller == None)
        return;

    Match = FHI(Level.Game);
    if (Match == None)
    {
        Super.SummonSouls();
        return;
    }

    // Keep v3.1's native notify, placement and cap. Only the add class and
    // the game counter differ, because v3.1 hard-codes its stock add class.
    LastSummonTime = Level.TimeSeconds;
    GetAxes(Rotation, Forward, Side, Up);
    if (Rand(2) == 1)
        Side *= -1;

    for (Attempt = 0; Attempt < 2 && MonsterCounter < ForgottenSpawnLimit; ++Attempt)
    {
        SpawnLocation = Location + 100 * Forward + 10 * Rand(10) * Side + 10 * Rand(10) * Up;
        Add = Spawn(class'FraghouseForgotten', self,, SpawnLocation, Rotation);
        if (Add == None || Add.bDeleteMe || Add.Health <= 0)
            continue;

        Add.Summoner = self;
        Add.CountedMatch = Match;
        ++MonsterCounter;
        ++Match.NumMonsters;
    }
}
