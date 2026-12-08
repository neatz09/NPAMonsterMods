//==============================================================================
// Q2Insane - Quake II "misc_insane" (the Insane Marine). See game/m_insane.c.
// DOESN'T ATTACK: he shuffles about screaming and now and then collapses and
// beats the floor. Scenery for the Quake II map imports; Q2InsaneCrucified is
// the one nailed to a cross.
//==============================================================================
class Q2Insane extends Q2Monster;

var Material RandomSkins[3];
var sound FistSound, ShakeSound, MoanSound, ScreamSounds[8];

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();
	Skins[0] = RandomSkins[Rand(3)];
}

// No attack: sometimes he falls down (insane_checkdown) instead.
function RangedAttack(Actor A)
{
	if ( bShotAnim || Physics != PHYS_Walking )
		return;
	if ( FRand() < 0.05 )
		StartAttack('FallDown');
}

function bool ChainAttack(name Finished)
{
	switch ( Finished )
	{
		case 'FallDown':
			ChainAnim('OnGround');
			return true;
		case 'OnGround':
			// insane_checkup
			if ( FRand() < 0.5 )
				ChainAnim('OnGround');
			else
				ChainAnim('GetUp');
			return true;
	}
	return false;
}

// insane_pain: the player's pain sounds, chosen by health
function PlayTakeHit(vector HitLocation, int Damage, class<DamageType> DamageType)
{
	local int i;

	if ( Level.TimeSeconds < NextPainTime )
		return;
	NextPainTime = Level.TimeSeconds + PainDebounce;

	PlayDirectionalHit(HitLocation);
	if ( Health < 25 )
		i = 0;
	else if ( Health < 50 )
		i = 1;
	else if ( Health < 75 )
		i = 2;
	else
		i = 3;
	PlaySound(HitSound[i], SLOT_Pain, 2 * TransientSoundVolume,, 400);
}

// animation notifies
function Fist()
{
	PlaySound(FistSound, SLOT_Misc);
}

function Shake()
{
	PlaySound(ShakeSound, SLOT_Talk);
}

function Moan()
{
	PlaySound(MoanSound, SLOT_Talk);
}

function Scream()
{
	PlaySound(ScreamSounds[Rand(8)], SLOT_Talk);
}

defaultproperties
{
	RandomSkins(0)=Texture'NPAQ2Textures.Skins.Q2Insane'
	RandomSkins(1)=Texture'NPAQ2Textures.Skins.Q2Insane2'
	RandomSkins(2)=Texture'NPAQ2Textures.Skins.Q2Insane3'
	FistSound=Sound'NPAQ2Sounds.Q2.Q2InsaneFist'
	ShakeSound=Sound'NPAQ2Sounds.Q2.Q2InsaneShake'
	MoanSound=Sound'NPAQ2Sounds.Q2.Q2InsaneMoan'
	ScreamSounds(0)=Sound'NPAQ2Sounds.Q2.Q2InsaneScream1'
	ScreamSounds(1)=Sound'NPAQ2Sounds.Q2.Q2InsaneScream2'
	ScreamSounds(2)=Sound'NPAQ2Sounds.Q2.Q2InsaneScream3'
	ScreamSounds(3)=Sound'NPAQ2Sounds.Q2.Q2InsaneScream4'
	ScreamSounds(4)=Sound'NPAQ2Sounds.Q2.Q2InsaneScream5'
	ScreamSounds(5)=Sound'NPAQ2Sounds.Q2.Q2InsaneScream6'
	ScreamSounds(6)=Sound'NPAQ2Sounds.Q2.Q2InsaneScream7'
	ScreamSounds(7)=Sound'NPAQ2Sounds.Q2.Q2InsaneScream8'
	bMeleeFighter=False
	ScoringValue=1
	Health=100
	GroundSpeed=60.000000
	WaterSpeed=60.000000
	AirSpeed=60.000000
	Mass=300.000000
	HitSound(0)=Sound'NPAQ2Sounds.Q2.Q2MalePain25'
	HitSound(1)=Sound'NPAQ2Sounds.Q2.Q2MalePain50'
	HitSound(2)=Sound'NPAQ2Sounds.Q2.Q2MalePain75'
	HitSound(3)=Sound'NPAQ2Sounds.Q2.Q2MalePain100'
	DeathSound(0)=Sound'NPAQ2Sounds.Q2.Q2MaleDeath1'
	DeathSound(1)=Sound'NPAQ2Sounds.Q2.Q2MaleDeath2'
	DeathSound(2)=Sound'NPAQ2Sounds.Q2.Q2MaleDeath3'
	DeathSound(3)=Sound'NPAQ2Sounds.Q2.Q2MaleDeath4'
	ChallengeSound(0)=Sound'NPAQ2Sounds.Q2.Q2InsaneScream1'
	ChallengeSound(1)=Sound'NPAQ2Sounds.Q2.Q2InsaneScream3'
	ChallengeSound(2)=Sound'NPAQ2Sounds.Q2.Q2InsaneScream5'
	ChallengeSound(3)=Sound'NPAQ2Sounds.Q2.Q2InsaneMoan'
	Mesh=VertMesh'NPAQ2Models.Q2InsaneMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Insane'
}
