"""Negative controls for FaceShare (paper #127, Proposition 3; with Claude (Anthropic)): each must FAIL."""
import subprocess, os
env = dict(os.environ, PATH=os.path.expanduser('~/.elan/bin') + ':' + os.environ['PATH'])
os.makedirs('negctl', exist_ok=True)
src = open('DictoStacking/FaceShare.lean').read()
MUT = [('wrong_share', 'shoe X_hH_0 / shoe V_hH = ((1 : ℚ) / 7) := by', 'shoe X_hH_0 / shoe V_hH = ((2 : ℚ) / 7) := by'),
       ('pentagon_in_triangle', 'theorem cert_c_tri_lo_sub : subCheck (faceH (-24) (15, 27, 27)) (faceH (-24) ((15, 27, 27) + (0, -12, -12)))',
        'theorem cert_c_tri_lo_sub : subCheck (faceH (-24) ((15, 27, 27) + (0, -12, -12))) (faceH (-24) (15, 27, 27))'),
       ('extra_vertex', 'def V_hHI : List Q2 := [', 'def V_hHI : List Q2 := [((9 : ℚ), (9 : ℚ)), '),
       ('partners_swapped', 'faceH (0) ((9, 9, 9) + (-6, -6, -18))) X_hH_0 = true', 'faceH (0) ((9, 9, 9) + (6, -6, -6))) X_hH_0 = true'),
       ('pentagon_as_triangle', 'V_hH.length = 5 := by', 'V_hH.length = 3 := by')]
ok = True
for name, a, b in [('positive', None, None)] + MUT:
    text = src if a is None else (src.replace(a, b) if src.count(a) == 1 else None)
    if text is None: print(name, 'pattern not unique'); ok = False; continue
    text = text.replace('module\n', '', 1).replace('public import', 'import').replace('@[expose] public section', '')
    open(f'negctl/{name}_face.lean', 'w').write(text)
    r = subprocess.run(['lake', 'env', 'lean', f'negctl/{name}_face.lean'], capture_output=True, text=True, env=env)
    errs = [l for l in (r.stdout + r.stderr).splitlines() if ': error' in l]
    print(f'PROGRESS {name}: exit {r.returncode}, {len(errs)} errors; first: {errs[0] if errs else "-"}')
    ok &= (r.returncode == 0 and not errs) if a is None else (r.returncode != 0 or bool(errs))
print('FINAL ok' if ok else 'FINAL FAIL')
