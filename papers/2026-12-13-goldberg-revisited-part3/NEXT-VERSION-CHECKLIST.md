# Part III Palomar entry: next version checklist (Fable once-over of bc1e0d8, 20 Dec 2026)

Verdict READY WITH SMALL FIXES: no fault in any Lean statement or definition; all faults in prose.
Full report: session record 20 Dec. Apply ALL with the next version (DICTO 20 Dec: "include next time").

## Prose fixes (19 findings)
1. CLAIMS.md "Not formalised" paragraph: completeness misfiled; withdrawn V1 survey ("no lean beyond the right prism"); inclined 7-II only along/across.
2. Cite paper Version 2 (10.5281/zenodo.25306905); "left open in the paper" is false since V2 Proposition 5 (columns) found inclined prisms.
3. 7-III-s, 7-IV-s, 7-IX-s are proved on fixed symmetric members (e = 1/2; b1 = 1/2; James D = pi/2) - say so everywhere.
4. CLAIMS.md:10 "full parameter range of Table 1" -> ranges in the hypotheses; name the fixed-member theorems.
5. Type 5 normal position; convexity hypothesis only for types 2, 6-9.
6. Inclined 7-II is Proposition 4, 7-IX Proposition 2: "Theorem 1 and Propositions 2 and 4" (yaml description = block abstract).
7. README opening: "in the normal forms and parameter ranges stated below".
8. Delete "Dehn invariants" from the not-formalised lists (not in the paper).
9. yaml divergence (2): add the 7-IX interval and 0 < l < 1.
10. 7-II rows: give hypotheses and the lateral vectors.
11. hc also on goldberg7IIs_symmetric; normal-form completeness not formalised.
12. XIV-0, XXII-0 are separate hulls, not stated special cases.
13. Block 7-X sentence: shape counts, not hypotheses; right-prism scope in block.
14. "every claim" -> every formalised claim.
15. Challenge.lean header comment (text only) - with the Lean change.
16. One open-items list in README Scope, yaml status.scope, CLAIMS.
17. One name for the comparator control.
18. wall_time dates.
19. Paper side (next paper version): Theorem 1 "every position" wording; Table 1 names; header commit 89ffaa2; abstract D interval vs convexity.

## Extra Lean the findings point to (candidates for the next version)
- Proposition 3 (columns) as a general theorem, and the Proposition 5 inclined prisms from it.
- 7-IV-s for every symmetric type-4 member, or the square-with-roof case as house pentagon (7-X).
- Uniqueness of the symmetric members (type 3 e = 1/2; James D = pi/2).
- XIV-0 = XIV at g = 0, XXII-0 = XXII at t = 1/2 as set equalities.
- Convexity on the whole 7-IX / abstract D interval.

## Extra Lean DONE 20 Dec (local commit in the entry clone, not pushed; not yet imported in GoldbergRevisited.lean)
- columns_fillsSpace (Proposition 3, any finite corner set), frame/similar/affine variants, t2..t5_tilesPlane.
- Proposition 5(b) complete: prop5b_7V_type4, prop5b_7V_type3, prop5b_7IV_type5 (+mirror), prop5b_7III_type5 (+mirror); prop5c_7II_example.
- Still open: 5(a) and 5(c) whole curves (type-2 lemma c = e, B + D = pi); 5(d) (types 10-13).
- Paper wording (next paper version): Prop 5(b) "q = ±1/3" — at the stated 7-V member only +1/3 (and +(√3−1)) works; the minus sign is the mirror member. State the three squeeze dualities.
- Version step: imports, chain_all.py lanes, CLAIMS/README/yaml rows, gate + comparator rerun, then Fable once-over.
