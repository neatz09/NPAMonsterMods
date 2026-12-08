//==============================================================================
// Q2MedicCommander - Quake II: Ground Zero "monster_medic_commander". See
// m_medic.cpp in the Quake II rerelease source. A tougher Medic with green
// blaster2 bolts that calls in reinforcements (soldiers, infantry, gunners,
// medics, gladiators). Reviving the dead is not ported.
//==============================================================================
class Q2MedicCommander extends Q2Medic;

struct Reinforcement
{
	var class<Monster> MonsterClass;
	var int Strength;            // how strong the pick may be (Quake II slots)
};

var Reinforcement Reinforcements[7];
var vector SpawnOffsets[3];
var sound SpawnCallSound;

function RangedAttack(Actor A)
{
	if ( bShotAnim )
		return;
	if ( Controller.InLatentExecution(501) ) // LATENT_MOVETO
		return;
	// medic_attack: call for help now and then while there is room
	if ( !InMeleeRange(A) && MinionSlotsLeft() > 0 && FRand() < 0.25 )
		StartAttack('AttackSpawn');
	else
		StartAttack('AttackBlaster');
}

function FireBlaster()
{
	if ( Controller == None )
		return;
	PlaySound(FireSound, SLOT_Interact);
	FireBolt(class'Q2GreenBolt', Q2Offset(MuzzleOffset), 2, Q2Scale * 1000);
}

// medic_start_spawn
function StartSpawn()
{
	PlaySound(SpawnCallSound, SLOT_Talk);
}

// medic_determine_spawn / medic_finish_spawn: up to three, weaker ones on
// lower difficulty; at its sides and behind it, out of its line of fire
function SpawnReinforcements()
{
	local int i, n, MaxPick;

	if ( Controller == None )
		return;
	MaxPick = 2 + int(Level.Game.GameDifficulty / 2);
	n = Min(3, MinionSlotsLeft());
	for ( i = 0; i < n; i++ )
		SpawnMinion(PickReinforcement(MaxPick), Q2Offset(SpawnOffsets[i]));
}

function class<Monster> PickReinforcement(int MaxPick)
{
	local int i, j;

	for ( i = 0; i < 20; i++ )
	{
		j = Rand(7);
		if ( Reinforcements[j].Strength <= MaxPick )
			return Reinforcements[j].MonsterClass;
	}
	return Reinforcements[0].MonsterClass;
}

defaultproperties
{
	Reinforcements(0)=(MonsterClass=Class'NPAQ2Monsters.Q2SoldierLight',Strength=1)
	Reinforcements(1)=(MonsterClass=Class'NPAQ2Monsters.Q2Soldier',Strength=2)
	Reinforcements(2)=(MonsterClass=Class'NPAQ2Monsters.Q2SoldierSS',Strength=2)
	Reinforcements(3)=(MonsterClass=Class'NPAQ2Monsters.Q2Infantry',Strength=3)
	Reinforcements(4)=(MonsterClass=Class'NPAQ2Monsters.Q2Gunner',Strength=4)
	Reinforcements(5)=(MonsterClass=Class'NPAQ2Monsters.Q2Medic',Strength=5)
	Reinforcements(6)=(MonsterClass=Class'NPAQ2Monsters.Q2Gladiator',Strength=6)
	SpawnOffsets(0)=(X=10.000000,Y=60.000000,Z=8.000000)
	SpawnOffsets(1)=(X=10.000000,Y=-60.000000,Z=8.000000)
	SpawnOffsets(2)=(X=-60.000000,Y=0.000000,Z=8.000000)
	MaxMinions=3
	SpawnCallSound=Sound'NPAQ2Sounds.Q2.Q2MedicCommanderSpawnCall'
	FireSound=Sound'NPAQ2Sounds.Q2.Q2MedicCommanderBlaster'
	AmmunitionClass=Class'NPAQ2Monsters.Q2GreenBoltAmmo'
	ScoringValue=12
	Health=600
	Mass=600.000000
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2MedicCommanderPain1'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2MedicCommanderPain2'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2MedicCommanderPain1'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2MedicCommanderPain2'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2MedicCommanderDeath'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2MedicCommanderDeath'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2MedicCommanderDeath'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2MedicCommanderDeath'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2MedicCommanderSight'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2MedicCommanderSight'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2MedicCommanderSearch'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2MedicCommanderIdle'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2MedicCommander'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2MedicCommanderPain'
}
