# Inclined prisms on Goldberg's pentagons 2-9 against all fifteen tiling types (15 Dec 2026)

Question (Part III open point): for which tilts does the squeezed base M P (M = R(-phi) diag(1, lam) R(phi), 0 < lam < 1) of an
inclined prism 7-II ... 7-IX become one of the fifteen convex pentagon types that tile (Wikipedia's list, complete by Rao 2017),
so that the inclined prism fills space by columns?

Method: incl_all15.py; 15 random members per Goldberg type, 36 starts in (phi, lam), all ten labellings, least squares on the
Wikipedia conditions (wres), hits kept at residual < 1e-10 with a convex result. FLOAT SURVEY, not a proof.

Controls: every member of types 3-9 found again as its own type unsqueezed (lam = 1); type 2 finds its glide-axis squeezes.
The first run failed the control on type 8: incl_pilot's res(8) labels the sides differently and generated pentagons of no tiling
type. The rerun takes type-8 members from the Lean family t8A..t8E (goldberg7VIII_fillsSpace), which is Wikipedia's type 8;
control ok. (The 13 Dec survey also used res(8): its type-8 line is superseded by this rerun.)

Result: type 2, all 15 members: tilted squeezes of type 2 only, one direction phi per member and a range of lam (the glide-axis
family). Types 3, 4, 5, 6, 7, 8, 9 (105 members): no tilted squeeze of any of the fifteen types.

Log: incl_all15_2026-12-15.log (types 2-9 first run; type 8 rerun appended).
