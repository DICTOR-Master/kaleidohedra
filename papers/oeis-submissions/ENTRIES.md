# OEIS submissions prepared for DICTO (7 November 2026; updated 8 November)

Update 8 November: DICTO's OEIS account is approved, and #102 is released (DICTO DOI 10.5281/zenodo.24037664), so its DOI is now in entries 1 and 7 and in the A002895/A002899 comments. All entries are ready to submit, entry 1 first.

Nothing has been submitted. DICTO submits these himself from his own OEIS account.

## How to submit

1. Register: done. DICTO registered as James Baker (approved 8 November); the %A lines carry "_James Baker_".
2. Log in, then open oeis.org/Submit.html ("Contribute a new sequence"). The form has one box per field below (%N name, data, %O offset, %C comments, %D references, %H links, %F formulas, %e example, %p/%o programs, %Y cross-references, %K keywords). Paste the text after the tag, without the "%X A??????" prefix.
3. Submit ONE entry first (recommended: entry 1). The draft gets its A-number at once; the editors then comment on the draft's page.
4. Answer the editors on the draft page ("Discussion"), and edit the draft there; do not resubmit a changed copy.
5. When entry 1 is approved, submit the next one, replacing the placeholder A?????? numbers in %Y and %C by the real A-numbers.
6. The comments on existing entries (section C) are added with "edit" on that entry's page; each also goes through the editors.
7. New contributors should keep only a few drafts open at a time; one at a time is safest.
8. Links (%H) must be stable: use the Zenodo DOIs; entry 1 and the comments on A002895/A002899 should wait until #102 is released and has its DOI.
9. The editors may shorten names, ask for a PARI/Mathematica program, or move text between fields; that is normal.
10. Each program below runs in python3 in under one second and prints exactly the data shown.
11. Learned on A400949 (editors J. Yuen, M. Marcus, R. C. Lyons, 9 Nov 2026): a work goes in REFERENCES or in LINKS, never both
    (if it has a DOI/URL, LINKS only); references in alphabetical order of first author; no notes about our own process
    (no "this program was run on ...", no "the sheet pointed to ..."); no stray characters at the end of the name.
    Apply these to entries 2-7 before each is submitted.
12. Learned on A402191 (editor M. Marcus, Nov 2026): worked examples ("a(4) = 15: ...") go in EXAMPLE (%e), never in COMMENTS (%C).
15. ORDER inside fields (learned on A008264, 16 Nov 2026): LINKS: the 'Table of n, a(n)' line first, then alphabetical by first author's surname (organisations by their name), and 'Index entries for ...' lines always LAST (place 'DICTO' in alphabetical position, not at the end); REFERENCES: alphabetical by first author; COMMENTS: chronological (new ones at the end). Copy pages must say exactly WHERE each line goes (after which existing line), after reading the live entry.
14. MAX 3 OPEN (DICTO 18 Nov 2026: "Stay at 3, as it gets a bit confusing who and what are being responded to as only 3-4 different editors so far"; OEIS allows new contributors 7, edit-heavy ones 3). ONE IN, ONE OUT, LIKE FOR LIKE (DICTO 16 Nov 2026): when a COMMENT is approved (or closed), send the next comment; when a SEQUENCE is approved (or closed), send the next sequence; never more in review than now; with three in review now (A402191, A402231, the A008264 comment), the next goes in only after one of them comes out.
0. OEIS AI POLICY (read 16 Nov 2026, https://oeis.org/wiki/Use_of_AI_for_OEIS_Submissions): PROHIBITED: AI-generated full text of comments; pasting AI-generated text into the Pink Boxes (replies to editors); AI programs the submitter does not understand; AI listed as author; bulk/serial AI submissions. REQUIRED: the human author checks name, terms, formulas (provably correct), programs (produce the terms), comments (accurate, clear). SO: DICTO writes comments and editor replies in his own words; Claude only checks facts/terms/format, lists what must be said, and explains each program line by line. Style Sheet (https://oeis.org/wiki/Style_Sheet) read the same day: Data about 260 characters (no padding beyond ~3 lines), ASCII only, signatures ' - ~~~~' on added lines and '# ~~~~' in programs, Links order (b-file first, Index entries last, rest by surname), Example shows 1-3 simple cases, Crossrefs 'Cf.' comma-space, comments chronological.
0c. WORKSHEETS RESUMED (DICTO 18 Dec 2026): every field of a worksheet, COMMENTS included, has numbered ready-to-paste options built from the wording of DICTO's own approved entries first and other approved entries second (working/PHRASEBOOK.md, refreshed live before each worksheet); each option names the entry whose wording it follows; DICTO picks, mixes or writes his own. "OEIS editors are now sending out AI reviewed and generated comments themselves. So the important aspect is accuracy and following rules as stated generally": every fact checked against the data, rules 1-15, the Style Sheet, PROVE BEFORE POSTING. The worksheet layout is the 24 Nov standard (form order, REQUIRED/OPTIONAL tags, background box not for pasting, his own box, model entries at the bottom). PINK BOXES stay his alone (rule 0b).
0b. WHO WRITES WHAT (DICTO 17 Nov 2026, settled): FORMULA-LIKE FIELDS (name, example, crossrefs, keywords, formula and program format): Claude gives TWO alternative wordings; DICTO picks one, mixes them or writes his own. COMMENTS: Claude gives a plain everyday-words note (facts + sources, deliberately not OEIS phrasing) and 2-3 human-written OEIS entries as style models; DICTO writes the comment. PINK BOXES (editor replies): DICTO only, in his own words (he addresses the editor by forename); Claude confirms facts on request, writes nothing. Claude then checks DICTO's text for facts only (terms, offsets, references).
13. BEFORE giving DICTO any OEIS text (16 Nov 2026, after A402231): start from the prepared entry in THIS file, never from raw data; run the checklist: rules 1-12; terms recomputed two independent ways; EVERY cited work opened and checked to CONTAIN the claim it supports (not only that the link resolves; A008264 comment, 16 Nov: the Spin Ice paper was linked but has no coordination sequences, link removed); program prints exactly the data; every A-number real (no A??????) or explained; OEIS searched for the terms; then one copy page, fields in form order.

Order suggested: 1, 2, 3, 4, 5, 6, then the comments, then 7 (optional).

All terms below were recomputed on 7 November 2026: `studies/2026-11-07-oeis-candidates/oeis_checks.py` rerun (output identical to `data-oeis-terms.txt`, FINAL ok); the coordination sequences extended to n = 100 by breadth-first search on all atoms of one period; and every program printed in this file was run as written and compared term by term with the data lines.

---

STATUS 2 Dec 2026 (later): Entry 3 (6H hexagonal atoms) SUBMITTED as A403066, DICTO's text (checked field by field: data = terms two ways, program prints the data, #102 link for the walks, Theorem 1). OPEN NOW (3, the limit): A403005 (4H), A403003 (Samson), A403066 (6H h). Next sequence only when one comes out.

STATUS 2 Dec 2026 (DICTO): Entry 6, the Fibonacci stacking, PUBLISHED as A401429. One sequence place free (like for like, rule 14): next in the queue goes in.

STATUS 1 Dec 2026 (DICTO): 4H DATA cut by the OEIS editor to the first 52 terms (281 chars with spaces; ours was 58 terms, 317 with spaces). Samson (A403003) DATA is 313 chars with spaces, so it may be cut the same way. RULE: DATA with ", " <= 280 chars. Samson's constant SUBMITTED 1 Dec as A403003 (proposed). A400064 (pyrochlore closed walks, Sweep 1) and A400069 (pyrochlore closed tailless walks, Sweep 2) APPROVED. Two sequence places free (like for like): 1. Samson's constant (Entry 9), DICTO's text as verified 27 Nov (digits and three links rechecked 1 Dec); 2. Entry 2, 4H: DICTO's text VERIFIED 1 Dec (working/entry2-4H-dicto.txt), to submit. Still open: Entry 6 Fibonacci stacking.

STATUS 24 Nov 2026 (DICTO): A400949, A402231 and A402191 APPROVED. A008264 comment PUBLISHED (DICTO 25 Nov). OPEN NOW (3, the limit): Entry 6 Fibonacci stacking (submitted 25 Nov, A-number pending); pyrochlore closed walks (Sweep 1) and pyrochlore closed tailless walks (Sweep 2 = A400069; editor R. C. Lyons: stray tilde in Python, fixed by DICTO 25 Nov), both PROPOSED, awaiting editors. One place free; the next COMMENT may go in (like for like, rule 14).

## QUEUE (DICTO 18 Nov 2026: "Queue all possible sequences"; MAX 3 OPEN, one in one out, rule 14)

The order in which items go in as places free up. Sources: this file, and the sweep in studies/2026-11-18-oeis-sweep/README.md (terms computed two independent ways, FINAL ok; OEIS searched 18 Nov: not found).

Sequences:
1. Entry 2: 4H hexagonal-layer coordination sequence. READY.
2. Sweep 1: closed walks per site of the pyrochlore (spin-ice) network, n = 0..40, from #102 Corollary 2. READY. Exact formula in the Domb numbers: a(n) = 1/2 Sum C(n,i) 2^(n-i) D(i) + 1/2 (-2)^n. The pyrochlore network is the line graph of diamond; the formula is not printed in #102.
3. Sweep 2: closed tailless walks per pyrochlore site, n = 1..40, from #102 Corollary 2. READY. Completes the set with A400949 (diamond) and A402231 (fcc).
4. Entries 3, 4, 5: 6H sites. READY. Sent one at a time, never in bulk (rule 0).
5. Entry 6: the Fibonacci stacking word. READY.
6. Entry 8: the cot(2*Pi/7) constant (Lucky 7). Waits for the die's published home.
6b. Entry 9 (SUBMITTED 1 Dec 2026 as A403003): Samson's fixed-shape ratio 2/(3*(2^(1/3) - 1)) = 2.5648814012... (DICTO 27 Nov: "yes according to agreed in house pattern and in accordance with oeis rules"). PREPARED: worksheet working/samson-constant.html (build_ws_samson.py). Digits two ways to 140 places, cubic 27x^3 - 54x^2 - 36x - 8 irreducible (sympy), Python program prints the Data line exactly; OEIS searched 27 Nov (also 1+cbrt2+cbrt4 and cbrt2+cbrt4): not found. Exact derivation: studies/2026-11-27-protocol-vacuus-solids/scripts/samson_exact.py. WAITS FOR: a free place (rule 14) and a released paper printing the derivation (rule 13; home to be chosen by DICTO). No PARI line: not run here.
    DICTO's entry VERIFIED 27 Nov (three rounds). His text is kept as written in working/samson-constant-dicto.txt (full stop after the last Comments sentence added, as agreed); FINAL text verified 27 Nov with three links (all three opened and checked); OEIS refused 27 Nov: "too many active edits" (the account limit is 3 open). Submit unchanged as soon as one of the three is approved.
7. DICTO'S CALL: sweep 3, the mode counts of the Poincare dodecahedral space (Queens book ch. 9 Thm 3). Classical mathematics (Aurich-Lustig-Steiner, Ikeda); DICTO's part is the check.
8. DICTO'S CALL: sweep 4, the slope of the great triangles of Kulaichev's Sri Yantra (#103 Thm 10). He dropped the yantra region sequence on 17 Nov.
9. NEEDS A HOME FIRST: sweep 5 (stackings by period and number of hexagonal layers; check McLarnan/Iglesias first) and sweep 6 (the 19-design station, which is only in a draft).

Candidates waiting for a home paper (DICTO 24 Nov): the type-B Vacuus count (5^n - 2*3^n + 1)/2 (not in OEIS), plus any genuinely new Resonus/Vacuus sequences found by studies/2026-11-24-resonus-sequences; they go in only after the Vacuus and Resonus paper is released. Entry 2 (4H) and Sweep 1 (pyrochlore) go first (working pages in working/).

After the Loop Equality Lean paper (DICTO 28 Nov: "after paper an extra link on several or all entries in OEIS"):
one %H line per entry ONLY where the paper states and proves (or formally checks) something about THAT sequence (rule 13), sent one at
a time within the 3-active limit, like for like. Qualify if printed: A400949, A402231 (formal proof of the per-site equality), A002895,
A002899 (with the planned comments), A038515 (polygon law, l = 18 formal), the pyrochlore entries, A288457 / A288461 / A293237 (only if
the corollary is printed). NOT on entries the paper only asks about (Q1-Q7: A001394 etc.): a question is not content for that entry.

Others' results that close gaps but are not in the OEIS (DICTO 28 Nov: "who are they, what does their work concern, how does it relate
to our open gaps"; checked 28 Nov):
- C. P. Herrero, Structural characterization of ice polymorphs from self-avoiding walks, Chem. Phys. 439 (2014), arXiv:1402.5036
  (abstract read): self-avoiding walk counts C_n for eight ice networks to n = 27. Ice Ih's network is lonsdaleite's; ice Ic's is
  diamond's (A001394, which does not cite Herrero). OEIS has NO entry for self-avoiding walks on lonsdaleite / ice Ih (searched).
  Relation: #102 (open walks differ between stackings from n = 15; polygons from 18, Thm 5). Possible new entry, credited to Herrero,
  terms from his table (paper to be opened).
- J. S. Joyce (diamond Green function as K(k+)K(k-)) and A. J. Guttmann, Lattice Green functions in all dimensions, J. Phys. A 43
  (2010), arXiv:1004.1435 (snippet read): closed forms for the diamond lattice Green function, hence its return/escape probability.
  OEIS has fcc A293237 and bcc A293238 but NO diamond escape probability. Relation: the Loop Equality makes that constant the same for
  every atom of every stacking (lonsdaleite included). Value to be taken from the sources, not from a snippet (an unverified
  12 Gamma(1/3)^6/(2^(4/3) pi^4) appeared in a search result).
- M. F. Thorpe, Random walks in polytype structures, J. Math. Phys. 13 (1972): closed walks equal on periodic polytypes; not
  mentioned in A002895 / A002899 (our planned comments add it, with #102 for every stacking).
- To check before naming as closing a gap: O'Keeffe 1991 (polytype coordination sequences: may already give our entries 2-5);
  McLarnan, Z. Kristallogr. 155 (1981) 269-291 (polytype counts: may give sweep 5 by hexagonal layers).
- No literature found yet for closed walks on the pyrochlore network (our sweeps 1-2).

Comments found 28 Nov 2026 (DICTO: "the loop equality theorem... how many more OEIS sequences does this apply to?"; OEIS searched 28 Nov):
- A288457 (Chebyshev coefficients of the density of states of diamond) and A288461 (the same for fcc): their own %C says the
  coefficients are fixed by the closed-walk counts W_k at the site, so by the Loop Equality they are the same at every atom of every
  stacking (A288457) and every sphere of every close-packed stacking, hcp included (A288461).
- A293237 (escape probability of a random walk on fcc): the return probability is 1 - 1/sum W_k/12^k, so it is the same for every
  sphere of every close-packed stacking.
  All three are one-line consequences NOT printed in #102: rule 13 needs them printed first (#102 next version, a corollary).
- NOT covered (do not comment): A038515 (polygons differ from length 18, #102 Thm 5: a separate comment), A001394 and other open
  self-avoiding walks (differ from length 15, Herrero), coordination sequences and theta series (differ), A338672 kagome (2D).
- Lead, outside the plan: no OEIS entry for the escape probability of the diamond lattice (fcc A293237 and bcc A293238 exist); the value
  is classical (not ours); check the literature before any entry.
- A038515 (diamond polygons, #102 Thm 5). READY once the factor of 2 in #102's wording is checked.
- A008651, with sweep 3.
- A402191: its three-valued part, after approval.
- A015448 and A033887: need a proof and a prior-art check.
- A011957 and A011768: with sweep 5.

## A. New entries

### Entry 1. Closed non-backtracking walks per atom of diamond: SUBMITTED 8 November as A400949 (proposed)

```
%I A??????
%S A?????? 0,0,24,48,480,3432,25704,194256,1509072,11820000,93722376,750276792,6056400480,
%T A?????? 49241424120,402912569544,3315331754256,27416593190640,227742362372496,
%U A?????? 1899436965599880,15899758239277008,133535586308211888,1124913591689189016,9502705513658774712
%N A?????? Number of closed non-backtracking walks of length 2n (cyclically non-backtracking, i.e., tailless) starting and ending at a fixed atom of the diamond network.
%C A?????? A walk v_0, v_1, ..., v_{2n} = v_0 along bonds is non-backtracking if v_{i+1} != v_{i-1} for all i, including v_1 != v_{2n-1}. a(n) = (1/|V|) trace(B^(2n)) for the Hashimoto (non-backtracking edge) matrix B of the diamond network; walks of odd length do not exist since the network is bipartite.
%C A?????? a(1) = a(2) = 0 because the shortest cycles of diamond are its six-rings.
%C A?????? The same numbers hold at every atom of lonsdaleite (hexagonal diamond, 2H) and of the tetrahedral network of every close-packed stacking (polytypes 4H, 6H, 9R, ..., periodic or not), although their coordination sequences differ (A008253, A008264, A??????): this is DICTO's Loop Equality, found in #74 for lengths 6 to 34 on five stackings and proved for all lengths in #102 (Theorem 1). The corresponding statement for all closed walks (A002895) is due to Nagle (1966, ice) and Thorpe (1972, periodic polytypes).
%D A?????? DICTO, Spin Ice and Kagome Magnets on Every Stacking (#74), Zenodo, 2026, DICTO DOI 10.5281/zenodo.23730421, Section 3.
%D A?????? DICTO, Every Site Hears the Same: the Loop Equality Is a Theorem (#102), Zenodo, 2026, DICTO DOI 10.5281/zenodo.24037664.
%D A?????? DICTO, HexOct: The Hexagonality Law, with the Window Law, the Rule of Halves & the Swap Rule (book), Zenodo, 2026, DICTO DOI 10.5281/zenodo.23731359, Chapter 13.
%D A?????? J. F. Nagle, Lattice statistics of hydrogen bonded crystals. I. The residual entropy of ice, J. Math. Phys. 7 (1966), 1484-1491.
%D A?????? M. F. Thorpe, Random walks in polytype structures, J. Math. Phys. 13 (1972), 294-299.
%D A?????? H. Bass, The Ihara-Selberg zeta function of a tree lattice, Internat. J. Math. 3 (1992), 717-797.
%H A?????? DICTO, <a href="https://doi.org/10.5281/zenodo.23730421">Spin Ice and Kagome Magnets on Every Stacking</a>, Zenodo (2026).
%H A?????? DICTO, <a href="https://doi.org/10.5281/zenodo.24037664">Every Site Hears the Same: the Loop Equality Is a Theorem</a>, Zenodo (2026).
%H A?????? DICTO, <a href="https://doi.org/10.5281/zenodo.23731359">HexOct: The Hexagonality Law</a>, Zenodo (2026).
%H A?????? M. F. Thorpe, <a href="https://doi.org/10.1063/1.1665973">Random walks in polytype structures</a>, J. Math. Phys. 13 (1972), 294-299.
%F A?????? Sum_{n>=1} a(n)*x^n/n = -2*log((1-x)*(1+3*x)) + Sum_{k>=1} A002895(k)*(x/(1+3*x)^2)^k/k (Ihara-Bass formula for a 4-regular net).
%F A?????? G.f.: 2*x/(1-x) - 6*x/(1+3*x) + ((1-3*x)/(1+3*x))*(D(x/(1+3*x)^2) - 1), where D(x) = Sum_{k>=0} A002895(k)*x^k.
%e A?????? a(3) = 24: each atom of diamond lies on 12 six-rings, and each can be walked round in 2 directions.
%o A?????? (Python)
%o A?????? from math import comb
%o A?????? from fractions import Fraction
%o A?????? def domb(n):  # A002895
%o A??????     return sum(comb(n,k)**2*comb(2*k,k)*comb(2*n-2*k,n-k) for k in range(n+1))
%o A?????? def loops(W, q):  # Ihara-Bass per vertex of a (q+1)-regular net; W[i] = closed i-step walks
%o A??????     M = len(W)-1; c = [Fraction(0)]*(M+1)
%o A??????     for k in range(1, M//2+1): c[2*k] += Fraction(q-1, 2*k)
%o A??????     for j in range(1, M+1):
%o A??????         for i in range(j+1):
%o A??????             if 2*j-i <= M: c[2*j-i] += Fraction(comb(j,i)*W[i]*(-q)**(j-i), j)
%o A??????     return [int(m*c[m]) for m in range(1, M+1)]   # lengths 1..M
%o A?????? t = loops([domb(i//2) if i%2 == 0 else 0 for i in range(47)], 3)
%o A?????? print([t[2*n-1] for n in range(1, 24)])
%Y A?????? Cf. A002895 (all closed walks), A008253, A008264, A002899, A??????(entry 7, fcc analog), A??????(entries 2-5).
%K A?????? nonn,walk
%O A?????? 1,3
%A A?????? _James Baker_, Nov 08 2026
```

Checked: the formula terms equal DICTO's direct count (loops2.py, five stackings) for lengths 6..34 (oeis_checks.py C1), and the g.f. form was expanded and compared for n = 1..30. #102 checked the loops at 686 sites of 42 stackings to length 24.

---

### Entry 2. Coordination sequence of the hexagonal-layer atoms of the 4H polytype

```
%I A??????
%S A?????? 1,4,12,24,42,66,96,130,170,214,264,318,378,444,516,592,674,760,852,948,1050,1158,1272,
%T A?????? 1390,1514,1642,1776,1914,2058,2208,2364,2524,2690,2860,3036,3216,3402,3594,3792,3994,
%U A?????? 4202,4414,4632,4854,5082,5316,5556,5800,6050,6304,6564,6828,7098,7374,7656,7942,8234,8530
%N A?????? Coordination sequence of an atom of a hexagonal (h) bilayer of the 4H polytype of diamond (4H-SiC network, stacking ABAC).
%C A?????? The network: close-packed bilayers stacked ABAC repeated (= ABCB, Jagodzinski symbol hc); each atom is bonded to the atom directly above or below it in its bilayer and to three atoms of the neighbouring bilayer, as in 4H silicon carbide with all atoms alike. The B and C bilayers are hexagonal (their two neighbours sit in the same position A); all their atoms have this sequence. The atoms of the cubic A bilayers have the sequence A008264 of lonsdaleite instead (checked for n <= 100).
%C A?????? The sequence first differs from diamond (A008253) at n = 5 and from lonsdaleite (A008264) at n = 3.
%C A?????? Although the shells differ, the numbers of closed walks (A002895) and of closed non-backtracking walks (A400949) of every length at this atom are those of diamond (DICTO, #102, Theorem 1).
%D A?????? DICTO, Spin Ice and Kagome Magnets on Every Stacking (#74), Zenodo, 2026, DICTO DOI 10.5281/zenodo.23730421, Figure 1a.
%D A?????? DICTO, HexOct: The Hexagonality Law, with the Window Law, the Rule of Halves & the Swap Rule (book), Zenodo, 2026, DICTO DOI 10.5281/zenodo.23731359.
%D A?????? M. O'Keeffe, Topological and geometrical characterization of sites in silicon carbide polytypes, Chemistry of Materials 3 (1991), 332-335.
%H A?????? DICTO, <a href="https://doi.org/10.5281/zenodo.23730421">Spin Ice and Kagome Magnets on Every Stacking</a>, Zenodo (2026).
%H A?????? M. O'Keeffe, <a href="https://doi.org/10.1021/cm00014a025">Topological and geometrical characterization of sites in silicon carbide polytypes</a>, Chem. Mater. 3 (1991), 332-335.
%F A?????? Empirical g.f.: (1 + 2*x + 5*x^2 + 4*x^3 + 6*x^4 + 6*x^5 + 6*x^6 + 4*x^7 + 5*x^8 + 2*x^9 + x^10)/((1-x)^2*(1-x^8)) (checked for n <= 100).
%e A?????? a(3) = 24: in diamond also 24, in lonsdaleite and at the A-bilayer atoms of the same 4H crystal 25.
%o A?????? (Python)
%o A?????? def coordseq(stack, k0, u0, N):
%o A??????     # tetrahedral (SiC-type) net on the periodic stacking `stack` of close-packed bilayers.
%o A??????     # Atom (k,x,y,u): bilayer k, in-plane point (x*a1+y*a2)/3, u = 0 lower / 1 upper atom.
%o A??????     p = len(stack); L = ['ABC'.index(c) for c in stack]
%o A??????     D = [(1,1), (-2,1), (1,-2)]          # the 3 shortest vectors from a point of A to B
%o A??????     eps = lambda k: 1 if (L[(k+1)%p]-L[k%p]) % 3 == 1 else -1
%o A??????     def nbrs(v):
%o A??????         k, x, y, u = v
%o A??????         if u: e = eps(k);  return [(k,x,y,0)] + [(k+1,x+e*a,y+e*b,0) for a,b in D]
%o A??????         e = eps(k-1);      return [(k,x,y,1)] + [(k-1,x-e*a,y-e*b,1) for a,b in D]
%o A??????     v0 = (k0, L[k0], L[k0], u0); seen = {v0}; front = {v0}; out = [1]
%o A??????     for _ in range(N):
%o A??????         front = {w for v in front for w in nbrs(v) if w not in seen}
%o A??????         seen |= front; out.append(len(front))
%o A??????     return out
%o A?????? print(coordseq('ABAC', 1, 0, 57))
%Y A?????? Cf. A008253 (diamond, 3C), A008264 (lonsdaleite, 2H; also the A-bilayer atoms of 4H), A??????, A??????, A?????? (6H sites), A002895.
%K A?????? nonn,easy
%O A?????? 0,2
%A A?????? _James Baker_, Nov 08 2026
```

The same program checks itself: `coordseq('ABC',0,0,n)` gives A008253 and `coordseq('AB',0,0,n)` gives A008264 (all 48 listed terms), as does `coordseq('ABAC',0,1,n)`.

---

### Entry 3. Coordination sequence of the hexagonal-layer atoms of the 6H polytype: SUBMITTED 2 Dec 2026 as A403066 (proposed)

WORKSHEET 2 Dec 2026 (DICTO: "prepare entry 3 for OEIS"): working/entry3-6H.html (build_ws_entry3.py), private page https://claude.ai/artifact/4LHdd4Ncoh9Wk8uNTHYHjW. Checks: studies/2026-12-02-oeis-entry3-6H (two methods to n = 200, g.f./recurrence/residue form, negative control; FINAL ok); both page programs print the Data (Python run; PARI via cypari2). DATA cut to n = 0..50 (275 chars with ', '). OEIS searched 2 Dec: not found. 4H = A403005 (draft) in %Y. Not submitted.

```
%I A??????
%S A?????? 1,4,12,24,42,64,92,127,168,213,264,319,380,445,516,591,672,757,848,946,1050,1158,1272,
%T A?????? 1390,1514,1642,1776,1914,2058,2206,2360,2521,2688,2859,3036,3217,3404,3595,3792,3993,
%U A?????? 4200,4411,4628,4852,5082,5316,5556,5800,6050,6304,6564,6828,7098,7372,7652,7939,8232,8529
%N A?????? Coordination sequence of an atom of a hexagonal (h) bilayer of the 6H polytype of diamond (6H-SiC network, stacking ABCACB).
%C A?????? The network: close-packed bilayers stacked ABCACB repeated (Jagodzinski symbol hcc), bonded as in 6H silicon carbide with all atoms alike. The two A bilayers of the period are hexagonal (both neighbours in position B, resp. C); all their atoms have this sequence. The four cubic bilayers carry two other sequences, A?????? (entry 4) and A?????? (entry 5), each at half of their atoms.
%C A?????? Although the shells differ, the numbers of closed walks (A002895) and of closed non-backtracking walks (A400949) of every length at this atom are those of diamond (DICTO, #102, Theorem 1).
%D A?????? DICTO, Spin Ice and Kagome Magnets on Every Stacking (#74), Zenodo, 2026, DICTO DOI 10.5281/zenodo.23730421.
%D A?????? DICTO, HexOct: The Hexagonality Law, with the Window Law, the Rule of Halves & the Swap Rule (book), Zenodo, 2026, DICTO DOI 10.5281/zenodo.23731359.
%D A?????? M. O'Keeffe, Topological and geometrical characterization of sites in silicon carbide polytypes, Chemistry of Materials 3 (1991), 332-335.
%H A?????? DICTO, <a href="https://doi.org/10.5281/zenodo.23730421">Spin Ice and Kagome Magnets on Every Stacking</a>, Zenodo (2026).
%H A?????? M. O'Keeffe, <a href="https://doi.org/10.1021/cm00014a025">Topological and geometrical characterization of sites in silicon carbide polytypes</a>, Chem. Mater. 3 (1991), 332-335.
%F A?????? Empirical g.f.: (1 + 2*x + 5*x^2 + 4*x^3 + 6*x^4 + 4*x^5 + 6*x^6 + 7*x^7 + 6*x^8 + 4*x^9 + 6*x^10 + 4*x^11 + 5*x^12 + 2*x^13 + x^14)/((1-x)^2*(1-x^12)) (checked for n <= 100).
%e A?????? a(5) = 64 as in diamond, against 66 at the hexagonal atoms of 4H and 67 in lonsdaleite.
%o A?????? (Python) # coordseq() as in A?????? (entry 2)
%o A?????? print(coordseq('ABCACB', 0, 0, 57))
%Y A?????? Cf. A008253, A008264, A??????(entry 2), A??????(entry 4), A??????(entry 5), A002895.
%K A?????? nonn,easy
%O A?????? 0,2
%A A?????? _James Baker_, Nov 08 2026
```

(When submitting, paste the full coordseq() function from entry 2 into %o; the editors prefer self-contained programs.)

---

### Entry 4. 6H polytype, cubic-layer atoms bonded to the hexagonal layer

```
%I A??????
%S A?????? 1,4,12,25,43,66,96,129,169,214,264,319,380,445,516,592,673,759,852,948,1051,1159,1272,
%T A?????? 1390,1514,1642,1776,1915,2059,2208,2364,2523,2689,2860,3036,3217,3404,3595,3792,3994,
%U A?????? 4201,4413,4632,4854,5083,5317,5556,5800,6050,6304,6564,6829,7099,7374,7656,7941,8233,8530
%N A?????? Coordination sequence of an atom of a cubic (c) bilayer of the 6H polytype of diamond (6H-SiC network, stacking ABCACB) whose three interlayer bonds go to the neighbouring hexagonal bilayer.
%C A?????? In the period ABCACB the bilayers B, C, C, B (positions 1, 2, 4, 5) are cubic and each lies next to one hexagonal A bilayer. Each atom of a cubic bilayer has its three interlayer bonds either towards that A bilayer (this sequence: the lower atoms of bilayers 1 and 4, the upper atoms of bilayers 2 and 5) or towards the other cubic bilayer (A??????, entry 5).
%C A?????? Although the shells differ, the numbers of closed walks (A002895) and of closed non-backtracking walks (A400949) of every length at this atom are those of diamond (DICTO, #102, Theorem 1).
%D A?????? DICTO, Spin Ice and Kagome Magnets on Every Stacking (#74), Zenodo, 2026, DICTO DOI 10.5281/zenodo.23730421.
%D A?????? DICTO, HexOct: The Hexagonality Law, with the Window Law, the Rule of Halves & the Swap Rule (book), Zenodo, 2026, DICTO DOI 10.5281/zenodo.23731359.
%D A?????? M. O'Keeffe, Topological and geometrical characterization of sites in silicon carbide polytypes, Chemistry of Materials 3 (1991), 332-335.
%H A?????? DICTO, <a href="https://doi.org/10.5281/zenodo.23730421">Spin Ice and Kagome Magnets on Every Stacking</a>, Zenodo (2026).
%H A?????? M. O'Keeffe, <a href="https://doi.org/10.1021/cm00014a025">Topological and geometrical characterization of sites in silicon carbide polytypes</a>, Chem. Mater. 3 (1991), 332-335.
%F A?????? Empirical g.f.: (1 + 2*x + 5*x^2 + 5*x^3 + 5*x^4 + 5*x^5 + 7*x^6 + 3*x^7 + 7*x^8 + 5*x^9 + 5*x^10 + 5*x^11 + 5*x^12 + 2*x^13 + x^14)/((1-x)^2*(1-x^12)) (checked for n <= 100).
%e A?????? a(4) = 43, between diamond's 42 and lonsdaleite's 44.
%o A?????? (Python) # coordseq() as in A?????? (entry 2)
%o A?????? print(coordseq('ABCACB', 1, 0, 57))
%Y A?????? Cf. A008253, A008264, A??????(entry 2), A??????(entry 3), A??????(entry 5), A002895.
%K A?????? nonn,easy
%O A?????? 0,2
%A A?????? _James Baker_, Nov 08 2026
```

---

### Entry 5. 6H polytype, cubic-layer atoms bonded to the other cubic layer

```
%I A??????
%S A?????? 1,4,12,24,43,67,96,130,169,213,264,319,380,445,516,591,673,760,852,949,1051,1158,1272,
%T A?????? 1390,1514,1642,1776,1914,2059,2209,2364,2524,2689,2859,3036,3217,3404,3595,3792,3993,
%U A?????? 4201,4414,4632,4855,5083,5316,5556,5800,6050,6304,6564,6828,7099,7375,7656,7942,8233,8529
%N A?????? Coordination sequence of an atom of a cubic (c) bilayer of the 6H polytype of diamond (6H-SiC network, stacking ABCACB) whose three interlayer bonds go to the neighbouring cubic bilayer.
%C A?????? These are the upper atoms of bilayers 1 and 4 and the lower atoms of bilayers 2 and 5 of the period ABCACB (positions 0..5); the other atoms of these cubic bilayers have A?????? (entry 4), the atoms of the hexagonal A bilayers A?????? (entry 3).
%C A?????? Although the shells differ, the numbers of closed walks (A002895) and of closed non-backtracking walks (A400949) of every length at this atom are those of diamond (DICTO, #102, Theorem 1).
%D A?????? DICTO, Spin Ice and Kagome Magnets on Every Stacking (#74), Zenodo, 2026, DICTO DOI 10.5281/zenodo.23730421.
%D A?????? DICTO, HexOct: The Hexagonality Law, with the Window Law, the Rule of Halves & the Swap Rule (book), Zenodo, 2026, DICTO DOI 10.5281/zenodo.23731359.
%D A?????? M. O'Keeffe, Topological and geometrical characterization of sites in silicon carbide polytypes, Chemistry of Materials 3 (1991), 332-335.
%H A?????? DICTO, <a href="https://doi.org/10.5281/zenodo.23730421">Spin Ice and Kagome Magnets on Every Stacking</a>, Zenodo (2026).
%H A?????? M. O'Keeffe, <a href="https://doi.org/10.1021/cm00014a025">Topological and geometrical characterization of sites in silicon carbide polytypes</a>, Chem. Mater. 3 (1991), 332-335.
%F A?????? Empirical g.f.: (1 + 2*x + 5*x^2 + 4*x^3 + 7*x^4 + 5*x^5 + 5*x^6 + 5*x^7 + 5*x^8 + 5*x^9 + 7*x^10 + 4*x^11 + 5*x^12 + 2*x^13 + x^14)/((1-x)^2*(1-x^12)) (checked for n <= 100).
%e A?????? a(3) = 24 as in diamond, while the other atoms of the same bilayer (entry 4) have a(3) = 25.
%o A?????? (Python) # coordseq() as in A?????? (entry 2)
%o A?????? print(coordseq('ABCACB', 1, 1, 57))
%Y A?????? Cf. A008253, A008264, A??????(entry 2), A??????(entry 3), A??????(entry 4), A002895.
%K A?????? nonn,easy
%O A?????? 0,2
%A A?????? _James Baker_, Nov 08 2026
```

---

### Entry 6. The Fibonacci stacking of close-packed layers as letters A, B, C = 0, 1, 2: PUBLISHED 2 Dec 2026 as A401429

```
%I A??????
%S A?????? 0,1,0,2,1,2,0,2,1,0,1,2,0,2,1,2,0,1,0,2,0,1,2,1,0,2,0,1,0,2,1,2,0,1,0,2,0,1,2,1,0,1,2,0,
%T A?????? 2,1,0,1,2,1,0,2,0,1,0,2,1,2,0,1,0,2,0,1,2,1,0,2,0,1,0,2,1,2,0,2,1,0,1,2,0,2,1,2,0,1,0,2,
%U A?????? 1,2,0,2,1,0,1,2,1,0,2,0,1,2,1,0,1,2,0,2,1,2,0,1,0,2,1,2,0,2,1,0,1,2,0,2,1,2,0,1,0,2
%N A?????? Position (A, B, C = 0, 1, 2) of layer n in the Fibonacci stacking of close-packed layers: the layer types (c, h) follow the Fibonacci word, a(0) = 0, a(1) = 1.
%C A?????? A layer is hexagonal (h) if its two neighbours have the same position and cubic (c) otherwise (Jagodzinski). Here layer n >= 1 is h exactly when A003849(n) = 1, i.e., the types follow the Fibonacci word c -> ch, h -> c started from c. Steps between layers are +1 or -1 mod 3; a cubic layer repeats the previous step and a hexagonal layer reverses it.
%C A?????? Convention: first layer A, first step forward (A -> B). The other three choices give the same sequence up to a permutation of 0, 1, 2.
%C A?????? Hexagonal layers never touch and their share is 1/phi^2 (DICTO, #69). The first 16 terms read ABACBCACBABCACBC, the 16-layer periodic approximant of #69.
%F A?????? a(n) = (2*Sum_{k=2..n+1} A085002(k) - n) mod 3, i.e., the step from layer k to layer k+1 is 2*A085002(k+2) - 1.
%e A?????? Layers 0..8 are A, B, A, C, B, C, A, C, B; layer types from layer 1 on: h, c, c, h, c, h, c, c (the Fibonacci word).
%o A?????? (Python)
%o A?????? def fib_stacking(N):   # a(0..N-1)
%o A??????     w = 'c'
%o A??????     while len(w) < N: w = ''.join('ch' if t == 'c' else 'c' for t in w)   # Fibonacci word
%o A??????     a = [0, 1]; s = 1
%o A??????     for k in range(1, N-1):
%o A??????         if w[k] == 'h': s = -s          # a hexagonal layer reverses the step
%o A??????         a.append((a[-1] + s) % 3)
%o A??????     return a[:N]
%o A?????? print(fib_stacking(130))
%D A?????? DICTO, The Hexagonality Law and the Fibonacci Stacking (#69), Zenodo, 2026, DICTO DOI 10.5281/zenodo.23721038.
%D A?????? DICTO, HexOct: The Hexagonality Law, with the Window Law, the Rule of Halves & the Swap Rule (book), Zenodo, 2026, DICTO DOI 10.5281/zenodo.23731359.
%H A?????? DICTO, <a href="https://doi.org/10.5281/zenodo.23721038">The Hexagonality Law and the Fibonacci Stacking</a>, Zenodo (2026).
%Y A?????? Cf. A003849 (Fibonacci word, the layer types), A085002 (the steps), A005614, A000201.
%K A?????? nonn,easy
%O A?????? 0,4
%A A?????? _James Baker_, Nov 08 2026
```

Checked: the Jagodzinski types recovered from the letters for 390 layers (oeis_checks.py C5); the A085002 formula checked for n < 2000 (assert in the test copy of the program); "layer n is h iff A003849(n) = 1" is the same rule as w[n] = 'h'.

---

### Entry 7. Closed non-backtracking walks per sphere of fcc: SUBMITTED 16 Nov 2026 as A402231 (proposed); example moved to %e as asked on A402191

Extension; not yet the subject of a DICTO paper beyond #102 Corollary 3 (lengths 3 to 12 printed there).

```
%I A??????
%S A?????? 0,0,48,264,1680,17016,151872,1401720,13238400,126357120,1221557040,11927724720,
%T A?????? 117462513168,1165493695464,11640248292288,116929064980056,1180626550585152,
%U A?????? 11975554917588624,121975042856240112,1246999597381941864,12791835532462832208,131625892179685049256
%N A?????? Number of closed non-backtracking walks of length n (cyclically non-backtracking, i.e., tailless) starting and ending at a fixed vertex of the face-centered cubic lattice (12 nearest neighbours).
%C A?????? The same numbers hold at every sphere of the hexagonal close packing and of every close-packed stacking (dhcp, ..., periodic or not), DICTO #102 Corollary 3; the corresponding statement for all closed walks (A002899) is Thorpe (1972) for periodic stackings.
%C A?????? a(3) = 48: each vertex lies on 24 triangles (the 24 edges of its cuboctahedron of neighbours), walked in 2 directions.
%D A?????? M. F. Thorpe, Random walks in polytype structures, J. Math. Phys. 13 (1972), 294-299.
%H A?????? DICTO, <a href="https://doi.org/10.5281/zenodo.24037664">Every Site Hears the Same: the Loop Equality Is a Theorem</a>, Zenodo (2026).
%F A?????? G.f.: 10*x^2/(1-x^2) - 22*x^2/(1+11*x^2) + ((1-11*x^2)/(1+11*x^2))*(F(x/(1+11*x^2)) - 1), where F(x) = Sum_{k>=0} A002899(k)*x^k (Ihara-Bass formula for a 12-regular net).
%e A?????? a(3) = 48, a(4) = 264.
%o A?????? (Python)
%o A?????? from math import comb
%o A?????? from fractions import Fraction
%o A?????? def domb(n):  # A002895
%o A??????     return sum(comb(n,k)**2*comb(2*k,k)*comb(2*n-2*k,n-k) for k in range(n+1))
%o A?????? def fcc(n):   # A002899
%o A??????     return sum(comb(n,k)*(-4)**(n-k)*domb(k) for k in range(n+1))
%o A?????? def loops(W, q):  # Ihara-Bass per vertex of a (q+1)-regular net; W[i] = closed i-step walks
%o A??????     M = len(W)-1; c = [Fraction(0)]*(M+1)
%o A??????     for k in range(1, M//2+1): c[2*k] += Fraction(q-1, 2*k)
%o A??????     for j in range(1, M+1):
%o A??????         for i in range(j+1):
%o A??????             if 2*j-i <= M: c[2*j-i] += Fraction(comb(j,i)*W[i]*(-q)**(j-i), j)
%o A??????     return [int(m*c[m]) for m in range(1, M+1)]   # lengths 1..M
%o A?????? print(loops([fcc(i) for i in range(23)], 11))
%Y A?????? Cf. A002899, A002895, A400949 (diamond analog), A293237.
%K A?????? nonn,walk
%O A?????? 1,3
%A A?????? _James Baker_, Nov 08 2026
```

Checked 16 Nov 2026: a direct count of tailless closed walks on the fcc lattice (studies/2026-11-07-oeis-candidates/fcc_tailless_direct.py) equals these terms for lengths 1..15 (FINAL ok). Earlier: lengths 3..24 equal oeis_checks.py C1b (fcc closed walks by direct propagation, then Ihara-Bass); the A002899 sum formula used in the program is David Broadhurst's PARI program on A002899; the g.f. form expanded and compared for lengths 1..40.

---

### Entry 8. Roundness r/R of the fair 14-face die = cot(2*Pi/7): QUEUED 18 Nov 2026 (DICTO said yes)

Waits for: (1) a free sequence slot (rule 14: A402191, A402231 still proposed on 18 Nov); (2) The Golden Ladder v8 published (DICTO 18 Nov: Lucky 7 goes in Chapter 3A, 5.4, Theorem 3A.1, beside the equal-depth solid) (the %H link must contain the claim, rule 13).
OEIS searched 18 Nov 2026: digits 7,9,7,4,7,3,3,8,8,8,8,2,4,0 -> no match; "cot 2*Pi/7 decimal", "tan 3*Pi/14 decimal", "heptagon cot" -> no entry for this constant (not found).
Digits: 110 digits computed two ways (mpmath cot(2*Pi/7) and the root near 0.797 of 7x^6 - 35x^4 + 21x^2 - 1), agreeing to 10^-120; also equal to tan(3*Pi/14).

Name, two wordings (DICTO picks):
  (a) Decimal expansion of cot(2*Pi/7).
  (b) Decimal expansion of tan(3*Pi/14).

```
%S A?????? 7,9,7,4,7,3,3,8,8,8,8,2,4,0,3,9,6,1,4,1,5,6,8,8,2,5,4,2,1,4,4,3,4,8,7,7,7,4,3,3,2,0,6,5,7,4,3,6,8,3,4,2,9,4,2,6,4,6,0,6,0,0,1,9,4,1,8,6,5,1,9,1,8,7,9,5,6,7,7,8,9,2,1,0,6,6,9,2,0,5,2,5,4,0,9,2,9,5,3,5
%F A?????? Equals tan(3*Pi/14) = 1/tan(2*Pi/7).
%F A?????? Root of 7*x^6 - 35*x^4 + 21*x^2 - 1 = 0.
%e A?????? 0.79747338888240396141568825421443487774332065743683...
%o A?????? (PARI) cotan(2*Pi/7) \\ ~~~~
%K A?????? nonn,cons,easy
%O A?????? 0,1
%A A?????? _James Baker_, (date of submission)
```

COMMENT facts for DICTO to write in his own words (rule 0b): the inradius/circumradius ratio r/R of the fair 14-face die (DICTO's fair die, #110 Section 9); its 12 sloping plates have unit normal (c, c, b*c), c = cos(2*Pi/7), at angle 2*Pi/7 to two cube axes; it is the roundest of the dice measured in #110 Table 5 (above the dodecahedron and icosahedron, 0.794654). Style models to read: A178817, A374971 (heptagon constants).
Before submitting: minimal polynomial 7x^6 - 35x^4 + 21x^2 - 1 to be proved irreducible (sympy factor) and the PARI line run; crossrefs to choose (A178817, A374971, cos(2*Pi/7) entry) after reading them.

---

## B. Comments for existing entries

Add with "edit" on each entry. Signature at the end: "- _DICTO_, Nov 07 2026" (or the registered real name).

**A002895** (Domb numbers; wait for #102's DOI): DRY RUN 16 Nov 2026: DICTO wrote his own version (to be retyped for real, after the A008264 comment is approved, like for like). Points to check in his final text: 'count closed walks' (no 'on'); 'lonsdaleite'; 'polytypes' (not polytopes); 'etc.'; 'even though'; no fragment sentences; signature ' - ~~~~'; Thorpe in References, #102 (DOI 10.5281/zenodo.24037664, contains it: Theorem 1, Corollary 3) in Links; Crossrefs A008264, A400949.
```
%C A002895 Also the number of closed 2n-step walks from any atom of lonsdaleite (A008264) and of the tetrahedral network of every close-packed stacking (polytypes 4H, 6H, 9R, ..., periodic or not), although the coordination sequences of these atoms differ. For periodic polytypes this is Thorpe (1972); for every atom of every stacking, including aperiodic ones, see DICTO (2026, #102, Lemma 2). Via the Ihara-Bass formula the same holds for the closed non-backtracking walks A??????.
%D A002895 M. F. Thorpe, Random walks in polytype structures, J. Math. Phys. 13 (1972), 294-299.
%H A002895 DICTO, <a href="https://doi.org/10.5281/zenodo.24037664">Every Site Hears the Same: the Loop Equality Is a Theorem</a>, Zenodo (2026).
%Y A002895 Cf. A008264, A400949.
```

**A002899** (fcc polygons; wait for #102's DOI):
```
%C A002899 Also the number of closed n-step walks from any sphere of the hexagonal close packing and of every close-packed stacking of equal spheres (dhcp, ..., periodic or not). For periodic stackings this is Thorpe (1972); every sphere of every stacking: DICTO (2026, #102, Corollary 3). Compare A293237 (equal escape probabilities of fcc and hcp).
%D A002899 M. F. Thorpe, Random walks in polytype structures, J. Math. Phys. 13 (1972), 294-299.
%H A002899 DICTO, <a href="https://doi.org/10.5281/zenodo.24037664">Every Site Hears the Same: the Loop Equality Is a Theorem</a>, Zenodo (2026).
%Y A002899 Cf. A293237, A402231.
```

**A008264** (lonsdaleite coordination sequence): PROPOSED 16 Nov 2026 by DICTO (comment only: the %H link to Spin Ice was wrong, it does not contain the claim, and is to be removed from the draft; entry-2 placeholders removed, signed _James Baker_).
```
%C A008264 Empirically also the coordination sequence of every atom of the cubic (A) bilayers of the 4H polytype (stacking ABAC, network of 4H-SiC with all atoms alike); checked for n <= 100. The atoms of the hexagonal bilayers of 4H have A??????(entry 2). - _DICTO_, Nov 07 2026
%H A008264 DICTO, <a href="https://doi.org/10.5281/zenodo.23730421">Spin Ice and Kagome Magnets on Every Stacking</a>, Zenodo (2026).
%Y A008264 Cf. A??????(entries 2-5).
```

**A085002** (floor(n*phi) mod 2):
```
%C A085002 2*a(n+2) - 1, n >= 0, is the sequence of steps (+1 forward A -> B -> C -> A, -1 backward) of the Fibonacci stacking of close-packed layers, whose layer types follow the Fibonacci word (A003849); its partial sums mod 3 give the layer positions A??????(entry 6). Checked for n < 2000; see DICTO (#69). - _DICTO_, Nov 07 2026
%H A085002 DICTO, <a href="https://doi.org/10.5281/zenodo.23721038">The Hexagonality Law and the Fibonacci Stacking</a>, Zenodo (2026).
%Y A085002 Cf. A003849, A??????(entry 6).
```

---

## C. Open points before submitting

1. **Name.** Settled 8 November: DICTO registered as James Baker, so every %A line reads "_James Baker_"; the %D and %H lines keep the author name DICTO as printed on the Zenodo records.
2. **O'Keeffe 1991** (Chem. Mater. 3, 332-335) characterized the sites of SiC polytypes topologically and is cited on A008264 for a formula; it very probably lists the first coordination-sequence terms of the 4H and 6H sites. It was not read (paywalled; Crossref has no abstract). Entries 2-5 credit it in %D; if the paper prints these sequences, the %N/%C should say "computed independently, extending O'Keeffe (1991)". The OEIS has no hits for any of the four sequences (searched 7 November 2026).
3. **The 4H "c" atoms equal lonsdaleite** (A008264) to n = 100 with the same g.f.: computed, not proved; therefore "Empirically" in the A008264 comment. The g.f.s of entries 2-5 are fitted (Berlekamp-Massey, order <= 14 from 100 terms) and verified to n = 100; rationality is known in general for periodic nets, the exact forms are marked "Empirical".
4. **Site names.** The script output labelled the sites "4H B" and "6H A, B atom 0, B atom 1". The entries name them by structure instead (hexagonal bilayers of 4H, which include both B and C; hexagonal A bilayers of 6H; the two halves of the cubic bilayers of 6H by the direction of their three interlayer bonds), since the letter alone does not fix the site.
5. **#102 DOI.** Replace zenodo.24037664 in entries 1, 7 and the A002895/A002899 comments once #102 is released.

STATUS 7 Dec 2026 (DICTO): A403003 (Samson's fixed-shape ratio 2/(3*(2^(1/3) - 1)) = 2.5648814012...) PUBLISHED in the OEIS.

STATUS 7 Dec 2026: Entry 4 final text checked with DICTO (worksheet https://claude.ai/artifact/QnMN2CFxmfqFdHca5uu5QM; checks studies/2026-12-07-oeis-entry4-6H FINAL ok); A400949 ACCEPTED; A403066 still proposed. Entry 4 ready to submit; Entry 5 worksheet built (entry5-6H.html), checks FINAL ok, waits for the second slot.
STATUS 7 Dec 2026 (DICTO): holding Entries 4 and 5 until the pending similar 6H entry (A403066) clears review, so any editor point can be applied to both before submitting.
STATUS 7 Dec 2026: Entry 5 final text checked with DICTO (worksheet https://claude.ai/artifact/LM9vSrii4fXwckznQ1NdAr). Entries 4 and 5 both final; held until A403066 clears.
STATUS 7 Dec 2026 (DICTO): Entry 4 (6H cubic atoms bonded to the hexagonal layer) SUBMITTED (A-number to record). Comment used the self-contained wording (no 'companion entry'). Entry 5 ready, waits for the next slot; add Cf. links between 4 and 5 once both have A-numbers.
STATUS 7 Dec 2026: Entry 4 = A403291 (proposed). Entry 5: add A403291 to Crossrefs (Cf. A002895, A008253, A008264, A400949, A403005, A403066, A403291); after Entry 5's number, edit A403291 to add it.
PLAN 7 Dec 2026 (DICTO): when Entry 5 gets its A-number, edit A403291 (if still in review): comment names it ('...have the coordination sequence A??????.') and add it to Cf.
CANDIDATES 8 Dec 2026: 8H SiC gives four new sequences (studies/2026-12-07-oeis-entry4-6H README, sic8h.py); prepare later, one or two at a time.
NOTE 8 Dec 2026 (DICTO): OEIS lets you reserve several A-numbers; reserved numbers expire after about a month. Plan for the 8H set: checks first (second method to n = 200, g.f., bond directions), THEN reserve (all four, or two at a time if the queue is slow), then submit as slots open; worksheets with the real numbers cross-referencing each other.
STATUS 8 Dec 2026 (DICTO): three more sequences APPROVED; 10 published OEIS sequences in all. (Which three: to record by number when DICTO gives them; likely A403066, A403291 and the third then in review.) Queue clear: Entry 5 can be submitted; then the 8H set (reserve four numbers).
STATUS 8 Dec 2026 (DICTO): A403005 (4H hexagonal-layer atoms) is one of the three approved today.
STATUS 8 Dec 2026 (DICTO): the three approved today are A403005 (4H hexagonal), A403066 (6H hexagonal), A403291 (6H cubic bonded to h, Entry 4). Entry 5 now cites approved A403291; after Entry 5 has its number, add it to A403291 by an ordinary edit.
STATUS 8 Dec 2026: DICTO reserved A403317-A403320 for the 8H set (expire about a month): A403317 hexagonal; A403318 cubic next to h, bonded to h; A403319 cubic next to h, bonded to the middle cubic layer; A403320 middle cubic. Worksheets built (working/A4033xx-8H.html).
STATUS 8 Dec 2026: Entry 5 SUBMITTED as A401417. TODO: edit A403291 to name A401417 in its comment and Cf.; 8H worksheets now cite A401417.
DECISION 8 Dec 2026 (DICTO): edit A403291 to name A401417 only AFTER A401417 is approved.
STATUS 8 Dec 2026 (DICTO): A403317 (8H hexagonal-layer atoms) SUBMITTED; comment uses 'the atoms of the hexagonal bilayers'. A403318-A403320 next as slots open (reserved, expire ~1 month).
STATUS 8 Dec 2026 (DICTO): A403318 (8H cubic next to h, bonded to it) SUBMITTED (comment: '...that have their three interlayer bonds to that bilayer'; Extensions left blank). Remaining reserved: A403319, A403320.
STATUS 8 Dec 2026 (DICTO): A403319 could NOT be submitted (per-person queue limit applies even within a reserved group). Text final and checked (comment '...have their three interlayer bonds to the middle cubic bilayer'). Submit A403319, then A403320, as slots clear (reservations ~1 month).
STATUS 14 Dec 2026 (DICTO): his 7 Dec sequences not yet touched by editors (expects review today or tomorrow morning); two more wait after them. New candidate working/diag-simplex.md (largest +-1 set with pairwise dot -1) ready; DECISION: make its copy-button page only when the next ones pass.
STATUS 15 Dec 2026 (DICTO): two more published: A401417 (6H Entry 5) and A403317 (8H hexagonal) (OEIS shows 'new'). A403318 still in review. Next: A403319 then A403320 (worksheets final; A403319 comment set to the 8 Dec wording). Pending by the 8 Dec decision: edit A403291 to name A401417 (now approved), on DICTO's cue.
STATUS 15 Dec 2026 (DICTO): A403319's text was submitted by mistake under an auto-assigned new number A403658; DICTO added an editor note on A403658 asking to move it to the reserved A403319 (cited by A403317 published and A403318) and recycle A403658. A403320 SUBMITTED. Watch: editors' answer on A403658/A403319; do not submit A403319 separately.
STATUS 15 Dec 2026 (DICTO): next = the +-1 diagonal-simplex sequence (worksheet https://claude.ai/artifact/L6GGLL3kBeC8Bn9nRxsavN, working/build_ws_diag.py; comments his, facts given; paper link added at #137's DOI). Then DICTO may reserve two sequential numbers for the pyrochlore pair (closed walks, tailless walks). Entry 8 (cot(2Pi/7)) not scheduled by him this time.

STATUS 15 Dec 2026: Hugo Pfoertner on A403320: "Where does this differ from A403005?" It does not: A403320 (8H middle cubic) equals A403005 (4H hexagonal) term by term for n = 0..50 (the data), both computed to n = 200, and both empirical formulas agree to n = 400; not proved for all n. A403318 and A403319 checked: no published match. Course: A403320 recycled; the 8H interpretation goes as a comment on A403005. RULE from now: before any submission, search the OEIS for the terms (from the fifth term on) and name any match.

STATUS 15 Dec 2026 (DICTO, 05:03): replied to Hugo Pfoertner: same as A403005 as far as computed (n = 200); asked to recycle A403320; will add the 8H interpretation as a comment on A403005. Checked: all four atoms of both middle cubic bilayers of 8H (bilayers 3 and 7 of ABACBABC) give A403005 (n <= 80 here, n = 200 before). Next edits: A403005 comment + Cf. A403317; remove A403320 from A403317 (comment + Crossrefs), A403318, A403319/A403658.

STATUS 15 Dec 2026 (DICTO): A403320 deleted (recycled) by the editors. One edit slot free: edits one at a time: 1 A403317 (point to A403005, drop A403320), 2 A403005 (8H comment + Cf. A403317), 3 A403318 and A403319/A403658 drop A403320 when their reviews allow.

STATUS 15 Dec 2026 (DICTO): moving A403658 text into A403319 now (worksheet updated, A403005 in place of A403320; Example line corrected before submitting). Then: line on A403658 asking to recycle; then A403317 edit; then A403005 comment.

STATUS 15 Dec 2026 (DICTO): A403319 SUBMITTED (moved from A403658, A403005 in place of A403320); note on A403658 asking Michel Marcus to recycle it. Next edits, one at a time: A403317 (drop A403320, name A403005), then A403005 (8H comment + Cf. A403317), then A403318 (drop A403320) when its review allows.
STATUS 15 Dec 2026 (DICTO): three entries open (the limit); A403658 waits in editing with its recycle note until a slot opens, then press submit. Queue after that: A403317 edit, A403005 comment, A403318 crossref.
STATUS 15 Dec 2026 (DICTO): A403658 submitted back to proposed with its recycle note.
STATUS 15/16 Dec 2026 (DICTO): A403658 RETIRED in favour of A403319. Waiting for publication: A403318, A403319. Slots now free: next the A403317 edit (drop A403320, name A403005), then the A403005 comment.
STATUS 16 Dec 2026 (DICTO): A403318 PUBLISHED (live %K nonn,easy,new). Live check 16 Dec: A403318 and A403317 Crossrefs both still list A403320 (recycled) and both already list A403005; A403005 Crossrefs: Cf. A002895, A008253, A008264, A400949 (no 8H comment yet). Edit queue (one at a time): 1 A403317 Crossrefs -> drop A403320; 2 A403005: 8H comment + Cf. A403317; 3 A403318 Crossrefs -> drop A403320. Waiting for publication: A403319.
STATUS 16 Dec 2026 (DICTO): A403317 Crossrefs edit done (drop A403320). Note: A403317's comment also names A403320 ("the other atom classes of 8H are A403318, A403319, A403320"), told DICTO. Next: A403005 8H comment + Cf. A403317 (DICTO writes the comment; facts given), then A403318 Crossrefs.
STATUS 16 Dec 2026: A403317 still needs its Comment fixed (names A403320); given to DICTO alone. A403005 and A403318 edits held back until he says A403317 is done.
WORKSHEET 16 Dec 2026: A403317 edit sheet (Comments + Crossrefs) working/A403317-edit-1612.html, private page https://claude.ai/artifact/SfRRTGzZCA16MccXnyVNrP
STATUS 16 Dec 2026 (DICTO): A403317 edit SUBMITTED (Comments + Crossrefs, A403320 removed, middle cubic = A403005). Next: A403005 sheet.
WORKSHEET 16 Dec 2026: A403005 edit sheet (new 8H comment line + Cf. A403317) working/A403005-edit-1612.html, https://claude.ai/artifact/VSKJnYPBP5BLtUfiMpuEw9
STATUS 16 Dec 2026 (DICTO): A403005 edit SUBMITTED (8H middle-cubic sentence + Cf. A403317). Next: A403318 (Comments + Crossrefs drop A403320).
WORKSHEET 16 Dec 2026: A403318 edit sheet (Comments + Crossrefs, A403320 out) working/A403318-edit-1612.html, https://claude.ai/artifact/DruXW3Le3vQTPHowMTo7tR
STATUS 18 Dec 2026: A403318 PUBLISHED (OEIS keyword new, checked 18 Dec; DICTO confirmed). A403319 still 'allocated' (not published): dropped from the Hägg paper until it is.
WORKSHEET 20 Dec 2026: Queens fifteen layers (row 2, DICTO 'row 2'): 20, 20, 30, 60, 60, 60, 20, 60, 20, 60, 60, 60, 30, 20, 20, offset 1,1, nonn,fini,full; Lean Rec040 rq_corner_layers + Python program (checked, prints the data); OEIS searched by terms: not found; links White Queen v3 23717227 and Red Queen v2 23717292 (both print the list, checked). working/queens-layers.html (build_ws_queens.py), page https://claude.ai/artifact/BidSmKWEn1DGNAct4sbfja. Goes in when a sequence place is free (rule 14).
