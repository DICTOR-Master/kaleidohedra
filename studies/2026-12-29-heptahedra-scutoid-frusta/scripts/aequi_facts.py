#!/usr/bin/env python3
"""Fair dice (Aequi): facts for the tie with the heptahedra and the Scutoid-Frusta.  Whole numbers only (counts read
from stored, already checked data); nothing is recomputed in floating point.
Study 2026-12-29-heptahedra-scutoid-frusta (DICTO, 29 Dec 2026; with Claude, Anthropic).
 A. names: the goroawase rule (approved 24 Nov 2026) re-applied; syllables per name against the die number.
 B. every die of the picker (1232) cut from its centre as in #126: number of cones (tetrahedra) and of rays; the piece
    counts of the whole shells that follow from #126 Theorem 7.
 C. the Scutoid-Frusta already built round Aequi (study 2026-11-24-aequi-vacuus-scutoids, stored cells): ends, Y
    corners, convex or not, per kind; is any of them of the heptahedron's type (ends 3 and 5, two Y corners)?
Run on the compute host:  python3 aequi_facts.py   (writes ../results/aequi_facts.json; seconds)."""
import json, os, sys, csv, glob, collections, itertools
HERE = os.path.dirname(os.path.abspath(__file__))
STUDIES = os.path.abspath(os.path.join(HERE, '..', '..'))
NUM = os.path.join(STUDIES, '2026-11-24-aequi-numberings')
AVS = os.path.join(STUDIES, '2026-11-24-aequi-vacuus-scutoids')
CHECKS = []


def check(name, ok, must=True):
    good = (bool(ok) == must)
    CHECKS.append(dict(name=name, outcome=bool(ok), must_pass=must, as_expected=good))
    print(('ok   ' if good else 'FAIL ') + name + ('' if must else ('  [control: fails as it must]' if good else '  [control did not fail]')), flush=True)
    return good


# ------------------------------------------------------------------ A. names
READ = {0: ['o', 're', 'maru'], 1: ['i', 'hi'], 2: ['ni', 'fu'], 3: ['mi', 'sa'], 4: ['yo', 'shi'], 5: ['go', 'ko'], 6: ['mu', 'ro'],
        7: ['na'], 8: ['ya', 'ha'], 9: ['ku']}


def name_of(n):
    out = []
    for ch in str(n):
        r = READ[int(ch)]
        s = r[0]
        if out and out[-1] == s and len(r) > 1:
            s = r[1]
        out.append(s)
    return out


def prefix_free(words):
    return not any(a != b and b.startswith(a) for a in words for b in words)


def parse(name, table):
    """All ways to split a name into syllables of the table; returns the list of digit strings."""
    name = name.lower()
    res = []

    def go(pos, digs):
        if pos == len(name):
            res.append(''.join(digs)); return
        for syl, dg in table.items():
            if name.startswith(syl, pos):
                go(pos + len(syl), digs + [dg])
    go(0, [])
    return res


def part_A(out):
    used = {s: str(d) for d, r in READ.items() for s in r[:2]}          # the readings the rule can produce
    allr = {s: str(d) for d, r in READ.items() for s in r}
    rows = list(csv.DictReader(open(os.path.join(NUM, 'names.csv'))))
    check('names.csv: 1232 names, numbers 1..1232', len(rows) == 1232 and [int(r['n']) for r in rows] == list(range(1, 1233)))
    check('the rule gives every stored name', all(''.join(name_of(int(r['n']))).capitalize() == r['name'] for r in rows))
    check('the syllables the rule can produce (%d; "maru" never) are prefix-free, so a name splits in one way only' % len(used), prefix_free(list(used)))
    check('control: a set with "sa" and "san" is not prefix-free', prefix_free(list(used) + ['san']), must=False)
    check('every stored name splits in exactly one way (all three readings of 0 allowed) and reads back as its own number',
          all(parse(r['name'], allr) == [r['n']] for r in rows))
    M = 10 ** 6
    seen = set(); ok = True
    for n in range(1, M + 1):
        s = name_of(n)
        ok &= len(s) == len(str(n))
        seen.add(''.join(s))
    check('numbers 1 to %d: one syllable per digit, and all names different' % M, ok and len(seen) == M)
    tab = []
    for d in range(1, 7):
        lo, hi = 10 ** (d - 1), 10 ** d - 1
        cur = [r for r in rows if len(r['n']) == d]
        letters = [len(''.join(name_of(n))) for n in range(lo, hi + 1)]
        tab.append(dict(syllables=d, die_numbers='%d to %d' % (lo, hi), numbers_with_this_many=9 * 10 ** (d - 1),
                        dice_named_so_far=len(cur), letters_min=min(letters), letters_max=max(letters),
                        first=''.join(name_of(lo)).capitalize(), last=''.join(name_of(hi)).capitalize(),
                        last_named_so_far=(cur[-1]['name'] + ' (No.%s)' % cur[-1]['n']) if cur else ''))
    check('table: dice named so far 9 + 90 + 900 + 233 = 1232', [t['dice_named_so_far'] for t in tab] == [9, 90, 900, 233, 0, 0])
    second = sum(1 for n in range(1, 1233) if any(s != READ[int(ch)][0] for s, ch in zip(name_of(n), str(n))))
    out['names'] = dict(rule='digit by digit; first reading, second reading when the first would repeat the syllable just before (7 and 9 have one reading)',
                        table=tab, names_using_a_second_reading_among_1232=second,
                        examples={str(n): ''.join(name_of(n)).capitalize() for n in (1, 9, 10, 11, 99, 100, 377, 999, 1000, 1232, 4553, 9999, 10000)})
    for t in tab:
        print('   %d syllable(s): die numbers %s; %d numbers; named so far %d; letters %d to %d; %s .. %s' % (
            t['syllables'], t['die_numbers'], t['numbers_with_this_many'], t['dice_named_so_far'], t['letters_min'], t['letters_max'], t['first'], t['last']))


# ------------------------------------------------------------------ B. cones of every die
def part_B(out):
    files = sorted(glob.glob(os.path.join(NUM, 'data', 'dice', '*.json')))
    check('1232 dice files', len(files) == 1232)
    rows = []; ok = True
    for fn in files:
        d = json.load(open(fn))
        N, V = d['N'], d['corners']
        sides = [len(f) for f in d['face_vertices']]
        E2 = sum(sides)
        deg = collections.Counter()
        for f in d['face_vertices']:
            deg.update(f)
        E = E2 // 2
        ok &= len(sides) == N and E2 % 2 == 0 and V - E + N == 2 and len(deg) == V and sum(deg.values()) == E2
        tri = sum(1 for s in sides if s == 3)
        cones = sum(1 if s == 3 else s for s in sides)       # #126: a triangle face is one cone; an n-gon gives n (face centre)
        rays = V + (N - tri)
        rows.append(dict(n=d['n'], name=d['name'], group=d['group'], N=N, V=V, E=E, triangle_faces=tri, simple=set(deg.values()) == {3},
                         face_sides=dict(sorted(collections.Counter(sides).items())), cones=cones, rays=rays))
    check('every die: faces N, V - E + N = 2 (counts of the stored face lattice)', ok)
    simple = [r for r in rows if r['simple']]
    check('dice with three edges at every corner: E = 3N - 6, V = 2N - 4', all(r['E'] == 3 * r['N'] - 6 and r['V'] == 2 * r['N'] - 4 for r in simple))
    notri = [r for r in rows if r['triangle_faces'] == 0]
    check('dice without triangle faces: cones = 2E, rays = V + N', all(r['cones'] == 2 * r['E'] and r['rays'] == r['V'] + r['N'] for r in notri))
    # control: the five Platonic solids give the body counts of #126 (4, 24, 8, 60, 20)
    plat = dict(T=[3] * 4, C=[4] * 6, O=[3] * 8, D=[5] * 12, I=[3] * 20)
    check('control: the same cone rule gives #126\'s bodies T 4, C 24, O 8, D 60, I 20',
          [sum(1 if s == 3 else s for s in v) for v in plat.values()] == [4, 24, 8, 60, 20])
    check('control: counting a triangle face as three cones gives other numbers (must fail)',
          [sum(s for s in v) for v in plat.values()] == [4, 24, 8, 60, 20], must=False)
    byN = collections.OrderedDict()
    for r in sorted(rows, key=lambda r: r['N']):
        b = byN.setdefault(r['N'], dict(N=r['N'], dice=0, cones=set(), simple=0))
        b['dice'] += 1; b['cones'].add(r['cones']); b['simple'] += r['simple']
    tabN = [dict(N=b['N'], dice=b['dice'], with_three_edges_at_every_corner=b['simple'], cones_min=min(b['cones']), cones_max=max(b['cones'])) for b in byN.values()]
    pick = {r['n']: r for r in rows}
    ex = []
    for n in (1, 5, 61, 377, 1232):
        r = pick[n]; c = r['cones']
        ex.append(dict(r, pieces_per_whole_shell=[c * (k + 1) ** 2 for k in range(5)],
                       pieces_filled_build=[c * (k + 1) * (k + 2) * (2 * k + 3) // 6 for k in range(5)]))
    out['dice'] = dict(count=len(rows), with_three_edges_at_every_corner=len(simple), with_triangle_faces=len(rows) - len(notri),
                       N_min=min(r['N'] for r in rows), N_max=max(r['N'] for r in rows), cones_min=min(r['cones'] for r in rows),
                       cones_max=max(r['cones'] for r in rows), by_N=tabN, examples=ex, rows=rows)
    print('   dice %d; three edges at every corner %d; with triangle faces %d; N %d..%d; cones %d..%d' % (
        len(rows), len(simple), len(rows) - len(notri), out['dice']['N_min'], out['dice']['N_max'], out['dice']['cones_min'], out['dice']['cones_max']))
    for e in ex:
        print('   No.%d %s (%s): N %d, V %d, E %d, cones %d, rays %d; pieces per whole shell %s' % (
            e['n'], e['name'], e['group'], e['N'], e['V'], e['E'], e['cones'], e['rays'], e['pieces_per_whole_shell']))


# ------------------------------------------------------------------ C. the Scutoid-Frusta built round Aequi
def part_C(out):
    files = sorted(glob.glob(os.path.join(AVS, 'data', 'cells', 'stand', '*.json')))
    cells = []; hits = []; tot = 0
    for fn in files:
        d = json.load(open(fn))
        kinds = []
        for k in d.get('kinds', []):
            rec = dict(ends=(k['sides_in'], k['sides_out']), Y=k['Y'], convex=k['convex'], pieces=len(k['members']),
                       corners=k['n_vertices'], edges=k['n_edges'], facets=k['n_facets'])
            kinds.append(rec); tot += rec['pieces']
            if sorted(rec['ends']) == [3, 5] and rec['Y'] == 2:
                hits.append(dict(cell=os.path.basename(fn), **rec))
        cells.append(dict(cell=os.path.basename(fn)[6:-5], faces=d.get('n_faces'), Y=d.get('n_Y'), change=d.get('n_change_sides'),
                          keep=d.get('n_keep_sides'), kinds=kinds))
    check('stored cells read (%d cells, %d pieces)' % (len(cells), tot), len(cells) >= 24 and tot > 0)
    conv7 = [h for h in hits if h['convex'] and h['corners'] == 10 and h['edges'] == 15 and h['facets'] == 7]
    out['aequi_cells'] = dict(cells=cells, kinds_with_ends_3_and_5_and_two_Y=hits, of_these_convex_with_10_corners_15_edges_7_faces=conv7)
    ends = collections.Counter()
    for c in cells:
        for k in c['kinds']:
            ends[(tuple(k['ends']), k['Y'], k['convex'])] += k['pieces']
    out['aequi_cells']['pieces_by_ends_Y_convex'] = [dict(ends=list(e), Y=y, convex=cv, pieces=n) for (e, y, cv), n in sorted(ends.items())]
    print('   kinds with ends 3 and 5 and two Y corners: %d; of these convex heptahedra (10 corners, 15 edges, 7 faces): %d' % (len(hits), len(conv7)))
    for c in cells:
        ch = collections.Counter((tuple(k['ends']), k['Y'], k['convex']) for k in c['kinds'] for _ in range(k['pieces']))
        print('   %-34s pieces %3s  Y %3s  ' % (c['cell'], c['faces'], c['Y']) + '; '.join('%d->%d Y%d %s x%d' % (e[0], e[1], y, 'convex' if cv else 'not convex', n) for (e, y, cv), n in sorted(ch.items())))


def main():
    out = dict(study='2026-12-29-heptahedra-scutoid-frusta')
    print('-- A. names'); part_A(out)
    print('-- B. cones'); part_B(out)
    print('-- C. Scutoid-Frusta round Aequi (stored cells)'); part_C(out)
    bad = [c for c in CHECKS if not c['as_expected']]
    out['checks'] = CHECKS; out['final'] = 'ok' if not bad else 'FAIL'
    json.dump(out, open(os.path.join(HERE, '..', 'results', 'aequi_facts.json'), 'w'), indent=1)
    print('\n%d checks, %d not as expected' % (len(CHECKS), len(bad)))
    print('FINAL ' + out['final'])
    sys.exit(0 if not bad else 1)


if __name__ == '__main__':
    main()
