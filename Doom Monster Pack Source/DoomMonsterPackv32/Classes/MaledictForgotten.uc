class MaledictForgotten extends Forgotten_Weak;

var MaledictFixed Summoner;

simulated function Destroyed()
{
    local MaledictFixed Boss;

    if (Role == ROLE_Authority)
    {
        // Possession changes Owner. Failed spawns never receive a Summoner.
        Boss = Summoner;
        Summoner = None;
        if (Boss != None)
            Boss.ReleaseForgotten();
    }
    Super(Forgotten).Destroyed();
}
