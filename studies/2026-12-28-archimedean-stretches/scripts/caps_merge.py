"""Merge the per-solid cap results (caps.py), add the Dehn column, screen the Dehn-zero cap solids, run the controls,
write results/caps.json, results/caps.log and results/caps-table.md.  29 Dec 2026.

Dehn column (README, Proposition 3: D(P (+) K) = D(P) + D(K); exact controls in caps_dehn.py):
  three caps: D = D(P): zero exactly for the cube, truncated octahedron, truncated cuboctahedron and truncated
              icosidodecahedron, nonzero otherwise;
  four caps:  D = D(P) + 6e (x) T, T = arccos(1/3).  With D(P) at edge e from the Dehn table (studies/2026-12-22-dehn-table,
              Table A; rhombicosidodecahedron from caps_dehn.py), in the basis T, A, B (independent modulo pi over Q,
              Conway-Radin-Sadun): zero iff D(P) = -6e (x) T, which holds for the truncated tetrahedron alone.
  The two snubs: nonzero numerically only (their angles are outside the basis; caps_dehn.py part 2).
Screen of the Dehn-zero cap solids: the edge-angle test of tiling.py (necessary for any tiling by congruent copies),
from the dihedral angles stored by caps.py (50 digits; search in floats with tolerance 1e-9, hits confirmed at 45 digits).
usage: python caps_merge.py OUTDIR
"""
import sys, os, json, math
import mpmath as mp

mp.mp.dps = 60
OUT = sys.argv[1]
ORDER = ['T', 'C', 'O', 'D', 'I', 'TT', 'CO', 'TC', 'TO', 'RCO', 'TCO', 'SC', 'ID', 'TD', 'TI', 'RID', 'TID', 'SD']
# D(P) at edge 1 as (L_T, has an A or B part); exact (Table A; TC, RCO from their dihedral angles pi/2 + T/2 and pi - T/2;
# RID = -60 A - 60 B from caps_dehn.py)
DEHN = {'T': (6, False), 'C': (0, False), 'O': (-12, False), 'D': (0, True), 'I': (0, True), 'TT': (-6, False), 'CO': (12, False),
        'TC': (12, False), 'TO': (0, False), 'RCO': (-12, False), 'TCO': (0, False), 'ID': (0, True), 'TD': (0, True), 'TI': (0, True),
        'RID': (0, True), 'TID': (0, False)}
NUMERIC = ('SC', 'SD')
LOG = open(os.path.join(OUT, 'caps.log'), 'w')
CHECKS = []


def say(*a):
    s = ' '.join(str(x) for x in a)
    print(s, flush=True)
    LOG.write(s + '\n')


def check(label, ok):
    CHECKS.append((label, bool(ok)))
    say(('PASS ' if ok else 'FAIL ') + label)


def dehn(r):
    ab = r['abbr']
    if ab in NUMERIC:
        return '≠ 0 (numerical only)', None
    lt, other = DEHN[ab]
    if r['caps'] == 4:
        lt += 6
    zero = (lt == 0 and not other)
    return ('0' if zero else '≠ 0'), zero


def label(r):
    p, hows, sym = r['position'], ' '.join(r['hows']), r['symmetry']
    is49 = '#49' in hows
    if r['caps'] == 3:
        if not r['fixed_by_symmetry']:
            return "⊥ 3-fold axis, sides along face diagonals of the cube of the 2-fold axes (#49's position; not fixed by symmetry)"
        if 'D3:' in hows:
            s = '⊥ 3-fold axis, corners on 2-fold axes'
        elif 'C3v:' in hows:
            s = '⊥ 3-fold axis, corners in mirror planes'
        else:
            pn = p['plane_normal_axis']
            s = (f'in a mirror plane ⊥ {pn}-fold axis' if pn else 'in a mirror plane') + f', one corner on a {max(p["corners_axis"])}-fold axis'
        return s + (" (#49's position)" if is49 else '')
    if is49:
        return f"inscribed in the cube of the three {max(p['twofold_axis'])}-fold axes (#49's position)"
    if sym in ('D2d', 'D2'):
        return '2-fold axes on one 4-fold and two 2-fold axes (inscribed position turned 45° about a 4-fold axis)'
    if 'C3v:' in hows:
        return 'one 3-fold axis on a 3-fold axis, mirror planes shared'
    return 'one 2-fold axis on a 2-fold axis, its two mirror planes shared'


def angle_screen(dih):
    ang = [mp.mpf(d['theta']) for d in dih]
    th = [float(a) for a in ang]
    n = len(th)
    od = sorted(range(n), key=lambda i: -th[i])

    def dfs(start, rem, cur):
        if abs(rem) < 1e-9:
            return list(cur)
        for oi in range(start, n):
            i = od[oi]
            if th[i] <= rem + 1e-9:
                cur.append(i)
                r = dfs(oi, rem - th[i], cur)
                cur.pop()
                if r is not None:
                    return r
        return None
    fails = []
    for i in range(n):
        ok = False
        for target, T in ((2 * math.pi, 2 * mp.pi), (math.pi, mp.pi)):
            r = dfs(0, target - th[i], [])
            if r is not None:
                assert abs(ang[i] + sum(ang[k] for k in r) - T) < mp.mpf(10) ** -45
                ok = True
                break
        if not ok:
            fails.append(round(dih[i]['deg'], 4))
    return fails


def faces_text(r):
    order_ = {'triangle': 0, 'square': 1, 'pentagon': 2, 'hexagon': 3, 'octagon': 4, 'decagon': 5}
    items = sorted(r['faces_by_type'].items(), key=lambda kv: (order_.get(kv[0], 9 if 'rhombus' not in kv[0] else 8), kv[0]))
    out = []
    for t, c in items:
        if t in order_:
            out.append(f'{c} {t}{"s" if c > 1 else ""}')
        elif t.startswith('rhombus'):
            out.append(f'{c} rhomb{"i" if c > 1 else "us"} {t.split()[1]}°')
        else:
            out.append(f'{c} × {t}')
    return ', '.join(out)


def main():
    rows = []
    for ab in ORDER:
        R = json.load(open(os.path.join(OUT, 'caps', ab + '.json')))
        labs = [label(r) for r in R]
        for i, r in enumerate(R):
            same = [j for j in range(len(R)) if labs[j] == labs[i] and R[j]['caps'] == r['caps']]
            if len(same) > 1:
                pts = [sorted(set(x for x in R[j]['position']['corners_point_at'] if x != 'no special point')) for j in same]
                if len(set(map(tuple, pts))) == len(same) and all(pts):
                    labs_i = labs[i] + '; corner towards ' + ' / '.join(sorted(set(x for x in r['position']['corners_point_at'] if x != 'no special point'))).replace(' centre', '')
                else:
                    labs_i = labs[i] + f' ({"abcd"[same.index(i)]})'
            else:
                labs_i = labs[i]
            r['label'] = labs_i
            r['dehn'], r['dehn_zero'] = dehn(r)
            if r['dehn_zero']:
                r['angles_without_completion'] = angle_screen(r['dihedrals'])
                r['edge_angle_test_pass'] = not r['angles_without_completion']
            rows.append(r)
    arch = [r for r in rows if r['kind'] == 'Archimedean']
    plat = [r for r in rows if r['kind'] == 'Platonic']
    f = lambda ab, caps, **kw: [r for r in rows if r['abbr'] == ab and r['caps'] == caps and all(r.get(k) == v for k, v in kw.items())]
    known = lambda r, s: any(s in k and 'NOT' not in k for k in r['known'])
    # ---- controls
    check(f'all {len(rows)} cap solids: exact hull, Euler, float cross-check at the true size, edge lengths e (or e and 2e) as classified',
          all(r['checks_ok'] and r['euler'] == 2 for r in rows))
    ctrl = json.load(open(os.path.join(OUT, 'caps', 'CTRL.json')))
    for lab_, ok in ctrl:
        check('(caps.py CTRL) ' + lab_, ok)
    check('CONTROL #49: tetrahedron, three caps on a triangle turned against its base = J3; the triangle turned the same way is rejected '
          '(not regular-faced, edges 2e)', len([r for r in f('T', 3) if known(r, 'J3_')]) == 1
          and len([r for r in f('T', 3) if r['symmetry'] == 'C3v' and not r['regular_faced'] and not r['equal_edged']]) == 1)
    check('CONTROL #49: tetrahedron, four caps on the tetrahedron turned the other way = cuboctahedron (full symmetry 48); '
          'the same way gives the tetrahedron of edge 2e', len([r for r in f('T', 4) if known(r, 'CUBOCTAHEDRON') and r['full_symmetry_order_numeric'] == 48]) == 1
          and len([r for r in f('T', 4) if r['F'] == 4 and r['V'] == 4]) == 1)
    check('CONTROL identity must fail: the cuboctahedron has the face counts of J27 but is not congruent to it',
          any('J27' in k and 'NOT' in k for r in f('T', 4) for k in r['known']))
    check('CONTROL #49: octahedron, four caps = truncated tetrahedron', len([r for r in f('O', 4) if known(r, 'TRUNCATED_TETRAHEDRON')]) == 1)
    d3 = [r for r in f('D', 3) if not r['fixed_by_symmetry']]
    d4 = [r for r in f('D', 4) if '#49' in ' '.join(r['hows'])]
    nrh = lambda r: sum(c for t, c in r['faces_by_type'].items() if 'rhombus' in t or t == 'square')
    check("CONTROL #49 Corollary: dodecahedron, three caps: 12 pentagons, 15 rhombi, 2 triangles (29 faces), every edge e",
          len(d3) == 1 and d3[0]['F'] == 29 and d3[0]['faces_by_type'].get('pentagon') == 12 and d3[0]['faces_by_type'].get('triangle') == 2
          and nrh(d3[0]) == 15 and d3[0]['equal_edged'])
    check("CONTROL #49 Corollary: dodecahedron, four caps: 12 pentagons, 18 rhombi, 4 triangles (34 faces), every edge e",
          len(d4) == 1 and d4[0]['F'] == 34 and d4[0]['faces_by_type'].get('pentagon') == 12 and d4[0]['faces_by_type'].get('triangle') == 4
          and nrh(d4[0]) == 18 and d4[0]['equal_edged'])
    i3 = [r for r in f('I', 3) if not r['fixed_by_symmetry']]
    i4 = [r for r in f('I', 4) if '#49' in ' '.join(r['hows'])]
    check('CONTROL #49 Figure 6: icosahedron with three and four caps in the cube position: every edge e',
          len(i3) == 1 and len(i4) == 1 and i3[0]['equal_edged'] and i4[0]['equal_edged'])
    want = {'T': (4, 4), 'TT': (4, 4), 'C': (6, 4), 'O': (6, 4), 'CO': (6, 4), 'TC': (6, 4), 'TO': (6, 4), 'RCO': (6, 4), 'TCO': (6, 4),
            'D': (5, 4), 'I': (5, 4), 'ID': (5, 4), 'TD': (5, 4), 'TI': (5, 4), 'RID': (5, 4), 'TID': (5, 4), 'SC': (3, 2), 'SD': (4, 2)}
    got = {ab: (len(f(ab, 3)), len(f(ab, 4))) for ab in ORDER}
    check(f'class counts (triangle, tetrahedron) agree with the count by hand from the subgroups: Td 4+4, Oh 6+4, Ih 4+4 and #49\'s triangle, '
          f'O 2+2 and #49\'s triangle, I 2+2 and #49\'s two triangles: {got}', got == want)
    check('every listed position is fixed by symmetry, except #49\'s triangle on the icosahedral solids and the two snubs (10 rows)',
          sum(1 for r in rows if not r['fixed_by_symmetry']) == 10 and all(r['caps'] == 3 and r['symmetry'] == 'C3' for r in rows if not r['fixed_by_symmetry']))
    tt = [r for r in f('TT', 4) if known(r, 'TRUNCATED_OCTAHEDRON')]
    check('truncated tetrahedron, four caps on the tetrahedron turned the other way = truncated octahedron (regular-faced, full symmetry 48)',
          len(tt) == 1 and tt[0]['regular_faced'] and tt[0]['full_symmetry_order_numeric'] == 48)
    check('CONTROL must pass: that truncated octahedron (a known space-filler) is Dehn-zero and passes the edge-angle test',
          len(tt) == 1 and tt[0]['dehn_zero'] and tt[0]['edge_angle_test_pass'])
    reg = [r for r in arch if r['regular_faced']]
    check(f'regular-faced cap solids on the Archimedean solids: exactly 1 of {len(arch)} (the truncated octahedron above)', len(reg) == 1 and reg[0] is tt[0])
    dz = [r for r in rows if r['dehn_zero']]
    # ---- summary
    say(f'{len(rows)} cap solids: {len(arch)} on the 13 Archimedean solids ({sum(1 for r in arch if r["caps"] == 3)} three caps, '
        f'{sum(1 for r in arch if r["caps"] == 4)} four caps), {len(plat)} on the 5 Platonic solids')
    say(f'Archimedean: equal-edged {sum(1 for r in arch if r["equal_edged"])}; regular-faced {len(reg)}; Dehn zero {sum(1 for r in arch if r["dehn_zero"])}; '
        f'full symmetry larger than the kept subgroup: {[(r["abbr"], r["caps"], r["symmetry"], r["full_symmetry_order_numeric"]) for r in arch if r["full_symmetry_order_numeric"] != r["symmetry_order"]]}')
    say(f'Platonic: equal-edged {sum(1 for r in plat if r["equal_edged"])}; regular-faced {sum(1 for r in plat if r["regular_faced"])} '
        f'{[(r["abbr"], r["caps"], r["known"]) for r in plat if r["regular_faced"]]}; Dehn zero {sum(1 for r in plat if r["dehn_zero"])}')
    for r in dz:
        say(f'  Dehn zero: {r["solid"]}, {r["caps"]} caps, {r["symmetry"]}, {r["label"]}: F={r["F"]}, equal-edged {r["equal_edged"]}; '
            f'edge-angle test {"passes (lead)" if r["edge_angle_test_pass"] else "FAILS, no tiling by congruent copies: angles without completion " + str(r["angles_without_completion"])}')
    json.dump(rows, open(os.path.join(OUT, 'caps.json'), 'w'), indent=0)
    # ---- tables
    def table(rs):
        L = ['| solid | caps | position of the triangle / tetrahedron | kept symmetry | faces | V | E | F | all edges e | regular faces | identity | Dehn |',
             '|---|---|---|---|---|---|---|---|---|---|---|---|']
        for r in rs:
            ek = r['edges_by_kind']
            ident_ = ', '.join(k.replace('_', ' ').title().replace('J27 Triangular Orthobicupola (Counts Only, Not Congruent)', '').strip(', ') for k in r['known'] if 'NOT' not in k)
            if r['F'] == 4 and r['V'] == 4:
                ident_ = 'tetrahedron of edge 2e'
            full = r['full_symmetry_order_numeric']
            sym = f'{r["symmetry"]} ({r["symmetry_order"]})' + (f'; full order {full}' if full != r['symmetry_order'] else '')
            dz_ = r['dehn']
            if r['dehn_zero']:
                dz_ += ' (edge-angle test: ' + ('passes' if r['edge_angle_test_pass'] else 'fails') + ')'
            L.append(f'| {r["solid"]} | {r["caps"]} | {r["label"]} | {sym} | {faces_text(r)} | {r["V"]} | {r["E"]} | {r["F"]} | '
                     f'{"yes" if r["equal_edged"] else "no (" + str(ek["merged"]) + " of 2e)"} | {"yes" if r["regular_faced"] else "no"} | {ident_} | {dz_} |')
        return '\n'.join(L)
    open(os.path.join(OUT, 'caps-table.md'), 'w').write(
        f'## Caps on the 13 Archimedean solids ({len(arch)} cap solids)\n\n' + table(arch) +
        f'\n\n## Caps on the 5 Platonic solids ({len(plat)} cap solids; #49\'s own cases are the controls)\n\n' + table(plat) + '\n')
    nf_ = sum(1 for c in CHECKS if not c[1])
    say(f'checks {len(CHECKS) - nf_}/{len(CHECKS)}')
    say('FINAL ok' if nf_ == 0 else 'FINAL FAIL')


if __name__ == '__main__':
    main()
