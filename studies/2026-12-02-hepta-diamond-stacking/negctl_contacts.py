"""Negative controls for Proposition 4 (a) in Lean (ContactRef, ContactTen; paper #127; with Claude (Anthropic)).
Each control changes ONE statement in a copy and compiles it with the same proofs; each must FAIL. Positive: unchanged copies compile.
Run in the Lean project folder on the compute host -> FINAL ok / FINAL FAIL."""
import subprocess, os
env = dict(os.environ, PATH=os.path.expanduser('~/.elan/bin') + ':' + os.environ['PATH'])
os.makedirs('negctl', exist_ok=True)
def run(name, src, a=None, b=None):
    text = open(src).read()
    if a is not None:
        assert text.count(a) == 1, (name, text.count(a)); text = text.replace(a, b)
    text = text.replace('module\n', '', 1).replace('public import', 'import').replace('@[expose] public section', '')
    path = f'negctl/{name}.lean'; open(path, 'w').write(text)
    r = subprocess.run(['lake', 'env', 'lean', path], capture_output=True, text=True, env=env)
    errs = [l for l in (r.stdout + r.stderr).splitlines() if ': error' in l]
    return r.returncode, errs
ok = True
for name, src in (('pos_ContactTen', 'DictoStacking/ContactTen.lean'),):
    c, e = run(name, src); print(f'PROGRESS {name}: exit {c}, {len(e)} errors'); ok &= c == 0 and not e
MUT = [
  ('nine_contacts', 'DictoStacking/ContactTen.lean', '∃ L : List P, L.length = 10 ∧', '∃ L : List P, L.length = 9 ∧'),
  ('six_in_layer', 'DictoStacking/ContactTen.lean', '(RA b κ).Nodup ∧ (RA b κ).length = 7 ∧', '(RA b κ).Nodup ∧ (RA b κ).length = 6 ∧'),
  ('h_like_c', 'DictoStacking/ContactTen.lean', '| true, false => touch_h_lo_H | true, true => touch_h_lo_HI',
   '| true, false => touch_c_lo_H | true, true => touch_c_lo_HI'),
]
# a non-touching neighbour declared touching: the first non-touch candidate of in_H joins its touch list
ref = open('DictoStacking/ContactRef.lean').read()
i = ref.index('def touch_in_H : List Z3 := [') + len('def touch_in_H : List Z3 := [')
MUT.append(('false_touch', 'DictoStacking/ContactRef.lean', 'def touch_in_H : List Z3 := [', 'def touch_in_H : List Z3 := [(-18, -18, 6), '))
for name, src, a, b in MUT:
    c, e = run(name, src, a, b); print(f'PROGRESS {name}: exit {c}, {len(e)} errors; first: {e[0] if e else "-"}')
    if c == 0 and not e: ok = False; print(f'  {name} COMPILED (control failed)')
print('FINAL ok' if ok else 'FINAL FAIL')
