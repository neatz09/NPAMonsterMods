class ExtremeBossWaveRules extends GameRules;

var MutExtremeBossWaves Adapter;

function ScoreKill(Controller Killer, Controller Killed)
{
    if (Adapter != None && Killed != None && Monster(Killed.Pawn) != None
        && Killed.Pawn.Health <= 0)
        Adapter.TryHandoff(Killed.Pawn);
    Super.ScoreKill(Killer, Killed);
}
