# NPAMonsterManager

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
