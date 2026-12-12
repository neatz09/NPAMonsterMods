# Boss Waves Extreme v1.0.1 staging evidence

The v1.0.1 companion passed the single-boss and sequential-boss pilots on isolated UT2004 build 3374 staging. Both pilots installed the same ZIP in fresh dedicated-server and graphical-client profiles. They used the original DM-Rankin and the released Boss Waves v1.6 and MonsterManager v1.0.3 binaries. Staging verified the loopback game socket before each client joined. The test observer used stock damage for controlled kills and logged the text sent to the inherited Extreme HUD and the text it actually drew.

## Reproduced defect

The `dbdfba2` companion held the wave correctly, but its second interval notification reached the client before the field containing the new text. The HUD drew `Krall is coming` for Gasbag. E-747 records the reproduced failure. E-757 confirms that the notification reached the client at 43.62 seconds with Krall’s text, and the replicated Gasbag text arrived at 43.74. The fix sends the message class, boss index, and text in one reliable owner-only call to each client. The original HUD still renders the message.

## Single-boss replay

All eight checks passed in E-768. Pupae died at 27.98 server game seconds and Krall spawned at 31.01. The wave held through timer zero. Krall died at 38.06, cleanup completed at 38.11, and both roles saw one advance. The client drew each of the three messages once. The first interval text was already drawn when the old replicated field updated.

```text
ScriptLog: IPP|client_payload|message_class=BossWavesv1_6.IntervalMessages|line=0|text=Krall is coming|time=25.30
ScriptLog: IPP|client_message|message_class=BossWavesv1_6.IntervalMessages|line=0|text=Krall is coming|time=25.31
ScriptLog: IPP|client_interval_field|text=Krall is coming|time=25.35
IPP|server_wave|from=0|to=1|gri=1|regular_deaths=1|krall_deaths=1|gasbag_deaths=0|hostiles=0|time=39.25
```

## Krall-to-Gasbag replay

All nine checks passed in E-769. Both roles held wave 1 during the gap with zero hostiles and Gasbag queued. The server measured 10.02 game seconds. Gasbag died at 55.00 and the server cleared the boss state at 55.04. Both roles advanced exactly once after the kill. All six delivered messages matched the rendered sequence. Event logs use zero-based wave indexes.

```text
ScriptLog: IPP|client_message|message_class=BossWavesv1_6.BossEndMessages|line=0|text=Krall defeated|time=36.44
ScriptLog: IPP|client_payload|message_class=BossWavesv1_6.IntervalMessages|line=1|text=Gasbag is coming|time=43.44
ScriptLog: IPP|client_message|message_class=BossWavesv1_6.IntervalMessages|line=1|text=Gasbag is coming|time=43.45
ScriptLog: IPP|client_message|message_class=BossWavesv1_6.BossMessages|line=1|text=Gasbag has arrived|time=46.46
IPP|server_wave|from=0|to=1|gri=1|regular_deaths=1|krall_deaths=1|gasbag_deaths=1|hostiles=0|time=56.14
ScriptLog: IPP|client_wave|from=0|to=1|time=54.60
```

## Build identity

E-767 records zero native compiler errors or warnings and 183 resolved dependency nodes. E-770 verifies the eight ZIP entries, 38 evidence hashes, and the identical installed companion binary and registration in both runs. The exercise covered one graphical client. The client warnings matched the prior stock GUI login and Extreme crosshair warnings.

| File | SHA-256 |
| --- | --- |
| `NPABossWavesExtreme-v1.0.1-staging.zip` | `12256cd8a1656dc6eaa4cfb64e90ac13786e6ab13972656de5573b95a4474308` |
| `NPABossWavesExtreme.u` | `808bdbeeaaf4644138cbfeb7ef7654bf8c0da9118c65a4bd5a44bd105bf71806` |
| `NPAMonsterManager.u` | `84be54473c985cbc60c85c55afecdad5835e55b502977ea75b33f05561a4c748` |
| `BossWavesv1_6.u` | `899f576b48fa8188b5ea7764c2b2860624a5bf64b436fa807698d22d2a6496d9` |
