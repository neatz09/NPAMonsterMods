# Maledict v3.1 for Fraghouse Invasion v5

`NPAFraghouseMaledict.u` is a compatibility add-on for UT2004 build 3374 with Fraghouse Invasion v5, the Doom Monster Pack v3, and its v3.1 update installed. Put the add-on in `System` on the server and on clients, or make it available to clients through the server's usual package distribution. Add `ServerPackages=NPAFraghouseMaledict` under `[Engine.GameEngine]` in the active Fraghouse server INI.

Use `NPAFraghouseMaledict.MaledictFraghouse` wherever the Fraghouse roster selects Maledict. Fraghouse's native optional extra-monster list is configured under `[FHI.FHI]` with `bUseExtraMonsters=True` and `ExtraMonsters=NPAFraghouseMaledict.MaledictFraghouse`. This list is sampled by Fraghouse's usual random extra-monster rule. A custom roster can select the same class explicitly. The class to select is the boss. It spawns its own `FraghouseForgotten` adds.

The boss keeps the Doom v3.1 notify and cap. The add-on registers only successful summons with the Fraghouse live count. Fraghouse already removes each normal kill from that count. A summon removed alive releases its registration when destroyed. The mode's roster-spawn tally and wave trigger use the original FHI logic.

For a source build, place the `NPAFraghouseMaledict` package directory under the root of a private UT2004 build installation and list `NPAFraghouseMaledict` after `FHI`, `DoomMonsterPackv3`, and `DoomMonsterPackv31` in the build profile's `EditPackages`. Run the build with native `UCC make` and that private profile. [Staging test evidence](staging-evidence.md)
