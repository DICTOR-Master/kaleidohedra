"""Negative controls for TwoSided (paper #127, two-sided words; with Claude (Anthropic)): each changed copy must FAIL to compile,
the unchanged copy must compile."""
import subprocess, os
env = dict(os.environ, PATH=os.path.expanduser('~/.elan/bin') + ':' + os.environ['PATH'])
os.makedirs('negctl', exist_ok=True)
src = open('DictoStacking/TwoSided.lean').read()
MUT = [('below_turned_not_inverse', '(turnEquiv (M (-(n : ℤ)))).symm.trans (gDn w M n)', '(turnEquiv (M (-(n : ℤ)))).trans (gDn w M n)'),
       ('below_letter_off_by_one', '| n + 1 => if w (-(n : ℤ)) then', '| n + 1 => if w (-(n : ℤ) - 1) then'),
       ('window_letters_shifted', 'def uK (w : ℤ → Bool) (K : ℕ) (n : ℕ) : Bool := w ((n : ℤ) - K)',
        'def uK (w : ℤ → Bool) (K : ℕ) (n : ℕ) : Bool := w ((n : ℤ) - K + 1)'),
       ('window_too_small', 'def Kof (j : ℤ) : ℕ := (5 - j).toNat', 'def Kof (j : ℤ) : ℕ := (1 - j).toNat'),
       ('across_letters_swapped', '(w m = true → sq (a - b) = 25 / 3 ∨ sq (a - b) = 49 / 3) ∧',
        '(w m = false → sq (a - b) = 25 / 3 ∨ sq (a - b) = 49 / 3) ∧'),
       ('own_c_side_swapped', '(if x.1.2 then w (idx x.1.1 - 2) else w (idx x.1.1 + 1)) = true) := by',
        '(if x.1.2 then w (idx x.1.1 + 1) else w (idx x.1.1 - 2)) = true) := by'),
       ('prop3_whole_at_c', 'theorem prop3_h2 (w : ℤ → Bool) (M : ℤ → P) (hM : axesOK2 w M) (m : ℤ) (hm : w m = true)',
        'theorem prop3_h2 (w : ℤ → Bool) (M : ℤ → P) (hM : axesOK2 w M) (m : ℤ) (hm : w m = false)')]
ok = True
for name, a, b in [('positive', None, None)] + MUT:
    text = src if a is None else (src.replace(a, b) if src.count(a) == 1 else None)
    if text is None: print(name, 'pattern not unique'); ok = False; continue
    text = text.replace('module\n', '', 1).replace('public import', 'import').replace('@[expose] public section', '')
    open(f'negctl/{name}_twosided.lean', 'w').write(text)
    r = subprocess.run(['lake', 'env', 'lean', f'negctl/{name}_twosided.lean'], capture_output=True, text=True, env=env)
    errs = [l for l in (r.stdout + r.stderr).splitlines() if ': error' in l]
    print(f'PROGRESS {name}: exit {r.returncode}, {len(errs)} errors; first: {errs[0] if errs else "-"}')
    ok &= (r.returncode == 0 and not errs) if a is None else (r.returncode != 0 or bool(errs))
print('FINAL ok' if ok else 'FINAL FAIL')
