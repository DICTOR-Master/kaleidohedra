"""Negative controls for FaceWord (paper #127, Proposition 3 for every word; with Claude (Anthropic)): each must FAIL."""
import subprocess, os
env = dict(os.environ, PATH=os.path.expanduser('~/.elan/bin') + ':' + os.environ['PATH'])
os.makedirs('negctl', exist_ok=True)
src = open('DictoStacking/FaceWord.lean').read()
MUT = [('c_triangle_is_pentagon', 'theorem ref_c_lo : face3 (24 * dLo false) (baseLo false true) ⊆',
        'theorem ref_c_lo : face3 (24 * dLo false) (baseLo false true) ='),
       ('h_wrong_partner', '(baseLo true true + (10, -10, -10)) := by', '(baseLo true true + (6, -6, -6)) := by'),
       ('h_pentagon_whole', 'theorem ref_h_lo : face3 (24 * dLo true) (baseLo true true) = face3 (24 * dLo true) (baseLo true true + ',
        'theorem ref_h_lo : face3 (24 * dLo true) (baseLo true false) = face3 (24 * dLo true) (baseLo true false + '),
       ('top_partners_by_bottom_rule', '∃ v ∈ RB (letter w m) κ, faceIn', '∃ v ∈ RC (letter w m) κ, faceIn'),
       ('wrong_plane', '{p | p ∈ pieceSet w M t κ ∧ f2 p = 4 * m}', '{p | p ∈ pieceSet w M t κ ∧ f2 p = 4 * m - 4}')]
ok = True
for name, a, b in [('positive', None, None)] + MUT:
    text = src if a is None else (src.replace(a, b) if src.count(a) == 1 else None)
    if text is None: print(name, 'pattern not unique'); ok = False; continue
    text = text.replace('module\n', '', 1).replace('public import', 'import').replace('@[expose] public section', '')
    open(f'negctl/{name}_faceword.lean', 'w').write(text)
    r = subprocess.run(['lake', 'env', 'lean', f'negctl/{name}_faceword.lean'], capture_output=True, text=True, env=env)
    errs = [l for l in (r.stdout + r.stderr).splitlines() if ': error' in l]
    print(f'PROGRESS {name}: exit {r.returncode}, {len(errs)} errors; first: {errs[0] if errs else "-"}')
    ok &= (r.returncode == 0 and not errs) if a is None else (r.returncode != 0 or bool(errs))
print('FINAL ok' if ok else 'FINAL FAIL')
