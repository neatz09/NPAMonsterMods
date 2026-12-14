"""Build the Quake II asset packages from a Quake II install.

Reads models, skins and sounds out of baseq2/pak0.pak, and out of the
mission packs' paks for paths given as 'xatrix:<path>' (The Reckoning) or
'rogue:<path>' (Ground Zero), and writes three
asset-only packages under the output folder, so the monster code package
(NPAQ2Monsters) holds code only and other mods can reuse the assets:

  NPAQ2Textures/  Textures/<Name>.bmp      8-bit skin, resized to a power of two
                  Classes/Q2Textures.uc    their #exec imports
                  -> shipped as Textures\\NPAQ2Textures.utx
  NPAQ2Models/    Models/<Mesh>_a.3d, _d.3d  Unreal vertex mesh (from MD2)
                  Classes/Q2Models.uc      their #exec imports
                  -> shipped as Animations\\NPAQ2Models.ukx
  NPAQ2Sounds/    Sounds/<Name>.wav        sounds, unchanged
                  Classes/Q2Sounds.uc      their #exec imports
                  -> shipped as Sounds\\NPAQ2Sounds.uax

UCC builds each one as a .u; move (do not copy) it to its folder and
extension afterwards: a .u left in System shadows the asset file of the
same name.

The Quake II files belong to id Software, so the Models, Textures and Sounds
folders are git-ignored: run this against your own copy of the game.

Usage:
  python q2monsters_assets.py "<Quake 2 folder>" "<output folder>"
"""
import os
import struct
import sys

# ---------------------------------------------------------------------------
# What to import
# ---------------------------------------------------------------------------

# Package names, referenced by the NPAQ2Monsters classes.
TEXTURE_PACKAGE = 'NPAQ2Textures'
MODEL_PACKAGE = 'NPAQ2Models'
SOUND_PACKAGE = 'NPAQ2Sounds'

# Unreal units per Quake II unit (same default as the map converter).
WORLD_SCALE = 1.6

# Quake II monsters stand on z=-24 with their box centred on z=+4
# (mins -24, maxs 32); Unreal pawns are centred on their collision cylinder,
# so the mesh is shifted down by 4 units. Monsters with a different box are
# shifted by minus the centre of their box (Q2Center in their class).
MONSTER_Z_SHIFT = -4.0


def hits(name):
    # HitF/HitB/HitL/HitR from (first, last) pairs
    return [('Hit' + d, a, b, 10, '') for d, (a, b) in zip('FBLR', name)]


def deaths(name):
    return [('Death' + d, a, b, 10, '') for d, (a, b) in zip('FBLR', name)]

# seq: (UnrealName, first Q2 frame, last Q2 frame, rate, group)
# notify: (UnrealSeq, Q2 frame the function runs on, Function)
MODELS = [
    dict(
        mesh='Q2SoldierMesh', md2='models/monsters/soldier/tris.md2', zshift=MONSTER_Z_SHIFT,
        skins=[('Q2SoldierLight', 'models/monsters/soldier/skin_lt.pcx'),
               ('Q2SoldierLightPain', 'models/monsters/soldier/skin_ltp.pcx'),
               ('Q2Soldier', 'models/monsters/soldier/skin.pcx'),
               ('Q2SoldierPain', 'models/monsters/soldier/pain.pcx'),
               ('Q2SoldierSS', 'models/monsters/soldier/skin_ss.pcx'),
               ('Q2SoldierSSPain', 'models/monsters/soldier/skin_ssp.pcx')],
        seqs=[('Idle_Rest', 'stand101', 'stand130', 10, ''),
              ('StillLook', 'stand301', 'stand339', 10, ''),
              ('WalkF', 'walk209', 'walk218', 10, ''),
              ('RunF', 'run03', 'run08', 10, ''),
              ('Attack1', 'attak101', 'attak112', 10, 'Attack'),
              ('Attack2', 'attak201', 'attak218', 10, 'Attack'),
              ('Attack4', 'attak401', 'attak406', 10, 'Attack'),
              ('Duck', 'duck01', 'duck05', 10, ''),
              ('HitF', 'pain101', 'pain105', 10, ''),
              ('HitB', 'pain201', 'pain207', 10, ''),
              ('HitL', 'pain101', 'pain105', 10, ''),
              ('HitR', 'pain201', 'pain207', 10, ''),
              ('DeathF', 'death101', 'death136', 10, ''),
              ('DeathB', 'death201', 'death235', 10, ''),
              ('DeathL', 'death501', 'death524', 10, ''),
              ('DeathR', 'death601', 'death610', 10, ''),
              ('Jump', 'run03', 'run03', 10, ''),
              ('Land', 'run04', 'run04', 10, ''),
              ('Turn', 'stand101', 'stand105', 10, '')],
        notifies=[('Attack1', 'attak103', 'FireWeapon'),
                  ('Attack2', 'attak205', 'FireWeapon'),
                  ('Attack4', 'attak402', 'FireWeapon'),
                  ('Attack4', 'attak403', 'FireWeapon'),
                  ('Attack4', 'attak404', 'FireWeapon'),
                  ('Attack4', 'attak405', 'FireWeapon')]),
    dict(
        mesh='Q2GunnerMesh', md2='models/monsters/gunner/tris.md2', zshift=MONSTER_Z_SHIFT,
        skins=[('Q2Gunner', 'models/monsters/gunner/skin.pcx'),
               ('Q2GunnerPain', 'models/monsters/gunner/pain.pcx')],
        seqs=[('Idle_Rest', 'stand01', 'stand30', 10, ''),
              ('StillLook', 'stand31', 'stand70', 10, ''),
              ('WalkF', 'walk07', 'walk19', 10, ''),
              ('RunF', 'run01', 'run08', 10, ''),
              ('AttackChain', 'attak209', 'attak230', 10, 'Attack'),
              ('AttackGrenade', 'attak101', 'attak121', 10, 'Attack'),
              ('Duck', 'duck01', 'duck08', 10, ''),
              ('HitF', 'pain301', 'pain305', 10, ''),
              ('HitB', 'pain201', 'pain208', 10, ''),
              ('HitL', 'pain301', 'pain305', 10, ''),
              ('HitR', 'pain201', 'pain208', 10, ''),
              ('DeathF', 'death01', 'death11', 10, ''),
              ('DeathB', 'death01', 'death11', 10, ''),
              ('DeathL', 'death01', 'death11', 10, ''),
              ('DeathR', 'death01', 'death11', 10, ''),
              ('Jump', 'run01', 'run01', 10, ''),
              ('Land', 'run02', 'run02', 10, ''),
              ('Turn', 'stand01', 'stand05', 10, '')],
        notifies=[('AttackChain', 'attak209', 'OpenGun')] +
                 [('AttackChain', 'attak2%02d' % f, 'FireChain') for f in range(16, 24)] +
                 [('AttackGrenade', 'attak1%02d' % f, 'FireGrenade') for f in (5, 8, 11, 14)]),
    dict(
        mesh='Q2BerserkerMesh', md2='models/monsters/berserk/tris.md2', zshift=MONSTER_Z_SHIFT,
        skins=[('Q2Berserker', 'models/monsters/berserk/skin.pcx'),
               ('Q2BerserkerPain', 'models/monsters/berserk/pain.pcx')],
        seqs=[('Idle_Rest', 'stand1', 'stand5', 10, ''),
              ('StillLook', 'standb1', 'standb20', 10, ''),
              ('WalkF', 'walkc1', 'walkc11', 10, ''),
              ('RunF', 'run1', 'run6', 10, ''),
              ('AttackSpike', 'att_c1', 'att_c8', 10, 'Attack'),
              ('AttackClub', 'att_c9', 'att_c20', 10, 'Attack'),
              ('HitF', 'painc1', 'painc4', 10, ''),
              ('HitB', 'painc1', 'painc4', 10, ''),
              ('HitL', 'painc1', 'painc4', 10, ''),
              ('HitR', 'painc1', 'painc4', 10, ''),
              ('DeathF', 'death1', 'death13', 10, ''),
              ('DeathB', 'deathc1', 'deathc8', 10, ''),
              ('DeathL', 'death1', 'death13', 10, ''),
              ('DeathR', 'deathc1', 'deathc8', 10, ''),
              ('Jump', 'run1', 'run1', 10, ''),
              ('Land', 'run2', 'run2', 10, ''),
              ('Turn', 'stand1', 'stand5', 10, '')],
        notifies=[('AttackSpike', 'att_c3', 'Swing'),
                  ('AttackSpike', 'att_c4', 'SpikeHit'),
                  ('AttackClub', 'att_c13', 'Swing'),
                  ('AttackClub', 'att_c17', 'ClubHit')]),
    dict(
        mesh='Q2InfantryMesh', md2='models/monsters/infantry/tris.md2', zshift=MONSTER_Z_SHIFT,
        skins=[('Q2Infantry', 'models/monsters/infantry/skin.pcx'),
               ('Q2InfantryPain', 'models/monsters/infantry/pain.pcx')],
        seqs=[('Idle_Rest', 'stand50', 'stand71', 10, ''),
              ('StillLook', 'stand01', 'stand49', 10, ''),
              ('WalkF', 'walk03', 'walk14', 10, ''),
              ('RunF', 'run01', 'run08', 10, ''),
              ('AttackStart', 'attak101', 'attak110', 10, 'Attack'),
              ('AttackHold', 'attak111', 'attak111', 10, 'Attack'),
              ('AttackEnd', 'attak112', 'attak115', 10, 'Attack'),
              ('AttackMelee', 'attak201', 'attak208', 10, 'Attack'),
              ('Duck', 'duck01', 'duck05', 10, '')] +
             hits([('pain101', 'pain110'), ('pain201', 'pain210'), ('pain101', 'pain110'), ('pain201', 'pain210')]) +
             deaths([('death101', 'death120'), ('death201', 'death225'), ('death301', 'death309'), ('death101', 'death120')]) +
             [('Jump', 'run01', 'run01', 10, ''),
              ('Land', 'run02', 'run02', 10, ''),
              ('Turn', 'stand50', 'stand54', 10, '')],
        notifies=[('AttackStart', 'attak104', 'CockGun'),
                  ('AttackMelee', 'attak203', 'Swing'),
                  ('AttackMelee', 'attak206', 'Smack')]),
    dict(
        mesh='Q2GladiatorMesh', md2='models/monsters/gladiatr/tris.md2', zshift=-20.0,
        skins=[('Q2Gladiator', 'models/monsters/gladiatr/skin.pcx'),
               ('Q2GladiatorPain', 'models/monsters/gladiatr/pain.pcx')],
        seqs=[('Idle_Rest', 'stand1', 'stand7', 10, ''),
              ('StillLook', 'stand1', 'stand7', 10, ''),
              ('WalkF', 'walk1', 'walk16', 10, ''),
              ('RunF', 'run1', 'run6', 10, ''),
              ('AttackMelee', 'melee1', 'melee17', 10, 'Attack'),
              ('AttackGun', 'attack1', 'attack9', 10, 'Attack')] +
             hits([('pain1', 'pain6')] * 4) +
             deaths([('death1', 'death22')] * 4) +
             [('Jump', 'run1', 'run1', 10, ''),
              ('Land', 'run2', 'run2', 10, ''),
              ('Turn', 'stand1', 'stand5', 10, '')],
        notifies=[('AttackMelee', 'melee5', 'Swing'),
                  ('AttackMelee', 'melee7', 'Cleave'),
                  ('AttackMelee', 'melee11', 'Swing'),
                  ('AttackMelee', 'melee14', 'Cleave'),
                  ('AttackGun', 'attack4', 'FireRail')]),
    dict(
        mesh='Q2MutantMesh', md2='models/monsters/mutant/tris.md2', zshift=-12.0,
        skins=[('Q2Mutant', 'models/monsters/mutant/skin.pcx'),
               ('Q2MutantPain', 'models/monsters/mutant/pain.pcx')],
        seqs=[('Idle_Rest', 'stand101', 'stand151', 10, ''),
              ('StillLook', 'stand152', 'stand164', 10, ''),
              ('WalkF', 'walk05', 'walk16', 10, ''),
              ('RunF', 'run03', 'run08', 10, ''),
              ('AttackMelee', 'attack09', 'attack15', 10, 'Attack'),
              ('AttackJump', 'attack01', 'attack04', 10, 'Attack'),
              ('AttackJumpAir', 'attack05', 'attack05', 10, 'Attack'),
              ('AttackJumpLand', 'attack06', 'attack08', 10, 'Attack')] +
             hits([('pain101', 'pain105'), ('pain201', 'pain206'), ('pain301', 'pain311'), ('pain101', 'pain105')]) +
             deaths([('death101', 'death109'), ('death201', 'death210'), ('death101', 'death109'), ('death201', 'death210')]) +
             [('Jump', 'attack05', 'attack05', 10, ''),
              ('Land', 'attack06', 'attack06', 10, ''),
              ('Turn', 'stand101', 'stand105', 10, '')],
        notifies=[('RunF', 'run04', 'Step'),
                  ('RunF', 'run06', 'Step'),
                  ('AttackMelee', 'attack11', 'HitLeft'),
                  ('AttackMelee', 'attack14', 'HitRight'),
                  ('AttackJump', 'attack03', 'JumpTakeoff')]),
    dict(
        mesh='Q2IronMaidenMesh', md2='models/monsters/bitch/tris.md2', zshift=-28.0,
        skins=[('Q2IronMaiden', 'models/monsters/bitch/skin.pcx'),
               ('Q2IronMaidenPain', 'models/monsters/bitch/pain.pcx'),
               # The Reckoning's heat-seeking Iron Maiden (bi_pain.pcx is the
               # damaged skin, bi_sk3.pcx the clean one)
               ('Q2IronMaidenHeat', 'xatrix:models/monsters/bitch/bi_sk3.pcx'),
               ('Q2IronMaidenHeatPain', 'xatrix:models/monsters/bitch/bi_pain.pcx')],
        seqs=[('Idle_Rest', 'stand101', 'stand130', 10, ''),
              ('StillLook', 'stand201', 'stand230', 10, ''),
              ('WalkF', 'walk11', 'walk20', 10, ''),
              ('RunF', 'walk11', 'walk20', 10, ''),
              ('AttackRocketStart', 'attak101', 'attak113', 10, 'Attack'),
              ('AttackRocket', 'attak114', 'attak127', 10, 'Attack'),
              ('AttackRocketEnd', 'attak128', 'attak132', 10, 'Attack'),
              ('AttackSlashStart', 'attak201', 'attak203', 10, 'Attack'),
              ('AttackSlash', 'attak204', 'attak212', 10, 'Attack'),
              ('AttackSlashEnd', 'attak213', 'attak216', 10, 'Attack'),
              ('Duck', 'duck01', 'duck07', 10, '')] +
             hits([('pain101', 'pain105'), ('pain201', 'pain205'), ('pain101', 'pain105'), ('pain201', 'pain205')]) +
             deaths([('death101', 'death112'), ('death201', 'death223'), ('death101', 'death112'), ('death201', 'death223')]) +
             [('Jump', 'walk11', 'walk11', 10, ''),
              ('Land', 'walk12', 'walk12', 10, ''),
              ('Turn', 'stand101', 'stand105', 10, '')],
        notifies=[('StillLook', 'stand209', 'Moan'),
                  ('AttackRocketStart', 'attak101', 'PreRocket'),
                  ('AttackRocket', 'attak114', 'FireRocket'),
                  ('AttackRocket', 'attak121', 'Reload'),
                  ('AttackSlash', 'attak205', 'Slash')]),
    dict(
        mesh='Q2TankMesh', md2='models/monsters/tank/tris.md2', zshift=-28.0,
        skins=[('Q2Tank', 'models/monsters/tank/skin.pcx'),
               ('Q2TankPain', 'models/monsters/tank/pain.pcx'),
               ('Q2TankCommander', 'models/monsters/tank/../ctank/skin.pcx'),
               ('Q2TankCommanderPain', 'models/monsters/tank/../ctank/pain.pcx')],
        seqs=[('Idle_Rest', 'stand01', 'stand30', 10, ''),
              ('StillLook', 'stand01', 'stand30', 10, ''),
              ('WalkF', 'walk05', 'walk20', 10, ''),
              ('RunF', 'walk05', 'walk20', 10, ''),
              ('AttackBlast', 'attak101', 'attak116', 10, 'Attack'),
              ('AttackReBlast', 'attak111', 'attak116', 10, 'Attack'),
              ('AttackBlastEnd', 'attak117', 'attak122', 10, 'Attack'),
              ('AttackRocketStart', 'attak301', 'attak321', 10, 'Attack'),
              ('AttackRocket', 'attak322', 'attak330', 10, 'Attack'),
              ('AttackRocketEnd', 'attak331', 'attak353', 10, 'Attack'),
              ('AttackChain', 'attak401', 'attak429', 10, 'Attack')] +
             hits([('pain101', 'pain104'), ('pain201', 'pain205'), ('pain101', 'pain104'), ('pain201', 'pain205')]) +
             deaths([('death101', 'death132')] * 4) +
             [('Jump', 'walk05', 'walk05', 10, ''),
              ('Land', 'walk06', 'walk06', 10, ''),
              ('Turn', 'stand01', 'stand05', 10, '')],
        notifies=[('WalkF', 'walk12', 'Footstep'), ('WalkF', 'walk20', 'Footstep'),
                  ('RunF', 'walk12', 'Footstep'), ('RunF', 'walk20', 'Footstep'),
                  ('AttackBlast', 'attak110', 'BlastA'),
                  ('AttackBlast', 'attak113', 'BlastB'),
                  ('AttackBlast', 'attak116', 'BlastC'),
                  ('AttackReBlast', 'attak113', 'BlastB'),
                  ('AttackReBlast', 'attak116', 'BlastC'),
                  ('AttackRocket', 'attak324', 'RocketA'),
                  ('AttackRocket', 'attak327', 'RocketB'),
                  ('AttackRocket', 'attak330', 'RocketC'),
                  ('DeathF', 'death128', 'Thud')] +
                 [('AttackChain', 'attak4%02d' % f, 'FireChain') for f in range(6, 25)]),
    dict(
        mesh='Q2ParasiteMesh', md2='models/monsters/parasite/tris.md2', zshift=0.0,
        skins=[('Q2Parasite', 'models/monsters/parasite/skin.pcx'),
               ('Q2ParasitePain', 'models/monsters/parasite/pain.pcx')],
        seqs=[('Idle_Rest', 'stand01', 'stand17', 10, ''),
              ('StillLook', 'stand22', 'stand27', 10, ''),
              ('WalkF', 'run03', 'run09', 10, ''),
              ('RunF', 'run03', 'run09', 10, ''),
              ('AttackDrain', 'drain01', 'drain18', 10, 'Attack')] +
             hits([('pain101', 'pain111')] * 4) +
             deaths([('death101', 'death107')] * 4) +
             [('Jump', 'run01', 'run01', 10, ''),
              ('Land', 'run02', 'run02', 10, ''),
              ('Turn', 'stand01', 'stand05', 10, '')],
        notifies=[('StillLook', 'stand22', 'Scratch'),
                  ('AttackDrain', 'drain01', 'Launch'),
                  ('AttackDrain', 'drain14', 'ReelIn')] +
                 [('AttackDrain', 'drain%02d' % f, 'Drain') for f in range(3, 14)]),
    dict(
        mesh='Q2MedicMesh', md2='models/monsters/medic/tris.md2', zshift=MONSTER_Z_SHIFT,
        skins=[('Q2Medic', 'models/monsters/medic/skin.pcx'),
               ('Q2MedicPain', 'models/monsters/medic/pain.pcx'),
               ('Q2MedicCommander', 'rogue:models/monsters/medic/rskin.pcx'),
               ('Q2MedicCommanderPain', 'rogue:models/monsters/medic/rpain.pcx')],
        seqs=[('Idle_Rest', 'wait1', 'wait90', 10, ''),
              ('StillLook', 'wait1', 'wait90', 10, ''),
              ('WalkF', 'walk1', 'walk12', 10, ''),
              ('RunF', 'run1', 'run6', 10, ''),
              ('AttackBlaster', 'attack1', 'attack14', 10, 'Attack'),
              ('AttackHyper', 'attack15', 'attack30', 10, 'Attack'),
              ('AttackSpawn', 'attack33', 'attack55', 10, 'Attack'),
              ('Duck', 'duck1', 'duck16', 10, '')] +
             hits([('paina1', 'paina8'), ('painb1', 'painb15'), ('paina1', 'paina8'), ('painb1', 'painb15')]) +
             deaths([('death1', 'death30')] * 4) +
             [('Jump', 'run1', 'run1', 10, ''),
              ('Land', 'run2', 'run2', 10, ''),
              ('Turn', 'wait1', 'wait5', 10, '')],
        notifies=[('AttackBlaster', 'attack9', 'FireBlaster'),
                  ('AttackBlaster', 'attack12', 'FireBlaster')] +
                 [('AttackHyper', 'attack%d' % f, 'FireBlaster') for f in range(19, 31)] +
                 [('AttackSpawn', 'attack42', 'StartSpawn'),
                  ('AttackSpawn', 'attack52', 'SpawnReinforcements')]),
    dict(
        mesh='Q2BrainMesh', md2='models/monsters/brain/tris.md2', zshift=MONSTER_Z_SHIFT,
        skins=[('Q2Brain', 'models/monsters/brain/skin.pcx'),
               ('Q2BrainPain', 'models/monsters/brain/pain.pcx')],
        seqs=[('Idle_Rest', 'stand01', 'stand30', 10, ''),
              ('StillLook', 'stand31', 'stand60', 10, ''),
              ('WalkF', 'walk101', 'walk111', 10, ''),
              ('RunF', 'walk101', 'walk111', 10, ''),
              ('AttackClaw', 'attak101', 'attak118', 10, 'Attack'),
              ('AttackTentacle', 'attak201', 'attak217', 10, 'Attack'),
              ('Duck', 'duck01', 'duck08', 10, '')] +
             hits([('pain201', 'pain208'), ('pain301', 'pain306'), ('pain201', 'pain208'), ('pain301', 'pain306')]) +
             deaths([('death101', 'death118'), ('death201', 'death205'), ('death101', 'death118'), ('death201', 'death205')]) +
             [('Jump', 'walk101', 'walk101', 10, ''),
              ('Land', 'walk102', 'walk102', 10, ''),
              ('Turn', 'stand01', 'stand05', 10, '')],
        notifies=[('AttackClaw', 'attak105', 'SwingRight'),
                  ('AttackClaw', 'attak108', 'HitRight'),
                  ('AttackClaw', 'attak110', 'SwingLeft'),
                  ('AttackClaw', 'attak112', 'HitLeft'),
                  ('AttackTentacle', 'attak205', 'ChestOpen'),
                  ('AttackTentacle', 'attak207', 'TentacleAttack'),
                  ('AttackTentacle', 'attak211', 'ChestClosed')]),
    dict(
        # the flyer's model sits well below its Quake II box; centre the
        # model itself (z -11 to 4.5) on the collision cylinder instead
        mesh='Q2FlyerMesh', md2='models/monsters/flyer/tris.md2', zshift=3.25,
        skins=[('Q2Flyer', 'models/monsters/flyer/skin.pcx'),
               ('Q2FlyerPain', 'models/monsters/flyer/pain.pcx')],
        seqs=[('Idle_Rest', 'stand01', 'stand45', 10, ''),
              ('StillLook', 'stand01', 'stand45', 10, ''),
              ('WalkF', 'stand01', 'stand45', 10, ''),
              ('RunF', 'stand01', 'stand45', 10, ''),
              ('AttackBlaster', 'attak201', 'attak217', 10, 'Attack'),
              ('AttackMeleeStart', 'attak101', 'attak106', 10, 'Attack'),
              ('AttackMelee', 'attak107', 'attak118', 10, 'Attack'),
              ('AttackMeleeEnd', 'attak119', 'attak121', 10, 'Attack'),
              ('Roll', 'rollr01', 'rollr09', 10, '')] +
             hits([('pain101', 'pain109'), ('pain201', 'pain204'), ('pain301', 'pain304'), ('pain201', 'pain204')]) +
             deaths([('pain101', 'pain109')] * 4) +
             [('Jump', 'stand01', 'stand01', 10, ''),
              ('Land', 'stand02', 'stand02', 10, ''),
              ('Turn', 'stand01', 'stand05', 10, '')],
        notifies=[('AttackMeleeStart', 'attak101', 'PopBlades'),
                  ('AttackMelee', 'attak109', 'SlashLeft'),
                  ('AttackMelee', 'attak114', 'SlashRight')] +
                 [('AttackBlaster', 'attak2%02d' % f, 'FireLeft') for f in (4, 6, 8, 10)] +
                 [('AttackBlaster', 'attak2%02d' % f, 'FireRight') for f in (5, 7, 9, 11)]),
    dict(
        mesh='Q2IcarusMesh', md2='models/monsters/hover/tris.md2', zshift=MONSTER_Z_SHIFT,
        skins=[('Q2Icarus', 'models/monsters/hover/skin.pcx'),
               ('Q2IcarusPain', 'models/monsters/hover/pain.pcx'),
               ('Q2Daedalus', 'rogue:models/monsters/hover/rskin.pcx'),
               ('Q2DaedalusPain', 'rogue:models/monsters/hover/rpain.pcx')],
        seqs=[('Idle_Rest', 'stand01', 'stand30', 10, ''),
              ('StillLook', 'stand01', 'stand30', 10, ''),
              ('WalkF', 'forwrd01', 'forwrd35', 10, ''),
              ('RunF', 'forwrd01', 'forwrd35', 10, ''),
              ('AttackStart', 'attak101', 'attak103', 10, 'Attack'),
              ('Attack', 'attak104', 'attak106', 10, 'Attack'),
              ('AttackEnd', 'attak107', 'attak108', 10, 'Attack')] +
             hits([('pain301', 'pain309'), ('pain201', 'pain212'), ('pain301', 'pain309'), ('pain201', 'pain212')]) +
             deaths([('death101', 'death111')] * 4) +
             [('Jump', 'forwrd01', 'forwrd01', 10, ''),
              ('Land', 'forwrd02', 'forwrd02', 10, ''),
              ('Turn', 'stand01', 'stand05', 10, '')],
        notifies=[('Attack', 'attak104', 'FireBlaster'),
                  ('Attack', 'attak105', 'FireBlaster')]),
    dict(
        mesh='Q2TechnicianMesh', md2='models/monsters/float/tris.md2', zshift=MONSTER_Z_SHIFT,
        skins=[('Q2Technician', 'models/monsters/float/skin.pcx'),
               ('Q2TechnicianPain', 'models/monsters/float/pain.pcx')],
        seqs=[('Idle_Rest', 'stand101', 'stand152', 10, ''),
              ('StillLook', 'stand201', 'stand252', 10, ''),
              ('WalkF', 'stand101', 'stand152', 10, ''),
              ('RunF', 'stand101', 'stand152', 10, ''),
              ('AttackBlaster', 'attak101', 'attak114', 10, 'Attack'),
              ('AttackWham', 'attak201', 'attak225', 10, 'Attack'),
              ('AttackZap', 'attak301', 'attak334', 10, 'Attack')] +
             hits([('pain101', 'pain107'), ('pain201', 'pain208'), ('pain301', 'pain312'), ('pain201', 'pain208')]) +
             deaths([('death01', 'death13')] * 4) +
             [('Jump', 'stand101', 'stand101', 10, ''),
              ('Land', 'stand102', 'stand102', 10, ''),
              ('Turn', 'stand101', 'stand105', 10, '')],
        notifies=[('AttackBlaster', 'attak1%02d' % f, 'FireBlaster') for f in range(4, 11)] +
                 [('AttackWham', 'attak212', 'Wham'),
                  ('AttackZap', 'attak309', 'Zap')]),
    dict(
        # box 0..112: centre 56
        mesh='Q2SupertankMesh', md2='models/monsters/boss1/tris.md2', zshift=-56.0,
        skins=[('Q2Supertank', 'models/monsters/boss1/skin.pcx'),
               ('Q2SupertankPain', 'models/monsters/boss1/pain.pcx')],
        seqs=[('Idle_Rest', 'stand1', 'stand60', 10, ''),
              ('StillLook', 'stand1', 'stand60', 10, ''),
              ('WalkF', 'forwrd1', 'forwrd18', 10, ''),
              ('RunF', 'forwrd1', 'forwrd18', 10, ''),
              ('AttackChain', 'attaka1', 'attaka6', 10, 'Attack'),
              ('AttackChainEnd', 'attaka7', 'attaka20', 10, 'Attack'),
              ('AttackRocket', 'attakb1', 'attakb27', 10, 'Attack')] +
             hits([('paina1', 'paina4'), ('painb5', 'painb8'), ('painc9', 'painc12'), ('painb5', 'painb8')]) +
             deaths([('death1', 'death24')] * 4) +
             [('Jump', 'forwrd1', 'forwrd1', 10, ''),
              ('Land', 'forwrd2', 'forwrd2', 10, ''),
              ('Turn', 'left1', 'left5', 10, '')],
        notifies=[('WalkF', 'forwrd1', 'Tread'), ('RunF', 'forwrd1', 'Tread'),
                  ('AttackRocket', 'attakb8', 'RocketA'),
                  ('AttackRocket', 'attakb11', 'RocketB'),
                  ('AttackRocket', 'attakb14', 'RocketC')] +
                 [('AttackChain', 'attaka%d' % f, 'FireChain') for f in range(1, 7)]),
    dict(
        # box 0..80: centre 40
        mesh='Q2HornetMesh', md2='models/monsters/boss2/tris.md2', zshift=-40.0,
        skins=[('Q2Hornet', 'models/monsters/boss2/skin.pcx'),
               ('Q2HornetPain', 'models/monsters/boss2/pain.pcx')],
        seqs=[('Idle_Rest', 'stand30', 'stand50', 10, ''),
              ('StillLook', 'stand1', 'stand29', 10, ''),
              ('WalkF', 'walk1', 'walk20', 10, ''),
              ('RunF', 'walk1', 'walk20', 10, ''),
              ('AttackChainStart', 'attack1', 'attack9', 10, 'Attack'),
              ('AttackChain', 'attack10', 'attack15', 10, 'Attack'),
              ('AttackChainEnd', 'attack16', 'attack19', 10, 'Attack'),
              ('AttackRocket', 'attack20', 'attack40', 10, 'Attack')] +
             hits([('pain20', 'pain23'), ('pain2', 'pain19'), ('pain20', 'pain23'), ('pain20', 'pain23')]) +
             deaths([('death2', 'death50')] * 4) +
             [('Jump', 'walk1', 'walk1', 10, ''),
              ('Land', 'walk2', 'walk2', 10, ''),
              ('Turn', 'stand30', 'stand34', 10, '')],
        notifies=[('AttackRocket', 'attack32', 'FireRockets')] +
                 [('AttackChain', 'attack%d' % f, 'FireChain') for f in range(10, 15)]),
    dict(
        # Jorg and the Makron riding him are two models drawn together in
        # Quake II; merged here, the Makron on skin slot 1. Box 0..140.
        mesh='Q2JorgMesh', md2='models/monsters/boss3/jorg/tris.md2', zshift=-70.0,
        extra=[('models/monsters/boss3/rider/tris.md2',
                [('Q2Makron', 'models/monsters/boss3/rider/skin.pcx'),
                 ('Q2MakronPain', 'models/monsters/boss3/rider/pain.pcx')])],
        skins=[('Q2Jorg', 'models/monsters/boss3/jorg/skin.pcx'),
               ('Q2JorgPain', 'models/monsters/boss3/jorg/pain.pcx')],
        seqs=[('Idle_Rest', 'stand01', 'stand33', 10, ''),
              ('StillLook', 'stand01', 'stand33', 10, ''),
              ('WalkF', 'walk06', 'walk19', 10, ''),
              ('RunF', 'walk06', 'walk19', 10, ''),
              ('AttackChainStart', 'attak101', 'attak108', 10, 'Attack'),
              ('AttackChain', 'attak109', 'attak114', 10, 'Attack'),
              ('AttackChainEnd', 'attak115', 'attak118', 10, 'Attack'),
              ('AttackBFG', 'attak201', 'attak213', 10, 'Attack')] +
             hits([('pain101', 'pain103'), ('pain201', 'pain203'), ('pain101', 'pain103'), ('pain201', 'pain203')]) +
             deaths([('death01', 'death50')] * 4) +
             [('Jump', 'walk06', 'walk06', 10, ''),
              ('Land', 'walk07', 'walk07', 10, ''),
              ('Turn', 'stand01', 'stand05', 10, '')],
        notifies=[('WalkF', 'walk06', 'StepLeft'), ('WalkF', 'walk13', 'StepRight'),
                  ('RunF', 'walk06', 'StepLeft'), ('RunF', 'walk13', 'StepRight'),
                  ('AttackBFG', 'attak207', 'FireBFG')] +
                 [('AttackChain', 'attak1%02d' % f, 'FireChain') for f in range(9, 15)]),
    dict(
        # box 0..90: centre 45
        mesh='Q2MakronMesh', md2='models/monsters/boss3/rider/tris.md2', zshift=-45.0,
        skins=[('Q2Makron', 'models/monsters/boss3/rider/skin.pcx'),
               ('Q2MakronPain', 'models/monsters/boss3/rider/pain.pcx')],
        seqs=[('Idle_Rest', 'stand201', 'stand260', 10, ''),
              ('StillLook', 'stand201', 'stand260', 10, ''),
              ('WalkF', 'walk204', 'walk213', 10, ''),
              ('RunF', 'walk204', 'walk213', 10, ''),
              ('Sight', 'active01', 'active13', 10, 'Attack'),
              ('AttackBFG', 'attak301', 'attak308', 10, 'Attack'),
              ('AttackHyper', 'attak401', 'attak426', 10, 'Attack'),
              ('AttackRail', 'attak501', 'attak516', 10, 'Attack'),
              ('Taunt', 'pain601', 'pain627', 10, '')] +
             hits([('pain401', 'pain404'), ('pain501', 'pain504'), ('pain401', 'pain404'), ('pain501', 'pain504')]) +
             deaths([('death201', 'death295')] * 4) +
             [('Jump', 'walk204', 'walk204', 10, ''),
              ('Land', 'walk205', 'walk205', 10, ''),
              ('Turn', 'stand201', 'stand205', 10, '')],
        notifies=[('WalkF', 'walk204', 'StepLeft'), ('WalkF', 'walk208', 'StepRight'),
                  ('RunF', 'walk204', 'StepLeft'), ('RunF', 'walk208', 'StepRight'),
                  ('AttackBFG', 'attak304', 'FireBFG'),
                  ('AttackRail', 'attak501', 'PreRail'),
                  ('AttackRail', 'attak508', 'SaveLoc'),
                  ('AttackRail', 'attak509', 'FireRail'),
                  ('Taunt', 'pain616', 'Popup'),
                  ('Taunt', 'pain624', 'TauntVoice')] +
                 [('Death' + d, 'death291', 'DeathHit') for d in 'FBLR'] +
                 [('Death' + d, 'death293', 'BrainSplorch') for d in 'FBLR'] +
                 [('AttackHyper', 'attak4%02d' % f, 'FireHyper') for f in range(5, 22)]),
    dict(
        # Barracuda Shark: box -8..20, centre 6. Swims only.
        mesh='Q2SharkMesh', md2='models/monsters/flipper/tris.md2', zshift=-6.0,
        skins=[('Q2Shark', 'models/monsters/flipper/skin.pcx'),
               ('Q2SharkPain', 'models/monsters/flipper/pain.pcx')],
        seqs=[('Idle_Rest', 'flphor01', 'flphor24', 10, ''),
              ('StillLook', 'flphor01', 'flphor24', 10, ''),
              ('WalkF', 'flphor01', 'flphor24', 10, ''),
              ('RunF', 'flpver06', 'flpver29', 10, ''),
              ('AttackBite', 'flpbit01', 'flpbit20', 10, 'Attack')] +
             hits([('flppn101', 'flppn105'), ('flppn201', 'flppn205')] * 2) +
             deaths([('flpdth01', 'flpdth56')] * 4) +
             [('Jump', 'flphor01', 'flphor01', 10, ''),
              ('Land', 'flphor02', 'flphor02', 10, ''),
              ('Turn', 'flphor01', 'flphor05', 10, '')],
        notifies=[('AttackBite', 'flpbit01', 'Chomp'),
                  ('AttackBite', 'flpbit14', 'Bite'),
                  ('AttackBite', 'flpbit19', 'Bite')]),
    dict(
        # Insane Marine (and the crucified one): never attacks
        mesh='Q2InsaneMesh', md2='models/monsters/insane/tris.md2', zshift=MONSTER_Z_SHIFT,
        skins=[('Q2Insane', 'models/monsters/insane/i_skin.pcx'),
               ('Q2Insane2', 'models/monsters/insane/i_skin02.pcx'),
               ('Q2Insane3', 'models/monsters/insane/i_skin03.pcx')],
        seqs=[('Idle_Rest', 'stand60', 'stand65', 10, ''),
              ('StillLook', 'stand65', 'stand94', 10, ''),
              ('WalkF', 'walk27', 'walk39', 10, ''),
              ('RunF', 'walk1', 'walk26', 10, ''),
              ('FallDown', 'stand1', 'stand40', 10, 'Attack'),
              ('OnGround', 'stand100', 'stand160', 10, 'Attack'),
              ('GetUp', 'stand41', 'stand59', 10, 'Attack'),
              ('Crawl', 'crawl1', 'crawl9', 10, ''),
              ('Cross', 'cross1', 'cross15', 10, ''),
              ('CrossStruggle', 'cross16', 'cross30', 10, '')] +
             hits([('st_pain2', 'st_pain12')] * 4) +
             deaths([('st_death2', 'st_death18')] * 4) +
             [('Jump', 'walk1', 'walk1', 10, ''),
              ('Land', 'walk2', 'walk2', 10, ''),
              ('Turn', 'stand60', 'stand64', 10, '')],
        notifies=[('StillLook', 'stand65', 'Shake'),
                  ('FallDown', 'stand8', 'Moan'),
                  ('FallDown', 'stand28', 'Fist'),
                  ('FallDown', 'stand34', 'Fist'),
                  ('OnGround', 'stand116', 'Fist'),
                  ('OnGround', 'stand133', 'Moan'),
                  ('OnGround', 'stand153', 'Scream'),
                  ('WalkF', 'walk27', 'Scream'),
                  ('RunF', 'walk1', 'Scream'),
                  ('Cross', 'cross1', 'Moan'),
                  ('CrossStruggle', 'cross16', 'Scream')]),
    dict(
        # The Reckoning's Gekk: box -24..24, centre 0
        mesh='Q2GekkMesh', md2='xatrix:models/monsters/gekk/tris.md2', zshift=0.0,
        skins=[('Q2Gekk', 'xatrix:models/monsters/gekk/gekk.pcx'),
               ('Q2GekkPain', 'xatrix:models/monsters/gekk/gekpain1.pcx'),
               ('Q2GekkPain2', 'xatrix:models/monsters/gekk/gekpain2.pcx')],
        seqs=[('Idle_Rest', 'stand_01', 'stand_39', 10, ''),
              ('StillLook', 'idle_01', 'idle_32', 10, ''),
              ('WalkF', 'run_01', 'run_06', 10, ''),
              ('RunF', 'run_01', 'run_06', 10, ''),
              ('Swim', 'swim_01', 'swim_32', 10, ''),
              ('AttackSpit', 'spit_01', 'spit_07', 10, 'Attack'),
              ('AttackClaw1', 'clawatk3_01', 'clawatk3_09', 10, 'Attack'),
              ('AttackClaw2', 'clawatk5_01', 'clawatk5_09', 10, 'Attack'),
              ('AttackWater', 'attack_01', 'attack_21', 10, 'Attack'),
              ('AttackLeap', 'leapatk_01', 'leapatk_06', 10, 'Attack'),
              ('AttackLeapAir', 'leapatk_09', 'leapatk_10', 10, 'Attack'),
              ('AttackLeapLand', 'leapatk_11', 'leapatk_19', 10, 'Attack'),
              ('Duck', 'lduck_01', 'lduck_13', 10, '')] +
             hits([('pain3_01', 'pain3_11'), ('pain4_01', 'pain4_13')] * 2) +
             deaths([('death1_01', 'death1_10'), ('death2_01', 'death2_11'),
                     ('death3_01', 'death3_07'), ('death1_01', 'death1_10')]) +
             [('Jump', 'leapatk_07', 'leapatk_07', 10, ''),
              ('Land', 'leapatk_11', 'leapatk_11', 10, ''),
              ('Turn', 'stand_01', 'stand_05', 10, '')],
        notifies=[('WalkF', 'run_04', 'Step'), ('RunF', 'run_04', 'Step'),
                  ('StillLook', 'idle_31', 'Heal'),
                  ('AttackSpit', 'spit_06', 'Loogie'),
                  ('AttackClaw1', 'clawatk3_04', 'HitLeft'),
                  ('AttackClaw2', 'clawatk5_03', 'HitLeft'),
                  ('AttackClaw2', 'clawatk5_06', 'HitRight'),
                  ('AttackWater', 'attack_05', 'Bite'),
                  ('AttackWater', 'attack_10', 'Bite'),
                  ('AttackWater', 'attack_14', 'HitLeft'),
                  ('AttackWater', 'attack_19', 'HitRight'),
                  ('AttackLeap', 'leapatk_05', 'JumpTakeoff')]),
    dict(
        mesh='Q2LoogieMesh', md2='xatrix:models/objects/loogy/tris.md2', zshift=0.0,
        skins=[('Q2Loogie', 'xatrix:models/objects/loogy/loogy_05.pcx')],
        seqs=[('Still', None, None, 10, '')], notifies=[]),
    dict(
        mesh='Q2RipperMesh', md2='xatrix:models/objects/boomrang/tris.md2', zshift=0.0,
        skins=[('Q2Ripper', 'xatrix:models/objects/boomrang/boo_post.pcx')],
        seqs=[('Still', None, None, 10, '')], notifies=[]),
    dict(
        mesh='Q2RocketMesh', md2='models/objects/rocket/tris.md2', zshift=0.0,
        skins=[('Q2Rocket', 'models/objects/rocket/skin.pcx')],
        seqs=[('Still', None, None, 10, '')], notifies=[]),
    dict(
        mesh='Q2LaserMesh', md2='models/objects/laser/tris.md2', zshift=0.0,
        skins=[('Q2Laser', 'models/objects/laser/skin.pcx'),
               ('Q2LaserBlue', 'models/objects/laser/skin.pcx', 'blue'),
               ('Q2LaserGreen', 'models/objects/laser/skin.pcx', 'green')],
        seqs=[('Still', None, None, 10, '')], notifies=[]),
    dict(
        mesh='Q2GrenadeMesh', md2='models/objects/grenade/tris.md2', zshift=0.0,
        skins=[('Q2Grenade', 'models/objects/grenade/skin.pcx')],
        seqs=[('Still', None, None, 10, '')], notifies=[]),
]


def model(mesh):
    return next(m for m in MODELS if m['mesh'] == mesh)


# The Reckoning's Phalanx Gladiator and ripper/hyperblaster/laser soldiers use
# the frames of the Gladiator and Soldier.
MODELS += [
    dict(
        mesh='Q2PhalanxMesh', md2='xatrix:models/monsters/gladb/tris.md2', zshift=-20.0,
        skins=[('Q2Phalanx', 'xatrix:models/monsters/gladb/skin.pcx'),
               ('Q2PhalanxPain', 'xatrix:models/monsters/gladb/pain.pcx')],
        seqs=model('Q2GladiatorMesh')['seqs'],
        notifies=[n for n in model('Q2GladiatorMesh')['notifies'] if n[0] == 'AttackMelee'] +
                 [('AttackGun', 'attack3', 'FirePlasma'),
                  ('AttackGun', 'attack6', 'FirePlasma')]),
    dict(
        mesh='Q2SoldierXMesh', md2='xatrix:models/monsters/soldierh/tris.md2', zshift=MONSTER_Z_SHIFT,
        skins=[('Q2SoldierRipper', 'xatrix:models/monsters/soldierh/sold01.pcx'),
               ('Q2SoldierRipperPain', 'xatrix:models/monsters/soldierh/sold01_p.pcx'),
               ('Q2SoldierHyper', 'xatrix:models/monsters/soldierh/sold02.pcx'),
               ('Q2SoldierHyperPain', 'xatrix:models/monsters/soldierh/sold02_p.pcx'),
               ('Q2SoldierLaser', 'xatrix:models/monsters/soldierh/sold03.pcx'),
               ('Q2SoldierLaserPain', 'xatrix:models/monsters/soldierh/sold03_p.pcx')],
        seqs=model('Q2SoldierMesh')['seqs'] + [('AttackBurst', 'attak103', 'attak107', 10, 'Attack')],
        notifies=[('Attack1', 'attak103', 'FireWeapon'),
                  ('Attack1', 'attak104', 'FireWeapon'),
                  ('Attack1', 'attak105', 'FireWeapon'),
                  ('Attack2', 'attak205', 'FireWeapon'),
                  ('Attack2', 'attak206', 'FireWeapon'),
                  ('Attack2', 'attak207', 'FireWeapon'),
                  ('Attack4', 'attak403', 'FireWeapon'),
                  ('AttackBurst', 'attak103', 'FireWeapon'),
                  ('AttackBurst', 'attak104', 'FireWeapon'),
                  ('AttackBurst', 'attak105', 'FireWeapon')]),
]

# The Reckoning and Ground Zero: the rest of the mission-pack monsters.
MODELS += [
    dict(
        # Repair Bot (monster_fixbot): box -32..32 x -24..24, centre 0. Flies.
        mesh='Q2RepairBotMesh', md2='xatrix:models/monsters/fixbot/tris.md2', zshift=0.0,
        skins=[('Q2RepairBot', 'xatrix:models/monsters/fixbot/droid.pcx')],
        seqs=[('Idle_Rest', 'ambient_01', 'ambient_19', 10, ''),
              ('StillLook', 'ambient_01', 'ambient_19', 10, ''),
              ('WalkF', 'freeze_01', 'freeze_01', 10, ''),
              ('RunF', 'freeze_01', 'freeze_01', 10, ''),
              ('AttackBlaster', 'charging_01', 'charging_31', 10, 'Attack')] +
             hits([('paina_01', 'paina_06'), ('painb_01', 'painb_08')] * 2) +
             deaths([('painb_01', 'painb_08')] * 4) +
             [('Jump', 'freeze_01', 'freeze_01', 10, ''),
              ('Land', 'freeze_01', 'freeze_01', 10, ''),
              ('Turn', 'ambient_01', 'ambient_05', 10, '')],
        notifies=[('AttackBlaster', 'charging_21', 'FireBlaster')]),
    dict(
        # Stalker: box -28..28 x -18..18, centre 0
        mesh='Q2StalkerMesh', md2='rogue:models/monsters/stalker/tris.md2', zshift=0.0,
        skins=[('Q2Stalker', 'rogue:models/monsters/stalker/skin.pcx'),
               ('Q2StalkerPain', 'rogue:models/monsters/stalker/pain.pcx')],
        seqs=[('Idle_Rest', 'idle01', 'idle21', 10, ''),
              ('StillLook', 'idle201', 'idle213', 10, ''),
              ('WalkF', 'walk01', 'walk08', 10, ''),
              ('RunF', 'run01', 'run04', 10, ''),
              ('AttackShoot', 'run01', 'run04', 10, 'Attack'),
              ('AttackSwingL', 'attack01', 'attack08', 10, 'Attack'),
              ('AttackSwingR', 'attack11', 'attack15', 10, 'Attack'),
              ('AttackPounce', 'jump01', 'jump07', 10, 'Attack'),
              ('FalseDeath', 'death01', 'death09', 10, 'Attack'),
              ('Twitch', 'twitch01', 'twitch10', 10, 'Attack'),
              ('Reactivate', 'reactive01', 'reactive04', 10, 'Attack')] +
             hits([('pain01', 'pain04')] * 4) +
             deaths([('death01', 'death09')] * 4) +
             [('Jump', 'jump03', 'jump03', 10, ''),
              ('Land', 'jump06', 'jump06', 10, ''),
              ('Turn', 'idle01', 'idle05', 10, '')],
        notifies=[('AttackShoot', 'run02', 'FireBlaster'),
                  ('AttackShoot', 'run04', 'FireBlaster2'),
                  ('AttackSwingL', 'attack02', 'Swing'),
                  ('AttackSwingL', 'attack05', 'SwingHit'),
                  ('AttackSwingR', 'attack11', 'Swing'),
                  ('AttackSwingR', 'attack13', 'SwingHit'),
                  ('AttackPounce', 'jump02', 'Pounce')] +
                 [('Twitch', 'twitch%02d' % f, 'Heal') for f in range(1, 11)]),
    dict(
        # Turret: box -12..12, centre 0. Bolted to a wall in Ground Zero.
        mesh='Q2TurretMesh', md2='rogue:models/monsters/turret/tris.md2', zshift=0.0,
        skins=[('Q2TurretBlaster', 'rogue:models/monsters/turret/skin.pcx'),
               ('Q2TurretMachineGun', 'rogue:models/monsters/turret/skin1.pcx'),
               ('Q2TurretRocket', 'rogue:models/monsters/turret/skin2.pcx')],
        seqs=[('Idle_Rest', 'stand01', 'stand02', 10, ''),
              ('StillLook', 'active01', 'active06', 10, ''),
              ('WalkF', 'run01', 'run02', 10, ''),
              ('RunF', 'run01', 'run02', 10, ''),
              ('AttackFire', 'pow01', 'pow04', 10, 'Attack')] +
             hits([('stand01', 'stand02')] * 4) +
             deaths([('death01', 'death02')] * 4) +
             [('Jump', 'stand01', 'stand01', 10, ''),
              ('Land', 'stand02', 'stand02', 10, ''),
              ('Turn', 'run01', 'run02', 10, '')],
        notifies=[('AttackFire', 'pow01', 'FireWeapon')]),
    dict(
        # Carrier: box -56..56 x -44..44, centre 0. Flying boss.
        mesh='Q2CarrierMesh', md2='rogue:models/monsters/carrier/tris.md2', zshift=0.0,
        skins=[('Q2Carrier', 'rogue:models/monsters/carrier/skin.pcx'),
               ('Q2CarrierPain', 'rogue:models/monsters/carrier/pain2.pcx')],
        seqs=[('Idle_Rest', 'search01', 'search13', 10, ''),
              ('StillLook', 'search01', 'search13', 10, ''),
              ('WalkF', 'search01', 'search13', 10, ''),
              ('RunF', 'search01', 'search13', 10, ''),
              ('AttackMGStart', 'firea01', 'firea08', 10, 'Attack'),
              ('AttackMG', 'firea09', 'firea11', 10, 'Attack'),
              ('AttackMGEnd', 'firea12', 'firea15', 10, 'Attack'),
              ('AttackGrenadeStart', 'fireb01', 'fireb06', 10, 'Attack'),
              ('AttackGrenade', 'fireb07', 'fireb10', 10, 'Attack'),
              ('AttackGrenadeEnd', 'fireb11', 'fireb16', 10, 'Attack'),
              ('AttackRocket', 'fireb01', 'fireb02', 10, 'Attack'),
              ('AttackRail', 'search01', 'search09', 10, 'Attack'),
              ('AttackSpawn', 'spawn01', 'spawn18', 10, 'Attack')] +
             hits([('spawn01', 'spawn04'), ('death01', 'death10'), ('spawn01', 'spawn04'), ('spawn01', 'spawn04')]) +
             deaths([('death01', 'death16')] * 4) +
             [('Jump', 'search01', 'search01', 10, ''),
              ('Land', 'search02', 'search02', 10, ''),
              ('Turn', 'search01', 'search05', 10, '')],
        notifies=[('AttackMGStart', 'firea01', 'Spool'),
                  ('AttackMG', 'firea09', 'FireMG'),
                  ('AttackMG', 'firea10', 'FireMG'),
                  ('AttackGrenade', 'fireb07', 'FireGrenade'),
                  ('AttackRocket', 'fireb01', 'FireRockets'),
                  ('AttackRail', 'search02', 'SaveLoc'),
                  ('AttackRail', 'search04', 'FireRail'),
                  ('AttackSpawn', 'spawn08', 'StartSpawn'),
                  ('AttackSpawn', 'spawn12', 'SpawnMinions')]),
    dict(
        # Black Widow, first form: box -40..40, 0..144, centre 72
        mesh='Q2WidowMesh', md2='rogue:models/monsters/blackwidow/tris.md2', zshift=-72.0,
        skins=[('Q2Widow', 'rogue:models/monsters/blackwidow/skin.pcx'),
               ('Q2WidowPain', 'rogue:models/monsters/blackwidow/pain.pcx')],
        seqs=[('Idle_Rest', 'idle01', 'idle11', 10, ''),
              ('StillLook', 'idle01', 'idle11', 10, ''),
              ('WalkF', 'walk01', 'walk13', 10, ''),
              ('RunF', 'walk01', 'walk13', 10, ''),
              ('AttackRun', 'run01', 'run08', 10, 'Attack'),
              ('AttackBlasterStart', 'fired01', 'fired02', 10, 'Attack'),
              ('AttackBlaster', 'fired02a', 'fired20', 10, 'Attack'),
              ('AttackBlasterEnd', 'fired21', 'fired22', 10, 'Attack'),
              ('AttackRailStart', 'transc01', 'transc04', 10, 'Attack'),
              ('AttackRail', 'firea01', 'firea09', 10, 'Attack'),
              ('AttackSpawn', 'spawn01', 'spawn18', 10, 'Attack'),
              ('AttackKick', 'kick01', 'kick08', 10, 'Attack')] +
             hits([('pain201', 'pain203'), ('pain01', 'pain13'), ('pain201', 'pain203'), ('pain201', 'pain203')]) +
             deaths([('death01', 'death31')] * 4) +
             [('Jump', 'walk01', 'walk01', 10, ''),
              ('Land', 'walk02', 'walk02', 10, ''),
              ('Turn', 'idle01', 'idle05', 10, '')],
        notifies=[('WalkF', 'walk01', 'Step'), ('WalkF', 'walk08', 'Step'),
                  ('RunF', 'walk01', 'Step'), ('RunF', 'walk08', 'Step'),
                  ('AttackRun', 'run01', 'Step'), ('AttackRun', 'run05', 'Step'),
                  ('AttackRail', 'firea03', 'SaveLoc'),
                  ('AttackRail', 'firea04', 'FireRail'),
                  ('AttackSpawn', 'spawn07', 'SpawnMinions'),
                  ('AttackKick', 'kick04', 'Kick')] +
                 [('AttackRun', 'run%02d' % f, 'FireBlaster') for f in (2, 3, 4, 6, 7, 8)] +
                 [('AttackBlaster', 'fired%02d' % f, 'FireBlaster') for f in range(3, 20)] +
                 [('AttackSpawn', 'spawn%02d' % f, 'FireBlaster') for f in (6, 8, 9, 11, 12, 13)]),
    dict(
        # Black Widow, second form: box -70..70, 0..144, centre 72
        mesh='Q2Widow2Mesh', md2='rogue:models/monsters/blackwidow2/tris.md2', zshift=-72.0,
        skins=[('Q2Widow2', 'rogue:models/monsters/blackwidow2/skin.pcx'),
               ('Q2Widow2Pain', 'rogue:models/monsters/blackwidow2/pain.pcx')],
        seqs=[('Idle_Rest', 'blackwidow3', 'blackwidow3', 10, ''),
              ('StillLook', 'blackwidow3', 'blackwidow3', 10, ''),
              ('WalkF', 'walk01', 'walk09', 10, ''),
              ('RunF', 'walk01', 'walk09', 10, ''),
              ('AttackBeamStart', 'fireb01', 'fireb04', 10, 'Attack'),
              ('AttackBeam', 'fireb05', 'fireb09', 10, 'Attack'),
              ('AttackBeamEnd', 'fireb10', 'fireb12', 10, 'Attack'),
              ('AttackDisrupt', 'firea01', 'firea07', 10, 'Attack'),
              ('AttackSpawn', 'spawn01', 'spawn18', 10, 'Attack'),
              ('AttackTongs', 'tongs01', 'tongs08', 10, 'Attack')] +
             hits([('pain01', 'pain05')] * 4) +
             deaths([('death01', 'death44')] * 4) +
             [('Jump', 'walk01', 'walk01', 10, ''),
              ('Land', 'walk02', 'walk02', 10, ''),
              ('Turn', 'walk01', 'walk03', 10, '')],
        notifies=[('WalkF', 'walk01', 'Step'), ('WalkF', 'walk06', 'Step'),
                  ('RunF', 'walk01', 'Step'), ('RunF', 'walk06', 'Step'),
                  ('AttackDisrupt', 'firea03', 'SaveLoc'),
                  ('AttackDisrupt', 'firea04', 'FireDisrupt'),
                  ('AttackSpawn', 'spawn10', 'SpawnMinions')] +
                 [('AttackBeam', 'fireb%02d' % f, 'FireBeam') for f in range(5, 10)] +
                 [('AttackSpawn', 'spawn%02d' % f, 'FireBeam') for f in (4, 5, 6, 7, 8, 9, 11, 12, 13)] +
                 [('AttackTongs', 'tongs%02d' % f, 'Tongue') for f in (1, 2, 3)] +
                 [('AttackTongs', 'tongs%02d' % f, 'TonguePull') for f in (4, 5, 6)] +
                 [('AttackTongs', 'tongs07', 'Crunch')] +
                 [('Death' + d, 'death%02d' % f, 'DeathBlast') for d in 'FBLR' for f in (3, 6, 18, 25, 29, 34, 38)]),
    dict(
        # The Reckoning's final boss: a Supertank with a power shield
        mesh='Q2Boss5Mesh', md2='xatrix:models/monsters/boss5/tris.md2', zshift=-56.0,
        skins=[('Q2Boss5', 'xatrix:models/monsters/boss5/skin.pcx'),
               ('Q2Boss5Pain', 'xatrix:models/monsters/boss5/pain.pcx')],
        seqs=model('Q2SupertankMesh')['seqs'],
        notifies=model('Q2SupertankMesh')['notifies']),
    dict(
        # disruptor (tracker) projectile
        mesh='Q2DisruptorMesh', md2='rogue:models/proj/disintegrator/tris.md2', zshift=0.0,
        skins=[('Q2Disruptor', 'rogue:models/proj/disintegrator/pskin.pcx')],
        seqs=[('Still', None, None, 10, '')], notifies=[]),
]


# (UnrealName, pak path)
SOUNDS = [
    ('Q2SoldierSight1', 'sound/soldier/SOLSGHT1.wav'),
    ('Q2SoldierIdle', 'sound/soldier/SOLIDLE1.wav'),
    ('Q2SoldierSearch', 'sound/soldier/SOLSRCH1.wav'),
    ('Q2SoldierPain1', 'sound/soldier/SOLPAIN1.wav'),
    ('Q2SoldierPain2', 'sound/soldier/SOLPAIN2.wav'),
    ('Q2SoldierPain3', 'sound/soldier/SOLPAIN3.wav'),
    ('Q2SoldierDeath1', 'sound/soldier/SOLDETH1.wav'),
    ('Q2SoldierDeath2', 'sound/soldier/SOLDETH2.wav'),
    ('Q2SoldierDeath3', 'sound/soldier/SOLDETH3.wav'),
    ('Q2SoldierShotgun', 'sound/soldier/Solatck1.wav'),
    ('Q2SoldierBlaster', 'sound/soldier/Solatck2.wav'),
    ('Q2SoldierMachinegun', 'sound/soldier/Solatck3.wav'),
    ('Q2GunnerSight', 'sound/gunner/sight1.wav'),
    ('Q2GunnerIdle', 'sound/gunner/Gunidle1.wav'),
    ('Q2GunnerSearch', 'sound/gunner/Gunsrch1.wav'),
    ('Q2GunnerPain1', 'sound/gunner/gunpain1.wav'),
    ('Q2GunnerPain2', 'sound/gunner/Gunpain2.wav'),
    ('Q2GunnerDeath', 'sound/gunner/death1.wav'),
    ('Q2GunnerOpen', 'sound/gunner/Gunatck1.wav'),
    ('Q2GunnerChain', 'sound/gunner/Gunatck2.wav'),
    ('Q2GunnerGrenade', 'sound/gunner/Gunatck3.wav'),
    ('Q2BerserkerSight', 'sound/berserk/sight.wav'),
    ('Q2BerserkerIdle', 'sound/berserk/Beridle1.wav'),
    ('Q2BerserkerSearch', 'sound/berserk/Bersrch1.wav'),
    ('Q2BerserkerPain', 'sound/berserk/Berpain2.wav'),
    ('Q2BerserkerDeath', 'sound/berserk/Berdeth2.wav'),
    ('Q2BerserkerPunch', 'sound/berserk/attack.wav'),
    ('Q2BerserkerHit', 'sound/berserk/xfire.wav'),
    ('Q2InfantrySight', 'sound/infantry/infsght1.wav'),
    ('Q2InfantryIdle', 'sound/infantry/infidle1.wav'),
    ('Q2InfantrySearch', 'sound/infantry/infsrch1.wav'),
    ('Q2InfantryPain1', 'sound/infantry/infpain1.wav'),
    ('Q2InfantryPain2', 'sound/infantry/infpain2.wav'),
    ('Q2InfantryDeath1', 'sound/infantry/infdeth1.wav'),
    ('Q2InfantryDeath2', 'sound/infantry/infdeth2.wav'),
    ('Q2InfantryGun', 'sound/infantry/infatck1.wav'),
    ('Q2InfantryCock', 'sound/infantry/infatck3.wav'),
    ('Q2InfantrySwing', 'sound/infantry/infatck2.wav'),
    ('Q2InfantryPunch', 'sound/infantry/melee2.wav'),
    ('Q2GladiatorSight', 'sound/gladiator/sight.wav'),
    ('Q2GladiatorIdle', 'sound/gladiator/gldidle1.wav'),
    ('Q2GladiatorSearch', 'sound/gladiator/gldsrch1.wav'),
    ('Q2GladiatorPain1', 'sound/gladiator/pain.wav'),
    ('Q2GladiatorPain2', 'sound/gladiator/gldpain2.wav'),
    ('Q2GladiatorDeath', 'sound/gladiator/glddeth2.wav'),
    ('Q2GladiatorCharge', 'sound/gladiator/railgun.wav'),
    ('Q2GladiatorSwing', 'sound/gladiator/melee1.wav'),
    ('Q2GladiatorHit', 'sound/gladiator/melee2.wav'),
    ('Q2GladiatorMiss', 'sound/gladiator/melee3.wav'),
    ('Q2RailFire', 'sound/weapons/railgf1a.wav'),
    ('Q2MutantSight', 'sound/mutant/mutsght1.wav'),
    ('Q2MutantIdle', 'sound/mutant/mutidle1.wav'),
    ('Q2MutantSearch', 'sound/mutant/mutsrch1.wav'),
    ('Q2MutantPain1', 'sound/mutant/mutpain1.wav'),
    ('Q2MutantPain2', 'sound/mutant/mutpain2.wav'),
    ('Q2MutantDeath', 'sound/mutant/mutdeth1.wav'),
    ('Q2MutantSwing', 'sound/mutant/mutatck1.wav'),
    ('Q2MutantHit1', 'sound/mutant/mutatck2.wav'),
    ('Q2MutantHit2', 'sound/mutant/mutatck3.wav'),
    ('Q2MutantStep1', 'sound/mutant/step1.wav'),
    ('Q2MutantStep2', 'sound/mutant/step2.wav'),
    ('Q2MutantStep3', 'sound/mutant/step3.wav'),
    ('Q2MutantThud', 'sound/mutant/thud1.wav'),
    ('Q2IronMaidenSight', 'sound/chick/chksght1.wav'),
    ('Q2IronMaidenIdle1', 'sound/chick/chkidle1.wav'),
    ('Q2IronMaidenIdle2', 'sound/chick/chkidle2.wav'),
    ('Q2IronMaidenSearch', 'sound/chick/chksrch1.wav'),
    ('Q2IronMaidenPain1', 'sound/chick/chkpain1.wav'),
    ('Q2IronMaidenPain2', 'sound/chick/chkpain2.wav'),
    ('Q2IronMaidenPain3', 'sound/chick/chkpain3.wav'),
    ('Q2IronMaidenDeath1', 'sound/chick/chkdeth1.wav'),
    ('Q2IronMaidenDeath2', 'sound/chick/chkdeth2.wav'),
    ('Q2IronMaidenPreRocket', 'sound/chick/chkatck1.wav'),
    ('Q2IronMaidenRocket', 'sound/chick/chkatck2.wav'),
    ('Q2IronMaidenSwing', 'sound/chick/chkatck3.wav'),
    ('Q2IronMaidenSlash', 'sound/chick/chkatck4.wav'),
    ('Q2IronMaidenReload', 'sound/chick/chkatck5.wav'),
    ('Q2TankSight', 'sound/tank/sight1.wav'),
    ('Q2TankIdle', 'sound/tank/tnkidle1.wav'),
    ('Q2TankPain', 'sound/tank/tnkpain2.wav'),
    ('Q2TankDeath', 'sound/tank/death.wav'),
    ('Q2TankThud', 'sound/tank/tnkdeth2.wav'),
    ('Q2TankStep', 'sound/tank/step.wav'),
    ('Q2TankRocket', 'sound/tank/tnkatck1.wav'),
    ('Q2TankBlaster', 'sound/tank/tnkatck3.wav'),
    ('Q2TankChain1', 'sound/tank/tnkatk2a.wav'),
    ('Q2TankChain2', 'sound/tank/tnkatk2b.wav'),
    ('Q2TankChain3', 'sound/tank/tnkatk2c.wav'),
    ('Q2ParasiteSight', 'sound/parasite/parsght1.wav'),
    ('Q2ParasiteSearch', 'sound/parasite/parsrch1.wav'),
    ('Q2ParasiteTap', 'sound/parasite/paridle1.wav'),
    ('Q2ParasiteScratch', 'sound/parasite/paridle2.wav'),
    ('Q2ParasitePain1', 'sound/parasite/parpain1.wav'),
    ('Q2ParasitePain2', 'sound/parasite/parpain2.wav'),
    ('Q2ParasiteDeath', 'sound/parasite/pardeth1.wav'),
    ('Q2ParasiteLaunch', 'sound/parasite/paratck1.wav'),
    ('Q2ParasiteImpact', 'sound/parasite/paratck2.wav'),
    ('Q2ParasiteSuck', 'sound/parasite/paratck3.wav'),
    ('Q2ParasiteReelIn', 'sound/parasite/paratck4.wav'),
    ('Q2MedicSight', 'sound/medic/medsght1.wav'),
    ('Q2MedicIdle', 'sound/medic/idle.wav'),
    ('Q2MedicSearch', 'sound/medic/medsrch1.wav'),
    ('Q2MedicPain1', 'sound/medic/medpain1.wav'),
    ('Q2MedicPain2', 'sound/medic/medpain2.wav'),
    ('Q2MedicDeath', 'sound/medic/meddeth1.wav'),
    ('Q2MedicBlaster', 'sound/medic/medatck1.wav'),
    ('Q2BrainSight', 'sound/brain/brnsght1.wav'),
    ('Q2BrainIdle1', 'sound/brain/brnidle1.wav'),
    ('Q2BrainIdle2', 'sound/brain/brnidle2.wav'),
    ('Q2BrainSearch', 'sound/brain/brnsrch1.wav'),
    ('Q2BrainPain1', 'sound/brain/brnpain1.wav'),
    ('Q2BrainPain2', 'sound/brain/brnpain2.wav'),
    ('Q2BrainDeath', 'sound/brain/brndeth1.wav'),
    ('Q2BrainChestOpen', 'sound/brain/brnatck1.wav'),
    ('Q2BrainTentacles', 'sound/brain/brnatck2.wav'),
    ('Q2BrainTentaclesBack', 'sound/brain/brnatck3.wav'),
    ('Q2BrainSwing', 'sound/brain/melee1.wav'),
    ('Q2BrainHit1', 'sound/brain/melee2.wav'),
    ('Q2BrainHit2', 'sound/brain/melee3.wav'),
    ('Q2FlyerSight', 'sound/flyer/flysght1.wav'),
    ('Q2FlyerSearch', 'sound/flyer/flysrch1.wav'),
    ('Q2FlyerIdle', 'sound/flyer/flyidle1.wav'),
    ('Q2FlyerPain1', 'sound/flyer/flypain1.wav'),
    ('Q2FlyerPain2', 'sound/flyer/flypain2.wav'),
    ('Q2FlyerDeath', 'sound/flyer/flydeth1.wav'),
    ('Q2FlyerSproing', 'sound/flyer/flyatck1.wav'),
    ('Q2FlyerSlash', 'sound/flyer/flyatck2.wav'),
    ('Q2FlyerBlaster', 'sound/flyer/flyatck3.wav'),
    ('Q2IcarusSight', 'sound/hover/hovsght1.wav'),
    ('Q2IcarusSearch1', 'sound/hover/hovsrch1.wav'),
    ('Q2IcarusSearch2', 'sound/hover/hovsrch2.wav'),
    ('Q2IcarusIdle', 'sound/hover/hovidle1.wav'),
    ('Q2IcarusPain1', 'sound/hover/hovpain1.wav'),
    ('Q2IcarusPain2', 'sound/hover/hovpain2.wav'),
    ('Q2IcarusDeath1', 'sound/hover/hovdeth1.wav'),
    ('Q2IcarusDeath2', 'sound/hover/hovdeth2.wav'),
    ('Q2IcarusBlaster', 'sound/hover/hovatck1.wav'),
    ('Q2TechnicianSight', 'sound/floater/fltsght1.wav'),
    ('Q2TechnicianSearch', 'sound/floater/fltsrch1.wav'),
    ('Q2TechnicianIdle', 'sound/floater/fltidle1.wav'),
    ('Q2TechnicianPain1', 'sound/floater/fltpain1.wav'),
    ('Q2TechnicianPain2', 'sound/floater/fltpain2.wav'),
    ('Q2TechnicianDeath', 'sound/floater/fltdeth1.wav'),
    ('Q2TechnicianBlaster', 'sound/floater/fltatck1.wav'),
    ('Q2TechnicianWham', 'sound/floater/fltatck2.wav'),
    ('Q2TechnicianZap', 'sound/floater/fltatck3.wav'),
    ('Q2SupertankSearch1', 'sound/bosstank/btkunqv1.wav'),
    ('Q2SupertankSearch2', 'sound/bosstank/btkunqv2.wav'),
    ('Q2SupertankPain1', 'sound/bosstank/btkpain1.wav'),
    ('Q2SupertankPain2', 'sound/bosstank/btkpain2.wav'),
    ('Q2SupertankPain3', 'sound/bosstank/btkpain3.wav'),
    ('Q2SupertankDeath', 'sound/bosstank/btkdeth1.wav'),
    ('Q2SupertankTread', 'sound/bosstank/btkengn1.wav'),
    ('Q2HornetSearch', 'sound/bosshovr/bhvunqv1.wav'),
    ('Q2HornetPain1', 'sound/bosshovr/bhvpain1.wav'),
    ('Q2HornetPain2', 'sound/bosshovr/bhvpain2.wav'),
    ('Q2HornetPain3', 'sound/bosshovr/bhvpain3.wav'),
    ('Q2HornetDeath', 'sound/bosshovr/bhvdeth1.wav'),
    ('Q2HornetEngine', 'sound/bosshovr/bhvengn1.wav'),
    ('Q2JorgIdle', 'sound/boss3/bs3idle1.wav'),
    ('Q2JorgSearch1', 'sound/boss3/bs3srch1.wav'),
    ('Q2JorgSearch2', 'sound/boss3/bs3srch2.wav'),
    ('Q2JorgSearch3', 'sound/boss3/bs3srch3.wav'),
    ('Q2JorgPain1', 'sound/boss3/bs3pain1.wav'),
    ('Q2JorgPain2', 'sound/boss3/bs3pain2.wav'),
    ('Q2JorgPain3', 'sound/boss3/bs3pain3.wav'),
    ('Q2JorgDeath', 'sound/boss3/bs3deth1.wav'),
    ('Q2JorgAttack1', 'sound/boss3/bs3atck1.wav'),
    ('Q2JorgAttack2', 'sound/boss3/bs3atck2.wav'),
    ('Q2JorgGunLoop', 'sound/boss3/w_loop.wav'),
    ('Q2JorgFire', 'sound/boss3/xfire.wav'),
    ('Q2JorgStep1', 'sound/boss3/step1.wav'),
    ('Q2JorgStep2', 'sound/boss3/step2.wav'),
    ('Q2MakronPain1', 'sound/makron/pain1.wav'),
    ('Q2MakronPain2', 'sound/makron/pain2.wav'),
    ('Q2MakronPain3', 'sound/makron/pain3.wav'),
    ('Q2MakronDeath', 'sound/makron/death.wav'),
    ('Q2MakronStep1', 'sound/makron/step1.wav'),
    ('Q2MakronStep2', 'sound/makron/step2.wav'),
    ('Q2MakronBFG', 'sound/makron/bfg_fire.wav'),
    ('Q2MakronBlaster', 'sound/makron/blaster.wav'),
    ('Q2MakronBrain', 'sound/makron/brain1.wav'),
    ('Q2MakronPreRail', 'sound/makron/rail_up.wav'),
    ('Q2MakronPopup', 'sound/makron/popup.wav'),
    ('Q2MakronTaunt1', 'sound/makron/voice4.wav'),
    ('Q2MakronTaunt2', 'sound/makron/voice3.wav'),
    ('Q2MakronTaunt3', 'sound/makron/voice.wav'),
    ('Q2MakronHit', 'sound/makron/bhit.wav'),
    ('Q2BFGFly', 'sound/weapons/bfg__l1a.wav'),
    ('Q2BFGExplode', 'sound/weapons/bfg__x1b.wav'),
    ('Q2RocketFly', 'sound/weapons/rockfly.wav'),
    ('Q2RocketExplode', 'sound/weapons/rocklx1a.wav'),
    ('Q2LaserFly', 'sound/misc/lasfly.wav'),
    ('Q2LaserHit', 'sound/weapons/lashit.wav'),
    ('Q2GrenadeBounce1', 'sound/weapons/HGRENB1A.WAV'),
    ('Q2GrenadeBounce2', 'sound/weapons/HGRENB2A.WAV'),
    ('Q2GrenadeExplode', 'sound/weapons/GRENLX1A.WAV'),
    ('Q2SharkChomp', 'sound/flipper/Flpatck1.wav'),
    ('Q2SharkAttack', 'sound/flipper/Flpatck2.wav'),
    ('Q2SharkPain1', 'sound/flipper/Flppain1.wav'),
    ('Q2SharkPain2', 'sound/flipper/Flppain2.wav'),
    ('Q2SharkDeath', 'sound/flipper/Flpdeth1.wav'),
    ('Q2SharkIdle', 'sound/flipper/Flpidle1.wav'),
    ('Q2SharkSearch', 'sound/flipper/Flpsrch1.wav'),
    ('Q2SharkSight', 'sound/flipper/Flpsght1.wav'),
    ('Q2InsaneFist', 'sound/insane/insane11.wav'),
    ('Q2InsaneShake', 'sound/insane/insane5.wav'),
    ('Q2InsaneMoan', 'sound/insane/insane7.wav'),
    ('Q2InsaneScream1', 'sound/insane/insane1.wav'),
    ('Q2InsaneScream2', 'sound/insane/insane2.wav'),
    ('Q2InsaneScream3', 'sound/insane/insane3.wav'),
    ('Q2InsaneScream4', 'sound/insane/insane4.wav'),
    ('Q2InsaneScream5', 'sound/insane/insane6.wav'),
    ('Q2InsaneScream6', 'sound/insane/insane8.wav'),
    ('Q2InsaneScream7', 'sound/insane/insane9.wav'),
    ('Q2InsaneScream8', 'sound/insane/insane10.wav'),
    ('Q2MalePain25', 'sound/player/male/pain25_1.wav'),
    ('Q2MalePain50', 'sound/player/male/pain50_1.wav'),
    ('Q2MalePain75', 'sound/player/male/pain75_1.wav'),
    ('Q2MalePain100', 'sound/player/male/pain100_1.wav'),
    ('Q2MaleDeath1', 'sound/player/male/death1.wav'),
    ('Q2MaleDeath2', 'sound/player/male/death2.wav'),
    ('Q2MaleDeath3', 'sound/player/male/death3.wav'),
    ('Q2MaleDeath4', 'sound/player/male/death4.wav'),
    ('Q2GekkSwing', 'xatrix:sound/gek/gk_atck1.wav'),
    ('Q2GekkHit1', 'xatrix:sound/gek/gk_atck2.wav'),
    ('Q2GekkHit2', 'xatrix:sound/gek/gk_atck3.wav'),
    ('Q2GekkDeath', 'xatrix:sound/gek/gk_deth1.wav'),
    ('Q2GekkPain1', 'xatrix:sound/gek/gk_pain1.wav'),
    ('Q2GekkPain2', 'xatrix:sound/gek/gk_pain2.wav'),
    ('Q2GekkSight', 'xatrix:sound/gek/gk_sght1.wav'),
    ('Q2GekkIdle', 'xatrix:sound/gek/gk_idle1.wav'),
    ('Q2GekkStep1', 'xatrix:sound/gek/gk_step1.wav'),
    ('Q2GekkStep2', 'xatrix:sound/gek/gk_step2.wav'),
    ('Q2GekkStep3', 'xatrix:sound/gek/gk_step3.wav'),
    ('Q2PlasmaShot', 'xatrix:sound/weapons/plasshot.wav'),
    ('Q2PlasmaExplode', 'xatrix:sound/weapons/plasexpl.wav'),
    ('Q2RipperFire', 'xatrix:sound/weapons/rippfire.wav'),
    ('Q2HyperFire', 'sound/weapons/Hyprbf1a.wav'),
    ('Q2HeatLock', 'sound/weapons/RAILGR1A.WAV'),
    ('Q2RepairBotWeld1', 'xatrix:sound/misc/welder1.wav'),
    ('Q2RepairBotWeld2', 'xatrix:sound/misc/welder2.wav'),
    ('Q2RepairBotWeld3', 'xatrix:sound/misc/welder3.wav'),
    ('Q2StalkerSight', 'rogue:sound/stalker/sight.wav'),
    ('Q2StalkerIdle', 'rogue:sound/stalker/idle.wav'),
    ('Q2StalkerPain', 'rogue:sound/stalker/pain.wav'),
    ('Q2StalkerDeath', 'rogue:sound/stalker/death.wav'),
    ('Q2StalkerPunch', 'rogue:sound/stalker/melee1.wav'),
    ('Q2StalkerPunchHit', 'rogue:sound/stalker/melee2.wav'),
    ('Q2DaedalusSight', 'rogue:sound/daedalus/daedsght1.wav'),
    ('Q2DaedalusSearch1', 'rogue:sound/daedalus/daedsrch1.wav'),
    ('Q2DaedalusSearch2', 'rogue:sound/daedalus/daedsrch2.wav'),
    ('Q2DaedalusIdle', 'rogue:sound/daedalus/daedidle1.wav'),
    ('Q2DaedalusPain1', 'rogue:sound/daedalus/daedpain1.wav'),
    ('Q2DaedalusPain2', 'rogue:sound/daedalus/daedpain2.wav'),
    ('Q2DaedalusDeath1', 'rogue:sound/daedalus/daeddeth1.wav'),
    ('Q2DaedalusDeath2', 'rogue:sound/daedalus/daeddeth2.wav'),
    ('Q2DaedalusBlaster', 'rogue:sound/daedalus/daedatck1.wav'),
    ('Q2MedicCommanderSight', 'rogue:sound/medic_commander/medsght.wav'),
    ('Q2MedicCommanderSearch', 'rogue:sound/medic_commander/medsrch.wav'),
    ('Q2MedicCommanderIdle', 'rogue:sound/medic_commander/medidle.wav'),
    ('Q2MedicCommanderPain1', 'rogue:sound/medic_commander/medpain1.wav'),
    ('Q2MedicCommanderPain2', 'rogue:sound/medic_commander/medpain2.wav'),
    ('Q2MedicCommanderDeath', 'rogue:sound/medic_commander/meddeth.wav'),
    ('Q2MedicCommanderBlaster', 'rogue:sound/medic_commander/medatck1a.wav'),
    ('Q2MedicCommanderSpawnCall', 'rogue:sound/medic_commander/medatck2c.wav'),
    ('Q2MonsterSpawn', 'rogue:sound/medic_commander/monsterspawn1.wav'),
    ('Q2CarrierSight', 'rogue:sound/carrier/sight.wav'),
    ('Q2CarrierPainSmall', 'rogue:sound/carrier/pain_sm.wav'),
    ('Q2CarrierPainMedium', 'rogue:sound/carrier/pain_md.wav'),
    ('Q2CarrierPainLarge', 'rogue:sound/carrier/pain_lg.wav'),
    ('Q2CarrierDeath', 'rogue:sound/carrier/death.wav'),
    ('Q2ChaingunSpinUp', 'sound/weapons/chngnu1a.wav'),
    ('Q2WidowStep1', 'rogue:sound/widow/bwstep1.wav'),
    ('Q2WidowStep2', 'rogue:sound/widow/bwstep2.wav'),
    ('Q2WidowStep3', 'rogue:sound/widow/bwstep3.wav'),
    ('Q2WidowLaugh', 'rogue:sound/widow/laugh.wav'),
    ('Q2WidowPain1', 'rogue:sound/widow/bw1pain1.wav'),
    ('Q2WidowPain2', 'rogue:sound/widow/bw1pain2.wav'),
    ('Q2WidowPain3', 'rogue:sound/widow/bw1pain3.wav'),
    ('Q2Widow2Pain1', 'rogue:sound/widow/bw2pain1.wav'),
    ('Q2Widow2Pain2', 'rogue:sound/widow/bw2pain2.wav'),
    ('Q2Widow2Pain3', 'rogue:sound/widow/bw2pain3.wav'),
    ('Q2WidowDeath', 'rogue:sound/widow/death.wav'),
    ('Q2WidowBeamOut', 'rogue:sound/misc/bwidowbeamout.wav'),
    ('Q2DisruptorFire', 'rogue:sound/weapons/disrupt.wav'),
    ('Q2DisruptorHit', 'rogue:sound/weapons/disrupthit.wav'),
]

# ---------------------------------------------------------------------------
# Pak
# ---------------------------------------------------------------------------

class Pak:
    def __init__(self, path):
        self.f = open(path, 'rb')
        head = self.f.read(12)
        if head[:4] != b'PACK':
            raise SystemExit('%s is not a Quake pak file' % path)
        ofs, size = struct.unpack('<ii', head[4:])
        self.f.seek(ofs)
        d = self.f.read(size)
        self.ents = {}
        for i in range(0, size, 64):
            name = d[i:i + 56].split(b'\0')[0].decode('latin-1')
            self.ents[name.lower()] = struct.unpack('<ii', d[i + 56:i + 64])

    def read(self, name):
        pos, size = self.ents[name.lower()]
        self.f.seek(pos)
        return self.f.read(size)


class PakSet:
    """baseq2/pak0.pak, plus a mission pack's pak0.pak for 'xatrix:' and
    'rogue:' paths (opened when first needed)."""

    def __init__(self, q2):
        self.q2 = q2
        self.paks = {'': Pak(os.path.join(q2, 'baseq2', 'pak0.pak'))}

    def read(self, path):
        game, _, name = path.rpartition(':')
        if game not in self.paks:
            self.paks[game] = Pak(os.path.join(self.q2, game, 'pak0.pak'))
        return self.paks[game].read(name)

# ---------------------------------------------------------------------------
# PCX -> 8-bit BMP
# ---------------------------------------------------------------------------

def read_pcx(b):
    xmin, ymin, xmax, ymax = struct.unpack('<4H', b[4:12])
    bpl = struct.unpack('<H', b[66:68])[0]
    w, h = xmax - xmin + 1, ymax - ymin + 1
    pal = b[-768:]
    pix = bytearray()
    i = 128
    rows = []
    for _ in range(h):
        row = bytearray()
        while len(row) < bpl:
            c = b[i]; i += 1
            if c >= 0xC0:
                n = c & 0x3F
                row += bytes([b[i]]) * n; i += 1
            else:
                row.append(c)
        rows.append(row[:w])
    return w, h, rows, pal


def pow2(n):
    p = 1
    while p < n:
        p *= 2
    return p


def q2gl_intensity(pal, gamma=1.0, intensity=2.0):
    """Quake II GL texture brightening, applied to the skin palette.

    ref_gl/gl_image.c (GL_LightScaleTexture) scales every uploaded texture,
    skins included, by the "intensity" cvar (default 2, clipped at 255), then
    applies its gamma table. Without it the skins look dull. Same equation as
    diffuse_table() in the map converter's quake_lightmap_baker.py.
    """
    lut = [i if gamma == 1 else min(255, int(255 * ((i + .5) / 255.5) ** gamma + .5)) for i in range(256)]
    table = [lut[min(255, int(i * intensity))] for i in range(256)]
    return bytes(table[c] for c in pal)


def write_bmp(path, w, h, rows, pal, recolor=None):
    pal = q2gl_intensity(pal)
    if recolor == 'blue':           # swap red and blue (the blue hyperblaster bolt)
        pal = b''.join(bytes([pal[i + 2], pal[i + 1], pal[i]]) for i in range(0, 768, 3))
    elif recolor == 'green':        # swap red and green (the Ground Zero blaster2 bolt)
        pal = b''.join(bytes([pal[i + 1], pal[i], pal[i + 2]]) for i in range(0, 768, 3))
    W, H = pow2(w), pow2(h)
    out = bytearray()
    for y in range(H - 1, -1, -1):          # BMP rows are bottom-up
        sy = rows[y * h // H]
        out += bytes(sy[x * w // W] for x in range(W))
    paldata = b''.join(bytes([pal[i * 3 + 2], pal[i * 3 + 1], pal[i * 3], 0]) for i in range(256))
    offset = 14 + 40 + len(paldata)
    with open(path, 'wb') as f:
        f.write(b'BM' + struct.pack('<IHHI', offset + len(out), 0, 0, offset))
        f.write(struct.pack('<IiiHHIIiiII', 40, W, H, 1, 8, 0, len(out), 2835, 2835, 256, 0))
        f.write(paldata)
        f.write(out)

# ---------------------------------------------------------------------------
# MD2 -> Unreal .3d
# ---------------------------------------------------------------------------

def read_md2(b):
    (ident, ver, sw, sh, fsize, nskins, nverts, nst, ntris, nglcmds, nframes,
     oskins, ost, otris, oframes, oglcmds, oend) = struct.unpack('<17i', b[:68])
    if ident != 0x32504449 or ver != 8:
        raise SystemExit('not an MD2 model')
    st = [struct.unpack('<hh', b[ost + i * 4:ost + i * 4 + 4]) for i in range(nst)]
    tris = [struct.unpack('<6H', b[otris + i * 12:otris + i * 12 + 12]) for i in range(ntris)]
    frames = []
    for k in range(nframes):
        o = oframes + k * fsize
        scale = struct.unpack('<3f', b[o:o + 12])
        trans = struct.unpack('<3f', b[o + 12:o + 24])
        name = b[o + 24:o + 40].split(b'\0')[0].decode('latin-1')
        vs = []
        for v in range(nverts):
            x, y, z, _ = b[o + 40 + v * 4:o + 44 + v * 4]
            vs.append((x * scale[0] + trans[0], y * scale[1] + trans[1], z * scale[2] + trans[2]))
        frames.append((name, vs))
    return sw, sh, st, tris, frames


def pack_vert(x, y, z):
    return ((int(round(x * 8.0)) & 0x7FF) |
            ((int(round(y * 8.0)) & 0x7FF) << 11) |
            ((int(round(z * 4.0)) & 0x3FF) << 22))


def merge_md2(parts):
    """Join models drawn together in Quake II (Jorg and his rider) into one.

    parts: read_md2() results; the first decides the frames, and every other
    part supplies its frames of the same names. Triangles keep the index of
    their part, used as their texture number (skin slot).
    """
    sw, sh, st, tris, frames = parts[0]
    names = [n for n, _ in frames]
    out_tris = [(t, 0, sw, sh, st) for t in tris]
    verts = [list(vs) for _, vs in frames]
    for k, (psw, psh, pst, ptris, pframes) in enumerate(parts[1:], 1):
        base = len(verts[0])
        byname = dict(pframes)
        for i, n in enumerate(names):
            verts[i] += byname[n]
        out_tris += [((a + base, b + base, c + base, t0, t1, t2), k, psw, psh, pst)
                     for a, b, c, t0, t1, t2 in ptris]
    return out_tris, list(zip(names, verts))


def write_3d(base, tris, frames, zshift):
    """tris: (md2 triangle, texture number, skin width, skin height, st)."""
    nverts = len(frames[0][1])
    # _d.3d: header + one 16-byte poly per triangle
    d = bytearray(struct.pack('<HHHH', len(tris), nverts, 0, 0))
    d += bytes(40)
    for (v0, v1, v2, t0, t1, t2), texnum, sw, sh, st in tris:
        uv = []
        for t in (t0, t1, t2):
            s, tt = st[t]
            uv += [min(255, max(0, int(s * 256 / sw))), min(255, max(0, int(tt * 256 / sh)))]
        # Quake II's Y axis points left, Unreal's points right, and Unreal's
        # frame is left-handed where Quake II's is right-handed. Mirroring Y
        # converts between the two, so the vertex order is kept as it is:
        # reversing it turns the mesh inside out (faces culled, body hollow).
        d += struct.pack('<3H', v0, v1, v2)
        d += struct.pack('<bb', 0, 0)
        d += bytes(uv)
        d += struct.pack('<bb', texnum, 0)
    with open(base + '_d.3d', 'wb') as f:
        f.write(d)
    # _a.3d: frame count, frame size, then packed vertices for every frame
    a = bytearray(struct.pack('<HH', len(frames), nverts * 4))
    for _, vs in frames:
        for x, y, z in vs:
            a += struct.pack('<I', pack_vert(x, -y, z + zshift))
    with open(base + '_a.3d', 'wb') as f:
        f.write(a)

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

def header(cls, *lines):
    return (['//' + '=' * 78,
             '// %s - GENERATED by Tools/q2monsters_assets.py, do not edit by hand.' % cls] +
            ['// ' + l for l in lines] +
            ['//' + '=' * 78,
             'class %s extends Object' % cls,
             '\tabstract;', ''])


def write_uc(pkgdir, cls, lines):
    lines = lines + ['defaultproperties', '{', '}', '']
    with open(os.path.join(pkgdir, 'Classes', cls + '.uc'), 'wb') as f:
        f.write('\r\n'.join(lines).encode('latin-1'))


def main():
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    q2, root = sys.argv[1], sys.argv[2]
    tex = os.path.join(root, TEXTURE_PACKAGE)
    mdl = os.path.join(root, MODEL_PACKAGE)
    snd = os.path.join(root, SOUND_PACKAGE)
    pak = PakSet(q2)
    for d, sub in ((tex, 'Textures'), (mdl, 'Models'), (snd, 'Sounds')):
        for s in (sub, 'Classes'):
            os.makedirs(os.path.join(d, s), exist_ok=True)

    tu = header('Q2Textures', 'Imports the Quake II monster and projectile skins into group Skins:',
                "Texture'%s.Skins.<Name>'. Shipped as Textures\\%s.utx." % (TEXTURE_PACKAGE, TEXTURE_PACKAGE))
    uc = header('Q2Models', 'Imports the Quake II monster and projectile meshes: VertMesh\'%s.<Mesh>\'.' % MODEL_PACKAGE,
                'Shipped as Animations\\%s.ukx. Built after %s, whose skins the' % (MODEL_PACKAGE, TEXTURE_PACKAGE),
                'meshes take as their default texture.')

    written = set()                 # skins shared by more than one mesh
    for m in MODELS:
        parts = [read_md2(pak.read(p)) for p in [m['md2']] + [e for e, _ in m.get('extra', [])]]
        tris, frames = merge_md2(parts)
        write_3d(os.path.join(mdl, 'Models', m['mesh']), tris, frames, m['zshift'])
        index = {name: i for i, (name, _) in enumerate(frames)}
        mesh = m['mesh']

        uc.append('// %s (%s: %d frames, %d triangles)' % (mesh, m['md2'], len(frames), len(tris)))
        uc.append('#exec MESH IMPORT MESH=%s ANIVFILE=Models\\%s_a.3d DATAFILE=Models\\%s_d.3d' % (mesh, mesh, mesh))
        uc.append('#exec MESH ORIGIN MESH=%s X=0 Y=0 Z=0' % mesh)
        seqstart = {}
        for name, first, last, rate, group in m['seqs']:
            if first is None:
                start, count = 0, len(frames)
            else:
                start = index[first]
                count = index[last] - start + 1
            seqstart[name] = (start, count)
            line = '#exec MESH SEQUENCE MESH=%s SEQ=%-14s STARTFRAME=%-4d NUMFRAMES=%-3d RATE=%d' % (mesh, name, start, count, rate)
            if group:
                line += ' GROUP=%s' % group
            uc.append(line)
        uc.append('#exec MESHMAP SCALE MESHMAP=%s X=%g Y=%g Z=%g' % (mesh, 0.125 * WORLD_SCALE, 0.125 * WORLD_SCALE, 0.25 * WORLD_SCALE))
        for name, pcx, *recolor in m['skins']:
            if name in written:
                continue
            w, h, rows, pal = read_pcx(pak.read(pcx))
            write_bmp(os.path.join(tex, 'Textures', name + '.bmp'), w, h, rows, pal, *recolor)
            tu.append('#exec TEXTURE IMPORT NAME=%s FILE=Textures\\%s.bmp GROUP=Skins MIPS=ON' % (name, name))
            written.add(name)
        uc.append('#exec MESHMAP SETTEXTURE MESHMAP=%s NUM=0 TEXTURE=%s' % (mesh, m['skins'][0][0]))
        for num, (_, eskins) in enumerate(m.get('extra', []), 1):
            for name, pcx in eskins:
                if name in written:
                    continue
                w, h, rows, pal = read_pcx(pak.read(pcx))
                write_bmp(os.path.join(tex, 'Textures', name + '.bmp'), w, h, rows, pal)
                tu.append('#exec TEXTURE IMPORT NAME=%s FILE=Textures\\%s.bmp GROUP=Skins MIPS=ON' % (name, name))
                written.add(name)
            uc.append('#exec MESHMAP SETTEXTURE MESHMAP=%s NUM=%d TEXTURE=%s' % (mesh, num, eskins[0][0]))
        for seq, frame, func in m['notifies']:
            start, count = seqstart[seq]
            t = (index[frame] - start) / float(count)
            # A notify at exactly 0 does not fire when the sequence is tweened
            # into (PlayAnim with a tween time), so put it just after the start.
            t = max(t, 0.01)
            uc.append('#exec MESH NOTIFY MESH=%s SEQ=%s TIME=%.3f FUNCTION=%s' % (mesh, seq, t, func))
        uc.append('')

    write_uc(tex, 'Q2Textures', tu + [''])
    write_uc(mdl, 'Q2Models', uc)

    su = header('Q2Sounds', "Imports the Quake II sounds into group Q2: Sound'%s.Q2.<Name>'." % SOUND_PACKAGE,
                'Shipped as Sounds\\%s.uax.' % SOUND_PACKAGE)
    for name, path in SOUNDS:
        with open(os.path.join(snd, 'Sounds', name + '.wav'), 'wb') as f:
            f.write(pak.read(path))
        su.append('#exec AUDIO IMPORT FILE="Sounds\\%s.wav" NAME="%s" GROUP="Q2"' % (name, name))
    write_uc(snd, 'Q2Sounds', su + [''])
    print('ok: %d models, %d sounds' % (len(MODELS), len(SOUNDS)))


if __name__ == '__main__':
    main()
