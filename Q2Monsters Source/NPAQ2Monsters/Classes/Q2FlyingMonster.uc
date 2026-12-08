//==============================================================================
// Q2FlyingMonster
// Base class for the Quake II monsters that fly (Flyer, Icarus, Technician).
// Like the Gasbag they move in PHYS_Flying and drop when they die.
//==============================================================================
class Q2FlyingMonster extends Q2Monster
	abstract;

function SetMovementPhysics()
{
	SetPhysics(PHYS_Flying);
}

singular function Falling()
{
	SetPhysics(PHYS_Flying);
}

defaultproperties
{
	bCanFly=True
	AirAnims(0)="RunF"
	AirAnims(1)="RunF"
	AirAnims(2)="RunF"
	AirAnims(3)="RunF"
	TakeoffAnims(0)="RunF"
	TakeoffAnims(1)="RunF"
	TakeoffAnims(2)="RunF"
	TakeoffAnims(3)="RunF"
	LandAnims(0)="RunF"
	LandAnims(1)="RunF"
	LandAnims(2)="RunF"
	LandAnims(3)="RunF"
	DodgeAnims(0)="RunF"
	DodgeAnims(1)="RunF"
	DodgeAnims(2)="RunF"
	DodgeAnims(3)="RunF"
	AirStillAnim="Idle_Rest"
	TakeoffStillAnim="Idle_Rest"
	TurnLeftAnim="Idle_Rest"
	TurnRightAnim="Idle_Rest"
}
