# EKP cell as a fair die (DICTO 7 Dec 2026)

Question (DICTO): can the Euclid–Kepler–Pacioli cell (#8) be a fair die? Fairness as in #35: every face subtends the same solid
angle 4π/N from the centre. Script `scripts/ekp_fair.py` (double precision, brentq), run on the compute host.

| line (EKP orientation, pyritohedral) | faces | fair at |
|---|---|---|
| CONTROL cube at 1 + octahedron |x|+|y|+|z| <= mu | 14 | mu = 1.756582135945 (matches fair_line.py co = Lucky 7 to all printed digits) |
| dodecahedron at 1 + cube faces at mu | 18 (12 + 6) | mu = 0.962978964170, spread 1e-16 |
| dodecahedron at 1 + octahedron faces at mu (normal distance) | 20 (12 + 8) | mu = 0.974154205934, spread 7e-16 |

Both EKP lines have exactly one fair member with all faces present on mu in [0.5, 3]. Status: FLOAT ONLY. Before any claim:
exact values (high precision + minimal polynomial, as fair_line.py does), face shapes, and a prior-art check (fair d18/d20 designs).
With Claude (Anthropic).
