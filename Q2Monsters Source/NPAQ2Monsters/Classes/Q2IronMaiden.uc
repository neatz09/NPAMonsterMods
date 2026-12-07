//==============================================================================
// Q2IronMaiden - Quake II "monster_chick" (the Iron Maiden). See game/m_chick.c.
// Rockets (50 damage) that she keeps firing while she can see the target, or
// claw slashes (10-15 damage) up close.
//==============================================================================
class Q2IronMaiden extends Q2Monster;

var sound PreRocketSound, ReloadSound, SwingSound, SlashSound, MoanSound;

function RangedAttack(Actor A)
{
	if ( bShotAnim )
		return;
	if ( Controller.InLatentExecution(501) ) // LATENT_MOVETO
		return;

	if ( InMeleeRange(A) )
		StartAttack('AttackSlashStart');
	else
		StartAttack('AttackRocketStart');
}

function bool ChainAttack(name Finished)
{
	switch ( Finished )
	{
		case 'AttackRocketStart':
			ChainAnim('AttackRocket');
			return true;
		case 'AttackRocket':
			// chick_rerocket
			if ( TargetStillValid() && !InMeleeRange(Controller.Target) && FRand() <= 0.6 )
				ChainAnim('AttackRocket');
			else
				ChainAnim('AttackRocketEnd');
			return true;
		case 'AttackSlashStart':
			ChainAnim('AttackSlash');
			return true;
		case 'AttackSlash':
			// chick_reslash
			if ( Controller.Target != None && InMeleeRange(Controller.Target) && FRand() <= 0.9
				&& (Pawn(Controller.Target) == None || Pawn(Controller.Target).Health > 0) )
				ChainAnim('AttackSlash');
			else
				ChainAnim('AttackSlashEnd');
			return true;
	}
	return false;
}

// animation notifies
function PreRocket()
{
	PlaySound(PreRocketSound, SLOT_Misc);
}

function FireRocket()
{
	PlaySound(FireSound, SLOT_Interact);
	SpawnProjectileFrom(Q2Offset(MuzzleOffset));
}

function Reload()
{
	PlaySound(ReloadSound, SLOT_Misc);
}

function Slash()
{
	PlaySound(SwingSound, SLOT_Misc);
	if ( Q2MeleeHit(10 + Rand(6), 10000) )
		PlaySound(SlashSound, SLOT_Interact);
}

function Moan()
{
	PlaySound(MoanSound, SLOT_Talk);
}

defaultproperties
{
	MuzzleOffset=(X=24.800000,Y=-9.000000,Z=39.000000)
	Q2Center=28.000000
	FireSound=Sound'NPAQ2Sounds.Q2.Q2IronMaidenRocket'
	PreRocketSound=Sound'NPAQ2Sounds.Q2.Q2IronMaidenPreRocket'
	ReloadSound=Sound'NPAQ2Sounds.Q2.Q2IronMaidenReload'
	SwingSound=Sound'NPAQ2Sounds.Q2.Q2IronMaidenSwing'
	SlashSound=Sound'NPAQ2Sounds.Q2.Q2IronMaidenSlash'
	MoanSound=Sound'NPAQ2Sounds.Q2.Q2IronMaidenIdle2'
	AmmunitionClass=Class'NPAQ2Monsters.Q2RocketAmmo'
	bMeleeFighter=False
	ScoringValue=7
	Health=175
	GroundSpeed=120.000000
	WaterSpeed=120.000000
	AirSpeed=120.000000
	Mass=200.000000
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2IronMaidenPain1'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2IronMaidenPain2'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2IronMaidenPain3'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2IronMaidenPain2'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2IronMaidenDeath1'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2IronMaidenDeath2'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2IronMaidenDeath1'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2IronMaidenDeath2'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2IronMaidenSight'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2IronMaidenSight'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2IronMaidenSearch'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2IronMaidenIdle1'
	Mesh=VertMesh'NPAQ2Models.Q2IronMaidenMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2IronMaiden'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2IronMaidenPain'
}
