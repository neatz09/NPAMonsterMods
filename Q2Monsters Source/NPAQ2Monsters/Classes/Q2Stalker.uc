//==============================================================================
// Q2Stalker - Quake II: Ground Zero "monster_stalker". See m_rogue_stalker.cpp
// in the Quake II rerelease source. A fast spider that shoots green blaster
// bolts (5 damage) on the run, pounces, and claws (5-10 damage) up close.
// Hurt below a quarter of its health it may play dead and heal; hitting it
// then wakes it up. It does not walk on ceilings here.
//==============================================================================
class Q2Stalker extends Q2Monster;

var sound SwingSound, SwingHitSound;
var bool bPlayingDead;           // false death: lying down and healing
var bool bWakeUp;                // hit while playing dead

function RangedAttack(Actor A)
{
	if ( bShotAnim )
		return;
	if ( Controller.InLatentExecution(501) ) // LATENT_MOVETO
		return;

	if ( InMeleeRange(A) )
	{
		if ( FRand() < 0.5 )
			StartAttack('AttackSwingL');
		else
			StartAttack('AttackSwingR');
	}
	else if ( Physics == PHYS_Walking && FRand() < 0.33 && VSize(A.Location - Location) < Q2Scale * 600 )
		StartAttack('AttackPounce');
	else
		StartAttack('AttackShoot');
}

function bool ChainAttack(name Finished)
{
	switch ( Finished )
	{
		case 'FalseDeath':
			ChainAnim('Twitch');
			return true;
		case 'Twitch':
			// stalker_heal: get up once healed or when hit
			if ( bWakeUp || Health >= default.Health )
			{
				bWakeUp = false;
				ChainAnim('Reactivate');
			}
			else
				ChainAnim('Twitch');
			return true;
		case 'Reactivate':
			bPlayingDead = false;
			return false;
	}
	return false;
}

// stalker_shoot_attack: green bolt, 5 damage at 800 Quake II units a second
function FireBlaster()
{
	if ( Controller == None || Controller.Target == None )
		return;
	PlaySound(FireSound, SLOT_Interact);
	FireBolt(class'Q2GreenBolt', Q2Offset(MuzzleOffset), 5, Q2Scale * 800);
}

// stalker_shoot_attack2: a second shot half the time
function FireBlaster2()
{
	if ( FRand() < 0.5 )
		FireBlaster();
}

function Swing()
{
	PlaySound(SwingSound, SLOT_Misc);
}

function SwingHit()
{
	if ( Q2MeleeHit(5 + Rand(6), 0) )
		PlaySound(SwingHitSound, SLOT_Interact);
}

// stalker_do_pounce: leap at the target
function Pounce()
{
	local vector Dir;

	if ( Controller == None || Controller.Target == None )
		return;
	Dir = Controller.Target.Location - Location;
	Dir.Z = 0;
	Velocity = FMin(VSize(Dir) * 1.5, Q2Scale * 800) * Normal(Dir);
	Velocity.Z = Q2Scale * 250;
	SetPhysics(PHYS_Falling);
	PlaySound(SwingSound, SLOT_Misc);
}

function Heal()
{
	Health = Min(Health + 2, default.Health);
	if ( Health >= default.Health / 2 )
		Skins[0] = default.Skins[0];
}

function PlayTakeHit(vector HitLocation, int Damage, class<DamageType> DamageType)
{
	if ( bPlayingDead )
	{
		// stalker_pain: wake up when hit while twitching
		if ( AttackAnim == 'Twitch' )
			bWakeUp = true;
		return;
	}
	if ( Health > 0 && Health < default.Health / 4 && Physics == PHYS_Walking && FRand() < 0.3 )
	{
		// stalker_false_death_start
		bPlayingDead = true;
		bWakeUp = false;
		if ( Controller != None )
			StartAttack('FalseDeath');
		return;
	}
	Super.PlayTakeHit(HitLocation, Damage, DamageType);
}

simulated function AnimEnd(int Channel)
{
	if ( Channel == 0 && bPlayingDead && Health > 0 && !bShotAnim )
		bPlayingDead = false;
	Super.AnimEnd(Channel);
}

defaultproperties
{
	MuzzleOffset=(X=24.000000,Y=0.000000,Z=6.000000)
	Q2Center=0.000000
	FireSound=Sound'NPAQ2Sounds.Q2.Q2SoldierBlaster'
	SwingSound=Sound'NPAQ2Sounds.Q2.Q2StalkerPunch'
	SwingHitSound=Sound'NPAQ2Sounds.Q2.Q2StalkerPunchHit'
	AmbientSound=None
	AmmunitionClass=Class'NPAQ2Monsters.Q2GreenBoltAmmo'
	bMeleeFighter=False
	MeleeRange=50.000000
	ScoringValue=6
	Health=250
	GroundSpeed=400.000000
	WaterSpeed=200.000000
	AirSpeed=400.000000
	JumpZ=420.000000
	Mass=250.000000
	CollisionRadius=44.799999
	CollisionHeight=28.799999
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2StalkerPain'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2StalkerPain'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2StalkerPain'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2StalkerPain'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2StalkerDeath'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2StalkerDeath'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2StalkerDeath'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2StalkerDeath'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2StalkerSight'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2StalkerSight'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2StalkerIdle'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2StalkerIdle'
	Mesh=VertMesh'NPAQ2Models.Q2StalkerMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Stalker'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2StalkerPain'
}
