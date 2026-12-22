# Goldberg Revisited Part IV (DICTO, with Claude (Anthropic)): check that every theorem stated in Challenge.lean is stated
# word for word in Solution.lean, and that the definitions block of Challenge.lean (from `namespace GoldbergRevisited` to
# `-- END DEFINITIONS`) is the Parts I-II block of GoldbergRevisited/Statement.lean (verbatim, first in that module, so
# auxiliary constants get the same names) followed by the namespace Octahedra of GoldbergRevisited/Statement4.lean (verbatim;
# its definitions contain no proofs or matches, so they create no auxiliary constants). Definitions of the Parts I-II block
# must not be defined again elsewhere; no other library file may open the namespace Octahedra. The comparator
# (scripts/verify-comparator.sh) is the final judge.
# Usage: python3 compare_statements.py <Challenge.lean> <Solution.lean> <dir containing GoldbergRevisited/>
import re, sys, os
ch, so, root = sys.argv[1], sys.argv[2], sys.argv[3]
norm = lambda t: ' '.join(t.split())
def theorems(text):
    return {m.group(1): norm(m.group(0)) for m in re.finditer(r'^theorem (\S+)(.*?):=', text, re.S | re.M)}
def defs(text):
    return {m.group(2): norm(m.group(1)) for m in re.finditer(r'^((?:noncomputable )?def (\S+).*?)(?=\n\n|\n/-|\n--|\Z)', text, re.S | re.M)}
C, S = open(ch).read(), open(so).read()
tc, ts = theorems(C), theorems(S)
bad = 0
for n, t in tc.items():
    if ts.get(n) != t:
        bad += 1; print('THEOREM DIFFERS OR MISSING:', n)
lib = os.path.join(root, 'GoldbergRevisited')
stmt = open(os.path.join(lib, 'Statement.lean')).read()
sblock = stmt[stmt.index('namespace GoldbergRevisited'):stmt.index('namespace Heptahedra')].rstrip()
s4 = open(os.path.join(lib, 'Statement4.lean')).read()
oblock = s4[s4.index('namespace Octahedra'):s4.index('end Octahedra') + len('end Octahedra')]
if re.search(r':= by|\bmatch\b|\bfun\s*\|', oblock):
    bad += 1; print('Statement4.lean: a definition contains a proof or a match')
cblock = C[C.index('namespace GoldbergRevisited'):C.index('-- END DEFINITIONS') + len('-- END DEFINITIONS')]
if cblock != sblock + '\n\n' + oblock + '\n\n-- END DEFINITIONS':
    bad += 1; print('DEFINITIONS BLOCK OF Challenge.lean IS NOT Statement.lean (Parts I-II) + Statement4.lean (Octahedra), verbatim')
d1 = defs(sblock)
for f in sorted(os.listdir(lib)):
    if not f.endswith('.lean') or f in ('Statement.lean', 'Statement4.lean'):
        continue
    src = open(os.path.join(lib, f)).read()
    if re.search(r'^namespace (GoldbergRevisited\.)?Octahedra\b', src, re.M):
        bad += 1; print('namespace Octahedra ALSO OPENED IN', f)
    for n in d1:
        if re.search(r'^(?:noncomputable )?(?:def|abbrev) ' + re.escape(n) + r'\b', src, re.M):
            bad += 1; print('DEFINITION ALSO IN', f + ':', n)
print('theorems', len(tc), 'Parts I-II definitions', len(d1), 'Part IV definitions', len(defs(oblock)))
print('FINAL ok' if bad == 0 else 'FINAL FAIL (%d)' % bad)
