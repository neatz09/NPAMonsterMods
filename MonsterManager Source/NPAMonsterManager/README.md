# NPAMonsterManager

## Unreleased
- add the kill event (MMKillEvent): each hostile monster death, with or without a killer, is announced once to other mods by name (stock TriggerEvent, no imports): class, pack, wave, tier and abilities (from NPA Elites), killer, credit, cause and damage type. A stuck monster the game or its AI gives up on is announced with cause cull (owner decision: culls drop no loot). Artifact Drop's context loot listens to it. DevKit docs/loot-kill-context.md
- add the raid reward hook: NPAEncounterEnd from a raid mod becomes one NPAEncounterReward per encounter ID on a map
- bDebugLog logs MMKill and MMEncounter lines
- drop the duplicate "[Q4R] Harvester" monster table row (it repeated Quake4Monstersv1.Q4Harvester; the ragdoll add-on has no Harvester): 411 rows
- the fallback roster (a wave with no configured monsters) adds each class once, even if the monster table lists it in more than one row
- fix the bots' Accessed None 'Game' spam: MMInvasion's bots are MMInvasionBot, whose SeeMonster reads MMInvasion's wave number (stock InvasionBot casts Level.Game to Invasion)
- WSUTComp (any version's MutUTComp) loaded with MMInvasion: its warmup no longer runs (it skips the warmup only for Invasion games, and its warmup zeroed every score, kill and life each second until every human typed ready, then restarted the match). MMInvasion turns it off on MutUTComp's instance after the mutators spawn, nothing saved, and logs one MMUTComp line; without WSUTComp nothing changes

## v1.0
- rename package to NPAMonsterManager (config NPAMonsterManager.ini)
- add 3d monster preview to monsters and monster cfg tabs
- add right-click monster preview popup to waves tabs
- add zoom slider, zoom buttons and drag zoom to preview
- add read-only monster stats to webadmin monsters page
- move the webadmin settings code into its own class, MMWebAdminSettings (same pages, ini sections and keys)
- fix waves tab not toggling with use custom waves in invasion
- fix gib reduction and kill sound settings swapping on ok
- fix clan tab toggled by gib reduction checkbox
- health bar draws an MMMonsterTag line above a monster (NPA Elites: tier name in its colour, abilities)
- fix Accessed None GRI in the HUD radar and wave timer while a joining client has no GameReplicationInfo yet
