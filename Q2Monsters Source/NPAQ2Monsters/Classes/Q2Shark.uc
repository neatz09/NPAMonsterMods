//==============================================================================
// Q2Shark - Quake II "monster_flipper" (the Barracuda Shark). See
// game/m_flipper.c. WATER ONLY: it swims and bites (5 damage, twice a bite).
// Out of the water it cannot move, as in Quake II, so it belongs in maps with
// water (the Quake II map imports), not in random Invasion waves.
//==============================================================================
class Q2Shark extends Q2Monster;

var sound ChompSound;

function RangedAttack(Actor A)
{
	if ( bShotAnim )
		return;
	if ( InMeleeRange(A) )
		StartAttack('AttackBite');
}

// animation notifies
function Chomp()
{
	PlaySound(ChompSound, SLOT_Interact);
}

function Bite()
{
	Q2MeleeHit(5, 0);
}

defaultproperties
{
	Q2Center=6.000000
	ChompSound=Sound'NPAQ2Sounds.Q2.Q2SharkChomp'
	bMeleeFighter=True
	bCanWalk=False
	bCanSwim=True
	UnderWaterTime=-1.000000
	ScoringValue=2
	Health=50
	GroundSpeed=0.000000
	WaterSpeed=384.000000
	AirSpeed=384.000000
	Mass=100.000000
	CollisionRadius=25.600000
	CollisionHeight=22.400000
	IdleSwimAnim="Idle_Rest"
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2SharkPain1'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2SharkPain2'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2SharkPain1'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2SharkPain2'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2SharkDeath'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2SharkDeath'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2SharkDeath'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2SharkDeath'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2SharkSight'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2SharkSight'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2SharkSearch'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2SharkIdle'
	Mesh=VertMesh'NPAQ2Models.Q2SharkMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Shark'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2SharkPain'
}
