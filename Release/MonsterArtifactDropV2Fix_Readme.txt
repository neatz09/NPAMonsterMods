Monster Artifact Drop v2 Fix  -  version 1.0
=============================================
Original mutator by Shaun Goeppinger (2011). This is a fixed, renamed build
(package MonsterArtifactDropV2Fix) so it cannot conflict with the original
MonsterArtifactDropv2 package.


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
Redirect\MonsterArtifactDropV2Fix.u.uz2  compressed, for redirect servers
Source\MonsterArtifactDropV2Fix\         UnrealScript source


INSTALL
-------
1. Copy the files from System\ into your UT2004\System folder.
2. Add the mutator "Monster Artifact Drop v2 Fix", or on a server:
     ?Mutator=MonsterArtifactDropV2Fix.MutMonsterDrop
3. Do not run it together with the old MonsterArtifactDropv2 mutator, or
   monsters will drop items twice.

The mutator adds itself to ServerPackages, so no ServerPackages line is
needed.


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


REDIRECT (FAST DOWNLOAD)
------------------------
Upload Redirect\MonsterArtifactDropV2Fix.u.uz2 to your redirect host. The
server itself still needs the uncompressed .u in System\.


BUILDING FROM SOURCE
--------------------
1. Copy Source\MonsterArtifactDropV2Fix into your UT2004 folder (next to
   System\).
2. In UT2004.ini add at the end of the EditPackages= lines:
     EditPackages=MonsterArtifactDropV2Fix
3. Delete any old MonsterArtifactDropV2Fix.u / .ucl from System\, then run
     ucc make
   from the System folder.
