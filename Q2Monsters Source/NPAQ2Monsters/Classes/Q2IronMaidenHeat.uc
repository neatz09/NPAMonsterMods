//==============================================================================
// Q2IronMaidenHeat - Quake II: The Reckoning "monster_chick_heat". The Iron
// Maiden with heat-seeking rockets (Q2HeatRocket). See m_chick.cpp in the
// Quake II rerelease source.
//==============================================================================
class Q2IronMaidenHeat extends Q2IronMaiden;

defaultproperties
{
	AmmunitionClass=Class'NPAQ2Monsters.Q2HeatRocketAmmo'
	ScoringValue=8
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2IronMaidenHeat'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2IronMaidenHeatPain'
}
