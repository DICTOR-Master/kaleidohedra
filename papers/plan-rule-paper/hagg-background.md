# Gunnar Hägg and the +/− notation: background notes (18 Dec 2026)

Collected from free web sources by a research agent (DICTO "2 y", 18 Dec). Facts marked (one source) were found in one place
only; nothing here goes into the paper until checked against the source itself.

## The man
- Gunnar Hägg, born 14 Dec 1903, Stockholm; died 28 May 1986, Uppsala (en/sv Wikipedia; IUCr page).
- Studied chemistry in Stockholm from 1922. Fil. dr and docent at Stockholms högskola in 1929. Thesis: X-ray studies of the binary systems of
  iron with N, P, As, Sb, Bi. Advisor Arne Westgren (one source).
- Spent 1926 in London with F. G. Donnan as a Ramsay Fellow (one source); lecturer in Stockholm, at Jena from 1930 (one source).
- Professor of general and inorganic chemistry, Uppsala, 1937–1969.
- Worked on X-ray structures of transition-metal nitrides, borides, carbides and hydrides, and built X-ray cameras and calculating machines.
  Wrote the Swedish standard textbooks Kemisk reaktionslära (1940) and Allmän och oorganisk kemi (1963; English 1969). Arne Magnéli was his
  student.
- Academies: Uppsala 1940, Royal Swedish Academy of Sciences 1942, Lund 1943, IVA 1957. Nobel Committee for Chemistry from 1965
  (chairman in 1976, one source).
- Obituary: A. Magnéli, "Gunnar Hägg, 1903–1986", J. Appl. Cryst. 20 (1987) 1–2, doi:10.1107/S0021889887087247. Profile: Oesper,
  J. Chem. Educ. 28 (1951) 484, doi:10.1021/ed028p484.

## His two contributions that bear his name
- Hägg's rule (interstitial compounds, 1931): Z. physik. Chem. B12 (1931) 33–56. This is why "Hägg's rule" would be ambiguous.
- The +/− notation (1943): Ark. Kem. Mineral. Geol. 16B (1943) 1–6 (title not confirmed). '+' for a cyclic move (A→B, B→C, C→A),
  '−' for an anticyclic one. The 1984 IUCr nomenclature report (Acta Cryst. A40, 399–404) says: "+ and - in Hägg's (1943)
  symbolism, which in turn is simplified to the short-hand form of Zhdanov's (1945) symbolism". Today it is called "Hägg notation",
  "Hägg code", or the Nabarro–Frank code (△/▽).
- Related notations: Zhdanov (1945; references differ between sources: C. R. Acad. Sci. URSS 48, 40–43, or Zhdanov & Minervina
  48, 182–184), Ramsdell (1947, Am. Mineral. 32, 64–82), Jagodzinski h/c (1949, Acta Cryst. 2, 201–207). International Tables Vol. C §9.2
  sets these side by side.

## Prior art on shell counts (for Section 7)
- Conway & Sloane, Low-dimensional lattices VII (1997), doi:10.1098/rspa.1997.0126: bounds 10n²+2 ≤ S(n) ≤ ⌊21n²/2⌋+2 for
  close-packed stackings. No Hägg/Zhdanov symbols.
- O'Keeffe, Z. Kristallogr. 196 (1991) 21–37 and 210 (1995) 905–908.
- NEW to check: A. E. Madison, Phys. Solid State 41 (1999) 160–163: coordination sequences of nonequivalent SiC-polytype sites
  computed from theta series (this may be the Springer Θ-series paper already noted).
- No paper was found that writes shell counts as a function of the Hägg or Zhdanov symbols.

## Independent work (checked 18 Dec 2026)
- Ryu Keonwoo, github aircloud09/a403005 @945b256 (created 18 Dec 2026 04:53Z): general formula for every diamond-type stacking
  and every atom, 4 a(n) = 12n^2 - 3(L^2 + R^2) + 8 - w(L)^2 - w(-R)^2 (L = floor(n/2), R = ceil(n/2), w the integer lift of the
  stacking letters = partial Hägg sums); proves the A403005 recurrence (n >= 11) and the A403291, A403317, A403318 formulas. Builds
  here (job ryu-lean, FINAL ok): Diamond.coordination, A403005, A403291, A403317, A403318 use only propext, Classical.choice,
  Quot.sound. He credits James Baker for the sequences and conjectures and the 6H note saiarung27/oeis-a403066 (Zenodo, 14 Dec
  2026) for the method. Our Hägg sum rule was proved and publicly committed 16 Dec 2026 (k-research 49ca31216). To cite as the
  first public proof of those formulas (DICTO 18 Dec "1 a"); our corollary derives them from Theorem 1.
- 20 Dec 2026: Ryu's statements checked against the live OEIS formula lines (fetched 20 Dec): A403005 recurrence for n >= 11
  (lags 8, 9, 10) exactly; A403291, A403317, A403318: HasGF f P num = coefficients of (1-x)^2 (1-x^(2P)) sum f(n) x^n, numerators
  identical to the OEIS empirical g.f.s (P = 6: denominator (1-x)^2 (1-x^12); P = 8: (1-x)^2 (1-x^16)); each theorem also fixes the
  first 51-52 terms to the OEIS data, so the network model is anchored to the published counts.
