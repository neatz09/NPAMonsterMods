Monster Artifact Drop v2 Fix  -  version 1.1
=============================================
Original mutator by Shaun Goeppinger (2011). This is a fixed, renamed build
(package MonsterArtifactDropV2Fix) so it cannot conflict with the original
MonsterArtifactDropv2 package.


WHAT'S NEW IN 1.1
-----------------
- Server-only. The mutator no longer adds itself to ServerPackages and
  clients never load or download it; every item it drops is a stock pickup
  or one from a package the server already sends. Players who still have
  version 1.0 can join a 1.1 server.
- Optional context loot tables: a monster's drop can depend on the wave it
  died in, its monster package and, with NPA MonsterManager and NPA Elites,
  whether it was a Champion or an Elite. See CONTEXT TABLES below. Without
  LootRules the mutator drops exactly as 1.0 did, at the same odds.
- A monster the game removes because it is stuck (Invasion's wave-timeout
  cull, or a monster that kills itself for having no path) drops nothing.
  A monster that dies to a player, another monster, its own splash damage,
  a fall or lava still drops as usual.


WHAT'S FIXED IN 1.0
-------------------
- Items dropped by monsters now work properly when picked up. Before, a
  dropped pickup was left in its "falling" state, and touching it gave the
  player nothing: a dropped UDamage showed its message but never enabled the
  weapon overlay or double damage, and health packs could log
  "Accessed None 'Copy'".
- DropLifeSpan now controls how long a dropped item stays. Before, every
  drop faded out after a fixed 8 seconds. Items now disappear when their
  DropLifeSpan runs out (0 = never).


CONTENTS
--------
System\MonsterArtifactDropV2Fix.u        the mutator
System\MonsterArtifactDropV2Fix.ucl      mutator list entry
Source\MonsterArtifactDropV2Fix\         UnrealScript source


INSTALL
-------
1. Copy the files from System\ into your UT2004\System folder.
2. Add the mutator "Monster Artifact Drop v2 Fix", or on a server:
     ?Mutator=MonsterArtifactDropV2Fix.MutMonsterDrop
3. Do not run it together with the old MonsterArtifactDropv2 mutator, or
   monsters will drop items twice.

The mutator is server-only: do not add it to ServerPackages. If your
server's ini has a ServerPackages=MonsterArtifactDropV2Fix line from an
older setup, remove it, or clients are sent a package they never use.


SETTINGS
--------
Settings are still stored in System\MonsterDropSettings.ini, but in a new
section. To keep your old drop list, copy the lines from
  [MonsterArtifactDropv2.MutMonsterDrop]
into
  [MonsterArtifactDropV2Fix.MutMonsterDrop]

Example:
  [MonsterArtifactDropV2Fix.MutMonsterDrop]
  OverallMonsterDropChance=0.25
  ItemsToDrop=(Item="XPickups.UDamagePack",DropChance=0.1,DropLifeSpan=20,bShowMessage=True,MessageColour=(B=255,G=0,R=255,A=255),ItemNameColour=(B=255,G=0,R=255,A=255))


CONTEXT TABLES (OPTIONAL)
-------------------------
Add LootRules and LootItems lines to the same section. When any LootRules
line is present, a monster's drop is rolled when it dies, from the first
matching rule's table instead of ItemsToDrop; every matching rule with
bBonus=True rolls as well. A monster no rule matches uses ItemsToDrop and
OverallMonsterDropChance as before.

  LootRules=(Table="late",FirstWave=5,LastWave=0,MinTier=0,Packs="",OverallChance=0.5,bBonus=False)
  LootRules=(Table="elite",FirstWave=0,LastWave=0,MinTier=1,Packs="",OverallChance=1,bBonus=True)
  LootItems=(Table="late",Item="XPickups.SuperHealthPack",DropChance=1,DropLifeSpan=20,bShowMessage=True,MessageColour=(B=255,G=0,R=255,A=255),ItemNameColour=(B=255,G=0,R=255,A=255))
  LootItems=(Table="elite",Item="XPickups.UDamagePack",DropChance=1,DropLifeSpan=20,bShowMessage=True,MessageColour=(B=255,G=0,R=255,A=255),ItemNameColour=(B=255,G=0,R=255,A=255))

  FirstWave, LastWave  one-based wave range; 0 = no limit
  MinTier              0 any monster, 1 Champion or Elite, 2 Elite
                       (needs NPA MonsterManager and NPA Elites; without
                       them every monster counts as tier 0)
  Packs                monster packages, comma separated; empty = any
  OverallChance        this table's roll, like OverallMonsterDropChance
  bLogLoot=True        logs one NPALoot line per table rolled (for testing)

NPA Studio's Loot Tables page edits these lines and shows the odds for any
wave, tier and pack.


BUILDING FROM SOURCE
--------------------
1. Copy Source\MonsterArtifactDropV2Fix into your UT2004 folder (next to
   System\).
2. In UT2004.ini add at the end of the EditPackages= lines:
     EditPackages=MonsterArtifactDropV2Fix
3. Delete any old MonsterArtifactDropV2Fix.u / .ucl from System\, then run
     ucc make
   from the System folder.
