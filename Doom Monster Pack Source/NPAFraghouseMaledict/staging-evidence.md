# Fraghouse Invasion v5 Maledict staging evidence

DevKit E-573 verifies the staging package and E-574 verifies the isolated dedicated-server and graphical-client run on UT2004 build 3374. The replay passed all ten checks. Earlier runs E-564 and E-565 reproduced the early wave advance with two and three living Forgotten respectively.

The passing run used the original `FHI.FHI` on `FHI-Beach` over loopback, the original Doom Monster Pack v3 assets, and the v3.1 overlay from [PR #12](https://github.com/neatz09/NPAMonsterMods/pull/12). A private observer selected `NPAFraghouseMaledict.MaledictFraghouse` in the roster. The second native roster spawn ran the original summon animation. After the boss died and the native spawn window had expired, the client withheld fire on the Forgotten for 4.52 game seconds. Normal Minigun kills triggered the game's native death accounting and wave logic. The optional extra-monster configuration and direct removal of living summons were outside this playtest.

## Wave and cleanup

| Dedicated-server event | Level time (s) | FHI hostiles | Live Forgotten | Wave |
| --- | ---: | ---: | ---: | ---: |
| Both summons registered alongside Maledict | 91.89 | 3 | 2 | 0 |
| Maledict death processed | 116.36 | 2 | 2 | 0 |
| End of the 4.52-second hold | 120.89 | 2 | 2 | 0 |
| First Forgotten death processed | 121.81 | 1 | 1 | 0 |
| Last Forgotten death processed | 122.78 | 0 | 0 | 0 |
| Native wave advance | 123.43 | 0 | 0 | 1 |

The last Forgotten died at 122.74 server seconds. The server advanced once 0.69 game seconds later. The client received wave 1 once with zero live Forgotten. The client saw both Maledict Karma ragdolls and their removal. Both roles finished with zero pilot pawns.

Selected dedicated-server log markers

```text
IT4|held|n=2|wave=0|hostiles=2|live_forgotten=2|elapsed=4.52|spawn_closed=True|time=120.89
IT4|add_result|n=2|ticket=3|remaining=1|hostiles=1|wave=0|time=121.81
IT4|add_result|n=2|ticket=4|remaining=0|hostiles=0|wave=0|time=122.78
IT4|wave_transition|from=0|to=1|hostiles=0|live_forgotten=0|boss_kills=2|add_kills=2|native_spawns=2|active=False|time=123.43
IT4|server_cleanup|boss_and_add_pawns=0|time=123.75
IT4|server_done|wave=1|advances=1|hostiles=0|boss_kills=2|add_kills=2|expected_adds=2|time=128.45
```

Selected graphical-client log markers. Client and server times have separate origins.

```text
ScriptLog: IT4|client_ragdoll|n=1|skeleton=Maledict|time=83.92
ScriptLog: IT4|client_boss_cleanup|n=1|time=85.97
ScriptLog: IT4|client_ragdoll|n=2|skeleton=Maledict|time=114.22
ScriptLog: IT4|client_boss_cleanup|n=2|time=116.98
ScriptLog: IT4|client_wave|from=0|wave=1|visible_forgotten=0|time=123.77
ScriptLog: IT4|client_done|wave=1|remaining=0|advances=1|time=126.36
```

## Build identity

Sweeney's checker and predictor passed. Native UCC 3374 compiled the add-on and the private observer with zero errors and the existing Doom v3 TriteMesh warning. Usagi verified imports of `Core`, `Engine`, `FHI`, `DoomMonsterPackv3`, and `DoomMonsterPackv31`. The ZIP and both test installations contained the same add-on binary.

| File | SHA-256 |
| --- | --- |
| `FHI.u` | `e551bf32c1daee31fae86a4477c669d51be5a2b382ab5e4d11f0606eb83ff722` |
| `FHI-Beach.ut2` | `5c611153707fe76043455aa2af4f244512b78f83a183f36c4d52e707478e27fb` |
| `DoomMonsterPackv31.u` | `ed5ea3eeae8f5dec5083d1aa671fd1f5ac06c68afb4ec1f7792d29f48266e9a7` |
| `NPAFraghouseMaledict.u` | `037ec814fc6e231f0e5d88a9f9995b1aa0ce1230e051d5bda45ae473a3d17106` |
| `NPAFraghouseMaledict-v1.0-staging.zip` | `14c9015fd2b88f30ced3563277fdd47b7ce249907ac013861486f45cd775e36a` |
| Dedicated-server stdout | `9e763bf445a018999573f00d5e028c260360843f4412e5b9844004ea4b3fb869` |
| Graphical-client log | `e1377b19622738be95737d9baefe8f2e6632062b67a0dd6035884fe2c51b3809` |
