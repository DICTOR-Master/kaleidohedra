"""Drawing sweep (29 Dec 2026), steps 1-2: inventory of Goldberg's drawings per symbol and the drawing verdicts already earned.
Rule for a verdict (DICTO, FIRM): MATCHED needs an overlay against Goldberg's drawing with a px score that beats a wrong-model
control AND the overlay looked at; read the pose off the page before any pose search; no margin stacking; exact models only.
So by-eye comparisons (Parts I-IV once-overs, Part V/VI first fits by p6_drawfit's grid search, which failed its recovery test)
are listed as history, NOT as verdicts. 'not matched' is entered only where a method that recovers known answers, or an exact
invariant, shows that no view of our exact member draws as his drawing.
Inputs: the Goldberg Concordance (read, and its 'drawing' field filled ONLY where it is null), models.json (dsweep_models.py),
goldberg-builds.json (which symbols the app can build). Every verdict below cites its source line. Output: drawing-sweep.json,
the README table (markdown on stdout), and the concordance with the earned values written.
Usage (compute host): dsweep_inventory.py CONCORDANCE.json MODELS.json BUILDS.json OUT_SWEEP.json [--write]. With Claude (Anthropic)."""
import sys, json, collections
CONC, MODELS, BUILDS, OUT = sys.argv[1:5]; WRITE = '--write' in sys.argv
C = json.load(open(CONC)); MOD = json.load(open(MODELS)); B = json.load(open(BUILDS))['symbols']
LED = 'studies/2026-12-05-goldberg-revisited/RECHECK-LEDGER.md'
P7R = 'studies/2026-12-27-goldberg-part7-dodecahedra/README.md'
P6R = 'studies/2026-12-23-goldberg-part6-decahedra/README.md'

# where Goldberg drew each Part (paper, pages / figures), read from the sources and the study READMEs
SOURCE = {
    'I': 'Goldberg 1972 JCTA 13, Table II FIGURE column pp. 439-440 and Fig. 1 p. 441; 1974 JCTA 17, Table II part 3 and Figs. 1-3 pp. 376-377 (lettered sketches of each family)',
    'II': 'Goldberg 1977 Geom. Dedicata 6, table pp. 100-103 (one drawing per row); 6-XXI: 1980 p. 377 Fig. 4',
    'III': 'Goldberg 1978 Geom. Dedicata 7, table pp. 176-180 (one drawing per row; 7-I to 7-IX and the -s rows have none)',
    'IV': 'Goldberg 1981 Geom. Dedicata 11, table pp. 329-335 (one drawing per row)',
    'V': 'Goldberg 1982 enneahedra, pp. 300-305 (41 drawings; crops p5_drawcrops.py)',
    '?': 'Goldberg 1982 enneahedra, pp. 304-305 (Koch Voronoi rows; crops p5_drawcrops.py)',
    'VI': 'Goldberg 1982 Structural Topology 7, pp. 42-44 (every one of 10-I to 10-XXVI drawn; crops p6_drawcrops.py for 15)',
    'VII': 'Goldberg 1981 Geom. Dedicata 10: Fig. 6 p. 84 (12-I to 12-IV), Fig. 7 p. 85 (12-V, 12-V-0, 12-VI, 12-VI-0, 12-VII, 12-VII-0), Fig. 8 (12-VIII), Fig. 9 (12-IX), Figs. 10-11 (12-X, 12-X-0); three views each',
    '1979': 'Goldberg 1979 Geom. Dedicata 8: Plate 1 p. 492 (16-I, 14-I to 14-V), Plate 2 p. 493 (14-VI, 14-VII, 14-VIII, 13-I, 13-II, 13-III; the -0 forms named in brackets under the same picture), Fig. 3 (14-VI views), Fig. 8 (13-IV views), Fig. 9 (13-V views)',
}
NODRAW = ['7-I', '7-II', '7-III', '7-IV', '7-V', '7-VI', '7-VII', '7-VIII', '7-IX', '7-I-s', '7-II-s', '7-III-s', '7-IV-s', '7-IX-s',
          '7-II-s-0', '7-III-s-0', '7-IX-s-0', '7-XVIII-0']
NODRAW_SRC = LED + ' "Part III drawing once-over (26 Dec)": "The prisms 7-I..7-IX and the -s / -s-0 rows have no drawings (pentagon conditions only); 7-XVIII-0 has a caption line but no drawing."'
UNKNOWN = {'7-XXXVI': 'from the 1981 octahedra paper\'s list of seven-faced space-fillers (p. 326, a list line); whether a drawing exists is not checked'}
SHARED = {'6-XX-0': 'one drawing shared with 6-XX-0-s (p. 103)', '13-I-0': 'named in brackets under the 13-I picture (Plate 2)',
          '13-II-0': 'named in brackets under the 13-II picture (Plate 2)', '13-III-0': 'named in brackets under the 13-III picture (Plate 2)',
          '12-V-0': 'its top view is the same plan as 12-V\'s, one drawing used twice (' + P7R + ' "12-V and 12-VII drawings")'}
# verdicts earned under the rule, with their source lines (existing ones are checked against the concordance, not rewritten)
EARNED = {
    '12-I': ('matched', P7R + ' "Stripped corner-path run p7realc2": 12-I 0.73 px (positive control); earlier fixed-pose fit 1.92 px vs RD control 5.22 px (Fit 5)'),
    '12-IV': ('matched', P7R + ' "Stripped corner-path run p7realc2": RDhex 1.07 px vs wrong model 12-VIII 8.06 px; overlay line for line (p7realc1 2.00 vs 9.38)'),
    '12-VII': ('matched', P7R + ' "12-VII (p7_fig6_fit.para ...)": read pose 0.80 px vs wrong model 12-V 5.78 px, overlay read; ledger 29 Dec'),
    '12-V': ('close', P7R + ' "Verdict 12-V: CLOSE": outline 1.66 px vs wrong 7.04 px, inner edges off and no flat-faced solid draws them'),
    '10-XIV': ('undecided', P6R + ' "Real drawings refitted with the corner solver (p6refit1)": 5.57 px, overlay disagrees; solver recovered 24 of 24 known views; control 10-XIX 3.28 px; lowered 29 Dec (readpose recheck): overlay only, no invariant'),
    '10-XV': ('not matched', P6R + ' p6refit1: 7.04 px, outline and inner edges disagree'),
    '10-XVII': ('not matched', P6R + ' p6refit1: 8.04 px, outline and inner edges disagree'),
    '10-XX': ('undecided', P6R + ' p6refit1: 4.17 px (VISIBLE), the grey inner edges have no red partner; lowered 29 Dec (readpose recheck): overlay only, no invariant'),
    '14-VI': ('matched', 'studies/2026-12-29-goldberg-14-VI-VII README; job g14fit1: Fig. 3 read pose 0.76 px vs 13-III 4.05 px, overlay checked (coordinator commit 8b262ca5e)'),
    # new in this sweep (taken from records, not from new fits):
    '10-XII': ('not matched', LED + ' "Part VI: every rebuilt decahedron compared" (10-XII): his drawing has our combinatorial type 1036-64, but the best parallel projection of our member over all 6 labellings leaves 14.7 % rms; our member\'s three corners lie over hexagon corners along (1,1,1), his inner corners lie strictly inside. Same type, other proportions'),
    '10-XVI': ('not matched', LED + ' "Part VI: every rebuilt decahedron compared" (10-XVI): his top line is divided 1 : 4 : 1; an edge-on affine image of a regular hexagon always divides it 1 : 2 : 1, so no view of any affine image of our member draws as his (exact invariant). Same type, other proportions'),
}
# earlier comparisons that do NOT meet the rule (history; each such symbol stays null until a batch earns a verdict)
HISTORY = {
    'I': LED + ' line 9: "All 19 hulls: labelled edges and faces match his tables and drawings" (by eye; no overlay, no px score, no control)',
    'II': LED + ' "Part II drawing pass (26 Dec, 600 dpi crops of pp. 100-103)" and "last three solids": by eye; 6-XX-1 / 6-XX-2 camera fits (4.55 px, 0.58 px with 10 unknowns) without a wrong-model control',
    'III': LED + ' "Part III drawing once-over": by eye; 7-X-0 / 7-X affine ratio test (alpha = 1.5, type-3 pentagon), no overlay score',
    'IV': LED + ' "Part IV drawing once-over": by eye; 8-XXX drawn ratios (123/627 -> z9 = -3/4); 8-XXXVI structure Q fits 14.4 px (not in the concordance)',
    'V': LED + ' "Part V - every rebuilt enneahedron matched": p5_drawfit grid search with affine refinement, overlays read; no wrong-model control per drawing, and the same search failed its recovery test in Part VI (0.9-2.6 px off known answers): not a verdict',
    '?': 'as Part V',
    'VI': LED + ' "Part VI: every rebuilt decahedron compared": p6_drawfit grid search (line for line 10-XXVI, 10-XXII, 10-XIII, 10-XXV; good 10-II, 10-XVIII, 10-XXI, 10-XXIII, 10-XIX); search failed its recovery test, no wrong-model control: not verdicts',
    'VII': P7R + ' Step 11 / Fit 2-5: 12-II 1.90 px (control 7.40), 12-II-0 1.60 (6.63), 12-III 3.13 (9.74), 12-III-0 3.78 (weak), 12-VI 1.22/2.39 and 12-VI-0 1.44/2.73 (top and front only), 12-VII-0 (two orthographic views, no wrong model), 12-VIII (front and side only), 12-IX (front heights off): all made with views() before the frame fix or with a missing view, reopened (README "View-frame error", "Fitter recovery test"); not verdicts',
    '1979': 'division atlas README line 358: Plates 1, 2 and Fig. 8 against fa2_render.png by eye (14-IV, 14-V, 13-II); 14-VII Plate 2 fit running in the coordinator\'s queue',
}
# exact models held by other fitters or builds (not in models.json): the batch for these uses that fitter
OTHER = {**{k: 'p7_fig6_fit.py MODELS (Part VII three-view fitter)' for k in ('12-II', '12-II-0', '12-III', '12-III-0', '12-V-0', '12-VIII')},
         '12-VI': 'p7_vi_fit.py (p7_vi.py)', '12-VI-0': 'p7_vi_fit.py (p7_vi.py)', '12-VII-0': 'p7_vii0_fit.py', '12-IX': 'p7_ix.py / p7ix_cornerfit4.py',
         '12-X': 'p7_x.py (exact build; no fitter model yet)', '12-X-0': 'p7_x.py (exact build; no fitter model yet)',
         '14-VII': 'studies/2026-12-29-goldberg-14-VI-VII g14lib.py (fit_plate.py, running in the coordinator queue)',
         '10-VI': 'division atlas fa5_open10.py (1/6 of 16-I, exact); no crop box yet',
         '8-XXX': 'Part IV study x30_build.py (exact); not in the app build file',
         **{k: 'division atlas fa2_1979.py / Part V thirteen-I (exact builds); no fitter for the 1979 plates yet'
            for k in ('13-I', '13-I-0', '14-VIII', '13-III', '13-III-0', '14-IV', '14-V', '13-II', '13-IV', '13-V', '14-II', '14-III', '16-I', '14-I')}}
for _k in ('5-I', '5-II-1', '5-II-0', '5-III', '5-IV', '5-V', '5-VI-1', '5-VI-0', '5-VII', '5-VIII-1', '5-VIII-0', '5-IX', '5-X', '5-XI', '5-XII',
           '5-XIII-1', '5-XIII-0', '5-XIV-1', '5-XIV-0'):
    OTHER[_k] = 'studies/2026-12-05-goldberg-revisited README Part I table (exact representative corners); not yet in models.json'
BATCH = {'VI': 'B6', 'V': 'B5', '?': 'B5', 'IV': 'B4', 'III': 'B3', 'II': 'B2', 'I': 'B1', 'VII': 'B7', '1979': 'B79'}
rows = {}; changed = []; conflicts = []
for s, c in C.items():
    part = c.get('part'); cur = c.get('drawing')
    drawn = 'no' if s in NODRAW else ('unknown' if s in UNKNOWN else 'yes')
    r = dict(symbol=s, part=part, drawn=drawn, source=SOURCE.get(part, ''), shared=SHARED.get(s),
             model_in_fitter_file=s in MOD, model_src=MOD[s]['src'] if s in MOD else OTHER.get(s),
             app_build=(B.get(s) or {}).get('mode', 'absent'), history=HISTORY.get(part), concordance_before=cur)
    if s in NODRAW: v, src = 'no drawing', NODRAW_SRC
    elif s in EARNED: v, src = EARNED[s]
    else: v, src = None, (UNKNOWN.get(s) or 'fit still needed (batch %s)' % BATCH.get(part, '?'))
    if cur is not None and cur != v:
        print(f'CONFLICT {s}: concordance has {cur!r}, sweep would give {v!r}; concordance kept', file=sys.stderr); conflicts.append(s); v = cur
    r.update(verdict=v, verdict_source=src, needs_fit=(v is None and drawn == 'yes'), batch=BATCH.get(part) if v is None and drawn == 'yes' else None)
    rows[s] = r
    if cur is None and v is not None: c['drawing'] = v; changed.append(s)
# drawn symbols that are not concordance rows (recorded so they are not lost)
EXTRA = {'6-XX-1': ('II', 'drawn p. 103; rebuilt from the drawing; camera fit 4.55 px, no wrong-model control'),
         '6-XX-2': ('II', 'drawn p. 103; camera fit 0.58 px with 10 unknowns; no control'),
         '8-XXXVI': ('IV', 'drawn p. 335; drawn structure = quarter Q of 16-I (a nonahedron) at 14.4 px; row matches neither drawing nor caption piece'),
         '9-XIII': ('V', 'drawn p. 303; model in models.json; B5'), '9-XIV': ('V', 'drawn p. 303; B5'), '9-XV': ('V', 'drawn p. 303; B5'), '9-XVI': ('V', 'drawn p. 303; B5'),
         '10-X': ('VI', 'drawn p. 43; reading only (cut ends at the rhomb corner); printed row impossible'),
         '10-XI': ('VI', 'drawn p. 43; cut ratio CP/CN = 0.40 by a parallel-projection invariant; renders agree in structure; no overlay score')}
extra = {k: dict(part=p, note=n) for k, (p, n) in EXTRA.items()}
per = collections.OrderedDict()
for s, r in rows.items():
    d = per.setdefault(r['part'], collections.Counter())
    d['rows'] += 1; d['drawn'] += r['drawn'] == 'yes'; d['no drawing'] += r['drawn'] == 'no'; d['unknown'] += r['drawn'] == 'unknown'
    d['verdict'] += r['verdict'] not in (None, 'no drawing'); d['needs fit'] += r['needs_fit']
    d['needs fit, no model in fitter file'] += r['needs_fit'] and not r['model_in_fitter_file']
    d['needs fit, no exact model found'] += r['needs_fit'] and not r['model_src']
out = dict(generated='29 Dec 2026, scripts/dsweep_inventory.py', rule=__doc__.split('\n')[1], sources=SOURCE, counts=per, rows=rows,
           drawn_not_in_concordance=extra, concordance_filled=changed)
json.dump(out, open(OUT, 'w'), indent=1, ensure_ascii=False)
if WRITE: json.dump(C, open(CONC, 'w'), indent=1, ensure_ascii=False)
print('| Part | rows | drawn | no drawing | drawing unknown | verdict recorded | needs fit | of these, model not in models.json | no exact model found |')
print('|---|---|---|---|---|---|---|---|---|')
for p, d in per.items():
    print(f"| {p} | {d['rows']} | {d['drawn']} | {d['no drawing']} | {d['unknown']} | {d['verdict']} | {d['needs fit']} | {d['needs fit, no model in fitter file']} | {d['needs fit, no exact model found']} |")
print('\nfilled now:', ', '.join(changed))
print('verdicts:', ', '.join(f'{s} {r["verdict"]}' for s, r in rows.items() if r['verdict'] not in (None, 'no drawing')))
print('needs fit, no exact model found:', ', '.join(s for s, r in rows.items() if r['needs_fit'] and not r['model_src']))
complete = all(r['verdict'] is not None or r['needs_fit'] or r['drawn'] == 'unknown' for r in rows.values())
print('FINAL ok' if complete and not conflicts and len(rows) == len(C) else 'FINAL FAIL (conflict with the concordance or a row without verdict or batch)')
