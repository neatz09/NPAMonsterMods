# Doom Monster Pack v3.1 and v3.2

These are Maledict updates for Shaun Goeppinger's Doom Monster Pack v3. Each loads the original v3 package for the existing roster, art, sounds, animations and Karma data, and replaces only the Maledict. The replacement Maledict registers each Forgotten only after a successful spawn. The Forgotten releases its slot on destruction using the recorded summoner, even after AI possession changes its engine owner.

| Package | Use with | Change |
| --- | --- | --- |
| `DoomMonsterPackv32` | NPAMonsterManager (`MMInvasion`) | Also counts each Forgotten in MMInvasion's monster count. MMInvasion is not an Invasion subclass, so v3.1 never counted them there. The count is raised by property name, so the package still needs no MonsterManager package. |
| `DoomMonsterPackv31` | Stock Invasion, and Fraghouse Invasion v5 through NPAFraghouseMaledict | The released v3.1 update (SHA-256 `ed5ea3eeae8f5dec5083d1aa671fd1f5ac06c68afb4ec1f7792d29f48266e9a7`). NPAFraghouseMaledict 1.0 is built against it. |

**Use v3.2 with MonsterManager.** v3.1 under MonsterManager lets a wave spawn past its monster cap, because each Forgotten that dies takes one off a count it never joined.

The `DoomMonsterPackv31` source here has the same MonsterManager count change as v3.2, made after the v3.1 release. Rebuilding it would not reproduce the released v3.1 package. Keep using the released file for v3.1, and build v3.2 for MonsterManager.

## Build

Use an isolated UT2004 installation with the original v3 files installed. Copy the `DoomMonsterPackv32` source directory into the installation root. In the isolated build INI, add `EditPackages=DoomMonsterPackv3` and then `EditPackages=DoomMonsterPackv32` after the stock editor packages. Run `ucc make` with that INI. The new package is `System/DoomMonsterPackv32.u`.

The original v3 `DoomMonsterPackv3.u` used for these updates has SHA-256 `58d1c15f9ee877af7da8f7f0d70e114ef5ff17b9b1d12a5cea7e8808c11574e8`. [Original v3 download and documentation](https://unreal.shaungoeppinger.com/doom-monster-pack-v3/)

## Install

Install the v3 package, configuration and Karma data as usual. Put `DoomMonsterPackv32.u` in `System` and add `ServerPackages=DoomMonsterPackv32` after the existing `ServerPackages=DoomMonsterPackv3` line. In the monster registry, change `DoomMonsterPackv3.Maledict` (or `DoomMonsterPackv31.MaledictFixed`) to `DoomMonsterPackv32.MaledictFixed`. v3.1 and v3.2 can be installed side by side, because they are different packages.

For custom Maledict settings, copy the existing `[DoomMonsterPackv3.Maledict]` section in `DoomMonsters.ini` to a new `[DoomMonsterPackv32.MaledictFixed]` section. The original class path can be selected again in the registry to roll back.
