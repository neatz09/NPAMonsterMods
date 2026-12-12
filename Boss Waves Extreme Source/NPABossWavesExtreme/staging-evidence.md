# Boss Waves v1.6 Extreme Invasion staging evidence

On December 12, 2026, the v1.0 companion passed all nine Pupae-to-Krall replay checks on isolated UT2004 build 3374 staging. DevKit E-722 records the clean package build and 183 resolved dependency nodes. E-723 records the final dedicated-server and graphical-client replay. Baseline E-712 reproduced the original Boss Waves mutator removing itself at startup because its stock Invasion cast failed on `NPAMonsterManager.MMInvasion`. In that baseline, the wave advanced after the last Pupae died and Krall never spawned.

The final pilot used the original DM-Rankin over loopback and the same private settings as the baseline. Wave 1 was a seven-second Extreme wave with a single stock Pupae. Boss Waves used a three-second boss interval and a 250 HP stock Krall with a four-second boss timer. The observer applied controlled stock Minigun damage for both kills and enabled god mode for the observing player. Staging verified the dedicated loopback endpoint before the graphical client joined. Both roles loaded byte-identical copies of the published MonsterManager v1.0.3 binary from `34a4612` and the original Boss Waves v1.6 binary.

## Final replay

| Check | Dedicated server | Graphical client |
| --- | --- | --- |
| Boss spawns after the last Pupae | Pupae died at 27.91 game seconds. Krall spawned at 30.91, exactly 3.00 seconds later. | Saw one stock Pupae and one Krall on wave 1. |
| Wave holds through timer expiry | Krall remained alive on wave 1 for 7.00 seconds and the boss timer reached zero. | Saw the replicated timer reach zero with Krall alive and wave 1 active. |
| Cleanup and one advance | Krall died at 37.92. Boss state cleared at 38.23 with zero live hostiles. Extreme advanced at 39.33 and stayed on wave 2 for eight more seconds. | Saw boss cleanup and exactly one advance to wave 2, then exited cleanly. |

Selected dedicated-server markers. The logs use zero-based wave indexes.

```text
IPP|regular_death|class=SkaarjPack.SkaarjPupae|wave=0|damage=XWeapons.DamTypeMinigunBullet|time=27.91
IPP|regular_cleared|wave=0|hostiles=0|time=27.91
IPP|boss_spawn|class=SkaarjPack.Krall|wave=0|hostiles=1|boss=True|hp=250|time=30.91
IPP|boss_hold|wave=0|hostiles=1|duration=7.00|boss_timer=0|time=37.92
IPP|boss_death|class=SkaarjPack.Krall|wave=0|damage=XWeapons.DamTypeMinigunBullet|time=37.92
IPP|boss_cleared|hostiles=0|active=False|timer_actor=False|time=38.23
IPP|server_wave|from=0|to=1|gri=1|regular_deaths=1|boss_deaths=1|hostiles=0|time=39.33
IPP|server_done|wave=1|advances=1|boss_deaths=1|timer_restored=True|time=47.36
```

Selected graphical-client markers. The client clock has its own time origin.

```text
ScriptLog: IPP|client_boss|wave=0|class=SkaarjPack.Krall|timer=4|time=24.62
ScriptLog: IPP|client_hold|wave=0|active=True|timer=0|time=27.49
ScriptLog: IPP|client_cleanup|wave=0|active=False|time=28.78
ScriptLog: IPP|client_wave|from=0|to=1|time=29.88
ScriptLog: IPP|client_done|wave=1|advances=1|saw_boss=True|saw_cleanup=True|invalid_case=False|time=37.91
```

The final live replay covered one boss and one graphical client. The client’s 52 script warning lines came from the same GUI login and Extreme crosshair code seen in the baseline. E-721 separately verified the missing-class timeout using the first staging candidate. After the spawn window expired, both roles advanced once, 12.25 seconds after the Pupae died.

## Staging identity

Both UCC compiles reported zero errors and zero warnings. The native-generated registration and companion package bytes matched on both roles.

| File | SHA-256 |
| --- | --- |
| `NPABossWavesExtreme-v1.0.zip` | `342e5685405e6015f34307709c68d2bcb64fe4d7d4c852b713d14ade1a25ba93` |
| `NPABossWavesExtreme.u` | `67350b921de2fe11a92294f98f3f806ff17bbcd9a5df611b8f4895eb08a45d3f` |
| `NPAMonsterManager.u` | `84be54473c985cbc60c85c55afecdad5835e55b502977ea75b33f05561a4c748` |
| `BossWavesv1_6.u` | `899f576b48fa8188b5ea7764c2b2860624a5bf64b436fa807698d22d2a6496d9` |
| Dedicated server stdout | `a2b8aefa8b1b91d8278feff9396b334706c01bc0f3541914d9d5cacde356b175` |
| Graphical client log | `ed0917e16cc0bf65a1d2284817976ebc1310b11d3897ff887294316277662e8a` |
