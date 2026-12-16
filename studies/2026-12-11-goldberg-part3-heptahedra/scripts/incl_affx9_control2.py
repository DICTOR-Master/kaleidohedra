"""Control of the CONSTRAINT path of incl_affine_xcheck2.py (the path type 9 uses), 17 Dec 2026, with Claude (Anthropic). The planted
type-9 control over Q(sqrt 28921) was too slow (killed). Instead: type 10 (exact normal form P10(t), incl_7II_inverse.form) written in
the constraint layout of type 9: target parameters (u, v), target P10(u), constraint G = v - u. The path must find the recorded 7-VI
type-10 lean at T = 1/sqrt3 (labellings (0,3), (1,2)), as the direct type-10 check did. FINAL ok only then."""
import sys, sympy as sp
sys.argv = ['x', '6', '9']
src = open('incl_affine_xcheck2.py').read()
src = src.replace("P9, G9 = type9()", "import incl_7II_inverse as INV\nP10, _sl, _ex = INV.form(10)\nP9 = [sp.sympify(z).subs(INV.t, u) for z in P10]; G9 = v - u")
src = src.replace("print(f'FINAL ok (7-{fam_no}, types {types})')", "print('FINAL ok (constraint-path control: 7-VI type-10 lean found)' if HIT else 'FINAL FAIL (constraint path missed the planted lean)')")
src = src.replace("        print(f'7-{fam_no} type {Tt} lab {lab}: {msg}{len(Tc)} candidate members; '", "        HIT = HIT or any('AFFINE IMAGE (a lean) at T = 0.5773' in x for x in verdicts)\n        print(f'7-{fam_no} type {Tt} lab {lab}: {msg}{len(Tc)} candidate members; '")
src = src.replace("for Tt in types:", "HIT = False\nfor Tt in types:", 1)
exec(src)
