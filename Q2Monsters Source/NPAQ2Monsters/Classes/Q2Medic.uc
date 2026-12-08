//==============================================================================
// Q2Medic - Quake II "monster_medic". See game/m_medic.c.
// Two blaster shots, then usually a twelve-shot hyperblaster burst (2 damage
// a bolt). The Quake II Medic also revives dead monsters with its cable;
// that is not ported.
//==============================================================================
class Q2Medic extends Q2Monster;

function RangedAttack(Actor A)
{
	if ( bShotAnim )
		return;
	if ( Controller.InLatentExecution(501) ) // LATENT_MOVETO
		return;
	StartAttack('AttackBlaster');
}

function bool ChainAttack(name Finished)
{
	// medic_continue
	if ( Finished == 'AttackBlaster' && TargetStillValid() && FRand() <= 0.95 )
	{
		ChainAnim('AttackHyper');
		return true;
	}
	return false;
}

// animation notify
function FireBlaster()
{
	PlaySound(FireSound, SLOT_Interact);
	SpawnProjectileFrom(Q2Offset(MuzzleOffset));
}

defaultproperties
{
	MuzzleOffset=(X=12.100000,Y=5.400000,Z=16.500000)
	FireSound=Sound'NPAQ2Sounds.Q2.Q2MedicBlaster'
	AmmunitionClass=Class'NPAQ2Monsters.Q2MedicAmmo'
	bMeleeFighter=False
	ScoringValue=8
	Health=300
	GroundSpeed=397.000000
	WaterSpeed=200.000000
	AirSpeed=397.000000
	Mass=400.000000
	CollisionRadius=38.400002
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2MedicPain1'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2MedicPain2'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2MedicPain1'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2MedicPain2'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2MedicDeath'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2MedicDeath'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2MedicDeath'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2MedicDeath'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2MedicSight'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2MedicSight'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2MedicSearch'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2MedicIdle'
	Mesh=VertMesh'NPAQ2Models.Q2MedicMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Medic'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2MedicPain'
}
