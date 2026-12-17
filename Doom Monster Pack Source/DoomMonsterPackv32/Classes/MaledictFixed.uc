class MaledictFixed extends Maledict config(DoomMonsters);

function SummonSouls()
{
    local vector Forward, Side, Up, SpawnLocation;
    local int Attempt;
    local MaledictForgotten Add;
    local Invasion Match;

    if (Role != ROLE_Authority || Controller == None)
        return;

    LastSummonTime = Level.TimeSeconds;
    GetAxes(Rotation, Forward, Side, Up);
    if (Rand(2) == 1)
        Side *= -1;

    Match = Invasion(Level.Game);
    for (Attempt = 0; Attempt < 2 && MonsterCounter < ForgottenSpawnLimit; ++Attempt)
    {
        SpawnLocation = Location + 100 * Forward + 10 * Rand(10) * Side + 10 * Rand(10) * Up;
        Add = Spawn(class'MaledictForgotten', self,, SpawnLocation, Rotation);
        if (Add == None || Add.bDeleteMe || Add.Health <= 0)
            continue;

        Add.Summoner = self;
        ++MonsterCounter;
        if (Match != None)
            ++Match.NumMonsters;
        else if (Level.Game != None && Level.Game.IsA('MMInvasion'))
        {
            // NPAMonsterManager's game extends xTeamGame, not Invasion; its Killed still takes
            // one off NumMonsters for each Forgotten, so count it here by name, with no import.
            Level.Game.SetPropertyText("NumMonsters", string(int(Level.Game.GetPropertyText("NumMonsters")) + 1));
        }
    }
}

function ReleaseForgotten()
{
    MonsterCounter = Max(0, MonsterCounter - 1);
}
