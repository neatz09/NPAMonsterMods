# Monster Mutations v5 staging evidence

Verified in an isolated Extreme Invasion match on UT2004 3374 with two graphical native clients on DM-Rankin. Both orders used the published MonsterManager v1.0.3 binary from `34a4612f4dd0a8e8fca150cecfeb4b3b7f3f733d`. The experiment used the Health mutation and held the actors 42 Unreal units apart. Both settings that permit friendly mutation were disabled.

| Input | SHA-256 |
| --- | --- |
| Tested `MonsterMutationsv5.u` | `91b40c80e58e82b0b278379ed858ee20516cb334f9a4b580681e5fe9669ebf01` |
| Tested `NPAMonsterManager.u` | `84be54473c985cbc60c85c55afecdad5835e55b502977ea75b33f05561a4c748` |
| Tested `FriendlyMonsterIdentify.u` | `ef26c4928e9f66e85e01c174f2c4d959655477aeb90117b9bd6bcabbed4f3361` |
| Tested teleport WAV | `cdba4b15699e21b1502f9db1c48635e7795e41cfed9b81071a3ab8f787231d24` |
| Local staging ZIP | `a750140d905e8cd9771e0714cc739c00af088e0884ac180161b9ed4cb001b158` |

Sweeney checker and predictor passed. Native UCC compiled with zero errors and warnings. Usagi verified that all 214 original exports and all six original package dependencies were retained. The rebuilt teleport WAV matched the original byte for byte. DevKit evidence E-1235.

| Mutator order | Friendly health | Rejected inventory after wave | Personal and team scores | Wave transition |
| --- | --- | ---: | --- | --- |
| MonsterManager, then Mutations v5 (E-1242) | Both stayed at 60 HP | 0 | 1 per hostile kill | Once on server and both clients |
| Mutations v5, then MonsterManager (E-1243) | Both stayed at 60 HP | 0 | 1 per hostile kill | Once on server and both clients |

The original package infected the WaveGuard-marked pawn and left three unassigned inventory actors in each order (E-1232). The corrected package preserved hostile infection and client emitters, while the direct friendly probes and the teleport-class exclusion also left zero detached inventory.

## Native log excerpts

### MonsterManager, then Mutations v5 (E-1242)

```text
MUP|spread|hostile=True|path=Infected|hostile_health=150|pet=False|marked=False|marked_before=60|marked_after=60|wave_friendly=True|marked_controller=SkaarjPack.MonsterController|distance=42.00|max_hostile_distance=42.00|max_marked_distance=42.00
MUP|fix_guard|marked_direct=False|pet_direct=False|teleport_allowed=False|detached=0
MUP|kill|index=1|value=1|dead=True|score=1.00|team=1.00|wave=0|time=38.43
MUP|kill|index=2|value=1|dead=True|score=2.00|team=2.00|wave=0|time=39.24
MUP|advance|from=0|to=1|count=0
MUP|done|wave=1|advances=1|hostile_emitters=0|pet_alive=True|marked_alive=True|rejected_inventory=0|count=0
ScriptLog: MUP|client_done|name=MutationLead|wave=1|advances=1|source=True|target=True|pet=False|marked=False|hostile_emitters=0
ScriptLog: MUP|client_done|name=MutationGuest|wave=1|advances=1|source=True|target=True|pet=False|marked=False|hostile_emitters=0
```

### Mutations v5, then MonsterManager (E-1243)

```text
MUP|spread|hostile=True|path=Infected|hostile_health=150|pet=False|marked=False|marked_before=60|marked_after=60|wave_friendly=True|marked_controller=SkaarjPack.MonsterController|distance=42.00|max_hostile_distance=42.00|max_marked_distance=42.00
MUP|fix_guard|marked_direct=False|pet_direct=False|teleport_allowed=False|detached=0
MUP|kill|index=1|value=1|dead=True|score=1.00|team=1.00|wave=0|time=38.44
MUP|kill|index=2|value=1|dead=True|score=2.00|team=2.00|wave=0|time=39.25
MUP|advance|from=0|to=1|count=0
MUP|done|wave=1|advances=1|hostile_emitters=0|pet_alive=True|marked_alive=True|rejected_inventory=0|count=0
ScriptLog: MUP|client_done|name=MutationLead|wave=1|advances=1|source=True|target=True|pet=False|marked=False|hostile_emitters=0
ScriptLog: MUP|client_done|name=MutationGuest|wave=1|advances=1|source=True|target=True|pet=False|marked=False|hostile_emitters=0
```
