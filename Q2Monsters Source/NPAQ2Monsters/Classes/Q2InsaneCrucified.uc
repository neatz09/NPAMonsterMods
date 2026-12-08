//==============================================================================
// Q2InsaneCrucified - Quake II "misc_insane" with spawnflag 8: an Insane Marine
// nailed to a cross. DOESN'T ATTACK OR MOVE: he hangs where the map puts him,
// moaning, and struggles when hurt. For the Quake II map imports.
//==============================================================================
class Q2InsaneCrucified extends Q2Insane;

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();
	SetPhysics(PHYS_None);
	LoopAnim('Cross', 1.0);
}

function SetMovementPhysics()
{
	SetPhysics(PHYS_None);
}

singular function Falling()
{
	SetPhysics(PHYS_None);
}

function RangedAttack(Actor A);

// insane_pain: struggle on the cross
function PlayTakeHit(vector HitLocation, int Damage, class<DamageType> DamageType)
{
	if ( Level.TimeSeconds < NextPainTime )
		return;
	NextPainTime = Level.TimeSeconds + PainDebounce;
	PlayAnim('CrossStruggle', 1.0, 0.1);
	PlaySound(HitSound[Rand(4)], SLOT_Pain, 2 * TransientSoundVolume,, 400);
}

simulated function AnimEnd(int Channel)
{
	if ( Channel == 0 && Health > 0 )
	{
		LoopAnim('Cross', 1.0, 0.1);
		return;
	}
	Super.AnimEnd(Channel);
}

// insane_die: the body stays on the cross
simulated function PlayDirectionalDeath(vector HitLoc)
{
	PlayAnim('CrossStruggle', 1.0, 0.1);
}

simulated function PlayDying(class<DamageType> DamageType, vector HitLoc)
{
	Super.PlayDying(DamageType, HitLoc);
	Velocity = vect(0,0,0);
	SetPhysics(PHYS_None);
}

defaultproperties
{
	bPhysicsAnimUpdate=False
	bCanWalk=False
	GroundSpeed=0.000000
	WaterSpeed=0.000000
	AirSpeed=0.000000
}
