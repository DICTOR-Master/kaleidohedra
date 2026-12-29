"""New-types census over the complete division lists of the ten atlas parents (29 Dec 2026). DICTO: "have we found many new
solids unmentioned by Goldberg in this manner, but perhaps discovered by others".

Input: results/division-completeness/dcp_*.json (dc_parents.py): every part of every STRICT division with its combinatorial type
(canonical code), number of automorphisms and of spanning trees. Compared with what Goldberg printed:
  5 faces   both combinatorial types occur in his list (prisms and pyramids, 1972 table);
  6 faces   the rebuilt rows of the 5 Dec study (data/hexahedra.json): face and vertex vectors (they fix the type: 7 types);
  7 faces   Federico numbers (Federico 1975 Table I, rows 11-44: faces, vertices, symmetry, complexity; the table is complete
            for heptahedra, so a part's number is read off exactly) against the numbers Goldberg printed (captions) and the
            numbers of the rebuilt rows (data/heptahedra.json);
  8 faces   printed formulas (dc_targets.json, concordance), and for the rebuilt rows (data/octahedra.json) the full Federico
            signature (faces, vertices, automorphisms, spanning trees);
  9 to 12   printed formulas (dc_targets.json: Part V, VI, VII galleries; concordance);
  13 to 16  the 1979 table (rows1979.py) with the corrected rows of the concordance notes.
Verdict per type:
  PRINTED TYPE       same combinatorial type as a Goldberg row (decided by structure: 5 to 7 faces, rebuilt 8-rows);
  PRINTED FORMULA    its face-vertex formula is printed for that face number; whether the type is the same is NOT decided
                     (two types can share a formula); counted as not new;
  NEW, SAME FORMULA  formula printed, but every row with that formula is rebuilt and none has this structure (8 faces), or the
                     Federico number is not one of Goldberg's (7 faces);
  NEW FORMULA        formula printed nowhere for that face number. Marked 'near' when a printed row of that face number has the
                     same face vector with another vertex vector (possible special member or misprint: a drawing question).
"New" is always: not printed by Goldberg in the rows we hold; prior art by others is a separate check (README).
Usage: dc_census.py results_dir out.json. With Claude (Anthropic)."""
import sys, os, json, glob, re
from collections import Counter, defaultdict
HERE = os.path.dirname(os.path.abspath(__file__)); ST = os.path.join(HERE, '..', '..')
FED7 = {11: ('2032', '(10)', 4, 1463), 12: ('1303', '(10)', 6, 1445), 13: ('1222', '(10)', 2, 1488), 14: ('1123', '18', 2, 935),
        15: ('1123', '18', 1, 928), 16: ('1042', '18', 4, 960), 17: ('1024', '107', 2, 560), 18: ('1024', '26', 4, 576),
        19: ('1006', '1006', 12, 320), 20: ('331', '(10)', 6, 1682), 21: ('313', '18', 2, 943), 22: ('313', '18', 2, 986),
        23: ('250', '(10)', 20, 1805), 24: ('232', '18', 2, 1045), 25: ('232', '18', 1, 1015), 26: ('214', '26', 1, 593),
        27: ('214', '26', 2, 585), 28: ('151', '18', 2, 1102), 29: ('133', '107', 2, 615), 30: ('133', '26', 2, 644),
        31: ('133', '26', 2, 638), 32: ('133', '26', 1, 608), 33: ('133', '26', 1, 633), 34: ('115', '115', 1, 353),
        35: ('115', '34', 2, 368), 36: ('52', '26', 4, 672), 37: ('52', '26', 2, 663), 38: ('34', '115', 2, 368),
        39: ('34', '34', 6, 361), 40: ('34', '34', 6, 392), 41: ('34', '34', 2, 377), 42: ('34', '34', 1, 386),
        43: ('16', '123', 2, 209), 44: ('16', '42', 4, 224)}     # study 2026-12-05-goldberg-revisited, scripts/heptahedra.py
def vec(s):
    out = []; i = 0
    while i < len(s):
        if s[i] == '(': j = s.index(')', i); out.append(int(s[i + 1:j])); i = j + 1
        else: out.append(int(s[i])); i += 1
    while len(out) > 1 and out[0] == 0: out.pop(0)
    return tuple(out)
def norm(form): ff, vf = form.split('-'); return vec(ff), vec(vf)
def fmtv(C): return ''.join(str(c) if c < 10 else f'({c})' for c in C)
def fmtc(vals): C = Counter(vals); return ''.join(str(C[k]) if C[k] < 10 else f'({C[k]})' for k in range(max(C), 2, -1))

def main(resdir, outfile):
    # ---------------- our types
    T = {}
    for f in sorted(glob.glob(os.path.join(resdir, 'dcp_*.json'))):
        d = json.load(open(f)); assert d['ok'], f
        for t in d['types']:
            F, E, form = t['formula'].split(); x = T.setdefault(t['type'], dict(F=int(F[1:]), E=int(E[1:]), formula=form, aut=t['automorphisms'], trees=t['spanning_trees'], occ=[]))
            assert (x['formula'], x['aut'], x['trees']) == (form, t['automorphisms'], t['spanning_trees'])
            x['occ'].append((d['parent'], t['k'], '/'.join(t['families'])))
    nparents = len(glob.glob(os.path.join(resdir, 'dcp_*.json')))
    print(f'== {nparents} parents, {sum(len(x["occ"]) for x in T.values())} (parent, fraction, type) entries, {len(T)} distinct combinatorial types')
    # ---------------- Goldberg's printed rows
    PF = defaultdict(lambda: defaultdict(list))        # face number -> normalised formula -> symbols
    tg = json.load(open(os.path.join(HERE, 'dc_targets.json')))['targets']
    conc = json.load(open(os.path.join(HERE, '..', 'goldberg-concordance.json')))
    for sym, (e, form) in tg.items(): PF[int(sym.split('-')[0])][norm(form)].append(sym)
    for sym, r in conc.items():
        if r['printed'] and sym not in tg: PF[int(sym.split('-')[0])][norm(r['printed'][1])].append(sym)
    PF[7][norm('52-26')].append('7-XXXVI (printed 52-36, corrected)'); PF[10][norm('11251-1(14)')].append('10-XXIV (printed 11251-(15), corrected)')
    g = {}; exec(open(os.path.join(HERE, 'rows1979.py')).read().split('for k, (f, v, e)')[0], g)
    for sym, (f, v, e) in g['R'].items(): PF[int(sym.split('-')[0])][(vec(fmtv(f)), vec(fmtv(v)))].append(sym + ' (1979 table as printed)')
    for sym, ff, vf in [('14-V (corrected)', (6, 4, 4, 0), (24,)), ('14-V-0 (corrected)', (4, 0, 6, 4), (6, 12)), ('13-II (corrected)', (2, 4, 7, 0), (3, 16)),
                        ('13-II-0 (corrected)', (2, 0, 9, 2), (6, 10)), ('13-IV (row as read 29 Dec)', (1, 0, 0, 2, 2, 2, 2, 4), (22,))]:
        PF[int(sym.split('-')[0])][(ff, vf)].append(sym)
    D5 = os.path.join(ST, '2026-12-05-goldberg-revisited', 'data')
    hexa = json.load(open(os.path.join(D5, 'hexahedra.json'))); G6 = defaultdict(list)
    for sym, v in hexa.items():
        if isinstance(v, dict) and isinstance(v.get('type'), dict): G6[(vec(fmtc(v['type']['faces'])), vec(fmtc(v['type']['degrees'])))].append(sym)
    hept = json.load(open(os.path.join(D5, 'heptahedra.json'))); G7 = defaultdict(list)
    for sym, v in hept.items():
        if isinstance(v, dict) and v.get('federico'): G7[v['federico'][0]].append(sym)
    for sym, cap in json.load(open(os.path.join(HERE, '..', 'results', 'descriptions_5to7.json'))).items():
        m = re.search(r'\bF(\d+)\b', cap)
        if sym.startswith('7-') and m and sym not in sum(G7.values(), []): G7[int(m.group(1))].append(sym + ' (printed number)')
    octa = json.load(open(os.path.join(D5, 'octahedra.json'))); G8 = defaultdict(list); rebuilt8 = set()
    for sym, v in octa.items():
        if not isinstance(v, dict) or not isinstance(v.get('table_check'), list): continue
        o = v['table_check'][0].get('ours') if v['table_check'] else None
        if o and 'face_formula' in o: G8[(vec(o['face_formula']), vec(o['vertex_formula']), o['automorphisms'], o['complexity'])].append(sym); rebuilt8.add(sym)
    print(f'== Goldberg rows held: printed formulas by face number ' + ', '.join(f'{F}: {sum(len(s) for s in PF[F].values())} rows / {len(PF[F])} formulas' for F in sorted(PF)) +
          f'; hexahedra rebuilt {sum(len(s) for s in G6.values())} rows / {len(G6)} types; heptahedra Federico numbers {sorted(G7)}; octahedra rebuilt {len(rebuilt8)} rows / {len(G8)} signatures')
    # ---------------- verdicts
    res = []
    for tid, x in sorted(T.items(), key=lambda kv: (kv[1]['F'], kv[1]['E'], kv[1]['formula'], kv[0])):
        F = x['F']; nf = norm(x['formula']); verdict = None; note = ''
        if F == 5: verdict = 'PRINTED TYPE'; note = 'triangular prism type (5-I)' if x['formula'] == '32-6' else 'quadrilateral pyramid type (5-III)'
        elif F == 6:
            if nf in G6: verdict = 'PRINTED TYPE'; note = ', '.join(G6[nf][:4])
            else: verdict = 'NEW FORMULA'
        elif F == 7:
            ff, vf = x['formula'].split('-'); fn = [k for k, row in FED7.items() if row == (ff, vf, x['aut'], x['trees'])]
            assert len(fn) == 1, ('heptahedron not identified in Federico Table I', x)
            x['federico'] = fn[0]
            if fn[0] in G7: verdict = 'PRINTED TYPE'; note = f'Federico F{fn[0]}: ' + ', '.join(G7[fn[0]][:4])
            elif nf in PF[7] or any(FED7[k][:2] == (ff, vf) for k in G7): verdict = 'NEW, SAME FORMULA'; note = f'Federico F{fn[0]}; Goldberg has ' + ', '.join(f'F{k}' for k in sorted(G7) if FED7[k][:2] == (ff, vf)) + ' with this formula'
            else: verdict = 'NEW FORMULA'; note = f'Federico F{fn[0]}'
        elif F == 8:
            key = nf + (x['aut'], x['trees'])
            if key in G8: verdict = 'PRINTED TYPE'; note = ', '.join(G8[key][:5])
            elif nf in PF[8]:
                rows = [s for s in PF[8][nf]]; allreb = all(s in rebuilt8 for s in rows)
                if allreb: verdict = 'NEW, SAME FORMULA'; note = 'formula of ' + ', '.join(rows[:5]) + ' (all rebuilt; none has this structure)'
                else: verdict = 'PRINTED FORMULA'; note = ', '.join(rows[:5]) + ' (rows not rebuilt: ' + ', '.join(s for s in rows if s not in rebuilt8) + ')'
            else: verdict = 'NEW FORMULA'
        else:
            if nf in PF[F]: verdict = 'PRINTED FORMULA'; note = ', '.join(PF[F][nf][:6])
            else: verdict = 'NEW FORMULA'
        if verdict == 'NEW FORMULA':
            near = [s for (a, b), syms in PF[F].items() if a == nf[0] for s in syms]
            if near: note += ('; ' if note else '') + 'near: face vector of ' + ', '.join(near[:4])
        res.append(dict(type=tid, F=F, E=x['E'], formula=x['formula'], automorphisms=x['aut'], spanning_trees=x['trees'], federico=x.get('federico'), verdict=verdict, note=note,
                        occurrences=sorted(set(x['occ']))))
    print('== census by face number (distinct combinatorial types over all ten parents)')
    print('   faces  types  printed type  printed formula  new, same formula  new formula  (of these near)  NEW total')
    tot = Counter()
    for F in sorted({r['F'] for r in res}):
        c = Counter(r['verdict'] for r in res if r['F'] == F); near = sum(1 for r in res if r['F'] == F and r['verdict'] == 'NEW FORMULA' and 'near:' in r['note'])
        n = sum(c.values()); new = c['NEW FORMULA'] + c['NEW, SAME FORMULA']; tot.update(c); tot['n'] += n; tot['near'] += near
        print(f'   {F:5d}  {n:5d}  {c["PRINTED TYPE"]:12d}  {c["PRINTED FORMULA"]:15d}  {c["NEW, SAME FORMULA"]:17d}  {c["NEW FORMULA"]:11d}  {near:15d}  {new:9d}')
    print(f'   total  {tot["n"]:5d}  {tot["PRINTED TYPE"]:12d}  {tot["PRINTED FORMULA"]:15d}  {tot["NEW, SAME FORMULA"]:17d}  {tot["NEW FORMULA"]:11d}  {tot["near"]:15d}  {tot["NEW FORMULA"] + tot["NEW, SAME FORMULA"]:9d}')
    newf = defaultdict(set)
    for r in res:
        if r['verdict'].startswith('NEW'): newf[r['F']].add(r['formula'])
    print('== new formulas or structures, counted as distinct formulas by face number: ' + ', '.join(f'{F}: {len(s)}' for F, s in sorted(newf.items())))
    for label, sel in (('NEW types (not printed by Goldberg in the rows we hold)', lambda r: r['verdict'].startswith('NEW')), ('PRINTED FORMULA, type not decided', lambda r: r['verdict'] == 'PRINTED FORMULA')):
        print(f'== {label}')
        for r in res:
            if not sel(r): continue
            occ = '; '.join(f'1/{k} of {p} [{fam}]' for p, k, fam in r['occurrences'])
            print(f'   F{r["F"]} E{r["E"]} {r["formula"]:22s} type {r["type"]} aut {r["automorphisms"]:2d} trees {r["spanning_trees"]:<9d} {r["verdict"]:18s} {r["note"]} | {occ}')
    json.dump(res, open(outfile, 'w'), indent=0)
    ok = len(res) == len(T) and all(r['verdict'] for r in res)
    print('FINAL ok' if ok else 'FINAL FAIL')
if __name__ == '__main__': main(*sys.argv[1:])
