# Doom Monster Pack v3.1

Doom Monster Pack v3.1 is a Maledict update for Shaun Goeppinger's Doom Monster Pack v3. It loads the original v3 package for the existing roster, art, sounds, animations and Karma data. The replacement Maledict registers each Forgotten only after a successful spawn. The Forgotten releases its slot on destruction using the recorded summoner, even after AI possession changes its engine owner. Under NPAMonsterManager's MMInvasion, which is not an Invasion subclass, each Forgotten is added to the game's monster count by property name, so the pack still needs no MonsterManager package.

## Build

Use an isolated UT2004 installation with the original v3 files installed. Copy the `DoomMonsterPackv31` source directory into the installation root. In the isolated build INI, add `EditPackages=DoomMonsterPackv3` and then `EditPackages=DoomMonsterPackv31` after the stock editor packages. Run `ucc make` with that INI. The new package is `System/DoomMonsterPackv31.u`.

The original v3 `DoomMonsterPackv3.u` used for this update has SHA-256 `58d1c15f9ee877af7da8f7f0d70e114ef5ff17b9b1d12a5cea7e8808c11574e8`. [Original v3 download and documentation](https://unreal.shaungoeppinger.com/doom-monster-pack-v3/)

## Install

Install the v3 package, configuration and Karma data as usual. Put `DoomMonsterPackv31.u` in `System` and add `ServerPackages=DoomMonsterPackv31` after the existing `ServerPackages=DoomMonsterPackv3` line. In the monster registry, change `DoomMonsterPackv3.Maledict` to `DoomMonsterPackv31.MaledictFixed`.

For custom Maledict settings, copy the existing `[DoomMonsterPackv3.Maledict]` section in `DoomMonsters.ini` to a new `[DoomMonsterPackv31.MaledictFixed]` section. The original class path can be selected again in the registry to roll back.
