# OEIS working page: largest set of ±1 vectors with pairwise dot product -1 (14 Dec 2026)

Status: DATA SUPPLIED, DICTO WRITES THE FIELDS. Queue: wait for a free slot (at most 3 open; A403319 is next in line).

## 1. The sequence (supplied, checked)
- Working name: largest number of vectors of length n with entries ±1 whose pairwise dot products are all -1.
  The same thing in other words: the largest set of diagonals of the n-cube (from its centre) that point to the corners of a
  regular simplex centred at the cube's centre; or the largest set of binary words of length n, pairwise at Hamming distance
  exactly (n+1)/2.
- Home: TO-pyrochlore study, 14 Dec 2026 (diamond nodes through the cube's body diagonals); no DOI yet.
- DATA (n = 1..87; 279 characters with ", "):
  2, 1, 4, 1, 2, 1, 8, 1, 2, 1, 12, 1, 2, 1, 16, 1, 2, 1, 20, 1, 2, 1, 24, 1, 2, 1, 28, 1, 2, 1, 32, 1, 2, 1, 36, 1, 2, 1, 40, 1, 2, 1, 44, 1, 2, 1, 48, 1, 2, 1, 52, 1, 2, 1, 56, 1, 2, 1, 60, 1, 2, 1, 64, 1, 2, 1, 68, 1, 2, 1, 72, 1, 2, 1, 76, 1, 2, 1, 80, 1, 2, 1, 84, 1, 2, 1, 88
- OFFSET: 1
- b-file: n = 1..663 (b_diag.txt), from the formula below; 663 is the last n whose Hadamard order n+1 is known for certain
  (every multiple of 4 below 668 is known; 668 is the smallest open order).

## 2. Facts for the fields (DICTO writes the sentences)
FORMULA facts (each proved):
- a(n) = 1 for even n: the dot product of two ±1 vectors has the parity of n, so it is never -1 (Lean: no_dot_neg_one_even).
- a(n) = 2 for n = 4k+1: the distance (n+1)/2 is odd, and three binary words can never be pairwise at odd distance (the three
  distances always add to an even number). Two vectors work, e.g. all ones and one with (n+1)/2 entries -1. (Lean: dimension 5,
  no_simplex_dim5, for six vectors; the parity argument covers three.)
- a(n) = n+1 for n = 4k+3 exactly when a Hadamard matrix of order n+1 exists (rows of a normalised Hadamard matrix without its
  all-ones column; and n+1 is the most possible: the dot-product (Gram) matrix (n+1)I - J of m such vectors has eigenvalue n+1-m, which must
  not be negative, so m <= n+1).
  Known for every n below 667; for all n by the Hadamard conjecture.
- Equivalent: for n = 4k+3, a(n) = n+1 iff A124505(n) > 0.
EXAMPLE facts:
- n = 3: (1,1,1), (1,-1,-1), (-1,1,-1), (-1,-1,1): the two alternating corners of the cube form a regular tetrahedron; a(3) = 4.
- n = 5: (1,1,1,1,1) and (1,-1,-1,-1,1) (dot -1); no third vector exists; a(5) = 2.
- n = 7: rows of the Sylvester Hadamard matrix of order 8 without the all-ones column; a(7) = 8.
PROG (run and checked):
- Python, formula (valid for n < 667): def a(n): return 1 if n % 2 == 0 else (2 if n % 4 == 1 else n + 1)
- Python, brute force (exhaustive, checked n = 1..9 against the formula: all agree): diag_seq.py (study folder).
REFERENCES (each checked at the source, 14 Dec):
- J. J. Sylvester, Thoughts on inverse orthogonal matrices, simultaneous sign-successions, and tessellated pavements in two or
  more colours, Phil. Mag. 34 (1867), 461-475.
- J. Hadamard, Résolution d'une question relative aux déterminants, Bull. Sci. Math. (2) 17 (1893), 240-246.
- R. E. A. C. Paley, On orthogonal matrices, J. Math. Phys. 12 (1933), 311-320, doi:10.1002/sapm1933121311.
- I. J. Schoenberg, Regular simplices and quadratic forms, J. London Math. Soc. 12 (1937), 48-55, doi:10.1112/jlms/s1-12.45.48.
- F. J. MacWilliams and N. J. A. Sloane, The Theory of Error-Correcting Codes, North-Holland, 1977 (Hadamard codes).
- K. J. Horadam, Hadamard Matrices and Their Applications, Princeton University Press, 2007 (ISBN 9780691119212); open orders
  668, 716, 892 (764 settled: D. Z. Djokovic, Hadamard matrices of order 764 exist, arXiv:math/0703312).
- H. Kharaghani and B. Tayfeh-Rezaie, A Hadamard matrix of order 428, J. Combin. Des. 13 (2005), 435-440 (after it, 668 is the
  smallest order with no known Hadamard matrix).
LINKS: DICTO, paper #137 (TO-pyrochlore; the 28-honeycomb table and the n-dimensional body-diagonal section), Zenodo, DICTO DOI: to add at release (DICTO 14 Dec: link our paper).
  Wikipedia, Hadamard matrix (https://en.wikipedia.org/wiki/Hadamard_matrix).
CROSSREFS (checked to exist and fit): A124505 (regular n-simplices inscribed in the n-cube; nonzero only for n = 4k+3),
  A108973 (its nonzero terms), A005864 (coding function A(n,4)).
KEYWORD suggestions: nonn, easy (closed form from classical results).
CREDIT note for the comments: every case follows from classical results (parity; Hadamard and Sylvester; Schoenberg's link
  between regular simplices in the cube and Hadamard matrices); the entry tabulates them, it claims no new theorem.

## 3. Model entries to follow
- A124505 (same objects, simple entry): look at the NAME and the single COMMENT.
  %N Number of regular n-dimensional simplices that can be inscribed on the vertices of an n-dimensional hypercube.
  %S 1,1,0,2,0,0,0,480,0,0,0,10321920,0,0,0,64561751654400,...
  %C Inscribing a k-simplex on the vertices of a k-cube is only possible when k is congruent to 3 mod 4 (excluding the trivial
     cases of k=0,1).
  %H Andrew Weimholt, Further comments (/A108973/a108973.txt)
  %Y See A108973 for another version.
  %K nonn   %A _Andrew Weimholt_, Dec 20 2006
- A108973 (the nonzero terms of A124505): look at how the n = 4k+3 indexing is named.
  %N Number of regular (4n+3)-dimensional simplices that can be inscribed on the vertices of a (4n+3)-dimensional hypercube.
  %S 2,480,10321920,64561751654400,...   %Y See A124505 for another version.   %K nonn   %A _Andrew Weimholt_, Jul 27 2005
- A005864 (coding function A(n,4), edited May 2026): look at REFERENCES (MacWilliams and Sloane cited with page) and CROSSREFS.
  %N The coding-theoretic function A(n,4).
  %D Conway and Sloane, Sphere Packings, Lattices and Groups, p. 248; MacWilliams and Sloane, The Theory of Error-Correcting
     Codes, 1978, p. 674; Sloane and Plouffe, The Encyclopedia of Integer Sequences, 1995.
  %Y Cf. A005865, A005866; A001839, A001843, A169763.   %K nonn,hard,nice,more   %A _N. J. A. Sloane_

## 4. DICTO's entry
15 Dec 2026, final as verified: Name 'Maximum number of vertices of the n-cube {-1,1}^n whose pairwise dot products are all -1.'; Data n = 1..114; Offset 1; Comment 'n = 4k+1: two such corners lie at Hamming distance (n+1)/2, which is odd; three corners cannot all be at an odd distance, because their three distances add up to an even number; two corners always work; a(n) = 2. n = 4k+3: the rows of a normalised Hadamard matrix of order n+1, without its all-ones column, give n+1 such corners, the corners of a regular simplex centred at the cube's centre; n+1 is the most possible.'; References Horadam 2007, MacWilliams-Sloane 1977; Links Djokovic arXiv, Schoenberg 1937; Formula option 1; Example a(3) = 4; Program Python; Crossrefs Cf. A005864, A108973, A124505; Keywords nonn,easy.

## 5. Verification
15 Dec 2026: every field verified (data and program run against the formula; facts as section 2).

## 6. Status
15 Dec 2026: worksheet published https://claude.ai/artifact/L6GGLL3kBeC8Bn9nRxsavN (DICTO: this one next).
14 Dec 2026: DICTO "yes, but we need to get good references"; data and references supplied; waiting for a queue slot.
STANDING (DICTO 14 Dec): a new, infinite sequence whose every term is explained: 1 for even n (parity, all n),
  2 for n = 4k+1 (odd distance, all n), n+1 for n = 4k+3 (Hadamard; certain to n = 663; beyond, exactly the Hadamard
  conjecture: the first open term is a(667)). Distinct from A124505 (a count of simplices): this is the maximum.

## 7. Q and A (justification for editors; facts for DICTO, 14 Dec)
Q1 Not just A124505? No: A124505 counts simplices of full size (0 when none); this is the LARGEST set in every n (2 for
   n = 4k+1 where A124505 is 0). They agree only on when the maximum reaches n+1.
Q2 Why 1 for even n? Dot product of two ±1 vectors has the parity of n; even n: never -1. All n; Lean.
Q3 Why 2 for n = 4k+1? Required distance (n+1)/2 is odd; the three distances among any three binary words sum to an even
   number, so not all odd; two words always work. All n.
Q4 Why n+1 for n = 4k+3, never more? Normalised Hadamard rows without the all-ones column give n+1; the Gram matrix
   (n+1)I - J of m vectors has eigenvalue n+1-m >= 0, so m <= n+1.
Q5 Infinite, known? Defined for every n; exact for even n and n = 4k+1; for 4k+3 certain to n = 663 (all Hadamard orders
   below 668 known); first open term a(667) = 668 iff a Hadamard matrix of order 668 exists.
Q6 Checked how? Exhaustive search n = 1..9 agrees; parity law and the 5D impossibility proved in Lean.
Q7 New vs classical? Classical (credited): parity, Hadamard matrices (Sylvester, Hadamard, Paley), Schoenberg 1937. New: the
   sequence (the maximum in every n), absent from OEIS; its origin: diamond nodes along the cube's body diagonals.
