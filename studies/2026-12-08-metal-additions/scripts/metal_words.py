# DICTO · dictospheres.com — Step 3: the close-packed stackings observed in metals, as quoted by the sources opened, read as words in
# h and c (Jagodzinski), and stacking faults as local word changes (DICTO 8 Dec 2026, metal additions point 3). With Claude (Anthropic).
# Each sequence below is copied from the source named (A, B, C positions as printed there); its letters are computed (a layer is h when
# the layers below and above it lie over the same position, c otherwise), cyclically for periodic structures and on the interior layers
# for faults. Nothing about physics is asserted here beyond the quoted sequences.
# Controls (must PASS): the two printings of the Sm-type sequence in [WP-cs] give the same word up to rotation; every quoted sequence
# is a stacking (no two consecutive layers alike). Control (must FAIL): the extrinsic example printed by [Albi] reads h c h (it reads
# h c c h; the single inserted plane of [Foell] reads h c h).
def word(seq, cyclic):
    n = len(seq)
    assert all(seq[i] != seq[(i + 1) % n] for i in range(n if cyclic else n - 1)), seq
    idx = range(n) if cyclic else range(1, n - 1)
    return ''.join('h' if seq[(i - 1) % n] == seq[(i + 1) % n] else 'c' for i in idx)

def canon(w):   # smallest rotation, and the primitive period
    for p in range(1, len(w) + 1):
        if len(w) % p == 0 and w == w[:p] * (len(w) // p): w = w[:p]; break
    return min(w[i:] + w[:i] for i in range(len(w)))

periodic = [
    ('hcp, Mg type (Be, Mg, Sc, Ti, Co, Zn, ...)', 'AB', 'WP-cs'),
    ('fcc, Cu type (Al, Ni, Cu, Ag, Au, Pb, ...)', 'ABC', 'WP-cs'),
    ('dhcp, alpha-La type (La, Ce, Pr, Nd, Pm, Am, Cm, Bk, Cf)', 'ABAC', 'WP-cs'),
    ('alpha-Sm type, close-packing section', 'ABABCBCAC', 'WP-cs'),
    ('alpha-Sm type, structure table', 'ABCBCACAB', 'WP-cs'),
    ('9R of Li and Na at low temperature', 'ABCBCACAB', 'RC24'),
]
ok = True; seen = {}
print('periodic stackings (word = primitive period, smallest rotation; Zhdanov-type name by period and letters):')
for name, s, src in periodic:
    w = canon(word(s, True)); seen.setdefault(name.split(',')[0], w)
    print(f'   {name} [{src}]: {s} -> {w}')
sm = [canon(word(s, True)) for n, s, _ in periodic if 'Sm' in n]; ok &= sm[0] == sm[1] == 'chh'
ok &= canon(word('AB', True)) == 'h' and canon(word('ABC', True)) == 'c' and canon(word('ABAC', True)) == 'ch'
faults = [
    ('fcc, intrinsic (one plane removed)', 'ABCABABCABC', 'Foell; WP-sf'),
    ('fcc, intrinsic', 'ABCACABCAB', 'Albi'),
    ('fcc, extrinsic (one plane inserted)', 'ABCABACABCA', 'Foell; WP-sf'),
    ('fcc, extrinsic (as printed)', 'ABCACBABC', 'Albi'),
    ('fcc, twin boundary', 'ABCABACBA', 'Cam'),
    ('fcc, twin boundary', 'ABCABCACBACBA', 'Albi'),
]
print('faults in fcc (interior letters; the perfect crystal reads c everywhere):')
fw = {}
for name, s, src in faults:
    w = word(s, False); core = w.strip('c'); fw[(name, src)] = core
    print(f'   {name} [{src}]: {s} -> {w}   (non-c core: {core})')
ok &= fw[('fcc, intrinsic (one plane removed)', 'Foell; WP-sf')] == 'hh' and fw[('fcc, intrinsic', 'Albi')] == 'hh'
ok &= fw[('fcc, extrinsic (one plane inserted)', 'Foell; WP-sf')] == 'hch'
ok &= fw[('fcc, twin boundary', 'Cam')] == 'h' and fw[('fcc, twin boundary', 'Albi')] == 'h'
ctrl = fw[('fcc, extrinsic (as printed)', 'Albi')] == 'hch'
print(f'control: the Albi extrinsic example reads hch: {ctrl} (must be False; it reads {fw[("fcc, extrinsic (as printed)", "Albi")]})')
ok &= not ctrl
print('FINAL ok' if ok else 'FINAL FAIL')
