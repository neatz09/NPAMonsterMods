//==============================================================================
// Q2PhalanxGladiator - Quake II: The Reckoning "monster_gladb". See
// m_gladiator.cpp in the Quake II rerelease source. Cleaver swings like the
// Gladiator, but fires two plasma balls (35 damage, then half that, plus a
// blast) from a phalanx cannon, and a power shield takes two thirds of the
// damage it is dealt until its 250 cells run out.
//==============================================================================
class Q2PhalanxGladiator extends Q2Gladiator;

var int ShieldPower;             // power shield cells; each absorbs 2 damage
var bool bSecondShot;

function RangedAttack(Actor A)
{
	if ( !bShotAnim )
		bSecondShot = false;
	Super.RangedAttack(A);
}

// gladbGun: at the saved spot, then save the target's eyes for the next shot
function FirePlasma()
{
	local vector Start;
	local Q2PlasmaBall B;

	if ( Controller == None )
		return;
	Start = Q2Offset(MuzzleOffset);
	B = Spawn(class'Q2PlasmaBall',,, Start, rotator(RailSpot - Start));
	if ( B != None && bSecondShot )
	{
		B.Damage *= 0.5;
		B.RadiusDamage *= 0.5;
	}
	bSecondShot = true;
	RailSpot = TargetEyes();
}

// CheckPowerArmor (power shield)
function TakeDamage(int Damage, Pawn InstigatedBy, vector HitLocation, vector Momentum, class<DamageType> DamageType)
{
	local int Save;

	if ( ShieldPower > 0 && Health > 0 && Damage > 0 )
	{
		Save = Min(Max(1, 2 * Damage / 3), 2 * ShieldPower);
		ShieldPower -= Max(1, Save / 2);
		Damage -= Save;
		if ( EffectIsRelevant(HitLocation, false) )
			Spawn(class'LinkProjSparks',,, HitLocation, rotator(HitLocation - Location));
	}
	Super.TakeDamage(Damage, InstigatedBy, HitLocation, Momentum, DamageType);
}

defaultproperties
{
	ShieldPower=250
	ChargeSound=Sound'NPAQ2Sounds.Q2.Q2PlasmaShot'
	ScoringValue=10
	Health=250
	Mass=350.000000
	Mesh=VertMesh'NPAQ2Models.Q2PhalanxMesh'
	Skins(0)=Texture'NPAQ2Textures.Skins.Q2Phalanx'
	PainSkin=Texture'NPAQ2Textures.Skins.Q2PhalanxPain'
}
