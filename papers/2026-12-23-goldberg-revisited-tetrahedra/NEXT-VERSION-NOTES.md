# Next version: notes

## Girard's theorem now in Lean (31 December 2026)
DICTO foundations project `lean-foundations/girard` (k-research fc21b62f0), on top of this entry's library at commit f82d591:
- `Girard.girard`: for any tetrahedron corner with independent edges, the corner cone holds cornerExcess / 4π of space (volume of cone ∩ unit ball over the ball);
- `Girard.girard_solidAngle`, `Girard.girard_sphere`: the solid angle (also as area on the unit sphere) equals cornerExcess;
- `Girard.sommerville1_spaceFractions`, `Girard.sommerville2_spaceFractions`: the Sommerville fractions are fractions of space (1/24 each; 1/48, 1/24, 1/8, 1/48).
Standard axioms only.

Sentences to change: Section 6 "Also not formalised: that the spherical excess is the solid angle (Girard's theorem ...)" and the matching remark in Section 4.2. Home of the Lean (this entry's next version, or a foundations entry) is DICTO's decision.

- 31 Dec 2026 (DICTO): redraw the tetrahedra of FIG-tet-gallery (and any other tetrahedron view) with a face on top seen from 40 degrees, as tet_view() in the counts paper scripts (b479adfea); the current views (chosen for three visible faces) read as flat triangles. At this version only.

- 1 Jan 2027: the reference to Kedlaya, Kolpakov, Poonen and Rubinstein gives "K. A. Kedlaya"; it is K. S. (Kiran S.) Kedlaya. Correct in paper.html and release-title/paper.html before the next release.
