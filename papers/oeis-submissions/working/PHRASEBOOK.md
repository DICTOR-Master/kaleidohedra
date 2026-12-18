# Phrasebook: the wording of DICTO's approved OEIS entries (fetched live 18 Dec 2026)

Source for the worksheet options in every field, Comments included (DICTO 18 Dec 2026). Each option on a worksheet names
the entry its wording follows. His own approved entries come first; other approved entries (model entries) second.
Facts are filled in only from checked data. Refresh this file before each worksheet (fmt=text, by A-number).

## A400949
```
%N A400949 Number of closed non-backtracking walks of length 2n (cyclically non-backtracking, i.e., tailless) starting and ending at a fixed atom of the diamond network.
%C A400949 A walk v_0, v_1, ..., v_{2n} = v_0 along bonds is non-backtracking if v_{i+1} != v_{i-1} for all i, including v_1 != v_{2n-1}. a(n) = (1/|V|) trace(B^(2n)) for the Hashimoto (non-backtracking edge) matrix B of the diamond network; walks of odd length do not exist since the network is bipartite.
%C A400949 a(1) = a(2) = 0 because the shortest cycles of diamond are its six-rings.
%C A400949 The same numbers hold at every atom of lonsdaleite (hexagonal diamond, 2H) and of the tetrahedral network of every close-packed stacking (polytypes 4H, 6H, 9R, ..., periodic or not), although their coordination sequences differ (e.g., A008253, A008264): this is DICTO's Loop Equality, found in #74 for lengths 6 to 34 on five stackings and proved for all lengths in #102 (Theorem 1). The corresponding statement for all closed walks (A002895) is due to Nagle (1966, ice) and Thorpe (1972, periodic polytypes).
%D A400949 H. Bass, The Ihara-Selberg zeta function of a tree lattice, Internat. J. Math. 3 (1992), 717-797.
%D A400949 J. F. Nagle, Lattice statistics of hydrogen bonded crystals. I. The residual entropy of ice, J. Math. Phys. 7 (1966), 1484-1491.
%H A400949 DICTO, <a href="https://doi.org/10.5281/zenodo.23730421">Spin Ice and Kagome Magnets on Every Stacking</a>, Zenodo (2026). See Section 3.
%H A400949 DICTO, <a href="https://doi.org/10.5281/zenodo.24037664">Every Site Hears the Same: the Loop Equality Is a Theorem</a>, Zenodo (2026).
%H A400949 DICTO, <a href="https://doi.org/10.5281/zenodo.23731359">HexOct: The Hexagonality Law, with the Window Law, the Rule of Halves & the Swap Rule</a>, Zenodo (2026). See Chapter 13.
%H A400949 M. F. Thorpe, <a href="https://doi.org/10.1063/1.1665973">Random walks in polytype structures</a>, J. Math. Phys. 13 (1972), 294-299.
%F A400949 Sum_{n>=1} a(n)*x^n/n = -2*log((1-x)*(1+3*x)) + Sum_{k>=1} A002895(k)*(x/(1+3*x)^2)^k/k (Ihara-Bass formula for a 4-regular net).
%F A400949 G.f.: 2*x/(1-x) - 6*x/(1+3*x) + ((1-3*x)/(1+3*x))*(D(x/(1+3*x)^2) - 1), where D(x) = Sum_{k>=0} A002895(k)*x^k.
%e A400949 a(3) = 24: each atom of diamond lies on 12 six-rings, and each can be walked round in 2 directions.
%Y A400949 Cf. A002895 (all closed walks), A002899, A008253, A008264.
%K A400949 nonn,walk
```

## A402231
```
%N A402231 Number of closed non-backtracking walks of length n starting and ending at a fixed vertex of the face-centered cubic lattice.
%C A402231 The same numbers hold at every sphere of the hexagonal close packing and of every close-packed stacking (dhcp, ..., periodic or not); the corresponding statement for all closed walks (A002899) is Thorpe (1972) for periodic stackings.
%D A402231 M. F. Thorpe, Random walks in polytype structures, J. Math. Phys. 13 (1972), 294-299.
%H A402231 DICTO, <a href="https://doi.org/10.5281/zenodo.24037664">Every Site Hears the Same: the Loop Equality Is a Theorem</a>, Zenodo (2026), Corollary 3.
%F A402231 G.f.: 10*x^2/(1-x^2) - 22*x^2/(1+11*x^2) + ((1-11*x^2)/(1+11*x^2))*(F(x/(1+11*x^2)) - 1), where F(x) is the g.f. for A002899 (Ihara-Bass formula for a 12-regular net).
%e A402231 a(3) = 48: each vertex lies on 24 triangles (the 24 edges of its cuboctahedron of neighbors), walked in 2 directions.
%Y A402231 Cf. A002899, A002895, A400949 (diamond analog), A293237.
%K A402231 nonn,walk
```

## A402191
```
%N A402191 Number of distinct hyperplanes through the center of the (n-1)-dimensional permutohedron that are spanned by its ridges (faces of codimension 2).
%C A402191 The permutohedron of order n is the convex hull of the n! permutations of (1, 2, ..., n); it has dimension n-1. Its ridges correspond to the ordered set partitions of {1, ..., n} into three blocks, so there are A001117(n) of them. Each ridge together with the center spans a hyperplane; a(n) counts the distinct hyperplanes obtained.
%C A402191 A ridge whose blocks have sizes (a, b, c) with a != c spans a hyperplane shared only with the reversed partition; ridges with a = c give hyperplanes with a two-valued normal, counted by T(n) in the formula.
%D A402191 G. M. Ziegler, Lectures on Polytopes, Springer, Graduate Texts in Mathematics 152, 1995, Example 0.10.
%H A402191 DICTO, <a href="https://doi.org/10.5281/zenodo.24121177">DICTO 1:2 Truncated Octahedron: The 4D Vacuus of the Permutohedron</a>, Zenodo (2026), Theorem 3.
%F A402191 a(n) = Sum_{a,b,c >= 1, a+b+c = n, a < c} n!/(a!*b!*c!) + T(n), where T(n) = 2^(n-1) - 1 for n odd and T(n) = 2^(n-2) - 1 for n even.
%e A402191 a(3) = 3: the hexagon's 6 vertices lie on its 3 long diagonals.
%e A402191 a(4) = 15: the truncated octahedron has 36 edges; 3 planes through its center contain 4 edges each and 12 planes contain 2 edges each, and 3*4 + 12*2 = 36.
%Y A402191 Cf. A001117 (number of ridges), A002426, A400949.
%K A402191 nonn
```

## A401429
```
%N A401429 Layer positions A, B, C = 0, 1, 2 of the close-packed stacking whose cubic and hexagonal layers follow the Fibonacci word, starting A, B.
%C A401429 A hexagonal (h) layer is such when two neighbors have the same position, otherwise it is cubic (c) (Jagodzinski); here layer n is h exactly when A003849(n) = 1, therefore these types follow the Fibonacci word c -> ch, h -> c; every step is +1 or -1 mod 3, a cubic layer repeats a step, a hexagonal layer reverses it. First layer A and first step forward, (the other selections permute 0,1,2). Hexagonal layers never touch and their share is 1/phi^2 (#69); the first 16 terms, ABACBCACBABCACBC, are #69's 16-layer approximant.
%H A401429 DICTO, <a href="https://doi.org/10.5281/zenodo.23721038">The Hexagonality Law and the Fibonacci Stacking</a>, Zenodo (2026).
%F A401429 a(n) = (2*Sum_{k=2..n+1} A085002(k) - n) mod 3, i.e., the step from layer k to layer k+1 is 2*A085002(k+2) - 1.
%e A401429 Layers 0..8 are A, B, A, C, B, C, A, C, B; layer types from layer 1 on: h, c, c, h, c, h, c, c (the Fibonacci word).
%Y A401429 Cf. A000201, A003849, A005614, A085002.
%K A401429 nonn,easy
```

## A403003
```
%N A403003 Decimal expansion of 2/(3*(2^(1/3) - 1)).
%C A403003 A unit cube with four alternate corners cut off at depth 2^(-1/3) (A270714) along the edges (Samson #51, The Delian Bond). In accordance with the Star Cores core rule its initial core is a truncated tetrahedron, and each and every later core is the same shape mirrored and scaled down. The long side of each hexagon (of that truncated tetrahedron) divided by the side of each triangle is this constant. A cut at depth a gives the ratio 2a/(3(1 - a)); a = 2^(-1/3) gives 2/(3(2^(1/3) - 1)).
%H A403003 DICTO, <a href="https://doi.org/10.5281/zenodo.23606828">The Delian Bond: Samson, Delilah and the Octet Between Kepler's Rhombic Dodecahedron and the Cube</a>, Zenodo (2026).
%H A403003 DICTO, <a href="https://github.com/DICTOR-Master/kaleidohedra/blob/faac610fe43c79e5057e6517d054dce9a47439c5/studies/2026-11-27-protocol-vacuus-solids/README.md">Samson's fixed shape: exact derivation</a>, study notes, GitHub (2026).
%H A403003 DICTO, <a href="https://doi.org/10.5281/zenodo.23782577">The Truncated Icosahedron Star (TI Star)</a>, Zenodo (2026).
%H A403003 <a href="/index/Al#algebraic_03">Index entries for algebraic numbers, degree 3</a>.
%F A403003 Equals 2/(3*(2^(1/3) - 1)) = (2/3)*(1 + 2^(1/3) + 2^(2/3)).
%F A403003 Real root of 27*x^3 - 54*x^2 - 36*x - 8 = 0.
%e A403003 2.564881401242048426345944164367024407307829861734241...
%Y A403003 Cf. A002580, A005480, A270714.
%K A403003 nonn,cons,easy,new
```

## A403005
```
%N A403005 Coordination sequence for the atoms of the hexagonal layers of the 4H (ABAC) stacking of the tetrahedral (diamond-type) network.
%C A403005 The network: close-packed bilayers stacked ABAC repeated, each atom bonded to the atom straight above or below it in its bilayer and to three atoms of the neighboring bilayer. The atoms of the A bilayers have the lonsdaleite sequence A008264. The closed walks (A002895) and closed non-backtracking walks (A400949) at these atoms are those of diamond, at every length (see the DICTO link, Theorem 1).
%H A403005 DICTO, <a href="https://doi.org/10.5281/zenodo.24037664">Every Site Hears the Same: the Loop Equality Is a Theorem</a>, Zenodo (2026).
%F A403005 Empirical: a(n) = 2*a(n-1) - a(n-2) + a(n-8) - 2*a(n-9) + a(n-10) for n >= 11.
%e A403005 a(5) = 66, between diamond (64) and lonsdaleite (67).
%Y A403005 Cf. A002895, A008253, A008264, A400949.
%K A403005 nonn,easy,new
```

## A403066
```
%N A403066 Coordination sequence for the atoms of the hexagonal layers of the 6H (ABCACB) stacking of the tetrahedral (diamond-type) network.
%C A403066 The network: close-packed bilayers stacked ABCACB repeated, each atom bonded to the atom straight above or below it in its bilayer and to three atoms of the neighboring bilayer. The closed walks (A002895) and closed non-backtracking walks (A400949) at these atoms are those of diamond, at every length (see the DICTO link, Theorem 1).
%H A403066 DICTO, <a href="https://doi.org/10.5281/zenodo.24037664">Every Site Hears the Same: the Loop Equality Is a Theorem</a>, Zenodo (2026).
%F A403066 Empirical: a(n) = 2*a(n-1) - a(n-2) + a(n-12) - 2*a(n-13) + a(n-14) for n >= 15.
%e A403066 a(7) = 127: diamond has 124, lonsdaleite and the hexagonal atoms of 4H have 130.
%Y A403066 Cf. A008253 (diamond, 3C), A008264 (lonsdaleite, 2H), A403005 (hexagonal atoms of 4H), A002895, A400949.
%K A403066 nonn,easy,new
```

## A403291
```
%N A403291 Coordination sequence for the cubic-layer atoms of the 6H (ABCACB) stacking of diamond that are bonded to a hexagonal layer.
%C A403291 In the 6H polytype of diamond (6H-SiC network, stacking ABCACB) each cubic bilayer lies next to one hexagonal bilayer. This is the coordination sequence of the cubic atoms whose three interlayer bonds go to that hexagonal bilayer; the other cubic atoms of the same bilayer, bonded to the other cubic bilayer, have a different coordination sequence.
%D A403291 M. O'Keeffe, Topological and geometrical characterization of sites in silicon carbide polytypes, Chemistry of Materials 3 (1991), 332-335.
%H A403291 DICTO, <a href="https://doi.org/10.5281/zenodo.23730421">Spin Ice and Kagome Magnets on Every Stacking</a>, Zenodo (2026).
%F A403291 Empirical g.f.: (1 + 2*x + 5*x^2 + 5*x^3 + 5*x^4 + 5*x^5 + 7*x^6 + 3*x^7 + 7*x^8 + 5*x^9 + 5*x^10 + 5*x^11 + 5*x^12 + 2*x^13 + x^14)/((1-x)^2*(1-x^12)).
%e A403291 a(4) = 43, between diamond's 42 and lonsdaleite's 44.
%Y A403291 Cf. A002895, A008253, A008264, A400949, A403005, A403066.
%K A403291 nonn,easy,new
```

## A401417
```
%N A401417 Coordination sequence for the cubic-layer atoms of the 6H (ABCACB) stacking of diamond that are bonded to the other cubic layer.
%C A401417 In the 6H polytype of diamond (6H-SiC network, stacking ABCACB) each cubic bilayer lies next to one hexagonal bilayer. This is the coordination sequence of the cubic atoms whose three interlayer bonds go to the other cubic bilayer; the other cubic atoms of the same bilayer, bonded to the hexagonal bilayer, have the coordination sequence A403291.
%D A401417 M. O'Keeffe, Topological and geometrical characterization of sites in silicon carbide polytypes, Chemistry of Materials 3 (1991), 332-335.
%H A401417 DICTO, <a href="https://doi.org/10.5281/zenodo.23730421">Spin Ice and Kagome Magnets on Every Stacking</a>, Zenodo (2026).
%F A401417 Empirical g.f.: (1 + 2*x + 5*x^2 + 4*x^3 + 7*x^4 + 5*x^5 + 5*x^6 + 5*x^7 + 5*x^8 + 5*x^9 + 7*x^10 + 4*x^11 + 5*x^12 + 2*x^13 + x^14)/((1-x)^2*(1-x^12)).
%e A401417 a(3) = 24 as in diamond, while the other cubic atoms of the same bilayer have a(3) = 25.
%Y A401417 Cf. A002895, A008253, A008264, A400949, A403005, A403066, A403291.
%K A401417 nonn,easy,new
```

## A403317
```
%N A403317 Coordination sequence for the hexagonal-layer atoms of the 8H (ABACBABC) stacking of diamond.
%C A403317 In the 8H polytype of diamond (8H-SiC network, stacking ABACBABC, Zhdanov symbol (44)) the bilayers run h c c c. This is the coordination sequence of the atoms of the hexagonal bilayers; the other atom classes of 8H are A403318, A403319, and the atoms of the middle cubic bilayers, whose sequence agrees with A403005 for n <= 200. Terms checked to n = 200 by two independent methods.
%D A403317 M. O'Keeffe, Topological and geometrical characterization of sites in silicon carbide polytypes, Chemistry of Materials 3 (1991), 332-335.
%H A403317 DICTO, <a href="https://doi.org/10.5281/zenodo.23730421">Spin Ice and Kagome Magnets on Every Stacking</a>, Zenodo (2026).
%F A403317 Empirical g.f.: (1 + 2*x + 5*x^2 + 4*x^3 + 6*x^4 + 4*x^5 + 6*x^6 + 4*x^7 + 6*x^8 + 8*x^9 + 6*x^10 + 4*x^11 + 6*x^12 + 4*x^13 + 6*x^14 + 4*x^15 + 5*x^16 + 2*x^17 + x^18)/((1-x)^2*(1-x^16)).
%e A403317 a(9) = 208, while diamond has 204.
%Y A403317 Cf. A002895, A008253, A008264, A400949, A403005, A403066, A403291, A401417, A403318, A403319.
%K A403317 nonn,easy,new
```

## A403318
```
%N A403318 Coordination sequence for the cubic-layer atoms of the 8H (ABACBABC) stacking of diamond that lie next to a hexagonal layer and are bonded to it.
%C A403318 In the 8H polytype of diamond (8H-SiC network, stacking ABACBABC, Zhdanov symbol (44)) the bilayers run h c c c. This is the coordination sequence of the cubic atoms next to a hexagonal bilayer that have their three interlayer bonds to that bilayer; the other atom classes of 8H are A403317, A403319, A403320.
%D A403318 M. O'Keeffe, Topological and geometrical characterization of sites in silicon carbide polytypes, Chemistry of Materials 3 (1991), 332-335.
%H A403318 DICTO, <a href="https://doi.org/10.5281/zenodo.23730421">Spin Ice and Kagome Magnets on Every Stacking</a>, Zenodo (2026).
%F A403318 Empirical g.f.: (1 + 2*x + 5*x^2 + 5*x^3 + 5*x^4 + 5*x^5 + 5*x^6 + 5*x^7 + 8*x^8 + 2*x^9 + 8*x^10 + 5*x^11 + 5*x^12 + 5*x^13 + 5*x^14 + 5*x^15 + 5*x^16 + 2*x^17 + x^18)/((1-x)^2*(1-x^16)).
%e A403318 a(3) = 25, while every other atom of 8H has a(3) = 24.
%Y A403318 Cf. A002895, A008253, A008264, A400949, A403005, A403066, A403291, A401417, A403317, A403319, A403320.
%K A403318 nonn,easy,new
```

## Model entries by other authors (approved)
### A008264
```
%N A008264 Coordination sequence for tridymite, lonsdaleite, and wurtzite.
%C A008264 Empirically also the coordination sequence of every atom of the cubic bilayers of the 4H polytype (stacking ABAC, the network of 4H-SiC with all atoms alike); checked for n <= 100. - _James Baker_, Nov 16 2026
%F A008264 a(4*m+k) = 42*m^2 + 21*k*m + [ 2, 4, 12, 25 ], 0 <= k < 4 (_N. J. A. Sloane_).
%F A008264 a(n) = 1 + (42*n^2 + (1 + (-1)^n)*(3 + 2*(-1)^((n - 1)*n/2)) + 6)/16 for n > 0, a(0) = 1. - _Bruno Berselli_, Jul 24 2013
%F A008264 G.f.: (1 + 2*x + 5*x^2 + 5*x^3 + 5*x^4 + 2*x^5 + x^6)/((1 - x)^3*(1 + x + x^2 + x^3)). - _Bruno Berselli_, Jul 24 2013
%Y A008264 Cf. A008524 for 4-D analog, A008253 for diamond.
%Y A008264 Cf. A217511 for theta series.
%K A008264 nonn,easy,nice
%A A008264 _Ralf W. Grosse-Kunstleve_
```
### A400064
```
%N A400064 Number of n-step closed walks on the pyrochlore network.
%C A400064 Pyrochlore networks are three-dimensional crystal lattices made of tetrahedra that share corners on a face centered cubic grid (fcc). The pyrochlore network is the line graph of the diamond network, which is why the Domb numbers appear in the formula.
%F A400064 a(n) = ((-2)^n + Sum_{k=0..floor(n/2)} binomial(n,2*k)*2^(n-2*k)*A002895(k))/2.
%F A400064 G.f.: (1/(1+2*x) + D(x^2/(1-2*x)^2)/(1-2*x))/2, where D(x) = Sum_{k>=0} A002895(k)*x^k.
%e A400064 or n = 2, there are 6 closed walks, one for each of the 6 neighbors of the site.
%e A400064 For n = 3, there are 12 closed walks: the site lies on 6 triangles, and each triangle can be walked in either of 2 directions.
%Y A400064 Cf. A002895, A002899, A338672, A400949, A402231.
%K A400064 nonn,walk
%A A400064 _James Baker_, Nov 24 2026
```
### A400069
```
%N A400069 Number of closed non-backtracking walks of length n (cyclically non-backtracking, i.e., tailless) starting and ending at a fixed site of the pyrochlore network.
%C A400069 Closed tailless walks on the pyrochlore network that never step straight back, not even across the start.
%F A400069 Sum_{n>=1} a(n)*x^n/n = -2*log(1-x^2) - (1/2)*log(1+6*x^2+25*x^4) + Sum_{k>=1} A002895(k)*(x/(1-2*x+5*x^2))^(2*k)/(4*k) (Ihara-Bass formula for a 6-regular net).
%e A400069 a(3) = 12: the site lies on 6 triangles, and each triangle can be walked in 2 directions.
%e A400069 a(4) = 12: the site lies on 2 tetrahedra, each with 3 four-cycles through the site, and each four-cycle can be walked in 2 directions.
%Y A400069 Cf. A002895, A400949, A402231.
%K A400069 nonn,walk
%A A400069 _James Baker_, Nov 24 2026
```
