"""Palomar entry for Part III (13 Dec 2026; with Claude (Anthropic)). Run in the Lean project root.
Inputs: /tmp/tb/deps.txt (module + name of every library definition the statements use, dependencies first; from deps.lean)
and /tmp/tb/sigs.txt (the library signatures, from sigs.lean). Writes:
  GoldbergRevisited/HeptaStatement.lean  verbatim copies of those definitions in namespace GoldbergRevisited.Heptahedra, each in
                                         its own section with the section variables in force at the original (so the
                                         arguments come out the same); imports only GoldbergRevisited.Statement
  Challenge.lean                         Mathlib only: the Statement block (Parts I-II, verbatim), the Heptahedra block
                                         (verbatim), -- END DEFINITIONS, the theorems with sorry
  Solution.lean                          the same theorems, each closed by the library theorem
  DefEqCheck.lean (test/)                @Heptahedra.X = @GoldbergRevisited.X := rfl for every copied definition
FINAL line conditional on every definition found and every signature present."""
import re, sys, pathlib

R = pathlib.Path('.')
deps = [l.split() for l in open('/tmp/tb/deps.txt') if l.startswith('GoldbergRevisited.')]
sigs = [l[4:].strip() for l in open('/tmp/tb/sigs.txt') if l.startswith('SIG ')]
SIMPLE = re.compile(r'(Fin \d+|Space|ℝ|ℕ|ℤ|[×→() ])+')
def top_groups(text):
    """binder groups at bracket depth 0 of a variable command: (opening bracket, inside)"""
    out, depth, start, op = [], 0, None, None
    for k, ch in enumerate(text):
        if ch in '({[':
            if depth == 0: start, op = k, ch
            depth += 1
        elif ch in ')}]':
            depth -= 1
            if depth == 0: out.append((op, text[start + 1:k], ch))
    return out
missing = []

def scan(mod):
    """per declaration name: (start line, end line, active variables) for every def/abbrev in the module"""
    lines = (R / 'GoldbergRevisited' / (mod + '.lean')).read_text().split('\n')
    frames = [[]]          # each frame: list of [name, kind, type]
    pending = None         # binder update for the next command only (variable (h) in)
    out = {}
    i = 0
    while i < len(lines):
        L = lines[i]
        s = L.strip()
        if s.startswith('/-') and '-/' not in s[2:]:
            while '-/' not in lines[i]:
                i += 1
            i += 1
            continue
        if re.match(r'^(section|namespace)\b', L):
            frames.append([list(v) for v in frames[-1]])
        elif re.match(r'^end\b', L) and len(frames) > 1:
            frames.pop()
        elif L.startswith('variable'):
            j = i + 1
            while j < len(lines) and lines[j].startswith(' '):
                j += 1
            text = ' '.join(x.strip() for x in lines[i:j])
            one_shot = text.rstrip().endswith(' in')
            groups = top_groups(text)
            upd = []
            for op, body, cl in groups:
                kind = {'(': '()', '{': '{}', '[': '[]'}[op]
                if ':' in body:
                    names, typ = body.split(':', 1)
                    typ = typ.strip()
                    if SIMPLE.fullmatch(typ) and not one_shot:
                        for n in names.split():
                            frames[-1] = [v for v in frames[-1] if v[0] != n] + [[n, kind, typ]]
                else:
                    for n in body.split():
                        upd.append((n, kind))
            if one_shot:
                pending = upd
            else:
                for n, k in upd:
                    for v in frames[-1]:
                        if v[0] == n: v[1] = k
            i = j
            continue
        m = re.match(r'^(@\[[^\]]*\]\s*)?(private\s+)?(noncomputable\s+)?(def|abbrev)\s+([^\s:({\[]+)', L)
        if m:
            name = m.group(5)
            st = i
            while st > 0 and re.match(r'^set_option .* in$', lines[st - 1]):
                st -= 1
            if st > 0 and lines[st - 1].rstrip().endswith('-/'):
                k = st - 1
                while not lines[k].lstrip().startswith('/--'):
                    k -= 1
                st = k
            j = i + 1
            while j < len(lines) and (lines[j] == '' or lines[j].startswith(' ')):
                if lines[j] == '' and (j + 1 >= len(lines) or not lines[j + 1].startswith(' ')):
                    break
                j += 1
            act = [list(v) for v in frames[-1]]
            if pending:
                for n, k in pending:
                    for v in act:
                        if v[0] == n: v[1] = k
            out[name] = (st, j, act, lines)
            pending = None
            i = j
            continue
        elif s and not L.startswith(' ') and not s.startswith('--') and not s.startswith('/-'):
            pending = None
        i += 1
    return out

cache = {}
blocks = []
for mod, full in deps:
    mod = mod.split('.', 1)[1]; name = full.split('.', 1)[1]
    if mod not in cache:
        cache[mod] = scan(mod)
    if name not in cache[mod]:
        missing.append((mod, name)); continue
    st, en, act, lines = cache[mod][name]
    src = '\n'.join(lines[st:en]).rstrip()
    var = ''
    if act:
        var = 'variable ' + ' '.join(('(' if k == '()' else '{' if k == '{}' else '[') + f'{n} : {t}' +
                                     (')' if k == '()' else '}' if k == '{}' else ']') for n, k, t in act) + '\n'
    blocks.append(f'section\n{var}{src}\n\nend')

defs_block = ('namespace Heptahedra\n\nopen Set MeasureTheory\nopen scoped Pointwise\n\n' + '\n\n'.join(blocks) +
              '\n\n-- END DEFINITIONS')
HDOC = '''/-!
# Goldberg Revisited, Part III: the heptahedra (statement definitions)

Verbatim copies, in the namespace `GoldbergRevisited.Heptahedra`, of the library definitions that the statements of the
Part III theorems use: Goldberg's heptahedra, each the convex hull of its corners or the part of a parent solid cut off by
planes, with their free parameters, and the helpers they are built from. Each copy stands in its own section with the
section variables in force at the original, so its arguments are the same. `test/DefEqCheck.lean` checks that every copy
is definitionally equal to the original. With Claude (Anthropic).
-/'''
(R / 'GoldbergRevisited' / 'HeptaStatement.lean').write_text(
    'module\n\npublic import GoldbergRevisited.Statement\n\n@[expose] public section\n\n' + HDOC +
    '\n\nnamespace GoldbergRevisited\n\n' + defs_block + '\n\nend Heptahedra\n\nend GoldbergRevisited\n')

stmt = (R / 'GoldbergRevisited' / 'Statement.lean').read_text()
sblock = stmt[stmt.index('namespace GoldbergRevisited'):stmt.rindex('end GoldbergRevisited')].rstrip()
thm_c, thm_s = [], []
for sg in sigs:
    nm = sg.split()[0]
    short = nm.split('.', 1)[1]
    rest = sg[len(nm):]
    head = f'theorem {short}{rest}'
    thm_c.append(f'{head} := by\n  sorry')
    thm_s.append(f'{head} := by\n  apply _root_.GoldbergRevisited.{short} <;> assumption')
CDOC = open('/tmp/tb/challenge_doc.txt').read().rstrip() if pathlib.Path('/tmp/tb/challenge_doc.txt').exists() else '/-! Part III -/'
(R / 'Challenge.lean').write_text('module\n\npublic import Mathlib\n\n@[expose] public section\n\n' + CDOC + '\n\n' + sblock +
    '\n\n' + defs_block + '\n\n' + '\n\n'.join(thm_c) + '\n\nend Heptahedra\n\nend GoldbergRevisited\n')
mods = sorted({d[0] for d in deps} | set(l.split()[1] for l in open('/tmp/tb/deps.lean') if l.startswith('import ')))
imports = '\n'.join(f'public import {m}' for m in ['GoldbergRevisited.HeptaStatement'] + [m for m in mods if m != 'GoldbergRevisited.HeptaStatement'])
(R / 'Solution.lean').write_text('module\n\npublic import Mathlib\n' + imports + '\n\n@[expose] public section\n\n' +
    CDOC.replace('(statements)', '(proved)') + '\n\nnamespace GoldbergRevisited\n\nopen Set\n\nnamespace Heptahedra\n\n' +
    '\n\n'.join(thm_s) + '\n\nend Heptahedra\n\nend GoldbergRevisited\n')
names = [full.split('.', 1)[1] for mod, full in deps if (mod.split('.', 1)[1], full.split('.', 1)[1]) not in missing]
(R / 'test').mkdir(exist_ok=True)
(R / 'test' / 'DefEqCheck.lean').write_text('import GoldbergRevisited.HeptaStatement\n' + imports.replace('public import', 'import') +
    '\n\nnamespace GoldbergRevisited\n\n' + '\n'.join(f'example : @Heptahedra.{n} = @GoldbergRevisited.{n} := rfl' for n in names) +
    '\n\nend GoldbergRevisited\n')
print('definitions', len(blocks), 'missing', missing, 'theorems', len(sigs))
print('FINAL ok' if not missing and len(sigs) == 54 else 'FINAL incomplete')
