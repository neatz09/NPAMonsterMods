//==============================================================================
// Q2TankCommander - Quake II "monster_tank_commander": the Tank with the red
// commander skin and 1000 health.
//==============================================================================
class Q2TankCommander extends Q2Tank;

defaultproperties
{
	ScoringValue=20
	Health=1000
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2TankCommander'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2TankCommanderPain'
}
