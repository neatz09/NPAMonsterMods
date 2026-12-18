class ItemDropInv extends Powerups;

var() class<Actor> ItemToDrop;
var() float DropLifeSpan;
var Actor Dropped;        // what DropFrom spawned; None when the spot left no room (Spawn failed)

function DropFrom(vector StartLocation)
{
	local vector X, Y, Z;
	local vector DropVelocity, SpawnLoc;
	local Actor A;
	local Pickup P;

	if(Pawn(Owner)!=None)
	{
		DropVelocity = Vector(Pawn(Owner).GetViewRotation());
		DropVelocity = DropVelocity * ((Pawn(Owner).Velocity Dot DropVelocity) + 300) + Vect(0,0,200);

		GetAxes(Pawn(Owner).GetViewRotation(), X, Y, Z);
		SpawnLoc = StartLocation + 0.8 * Pawn(Owner).CollisionRadius * X - 0.5 * Pawn(Owner).CollisionRadius * Y;
		A = Spawn(ItemToDrop,Pawn(Owner),,SpawnLoc);
		Dropped = A;
		if ( A != None )
		{
			A.LifeSpan = DropLifeSpan;

			P = Pickup(A);
			if(P != None)
			{
				// InitDroppedPickupFor() sets up a dropped item but parks it in
				// Engine.Pickup's FallingPickup state (and later FadeOut). Both extend
				// Engine.Pickup's own 'Pickup' state, so a touch runs the generic
				// Pickup.Touch(), not the item's override: UDamagePack, health packs etc.
				// then SpawnCopy() a None InventoryType. The player gets the
				// "DOUBLE DAMAGE!" message but EnableUDamage() never runs: no weapon
				// shader and no extra damage. Put the item back in its own 'Pickup' state.
				P.InitDroppedPickupFor(None);
				P.GotoState('Pickup');

				// Pickup.BeginState() starts an 8s timer into FadeOut (same generic
				// Touch problem). Let LifeSpan remove the drop instead; this also makes
				// DropLifeSpan work, which InitDroppedPickupFor() overwrote with 16.
				P.SetTimer(0, false);
				if(DropLifeSpan > 0)
					P.LifeSpan = DropLifeSpan;
			}
			else
			{
				A.SetPhysics(PHYS_Falling);
				A.bAlwaysRelevant = false;
				A.bUpdateSimulatedPosition = true;
				A.LifeSpan = DropLifeSpan;
				A.bIgnoreEncroachers = false;
				A.NetUpdateFrequency = 8;
			}

			A.Velocity = DropVelocity;
		}
	}
}

defaultproperties
{
	// Server only: a monster carries it, no client owns it, and clients never need this package.
	RemoteRole=ROLE_None
}
