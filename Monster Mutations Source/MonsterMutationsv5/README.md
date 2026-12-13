# Monster Mutations v5 compatibility fix

This source overlay is for Shaun Goeppinger’s original Monster Mutations v5 for UT2004. It recognizes an attached WaveGuard friendly marker alongside the original friendly and pet controller checks. The direct-mutation and infection flags still control their respective paths. Mutation eligibility is checked before creating inventory, including the existing speed and teleport exclusions. The rebuilt package retains the original name and dependencies.

## Build in an isolated UT2004 3374 profile

1. Obtain the original `MonsterMutationsv5.zip` and verify SHA-1 `15b4860a49903d0e80925b628e3e1710368978cc`. The original `MonsterMutationsv5.u` has SHA-256 `836503f6e662a846ec21cc6f385eea92f8e07acaad2ce86b548e5d42b8bdb946`. [Publisher release](https://unreal.shaungoeppinger.com/monster-mutations/) · [Unreal Archive record](https://unrealarchive.org/unreal-tournament-2004/mutators/M/monster-mutations-v5_15b4860a.html)
2. Run native UCC from the export profile’s `System` directory. Use `ucc batchexport MonsterMutationsv5.u Class uc "<classes-output>"` to export the 20 original classes to `MonsterMutationsv5/Classes` in the private build profile. Use `ucc batchexport MonsterMutationsv5.u Sound wav "<sounds-output>"` to export `MutationTeleport.wav` to `MonsterMutationsv5/Sounds`. The WAV SHA-256 is `cdba4b15699e21b1502f9db1c48635e7795e41cfed9b81071a3ab8f787231d24`.
3. Overlay this checkout’s `Classes/MutMMutations.uc`. Make the stock `Textures/AW-2004Particles.utx` and `Sounds/AnnouncerFemale2K4.uax` available in the private build profile. Keep the original package in the separate export profile. In the build profile, add `EditPackages=MonsterMutationsv5` after the stock packages and run Sweeney’s checker and predictor, then native `ucc make`.
4. Stage the rebuilt package with the original `MMutations.ini` and registration. Use the exact same rebuilt binary on the dedicated server and both clients before comparing mutator order.

The [staging evidence](staging-evidence.md) identifies the tested binary, controls, outcomes, and verification scope.
