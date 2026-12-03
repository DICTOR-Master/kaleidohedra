"""Negative controls for DictoStacking.Compose (paper #127, Theorem 2 (b), (c) for every word).

Each control changes ONE statement (or the axis condition) in a copy of Compose.lean and compiles the copy with the same
proofs; every control must FAIL. The unchanged copy is compiled too and must pass (positive control).
Run in the Lean project folder on the compute host: python3 negctl_compose.py  -> FINAL ok / FINAL FAIL."""
import subprocess, os, sys

SRC = 'DictoStacking/Compose.lean'
src = open(SRC).read()

MUT = {
    'letters_swapped': ('(letter w m = true → sq (a - b) = 25 / 3 ∨ sq (a - b) = 49 / 3) ∧\n'
                        '    (letter w m = false → sq (a - b) = 11 ∨ sq (a - b) = 19)',
                        '(letter w m = true → sq (a - b) = 11 ∨ sq (a - b) = 19) ∧\n'
                        '    (letter w m = false → sq (a - b) = 25 / 3 ∨ sq (a - b) = 49 / 3)'),
    'five_bonds': ('∃ L : List P, L.length = 4 ∧', '∃ L : List P, L.length = 5 ∧'),
    'window_always_h': ('∃ e, inTh e ∧ win (letter w m) e ∧ x = frame w M m e) ∧',
                        '∃ e, inTh e ∧ win true e ∧ x = frame w M m e) ∧'),
    'corner_unpaired': ('(t\'\', κ\'\') = (t, κ) ∨ (t\'\', κ\'\') = (t\', κ\')', '(t\'\', κ\'\') = (t, κ)'),
    'hexagon_of_four': ('(facingR (verts w M t κ) (ptw w M t κ 0) (ptw w M t\' κ\' 0)).length = 6 ∧',
                        '(facingR (verts w M t κ) (ptw w M t κ 0) (ptw w M t\' κ\' 0)).length = 4 ∧'),
    'inside_eclipsed': ('    sq (a - b) = 11 ∨ sq (a - b) = 19 := by\n  obtain ⟨t, ht, κ, rfl⟩ := hx',
                        '    sq (a - b) = 25 / 3 ∨ sq (a - b) = 49 / 3 := by\n  obtain ⟨t, ht, κ, rfl⟩ := hx'),
    'axis_not_a_bond': ('isH p ∧ sv p = 24 * (n : ℤ) - 9 ∧ M n = unscale (p + (3, -3, -3))',
                        'isHI p ∧ sv p = 24 * (n : ℤ) - 15 ∧ M n = unscale (p + (3, -3, -3))'),
}

os.makedirs('negctl', exist_ok=True)
env = dict(os.environ, PATH=os.path.expanduser('~/.elan/bin') + ':' + os.environ['PATH'])

def run(name, text):
    path = f'negctl/{name}.lean'
    open(path, 'w').write(text.replace('module\n', '', 1).replace('public import', 'import').replace('@[expose] public section', ''))
    r = subprocess.run(['lake', 'env', 'lean', path], capture_output=True, text=True, env=env)
    errs = [l for l in (r.stdout + r.stderr).splitlines() if ': error' in l]
    return r.returncode, errs

ok = True
n = len(MUT) + 1
code, errs = run('positive_unchanged', src)
print(f'PROGRESS 1/{n} positive_unchanged: exit {code}, {len(errs)} errors')
if code != 0 or errs:
    ok = False; print('  POSITIVE CONTROL FAILED:', errs[:5])
for i, (name, (a, b)) in enumerate(MUT.items(), 2):
    if src.count(a) != 1:
        ok = False; print(f'  {name}: pattern found {src.count(a)} times (must be 1)'); continue
    code, errs = run(name, src.replace(a, b))
    print(f'PROGRESS {i}/{n} {name}: exit {code}, {len(errs)} errors; first: {errs[0] if errs else "-"}')
    if code == 0 and not errs:
        ok = False; print(f'  {name}: the changed statement COMPILED (control failed)')
print('FINAL ok' if ok else 'FINAL FAIL')
