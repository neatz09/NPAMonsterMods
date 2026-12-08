//==============================================================================
// Q2ReckoningBoss - Quake II: The Reckoning "monster_boss5", the final boss:
// a Supertank with a 400-cell power shield whose rockets are heat-seeking
// (40 damage, 500 Quake II units a second). See m_supertank.cpp in the
// Quake II rerelease source.
//==============================================================================
class Q2ReckoningBoss extends Q2Supertank;

defaultproperties
{
	PowerArmor=400
	RocketClass=Class'NPAQ2Monsters.Q2BossHeatRocket'
	ScoringValue=35
	Mesh=VertMesh'NPAQ2Models.Q2Boss5Mesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Boss5'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2Boss5Pain'
}
