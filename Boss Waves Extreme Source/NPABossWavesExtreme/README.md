# Boss Waves v1.6 for Extreme Invasion

Install the companion package alongside Shaun Goeppinger’s Boss Waves v1.6 and MonsterManager v1.0.3. The original Boss Waves package supplies the boss configuration, localized messages, and timer HUD. MonsterManager supplies the Extreme Invasion game type.

Copy the archive’s `System` files into an isolated UT2004 build 3374 staging installation. Set the Extreme launch mutator to `NPABossWavesExtreme.MutExtremeBossWaves` in place of `BossWavesv1_6.MutBossWaves`. Keep the usual MonsterManager mutator and `NPAMonsterManager.MMInvasion` game type. Configure `BossWavesConfig.ini` under `[BossWavesv1_6.MutBossWaves]` and use one-based wave numbers. For clients which install packages manually, provide the same `NPABossWavesExtreme.u` and its dependencies. For stock Invasion, select the original Boss Waves mutator.

A configured Extreme wave reaches its ordinary deadline and clears its remaining hostiles before the boss interval. During the encounter the companion holds the native wave timer. After the final configured boss dies, or the configured spawn attempts are exhausted, it resumes Extreme’s timer. Extreme handles scoring, the wave increment, replication and intermission. On successive configured bosses the companion applies the inter-boss pause before the next interval.

v1.0.1 delivers each announcement with the text for that event. The existing Boss Waves message classes and timer HUD still control how announcements and the countdown appear.
