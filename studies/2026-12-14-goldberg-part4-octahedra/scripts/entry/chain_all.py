# Goldberg Revisited Part IV (DICTO, with Claude (Anthropic); method of the Part III entry): cap how many modules Lake builds at once, so the entry builds
# within Palomar's default runner (16 cores, 28 GiB). Every library module is put in a lane; each module imports the module
# before it in its lane (earlier in a topological order of the imports, so no cycle), so at most LANES modules build together.
# The HEAVY modules (peak 6 GB or more, measured 14 Dec 2026; the Part IV joins measured 23 Dec 2026 at 6-7.5 GB, and the larger Part IV modules added) share one lane, one at a time. Imports only: no statement or
# proof changes. Replaces scripts/chain_parts.py (its lane imports are removed). Idempotent. Usage: python3 scripts/chain_all.py [LIGHT_LANES]
import os, re, sys
LIGHT = int(sys.argv[1]) if len(sys.argv) > 1 else 4
lib = 'GoldbergRevisited'; TAG = '-- lane import (scripts/chain_all.py)'; OLD = '-- lane import (scripts/chain_parts.py)'
HEAVY = ['Hepta7XXI', 'Penta5VII', 'Hepta7XXXIV', 'Hepta7IX', 'Hepta7XXIII', 'Penta5VI0', 'Hepta7XXXII', 'Hepta7III', 'Hepta7XXX',
         'Penta5V', 'Hepta7XXII', 'Hepta7XXIX',
         'P4Gable', 'P4HexPrisms', 'P4Join21', 'P4Join21i', 'P4Trap12V', 'P4Tod', 'P4CJ8I', 'P4CJ8XXIIa', 'P4CJ8XXII', 'P4CJ8XXIIia',
         'P4CJ8XXIIi', 'P4CJ8XXIIIa', 'P4CJ8XXIII', 'P4CJ8XXIIIia', 'P4CJ8XXIIIi']
mods = sorted(f[:-5] for f in os.listdir(lib) if f.endswith('.lean'))
src = {}
for m in mods:
    s = open(os.path.join(lib, m + '.lean')).read()
    s = re.sub(r'\npublic import [^\n]+  (' + re.escape(TAG) + '|' + re.escape(OLD) + ')', '', s)
    src[m] = s
deps = {m: set(re.findall(rf'^(?:public )?import {lib}\.(\w+)', src[m], re.M)) & set(mods) for m in mods}
order, seen = [], set()
def visit(m, stack=()):
    if m in seen: return
    assert m not in stack, f'cycle at {m}'
    for d in sorted(deps[m]): visit(d, stack + (m,))
    seen.add(m); order.append(m)
for m in mods: visit(m)
assert all(h in mods for h in HEAVY)
lanes = [[] for _ in range(LIGHT + 1)]; k = 0
for m in order:
    if m in HEAVY: lanes[0].append(m)
    else: lanes[1 + k % LIGHT].append(m); k += 1
# Part IV: some library modules declare the same names (P4Bee and Hepta7XIII, HeptaHalf and HexaClam, Hepta7XIV and HexaCube) and
# were never imported together; a lane import that would bring two such modules into one import closure is skipped.
CLASH = [('P4Bee', 'Hepta7XIII'), ('P4Bee', 'Hepta7XIIIT'), ('HeptaHalf', 'HexaClam'), ('Hepta7XIV', 'HexaCube')]
def closure(m, memo={}):
    if m not in memo:
        c = {m}
        for d in deps[m]: c |= closure(d)
        memo[m] = c
    return memo[m]
added = 0; skipped = 0
for lane in lanes:
    prev = None
    for b in lane:
        a = prev; prev = b
        if a is None or a in deps[b]: continue
        deps[b] = deps[b] | {a}; closure.__defaults__[0].clear()
        if any(x in closure(m) and y in closure(m) for m in mods for x, y in CLASH):
            deps[b] = deps[b] - {a}; closure.__defaults__[0].clear(); skipped += 1; continue
        lines = src[b].split('\n'); i = max(j for j, l in enumerate(lines) if re.match(r'(public )?import ', l))
        lines.insert(i + 1, f'public import {lib}.{a}  {TAG}'); src[b] = '\n'.join(lines); added += 1
        deps[b] = deps[b] | {a}; closure.__defaults__[0].clear()
closure.__defaults__[0].clear()
bad = [(m, x, y) for m in mods for x, y in CLASH if x in closure(m) and y in closure(m)]
assert not bad, ('a lane import brings clashing modules together', bad[:5])
for m in mods: open(os.path.join(lib, m + '.lean'), 'w').write(src[m])
print(len(mods), 'modules;', LIGHT, 'light lanes + 1 heavy lane of', len(lanes[0]), '; lane imports added', added, '; skipped (name clash)', skipped,
      '; longest light lane', max(len(l) for l in lanes[1:]))
