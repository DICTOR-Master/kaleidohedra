# Record the batch in the Concordance (gap rows L1, R15, L14; waiting results; ledger entries). Usage: concordance_edit.py PATH CTO_STATUS CTO_LEDGER_STATUS CTO_RESULT
import json, sys
p, cto_status, cto_ledger, cto_result = sys.argv[1:5]
d = json.load(open(p))
g = d['gaps']; S = 'study 2026-12-04-torus-sat-batch'
l1 = g['loose'][0]; assert l1['src'] == '#92, #93'
l1['status'] = ('CLOSED (' + S + '): all ten combinations of #93 Table 1 occur; E600, E040, E202, E003, E401, F300, F020, F101 in periodic '
    'tilings with all pieces parallel (exact torus SAT, verified); E320, E121 impossible with all pieces parallel (edge directions), '
    'occurring after gluing two half-spaces of #93 Proposition 3 with one turned by arccos(1/sqrt3) (exact line check). TRD pyramid '
    'control: the hcp TRD tiling found; the trapezoid pyramid fills space alone (4 copies per period, verified). Earlier parts: #92 v3 '
    'Theorem 12, Table 2; #93 v2 Theorem E. Still open: E320/E121 in a tiling periodic in three directions; a structure theorem')
r15 = g['ranked'][14]; assert r15[0].startswith('Joining the fill thread')
r15[1] = '#89 §7 and #93 are already fillings by the sweep\'s pieces — ' + cto_status
l14 = g['loose'][13]; assert l14['src'] == '#47'
l14['status'] = 'open · C + T + O with no connector, never face to face (Version 3, Theorem 2); smallest kit still open · ' + cto_status
W = g['waiting']
W.append({'result': 'All ten wedge combinations of #93 Table 1 occur in tilings by R12: eight in periodic tilings with parallel pieces (3- and 6-copy models), E320 and E121 only with a turned half-space (Proposition 3 planes); none of E320, E121 with all pieces parallel', 'study': '2026-12-04-torus-sat-batch', 'goes_to': '#93 next version (open point 1)', 'date': '2026-12-04'})
W.append({'result': 'The TRD trapezoid pyramid fills space alone (periodic, 4 copies per period); the TRD pyramids need not form whole TRDs', 'study': '2026-12-04-torus-sat-batch', 'goes_to': '#93 next version (open point 2)', 'date': '2026-12-04'})
W.append({'result': cto_result, 'study': '2026-12-04-torus-sat-batch', 'goes_to': '#47 next version (question 4)', 'date': '2026-12-04'})
E = d['ledger']['entries']
E.append({'question': '#93 Table 1: which of the ten wedge combinations of R12 occur in tilings (gap L1)', 'method': 'exact torus SAT (msat.py, class O, grid of half #93 unit, 729 period lattices N <= 24) + exact half-space gluing check', 'status': 'SETTLED (all ten occur)', 'result': 'eight in periodic parallel tilings (verified); E320, E121 impossible with parallel pieces, occur with a turned half-space', 'retry': 'never for occurrence; open only: E320/E121 in a three-periodic tiling (two-frame module)', 'study': '2026-12-04-torus-sat-batch', 'date': '2026-12-04'})
E.append({'question': 'TRD centre pyramids: tilings other than the TRD tiling (#93 open point 2)', 'method': 'exact torus SAT, hcp frame (24 orientations), vertex module, N <= 12 and the hcp lattice', 'status': 'SETTLED (free: trapezoid pyramid alone tiles)', 'result': 'hcp control found; Z alone and Z not in a whole TRD found, verified', 'retry': 'never; open only prior art', 'study': '2026-12-04-torus-sat-batch', 'date': '2026-12-04'})
E.append({'question': '#47 question 4: C + T + O (edge 1, no connector) periodic in three directions', 'method': 'exact torus SAT in Z[sqrt2], frame F1 (cube group and 45 deg turns), vertex module, 1593 period lattices (a + 3b <= 10, 6D norm^2 <= 24), height R2 <= 16', 'status': cto_ledger, 'result': cto_result, 'retry': 'only with another frame (octet (111) planes and cube faces together, Q(sqrt2, sqrt3)), larger lattices or heights, or a proof of impossibility', 'study': '2026-12-04-torus-sat-batch', 'date': '2026-12-04'})
s = json.dumps(d, indent=1, ensure_ascii=False)
open(p, 'w').write(s); print('concordance updated')
