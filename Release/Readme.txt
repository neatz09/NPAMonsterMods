NPA Monster Manager v1.0
========================
For Unreal Tournament 2004 (Invasion and NPA Extreme Invasion)

Manage which monsters are used, tune their size, health, speed, score and
damage, randomize them, and build custom wave lists. Based on Monster
Manager 1.8, renamed to NPAMonsterManager so it can be installed next to
the old version without conflicts as well as preserve the original source.


WHAT'S NEW IN v1.0
------------------
- 3D monster preview in the config menu:
    * Monsters tab: preview of the selected monster.
    * Monster Cfg tab: preview of the monster you are configuring.
    * Waves tab: right-click any monster in either list to open a preview.
  Drag left/right to turn the model, drag up/down or use the Zoom slider
  and +/- buttons to zoom. A stats line shows default health, speed,
  score and collision size.
- Webadmin: the Monsters page shows a read-only "Monster Stats" line for
  the selected monster.
- Fixed: "Use Custom Waves" did not enable/disable the Waves tab in
  standard Invasion.
- Fixed: "Enable GIB Reduction" and "Use Kill Sound" were loaded from each
  other's settings, so pressing OK swapped them.
- Fixed: the Clan tab was enabled/disabled by the GIB Reduction checkbox
  instead of the Clan checkbox.
- Renamed package to NPAMonsterManager, settings file to
  NPAMonsterManager.ini, and menu names to "NPA Monster Manager" /
  "NPA Extreme Invasion".


FILES
-----
System\NPAMonsterManager.u
System\NPAMonsterManager.ucl
System\NPAMonsterManager.int
System\FriendlyMonsterIdentify.u   (shared helper package, unchanged;
                                    keep any copy you already have)
Redirect\NPAMonsterManager.u.uz2       (compressed, for redirect servers)
Redirect\FriendlyMonsterIdentify.u.uz2
Source\                               UnrealScript source for both packages


INSTALL (client or listen server)
---------------------------------
1. Copy the files from System\ into your UT2004\System folder.
2. Start UT2004. Instant Action / Host Game -> Mutators ->
   add "NPA Monster Manager v1.0" -> Configure Mutators to set it up.
   Or choose the "NPA Extreme Invasion" game type.

Monster packs you want to use must be installed too (the preview shows
"Not installed" for monsters whose package is missing).


DEDICATED SERVER
----------------
1. Copy the files from System\ into the server's System folder.
2. In the server ini (e.g. UT2004.ini), section [Engine.GameEngine], add:
     ServerPackages=FriendlyMonsterIdentify
     ServerPackages=NPAMonsterManager
3. Start with the mutator:
     ?Mutator=NPAMonsterManager.MutMonsterManager
   or the game type:
     ?game=NPAMonsterManager.MMInvasion
4. Settings are in System\NPAMonsterManager.ini, and can be edited in
   webadmin (Defaults -> Monster Manager groups).


REDIRECT (FAST DOWNLOAD)
------------------------
Upload the two files from Redirect\ to your redirect host, in the same
folder as your other .uz2 files. Clients then download the compressed
packages from there instead of from the game server.
The server itself still needs the uncompressed .u files in System\.


BUILDING FROM SOURCE
--------------------
1. Copy Source\NPAMonsterManager and Source\FriendlyMonsterIdentify into
   your UT2004 folder (next to System\).
2. In UT2004.ini, find the section that holds the EditPackages= lines
   and add at the end, in this order:
     EditPackages=FriendlyMonsterIdentify
     EditPackages=NPAMonsterManager
3. Delete any old NPAMonsterManager.u / .ucl from System\, then run
     ucc make
   from the System folder.


UPGRADING FROM MONSTER MANAGER 1.8
----------------------------------
Old settings in MonsterManager.ini are not read by this version. To keep
them, copy the sections from MonsterManager.ini into NPAMonsterManager.ini
and rename each section header from
    [MonsterManager_1_8.<Name>]   to   [NPAMonsterManager.<Name>]
Do not run the old and new mutator at the same time (they share a mutator
group, so the menu only lets you pick one).
