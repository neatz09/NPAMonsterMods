"""Build the NPAQ2Monsters asset folders from a Quake II install.

Reads models, skins and sounds out of baseq2/pak0.pak and writes, under
the package folder:
  Models/<Mesh>_a.3d, Models/<Mesh>_d.3d   Unreal vertex mesh (from MD2)
  Textures/<Name>.bmp                        8-bit skin, resized to a power of two
  Sounds/<Name>.wav                          sounds, unchanged
  Classes/Q2Assets.uc                        the #exec lines that import them

The Quake II files belong to id Software, so the Models, Textures and Sounds
folders are git-ignored: run this against your own copy of the game.

Usage:
  python q2monsters_assets.py "<Quake 2 folder>" "<package folder>"
"""
import os
import struct
import sys

# ---------------------------------------------------------------------------
# What to import
# ---------------------------------------------------------------------------

# Unreal units per Quake II unit (same default as the map converter).
WORLD_SCALE = 1.6

# Quake II monsters stand on z=-24 with their box centred on z=+4
# (mins -24, maxs 32); Unreal pawns are centred on their collision cylinder,
# so the mesh is shifted down by 4 units.
MONSTER_Z_SHIFT = -4.0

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
              ('Jump', 'run1', 'run1', 10, ''),
              ('Land', 'run2', 'run2', 10, ''),
              ('Turn', 'stand1', 'stand5', 10, '')],
        notifies=[('AttackSpike', 'att_c3', 'Swing'),
                  ('AttackSpike', 'att_c4', 'SpikeHit'),
                  ('AttackClub', 'att_c13', 'Swing'),
                  ('AttackClub', 'att_c17', 'ClubHit')]),
    dict(
        mesh='Q2LaserMesh', md2='models/objects/laser/tris.md2', zshift=0.0,
        skins=[('Q2Laser', 'models/objects/laser/skin.pcx')],
        seqs=[('Still', None, None, 10, '')], notifies=[]),
    dict(
        mesh='Q2GrenadeMesh', md2='models/objects/grenade/tris.md2', zshift=0.0,
        skins=[('Q2Grenade', 'models/objects/grenade/skin.pcx')],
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
    ('Q2LaserFly', 'sound/misc/lasfly.wav'),
    ('Q2LaserHit', 'sound/weapons/lashit.wav'),
    ('Q2GrenadeBounce1', 'sound/weapons/HGRENB1A.WAV'),
    ('Q2GrenadeBounce2', 'sound/weapons/HGRENB2A.WAV'),
    ('Q2GrenadeExplode', 'sound/weapons/GRENLX1A.WAV'),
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


def write_bmp(path, w, h, rows, pal):
    pal = q2gl_intensity(pal)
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


def write_3d(base, sw, sh, st, tris, frames, zshift):
    nverts = len(frames[0][1])
    # _d.3d: header + one 16-byte poly per triangle
    d = bytearray(struct.pack('<HHHH', len(tris), nverts, 0, 0))
    d += bytes(40)
    for v0, v1, v2, t0, t1, t2 in tris:
        uv = []
        for t in (t0, t1, t2):
            s, tt = st[t]
            uv += [min(255, max(0, int(s * 256 / sw))), min(255, max(0, int(tt * 256 / sh)))]
        # Quake II's Y axis points left, Unreal's points right. Mirroring Y
        # flips the winding, so the vertex order is reversed to match.
        d += struct.pack('<3H', v0, v2, v1)
        d += struct.pack('<bb', 0, 0)
        d += bytes([uv[0], uv[1], uv[4], uv[5], uv[2], uv[3]])
        d += struct.pack('<bb', 0, 0)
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

def main():
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    q2, pkg = sys.argv[1], sys.argv[2]
    pak = Pak(os.path.join(q2, 'baseq2', 'pak0.pak'))
    for sub in ('Models', 'Textures', 'Sounds', 'Classes'):
        os.makedirs(os.path.join(pkg, sub), exist_ok=True)

    uc = ['//' + '=' * 78,
          '// Q2Assets - GENERATED by Tools/q2monsters_assets.py, do not edit by hand.',
          '// Imports the Quake II models, skins and sounds the monsters use.',
          '//' + '=' * 78,
          'class Q2Assets extends Object',
          '\tabstract;', '']

    for m in MODELS:
        sw, sh, st, tris, frames = read_md2(pak.read(m['md2']))
        write_3d(os.path.join(pkg, 'Models', m['mesh']), sw, sh, st, tris, frames, m['zshift'])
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
        for n, (tex, pcx) in enumerate(m['skins']):
            w, h, rows, pal = read_pcx(pak.read(pcx))
            write_bmp(os.path.join(pkg, 'Textures', tex + '.bmp'), w, h, rows, pal)
            uc.append('#exec TEXTURE IMPORT NAME=%s FILE=Textures\\%s.bmp GROUP=Skins MIPS=ON' % (tex, tex))
        uc.append('#exec MESHMAP SETTEXTURE MESHMAP=%s NUM=0 TEXTURE=%s' % (mesh, m['skins'][0][0]))
        for seq, frame, func in m['notifies']:
            start, count = seqstart[seq]
            t = (index[frame] - start) / float(count)
            uc.append('#exec MESH NOTIFY MESH=%s SEQ=%s TIME=%.3f FUNCTION=%s' % (mesh, seq, t, func))
        uc.append('')

    uc.append('// Sounds')
    for name, path in SOUNDS:
        with open(os.path.join(pkg, 'Sounds', name + '.wav'), 'wb') as f:
            f.write(pak.read(path))
        uc.append('#exec AUDIO IMPORT FILE="Sounds\\%s.wav" NAME="%s" GROUP="Q2"' % (name, name))
    uc += ['', 'defaultproperties', '{', '}', '']

    with open(os.path.join(pkg, 'Classes', 'Q2Assets.uc'), 'wb') as f:
        f.write('\r\n'.join(uc).encode('latin-1'))
    print('ok: %d models, %d sounds' % (len(MODELS), len(SOUNDS)))


if __name__ == '__main__':
    main()
