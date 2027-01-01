/-
# Theorem 6: the Euler characteristic 2 of the surface of the filled build, every depth n, five builds

Heptahedra counts paper, Theorem 6 ("one sphere"). 1 January 2027. With Claude (Anthropic).

The surface complex. Faces: the surface cells of `Surface` (hexagons and triangles), each once in space; edges: their sides;
vertices: the ends of these sides. A face is given by its corners in cyclic order (`fU`: the cut hexagon and the three cut
triangles of a moved piece; `fD`: the three halved-pentagon triangles of a turned piece), so the sides are not a separate list
(`sides`). `surface_faces`: the faces are exactly the cells `sCells`, whose union is the boundary of the filled build
(`sCells_cover`). `surface_euler`: V − E + F = 2, with V = k(5n² + 12n + 7) + 2, E = k(12n² + 27n + 15), F = k(7n² + 15n + 8),
N = 2k pieces in the body.

Not proved here: that the surface is a sphere. Besides V − E + F = 2 this needs that the complex is a connected closed surface
and the classification of closed surfaces, which Mathlib does not have.
-/
import HeptaCounts.SurfaceAngles
open Finset HeptaAngles

namespace HeptaCells

variable {B : List Tet} {k : ℕ}

/-! ### The complex in one cone -/

/-- the surface cells of a moved piece at the origin, corners in cyclic order: the hexagon and the three cut triangles -/
def fU : List (List P3) := [[(2, 1, 0), (1, 2, 0), (0, 2, 1), (0, 1, 2), (1, 0, 2), (2, 0, 1)],
  [(2, 0, 0), (2, 1, 0), (2, 0, 1)], [(0, 2, 0), (1, 2, 0), (0, 2, 1)], [(0, 0, 2), (1, 0, 2), (0, 1, 2)]]
/-- the surface cells of a turned piece at the origin: three triangles at its tip (2,2,2) -/
def fD : List (List P3) := [[(2, 2, 2), (2, 1, 2), (2, 2, 1)], [(2, 2, 2), (1, 2, 2), (2, 2, 1)], [(2, 2, 2), (1, 2, 2), (2, 1, 2)]]
/-- the sides of a polygon given by its corners in cyclic order -/
def sides (l : List P3) : List (Finset P3) := (l.zip (l.rotate 1)).map (fun x => {x.1, x.2})
def facesL (l : List (List P3)) : List (Finset P3) := l.map List.toFinset
def edgesL (l : List (List P3)) : List (Finset P3) := l.flatMap sides
def vertsL (l : List (List P3)) : List (Finset P3) := l.flatten.map (fun p => {p})

/-- the distinct cells in one cone: from the moved pieces at a + b + c = n and the turned pieces at a + b + c = n − 1 -/
def surf (cU cD : List (Finset P3)) (n : ℕ) : Finset (Finset P3) := (layer n).biUnion (pieceU cU) ∪ (layerD n).biUnion (pieceU cD)

theorem mem_surf {cU cD : List (Finset P3)} {n : ℕ} {c : Finset P3} : c ∈ surf cU cD n ↔
    (∃ m, s3 m = n ∧ ∃ a ∈ cU, c = tr (dbl m) a) ∨ (∃ m, s3 m + 1 = n ∧ ∃ a ∈ cD, c = tr (dbl m) a) := by
  simp only [surf, mem_union, mem_biUnion, pieceU, mem_image, List.mem_toFinset, mem_layer', mem_layerD', eq_comm (a := c)]

/-! ### Counting for every n, with separate lists for moved and turned pieces -/
def okS (shp : List (Finset P3)) (TU TD : List (ℕ × P3)) : Prop :=
  (∀ s ∈ shp, nrm s) ∧ shp.Nodup ∧ (∀ it ∈ TU ++ TD, it.1 < shp.length)
instance (shp : List (Finset P3)) (TU TD : List (ℕ × P3)) : Decidable (okS shp TU TD) := by unfold okS; infer_instance
def blks (TU TD : List (ℕ × P3)) (n : ℕ) : List Blk := if n = 0 then TU.map (toBlk 0) else TU.map (toBlk 1) ++ TD.map (toBlk 0)

theorem blks_props {shp : List (Finset P3)} {TU TD : List (ℕ × P3)} (hd : okS shp TU TD) (n : ℕ) :
    ∀ b ∈ blks TU TD n, bval b ∧ b.i < shp.length ∧ (shp.getD b.i ∅).Nonempty := by
  obtain ⟨hn, -, hl⟩ := hd
  intro b hb
  have hi : ∃ it ∈ TU ++ TD, ∃ e, b = toBlk e it := by
    unfold blks at hb
    split_ifs at hb
    · obtain ⟨it, hit, rfl⟩ := List.mem_map.mp hb; exact ⟨it, by simp [hit], 0, rfl⟩
    · rcases List.mem_append.mp hb with h | h
      · obtain ⟨it, hit, rfl⟩ := List.mem_map.mp h; exact ⟨it, by simp [hit], 1, rfl⟩
      · obtain ⟨it, hit, rfl⟩ := List.mem_map.mp h; exact ⟨it, by simp [hit], 0, rfl⟩
  obtain ⟨it, hit, e, rfl⟩ := hi
  have hlt := hl it hit
  refine ⟨⟨by simp only [toBlk]; omega, by simp only [toBlk]; omega, by simp only [toBlk]; omega⟩, hlt, ?_⟩
  simp only [toBlk, List.getD_eq_getElem _ _ hlt]
  obtain ⟨⟨p, hp, -⟩, -⟩ := hn _ (List.getElem_mem hlt)
  exact ⟨p, hp⟩

theorem card_surf {shp cU cD : List (Finset P3)} {TU TD : List (ℕ × P3)} (hd : okS shp TU TD)
    (hU : cU.toFinset = (TU.map (fun it => tr it.2 (shp.getD it.1 ∅))).toFinset)
    (hD : cD.toFinset = (TD.map (fun it => tr it.2 (shp.getD it.1 ∅))).toFinset) (w : ℕ) (hw : w ≤ 2) (n : ℕ) :
    (((surf cU cD n).filter (inW w)).card : ℤ) =
      gval false w (ieT false ((blks TU TD n).filter (wcond shp w)).length ((blks TU TD n).filter (wcond shp w))) (n - 1) := by
  have hp := blks_props hd n
  have hS : surf cU cD n = (bunion false 0 (blks TU TD n) (n - 1)).image (pts shp) := by
    unfold surf pieceU
    rw [hU, hD, biUnion_piece shp TU _ rfl, biUnion_piece shp TD _ rfl, ← image_union]
    congr 1
    rcases n with _ | j
    · simp only [blks, ite_true, layerD_zero, layer_eq]
      rw [← codes_reg]; simp [codes]
    · simp only [blks, Nat.add_one_sub_one, Nat.add_one_ne_zero, ite_false, layerD_succ, layer_eq]
      rw [bunion_append, ← codes_reg, ← codes_reg]
      rfl
  rw [hS, filter_image, filter_bunion shp false w _ _ (fun b hb => (hp b hb).2.2), card_image_of_injOn, card_bunion_gval false w hw]
  · intro b hb; exact (hp b (List.mem_of_mem_filter hb)).1
  · intro x hx y hy hxy
    obtain ⟨hn, hnd, -⟩ := hd
    have hlen : ∀ z ∈ (bunion false w ((blks TU TD n).filter (wcond shp w)) (n - 1)), z.1 < shp.length := by
      intro z hz
      obtain ⟨b, hb, hzb⟩ := mem_bunion.mp hz
      rw [mem_bset] at hzb
      rw [hzb.1]; exact (hp b (List.mem_of_mem_filter hb)).2.1
    exact pts_inj hn hnd (hlen x hx) (hlen y hy) hxy

theorem count_surf {shp cU cD : List (Finset P3)} {TU TD : List (ℕ × P3)} (hd : okS shp TU TD)
    (hU : cU.toFinset = (TU.map (fun it => tr it.2 (shp.getD it.1 ∅))).toFinset)
    (hD : cD.toFinset = (TD.map (fun it => tr it.2 (shp.getD it.1 ∅))).toFinset) (w : ℕ) (hw : w ≤ 2) (a b c : ℤ)
    (h0 : 2 * gval false w (ieT false ((blks TU TD 0).filter (wcond shp w)).length ((blks TU TD 0).filter (wcond shp w))) 0 = c)
    (hK : Kof (ieT false ((blks TU TD 1).filter (wcond shp w)).length ((blks TU TD 1).filter (wcond shp w))) ≤ 2)
    (hv : ∀ j < 6, 2 * gval false w (ieT false ((blks TU TD 1).filter (wcond shp w)).length ((blks TU TD 1).filter (wcond shp w))) j =
      a * ((j : ℤ) + 1) ^ 2 + b * ((j : ℤ) + 1) + c) (n : ℕ) :
    2 * (((surf cU cD n).filter (inW w)).card : ℤ) = a * (n : ℤ) ^ 2 + b * n + c := by
  rw [card_surf hd hU hD w hw n]
  rcases n with _ | j
  · simpa using h0
  · rw [show j + 1 - 1 = j from rfl, show blks TU TD (j + 1) = blks TU TD 1 from rfl]; push_cast
    exact gval_poly false w hw _ 2 (fun j => a * ((j : ℤ) + 1) ^ 2 + b * ((j : ℤ) + 1) + c)
      (fun j => by simp only [D4]; push_cast; ring) 2 hK hv j

def shV : List (Finset P3) := [{(0, 0, 0)}]
def VU : List (ℕ × P3) := [(0, (2, 1, 0)), (0, (1, 2, 0)), (0, (0, 2, 1)), (0, (0, 1, 2)), (0, (1, 0, 2)), (0, (2, 0, 1)),
  (0, (2, 0, 0)), (0, (0, 2, 0)), (0, (0, 0, 2))]
def VD : List (ℕ × P3) := [(0, (2, 2, 2)), (0, (1, 2, 2)), (0, (2, 1, 2)), (0, (2, 2, 1))]
def EU : List (ℕ × P3) := [(1, (2, 0, 0)), (2, (2, 0, 0)), (0, (0, 2, 0)), (2, (0, 2, 0)), (0, (0, 0, 2)), (1, (0, 0, 2)),
  (3, (1, 1, 0)), (4, (1, 0, 1)), (5, (0, 1, 1)), (5, (2, 0, 0)), (4, (0, 2, 0)), (3, (0, 0, 2))]
def ED : List (ℕ × P3) := [(0, (1, 2, 2)), (1, (2, 1, 2)), (2, (2, 2, 1)), (3, (1, 1, 2)), (4, (1, 2, 1)), (5, (2, 1, 1))]
def FU : List (ℕ × P3) := [(4, (2, 0, 0)), (2, (0, 2, 0)), (0, (0, 0, 2)), (6, (0, 0, 0))]
def FD : List (ℕ × P3) := [(7, (1, 1, 2)), (8, (1, 2, 1)), (9, (2, 1, 1))]

def sV (n : ℕ) := surf (vertsL fU) (vertsL fD) n
def sE (n : ℕ) := surf (edgesL fU) (edgesL fD) n
def sF (n : ℕ) := surf (facesL fU) (facesL fD) n

theorem nV0 (n : ℕ) : 2 * ((((surf (vertsL fU) (vertsL fD) n).filter (inW 0)).card : ℕ) : ℤ) = 5 * (n : ℤ) ^ 2 + 21 * n + 18 := count_surf (shp := shV) (cU := vertsL fU) (cD := vertsL fD) (TU := VU) (TD := VD) (by decide +kernel)
  (by decide +kernel) (by decide +kernel) 0 (by norm_num) 5 21 18 (by decide +kernel) (by decide +kernel) (by decide +kernel) n
theorem nV1 (n : ℕ) : 2 * ((((surf (vertsL fU) (vertsL fD) n).filter (inW 1)).card : ℕ) : ℤ) = 0 * (n : ℤ) ^ 2 + 6 * n + 8 := count_surf (shp := shV) (cU := vertsL fU) (cD := vertsL fD) (TU := VU) (TD := VD) (by decide +kernel)
  (by decide +kernel) (by decide +kernel) 1 (by norm_num) 0 6 8 (by decide +kernel) (by decide +kernel) (by decide +kernel) n
theorem nV2 (n : ℕ) : 2 * ((((surf (vertsL fU) (vertsL fD) n).filter (inW 2)).card : ℕ) : ℤ) = 0 * (n : ℤ) ^ 2 + 0 * n + 2 := count_surf (shp := shV) (cU := vertsL fU) (cD := vertsL fD) (TU := VU) (TD := VD) (by decide +kernel)
  (by decide +kernel) (by decide +kernel) 2 (by norm_num) 0 0 2 (by decide +kernel) (by decide +kernel) (by decide +kernel) n
theorem nE0 (n : ℕ) : 2 * ((((surf (edgesL fU) (edgesL fD) n).filter (inW 0)).card : ℕ) : ℤ) = 12 * (n : ℤ) ^ 2 + 36 * n + 24 := count_surf (shp := dRE.shp) (cU := edgesL fU) (cD := edgesL fD) (TU := EU) (TD := ED) (by decide +kernel)
  (by decide +kernel) (by decide +kernel) 0 (by norm_num) 12 36 24 (by decide +kernel) (by decide +kernel) (by decide +kernel) n
theorem nE1 (n : ℕ) : 2 * ((((surf (edgesL fU) (edgesL fD) n).filter (inW 1)).card : ℕ) : ℤ) = 0 * (n : ℤ) ^ 2 + 6 * n + 6 := count_surf (shp := dRE.shp) (cU := edgesL fU) (cD := edgesL fD) (TU := EU) (TD := ED) (by decide +kernel)
  (by decide +kernel) (by decide +kernel) 1 (by norm_num) 0 6 6 (by decide +kernel) (by decide +kernel) (by decide +kernel) n
theorem nE2 (n : ℕ) : 2 * ((((surf (edgesL fU) (edgesL fD) n).filter (inW 2)).card : ℕ) : ℤ) = 0 * (n : ℤ) ^ 2 + 0 * n + 0 := count_surf (shp := dRE.shp) (cU := edgesL fU) (cD := edgesL fD) (TU := EU) (TD := ED) (by decide +kernel)
  (by decide +kernel) (by decide +kernel) 2 (by norm_num) 0 0 0 (by decide +kernel) (by decide +kernel) (by decide +kernel) n
theorem nF0 (n : ℕ) : 2 * ((((surf (facesL fU) (facesL fD) n).filter (inW 0)).card : ℕ) : ℤ) = 7 * (n : ℤ) ^ 2 + 15 * n + 8 := count_surf (shp := dRF.shp) (cU := facesL fU) (cD := facesL fD) (TU := FU) (TD := FD) (by decide +kernel)
  (by decide +kernel) (by decide +kernel) 0 (by norm_num) 7 15 8 (by decide +kernel) (by decide +kernel) (by decide +kernel) n
theorem nF1 (n : ℕ) : 2 * ((((surf (facesL fU) (facesL fD) n).filter (inW 1)).card : ℕ) : ℤ) = 0 * (n : ℤ) ^ 2 + 0 * n + 0 := count_surf (shp := dRF.shp) (cU := facesL fU) (cD := facesL fD) (TU := FU) (TD := FD) (by decide +kernel)
  (by decide +kernel) (by decide +kernel) 1 (by norm_num) 0 0 0 (by decide +kernel) (by decide +kernel) (by decide +kernel) n
theorem nF2 (n : ℕ) : 2 * ((((surf (facesL fU) (facesL fD) n).filter (inW 2)).card : ℕ) : ℤ) = 0 * (n : ℤ) ^ 2 + 0 * n + 0 := count_surf (shp := dRF.shp) (cU := facesL fU) (cD := facesL fD) (TU := FU) (TD := FD) (by decide +kernel)
  (by decide +kernel) (by decide +kernel) 2 (by norm_num) 0 0 0 (by decide +kernel) (by decide +kernel) (by decide +kernel) n

/-! ### The gluing in space -/
def symL (l : List (Finset P3)) : Prop := ∀ π : Equiv.Perm (Fin 3), ∀ c ∈ l, c.image (act π) ∈ l
instance (l : List (Finset P3)) : Decidable (symL l) := by unfold symL; infer_instance

theorem surf_sym {cU cD : List (Finset P3)} (h : symL cU) (h' : symL cD) (n : ℕ) : symC (surf cU cD n) := by
  intro π c hc
  rw [mem_surf] at hc ⊢
  rcases hc with ⟨m, hm, a, ha, rfl⟩ | ⟨m, hm, a, ha, rfl⟩
  · exact Or.inl ⟨act π m, by rw [s3_act, hm], _, h π a ha, image_act_tr π m a⟩
  · exact Or.inr ⟨act π m, by rw [s3_act, hm], _, h' π a ha, image_act_tr π m a⟩

/-- **The gluing** for the surface cells: cells in space from the cells of a cone, a wall and a ray -/
theorem surf_glue (hB : IsBuild B k) {cU cD : List (Finset P3)} (h : symL cU) (h' : symL cD)
    (hv : ∀ c ∈ cU ++ cD, c.Nonempty ∧ cvx c ∧ c ≠ {(0, 0, 0)}) (n : ℕ) :
    ((spaceCells B (surf cU cD n)).card : ℤ) = glue k (fun w => (((surf cU cD n).filter (inW w)).card : ℤ)) := by
  obtain ⟨⟨w, Ry, hf⟩, hs, -⟩ := hB
  have hc : ∀ c ∈ surf cU cD n, ∃ m, ∃ a ∈ cU ++ cD, c = tr (dbl m) a := by
    intro c hc
    rcases mem_surf.mp hc with ⟨m, -, a, ha, rfl⟩ | ⟨m, -, a, ha, rfl⟩
    · exact ⟨m, a, List.mem_append_left _ ha, rfl⟩
    · exact ⟨m, a, List.mem_append_right _ ha, rfl⟩
  rw [spaceCells_card hf hs (surf_sym h h' n) (fun c hc' => by obtain ⟨m, a, ha, rfl⟩ := hc c hc'; exact cvx_tr _ (hv a ha).2.1)]
  have : cnt (surf cU cD n) ∅ = 0 := by
    rw [cnt, card_eq_zero, filter_eq_empty_iff]
    intro c hc' e
    obtain ⟨m, a, ha, rfl⟩ := hc c hc'
    rw [sI_empty (c := tr (dbl m) a) ((hv a ha).1.image _)] at e
    refine (hv a ha).2.2 (eq_singleton_iff_nonempty_unique_mem.mpr ⟨(hv a ha).1, fun p hp => ?_⟩)
    have h1 : add3 (dbl m) p ∈ tr (dbl m) a := mem_image_of_mem _ hp
    rw [e, mem_singleton] at h1
    obtain ⟨p1, p2, p3⟩ := p
    simp only [add3, dbl, Prod.mk.injEq] at h1 ⊢; omega
  rw [this]; simp

theorem surface_V (hB : IsBuild B k) (n : ℕ) : (spaceCells B (sV n)).card = k * (5 * n ^ 2 + 12 * n + 7) + 2 := by
  have h := surf_glue hB (cU := vertsL fU) (cD := vertsL fD) (by decide +kernel) (by decide +kernel) (by decide +kernel) n
  have h0 := nV0 n; have h1 := nV1 n; have h2 := nV2 n
  have : 2 * ((spaceCells B (sV n)).card : ℤ) = 2 * (k * (5 * n ^ 2 + 12 * n + 7) + 2) := by
    rw [sV, h]; simp only [glue]; linear_combination 2 * (k : ℤ) * h0 - 3 * k * h1 + (k + 2) * h2
  zify; linarith
theorem surface_E (hB : IsBuild B k) (n : ℕ) : (spaceCells B (sE n)).card = k * (12 * n ^ 2 + 27 * n + 15) := by
  have h := surf_glue hB (cU := edgesL fU) (cD := edgesL fD) (by decide +kernel) (by decide +kernel) (by decide +kernel) n
  have h0 := nE0 n; have h1 := nE1 n; have h2 := nE2 n
  have : 2 * ((spaceCells B (sE n)).card : ℤ) = 2 * (k * (12 * n ^ 2 + 27 * n + 15)) := by
    rw [sE, h]; simp only [glue]; linear_combination 2 * (k : ℤ) * h0 - 3 * k * h1 + (k + 2) * h2
  zify; linarith
theorem surface_F (hB : IsBuild B k) (n : ℕ) : (spaceCells B (sF n)).card = k * (7 * n ^ 2 + 15 * n + 8) := by
  have h := surf_glue hB (cU := facesL fU) (cD := facesL fD) (by decide +kernel) (by decide +kernel) (by decide +kernel) n
  have h0 := nF0 n; have h1 := nF1 n; have h2 := nF2 n
  have : 2 * ((spaceCells B (sF n)).card : ℤ) = 2 * (k * (7 * n ^ 2 + 15 * n + 8)) := by
    rw [sF, h]; simp only [glue]; linear_combination 2 * (k : ℤ) * h0 - 3 * k * h1 + (k + 2) * h2
  zify; linarith

/-- **The Euler characteristic of the surface is 2**, every depth n ≥ 0, every build. -/
theorem surface_euler (hB : IsBuild B k) (n : ℕ) :
    ((spaceCells B (sV n)).card : ℤ) - (spaceCells B (sE n)).card + (spaceCells B (sF n)).card = 2 := by
  rw [surface_V hB, surface_E hB, surface_F hB]; push_cast; ring

/-! ### The faces are the surface cells, and the corners are among the vertices -/

theorem toR_tr (m p : P3) : toR (add3 (dbl m) p) = (2 * (m.1 : ℝ) + p.1, 2 * (m.2.1 : ℝ) + p.2.1, 2 * (m.2.2 : ℝ) + p.2.2) := by
  simp [toR, add3, dbl]

theorem seg {S : Set R3} (hS : Convex ℝ S) {x y a : R3} (hx : x ∈ S) (hy : y ∈ S) {t : ℝ} (h0 : 0 ≤ t) (h1 : t ≤ 1)
    (e : a = (1 - t) • x + t • y) : a ∈ S := by rw [e]; exact hS hx hy (by linarith) h0 (by ring)

theorem tri {S : Set R3} (hS : Convex ℝ S) {x y z a : R3} (hx : x ∈ S) (hy : y ∈ S) (hz : z ∈ S) {s t : ℝ} (h0 : 0 ≤ s) (h1 : 0 ≤ t)
    (h2 : s + t ≤ 1) (e : a = (1 - s - t) • x + s • y + t • z) : a ∈ S := by
  rcases eq_or_lt_of_le h2 with h | h
  · rw [e, show 1 - s - t = 0 by linarith, zero_smul, zero_add]; exact hS hy hz h0 h1 h
  · rcases eq_or_lt_of_le h1 with h3 | h3
    · rw [e, ← h3, zero_smul, add_zero, sub_zero]; exact hS hx hy (by linarith) h0 (by ring)
    · have hd : 0 < 1 - t := by linarith
      have h4 : ((1 - s - t) / (1 - t)) • x + (s / (1 - t)) • y ∈ S :=
        hS hx hy (div_nonneg (by linarith) hd.le) (div_nonneg h0 hd.le) (by field_simp; ring)
      have h5 := hS h4 hz hd.le h1 (by ring)
      rw [smul_add, smul_smul, smul_smul, mul_div_cancel₀ _ hd.ne', mul_div_cancel₀ _ hd.ne'] at h5
      rw [e]; exact h5

theorem cell_convex (n : ℕ) (τ : Option (Fin 3)) (b : Bool) (m : P3) : Convex ℝ {a | cellIn n τ b m a} := by
  intro x hx y hy s t hs ht hst
  have hsm : sm (s • x + t • y) = s * sm x + t * sm y := by simp [sm]; ring
  have hb : bx m x → bx m y → bx m (s • x + t • y) := by
    intro h1 h2 i
    rw [g3_add, g3_smul, g3_smul]
    obtain ⟨a1, a2⟩ := h1 i; obtain ⟨b1, b2⟩ := h2 i
    have hs' : s = 1 - t := by linarith
    subst hs'
    constructor <;> nlinarith
  rcases τ with _ | i
  · refine ⟨hx.1, hb hx.2.1 hy.2.1, ?_⟩
    rw [hsm, hx.2.2, hy.2.2, ← add_mul, hst, one_mul]
  · cases b
    · refine ⟨hx.1, hb hx.2.1 hy.2.1, ?_, ?_⟩
      · rw [g3_add, g3_smul, g3_smul, hx.2.2.1, hy.2.2.1, ← add_mul, hst, one_mul]
      · rw [hsm]
        calc (2 * (s3 m : ℝ) + 5) = s * (2 * (s3 m : ℝ) + 5) + t * (2 * (s3 m : ℝ) + 5) := by rw [← add_mul, hst, one_mul]
          _ ≤ _ := add_le_add (mul_le_mul_of_nonneg_left hx.2.2.2 hs) (mul_le_mul_of_nonneg_left hy.2.2.2 ht)
    · refine ⟨hx.1, hb hx.2.1 hy.2.1, ?_, ?_⟩
      · rw [g3_add, g3_smul, g3_smul, hx.2.2.1, hy.2.2.1, ← add_mul, hst, one_mul]
      · rw [hsm]
        calc _ ≤ s * (2 * (s3 m : ℝ) + 3) + t * (2 * (s3 m : ℝ) + 3) :=
              add_le_add (mul_le_mul_of_nonneg_left hx.2.2.2 hs) (mul_le_mul_of_nonneg_left hy.2.2.2 ht)
          _ = _ := by rw [← add_mul, hst, one_mul]

/-- the corners of the cell (τ, b) at the origin -/
def cor (τ : Option (Fin 3)) (b : Bool) : Finset P3 :=
  match τ, b with
  | none, _ => {(2, 1, 0), (1, 2, 0), (0, 2, 1), (0, 1, 2), (1, 0, 2), (2, 0, 1)}
  | some i, true => (![{(2, 0, 0), (2, 1, 0), (2, 0, 1)}, {(0, 2, 0), (1, 2, 0), (0, 2, 1)}, {(0, 0, 2), (1, 0, 2), (0, 1, 2)}] : Fin 3 → Finset P3) i
  | some i, false => (![{(2, 2, 2), (2, 1, 2), (2, 2, 1)}, {(2, 2, 2), (1, 2, 2), (2, 2, 1)}, {(2, 2, 2), (1, 2, 2), (2, 1, 2)}] : Fin 3 → Finset P3) i

theorem hull_cell {n : ℕ} {x : Ix} (hx : x ∈ idx n) : hull (tr (dbl x.2.2) (cor x.1 x.2.1)) = {a | cellIn n x.1 x.2.1 x.2.2 a} := by
  obtain ⟨τ, b, m⟩ := x
  have hm : if b then s3 m = n else s3 m + 1 = n := by
    rcases mem_idx.mp hx with ⟨rfl, h⟩ | ⟨rfl, -, h⟩ <;> simpa using h
  have hτ : τ = none → b = true := by
    rintro rfl; rcases mem_idx.mp hx with ⟨h, -⟩ | ⟨-, h, -⟩
    · exact h
    · exact absurd rfl h
  have hs : (s3 m : ℝ) = m.1 + m.2.1 + m.2.2 := by simp [s3]
  simp only
  apply Set.Subset.antisymm
  · refine convexHull_min ?_ (cell_convex n τ b m)
    rintro _ ⟨p, hp, rfl⟩
    obtain ⟨o, ho, rfl⟩ := mem_image.mp (mem_coe.mp hp)
    rw [Set.mem_ofPred_eq, toR_tr]
    rcases τ with _ | i
    · obtain rfl := hτ rfl
      simp only [cor, mem_insert, mem_singleton] at ho
      rcases ho with rfl | rfl | rfl | rfl | rfl | rfl <;>
        exact ⟨hm, fun i => by fin_cases i <;> simp, by simp [sm, hs]; ring⟩
    · cases b <;> fin_cases i <;> simp [cor] at ho <;> rcases ho with rfl | rfl | rfl <;>
        exact ⟨hm, fun i => by fin_cases i <;> simp, by simp, by simp [sm, hs]; linarith⟩
  · rintro ⟨x, y, z⟩ ha
    have V : ∀ o ∈ cor τ b, ((2 * (m.1 : ℝ) + o.1, 2 * (m.2.1 : ℝ) + o.2.1, 2 * (m.2.2 : ℝ) + o.2.2) : R3) ∈
        hull (tr (dbl m) (cor τ b)) := fun o ho => by
      rw [← toR_tr]; exact subset_convexHull ℝ _ ⟨_, mem_coe.mpr (mem_image_of_mem _ ho), rfl⟩
    have C : Convex ℝ (hull (tr (dbl m) (cor τ b))) := convex_convexHull ℝ _
    rcases τ with _ | i
    · obtain ⟨-, hb, hS⟩ := ha
      have b0 := hb 0; have b1 := hb 1; have b2 := hb 2
      simp [sm] at b0 b1 b2 hS
      rw [hs] at hS
      have v1 := V (2, 1, 0) (by simp [cor]); have v2 := V (1, 2, 0) (by simp [cor]); have v3 := V (0, 2, 1) (by simp [cor])
      have v4 := V (0, 1, 2) (by simp [cor]); have v5 := V (1, 0, 2) (by simp [cor]); have v6 := V (2, 0, 1) (by simp [cor])
      simp only [Nat.cast_ofNat, Nat.cast_one, Nat.cast_zero] at v1 v2 v3 v4 v5 v6
      rcases le_total z (2 * m.2.2 + 1) with hz | hz
      · have p1 := seg C v1 v6 (a := (2 * (m.1 : ℝ) + 2, 2 * (m.2.1 : ℝ) + 1 - (z - 2 * m.2.2), z)) (t := z - 2 * m.2.2)
          (by linarith) (by linarith) (by ext <;> simp <;> ring)
        have p2 := seg C v2 v3 (a := (2 * (m.1 : ℝ) + 1 - (z - 2 * m.2.2), 2 * (m.2.1 : ℝ) + 2, z)) (t := z - 2 * m.2.2)
          (by linarith) (by linarith) (by ext <;> simp <;> ring)
        have hd : 0 < 1 + (z - 2 * (m.2.2 : ℝ)) := by linarith
        refine seg C p1 p2 (t := (2 * m.1 + 2 - x) / (1 + (z - 2 * m.2.2))) (div_nonneg (by linarith) hd.le)
          ((div_le_one hd).mpr (by linarith)) ?_
        ext <;> simp <;> field_simp <;> first | (ring; done) | linear_combination (1 + (z - 2 * (m.2.2 : ℝ))) * hS
      · have p1 := seg C v6 v5 (a := (2 * (m.1 : ℝ) + 3 - (z - 2 * m.2.2), 2 * (m.2.1 : ℝ), z)) (t := z - 2 * m.2.2 - 1)
          (by linarith) (by linarith) (by ext <;> simp <;> ring)
        have p2 := seg C v3 v4 (a := (2 * (m.1 : ℝ), 2 * (m.2.1 : ℝ) + 3 - (z - 2 * m.2.2), z)) (t := z - 2 * m.2.2 - 1)
          (by linarith) (by linarith) (by ext <;> simp <;> ring)
        have hd : 0 < 3 - (z - 2 * (m.2.2 : ℝ)) := by linarith
        refine seg C p1 p2 (t := (y - 2 * m.2.1) / (3 - (z - 2 * m.2.2))) (div_nonneg (by linarith) hd.le)
          ((div_le_one hd).mpr (by linarith)) ?_
        ext <;> simp <;> field_simp <;> first | (ring; done) | linear_combination (3 - (z - 2 * (m.2.2 : ℝ))) * hS
    · cases b
      · obtain ⟨-, hb, he, hS⟩ := ha
        have b0 := hb 0; have b1 := hb 1; have b2 := hb 2
        simp [sm] at b0 b1 b2 hS
        rw [hs] at hS
        fin_cases i <;> simp at he <;> subst he
        · exact tri C (V (2, 2, 2) (by simp [cor])) (V (2, 1, 2) (by simp [cor])) (V (2, 2, 1) (by simp [cor]))
            (s := 2 * m.2.1 + 2 - y) (t := 2 * m.2.2 + 2 - z) (by linarith) (by linarith) (by linarith) (by ext <;> simp <;> ring)
        · exact tri C (V (2, 2, 2) (by simp [cor])) (V (1, 2, 2) (by simp [cor])) (V (2, 2, 1) (by simp [cor]))
            (s := 2 * m.1 + 2 - x) (t := 2 * m.2.2 + 2 - z) (by linarith) (by linarith) (by linarith) (by ext <;> simp <;> ring)
        · exact tri C (V (2, 2, 2) (by simp [cor])) (V (1, 2, 2) (by simp [cor])) (V (2, 1, 2) (by simp [cor]))
            (s := 2 * m.1 + 2 - x) (t := 2 * m.2.1 + 2 - y) (by linarith) (by linarith) (by linarith) (by ext <;> simp <;> ring)
      · obtain ⟨-, hb, he, hS⟩ := ha
        have b0 := hb 0; have b1 := hb 1; have b2 := hb 2
        simp [sm] at b0 b1 b2 hS
        rw [hs] at hS
        fin_cases i <;> simp at he <;> subst he
        · exact tri C (V (2, 0, 0) (by simp [cor])) (V (2, 1, 0) (by simp [cor])) (V (2, 0, 1) (by simp [cor]))
            (s := y - 2 * m.2.1) (t := z - 2 * m.2.2) (by linarith) (by linarith) (by linarith) (by ext <;> simp <;> ring)
        · exact tri C (V (0, 2, 0) (by simp [cor])) (V (1, 2, 0) (by simp [cor])) (V (0, 2, 1) (by simp [cor]))
            (s := x - 2 * m.1) (t := z - 2 * m.2.2) (by linarith) (by linarith) (by linarith) (by ext <;> simp <;> ring)
        · exact tri C (V (0, 0, 2) (by simp [cor])) (V (1, 0, 2) (by simp [cor])) (V (0, 1, 2) (by simp [cor]))
            (s := x - 2 * m.1) (t := y - 2 * m.2.1) (by linarith) (by linarith) (by linarith) (by ext <;> simp <;> ring)

theorem facesU_cor : ∀ a, a ∈ facesL fU ↔ ∃ τ : Option (Fin 3), a = cor τ true := by
  intro a
  have h1 : ∀ τ : Option (Fin 3), cor τ true ∈ facesL fU := by decide +kernel
  have h2 : ∀ a ∈ facesL fU, ∃ τ : Option (Fin 3), a = cor τ true := by decide +kernel
  exact ⟨h2 a, by rintro ⟨τ, rfl⟩; exact h1 τ⟩
theorem facesD_cor : ∀ a, a ∈ facesL fD ↔ ∃ i : Fin 3, a = cor (some i) false := by
  intro a
  have h1 : ∀ i : Fin 3, cor (some i) false ∈ facesL fD := by decide +kernel
  have h2 : ∀ a ∈ facesL fD, ∃ i : Fin 3, a = cor (some i) false := by decide +kernel
  exact ⟨h2 a, by rintro ⟨i, rfl⟩; exact h1 i⟩

/-- **The faces of the complex are exactly the surface cells.** -/
theorem surface_faces (B : List Tet) (n : ℕ) : spaceCells B (sF n) = sCells B n := by
  classical
  have key : ∀ T, ∀ x ∈ idx n, poly T (tr (dbl x.2.2) (cor x.1 x.2.1)) = cellS n T x := fun T x hx => by
    rw [poly_eq, hull_cell hx]; rfl
  have e : sF n = (idx n).image (fun x => tr (dbl x.2.2) (cor x.1 x.2.1)) := by
    ext c
    rw [sF, mem_surf, mem_image]
    constructor
    · rintro (⟨m, hm, a, ha, rfl⟩ | ⟨m, hm, a, ha, rfl⟩)
      · obtain ⟨τ, rfl⟩ := (facesU_cor a).mp ha
        exact ⟨(τ, true, m), mem_idx.mpr (Or.inl ⟨rfl, hm⟩), rfl⟩
      · obtain ⟨i, rfl⟩ := (facesD_cor a).mp ha
        exact ⟨(some i, false, m), mem_idx.mpr (Or.inr ⟨rfl, by simp, hm⟩), rfl⟩
    · rintro ⟨⟨τ, b, m⟩, hx, rfl⟩
      rcases mem_idx.mp hx with ⟨rfl, h⟩ | ⟨rfl, h0, h⟩
      · exact Or.inl ⟨m, h, _, (facesU_cor _).mpr ⟨τ, rfl⟩, rfl⟩
      · obtain ⟨i, rfl⟩ := Option.ne_none_iff_exists'.mp h0
        exact Or.inr ⟨m, h, _, (facesD_cor _).mpr ⟨i, rfl⟩, rfl⟩
  ext K
  rw [e]
  simp only [spaceCells, sCells, mem_image, mem_product, List.mem_toFinset]
  constructor
  · rintro ⟨⟨T, c⟩, ⟨hT, x, hx, rfl⟩, rfl⟩; exact ⟨(T, x), ⟨hT, hx⟩, (key T x hx).symm⟩
  · rintro ⟨⟨T, x⟩, ⟨hT, hx⟩, rfl⟩; exact ⟨(T, _), ⟨hT, x, hx, rfl⟩, key T x hx⟩

/-- the union of the faces is the boundary of the filled build -/
theorem surface_union (hB : IsBuild B k) (n : ℕ) : ⋃ K ∈ spaceCells B (sF n), K = frontier (filled B n) := by
  rw [surface_faces]; exact sCells_cover hB n

theorem cand_vert {n : ℕ} {p : P3} (hp : isC n p) : {p} ∈ sV n := by
  obtain ⟨x, y, z⟩ := p
  have key : ∀ m o : P3, add3 (dbl m) o = (x, y, z) → tr (dbl m) {o} = {(x, y, z)} := fun m o h => by rw [tr, image_singleton, h]
  rw [sV, mem_surf]
  have U : ∀ m o : P3, s3 m = n → {o} ∈ vertsL fU → add3 (dbl m) o = (x, y, z) →
      ∃ m, s3 m = n ∧ ∃ a ∈ vertsL fU, {(x, y, z)} = tr (dbl m) a := fun m o h1 h2 h3 => ⟨m, h1, _, h2, (key m o h3).symm⟩
  have hp' := (isC_g n _).mp hp
  have hs := s3_g (x, y, z)
  simp [g3] at hs
  rcases hp' with ⟨he, hl⟩ | ⟨ho, hl, hb⟩ | ⟨he, hl, h2⟩
  · have h0 := he 0; have h1 := he 1; have h2 := he 2
    simp [g3] at h0 h1 h2
    left
    rcases (by omega : 2 ≤ x ∨ 2 ≤ y ∨ 2 ≤ z) with h | h | h
    · exact U (x / 2 - 1, y / 2, z / 2) (2, 0, 0) (by simp only [s3]; omega) (by decide) (by simp only [add3, dbl, Prod.mk.injEq]; omega)
    · exact U (x / 2, y / 2 - 1, z / 2) (0, 2, 0) (by simp only [s3]; omega) (by decide) (by simp only [add3, dbl, Prod.mk.injEq]; omega)
    · exact U (x / 2, y / 2, z / 2 - 1) (0, 0, 2) (by simp only [s3]; omega) (by decide) (by simp only [add3, dbl, Prod.mk.injEq]; omega)
  · rw [Fin.sum_univ_three] at ho
    have h0 := hb 0; have h1 := hb 1; have h2 := hb 2
    simp [g3] at h0 h1 h2 ho
    left
    rcases (by omega : x % 2 = 1 ∧ 2 ≤ y ∨ x % 2 = 1 ∧ 2 ≤ z ∨ y % 2 = 1 ∧ 2 ≤ x ∨ y % 2 = 1 ∧ 2 ≤ z ∨ z % 2 = 1 ∧ 2 ≤ x ∨
      z % 2 = 1 ∧ 2 ≤ y) with h | h | h | h | h | h
    · exact U (x / 2, y / 2 - 1, z / 2) (1, 2, 0) (by simp only [s3]; omega) (by decide) (by simp only [add3, dbl, Prod.mk.injEq]; omega)
    · exact U (x / 2, y / 2, z / 2 - 1) (1, 0, 2) (by simp only [s3]; omega) (by decide) (by simp only [add3, dbl, Prod.mk.injEq]; omega)
    · exact U (x / 2 - 1, y / 2, z / 2) (2, 1, 0) (by simp only [s3]; omega) (by decide) (by simp only [add3, dbl, Prod.mk.injEq]; omega)
    · exact U (x / 2, y / 2, z / 2 - 1) (0, 1, 2) (by simp only [s3]; omega) (by decide) (by simp only [add3, dbl, Prod.mk.injEq]; omega)
    · exact U (x / 2 - 1, y / 2, z / 2) (2, 0, 1) (by simp only [s3]; omega) (by decide) (by simp only [add3, dbl, Prod.mk.injEq]; omega)
    · exact U (x / 2, y / 2 - 1, z / 2) (0, 2, 1) (by simp only [s3]; omega) (by decide) (by simp only [add3, dbl, Prod.mk.injEq]; omega)
  · have h0 := he 0; have h1 := he 1; have h2' := he 2
    have k0 := h2 0; have k1 := h2 1; have k2 := h2 2
    simp [g3] at h0 h1 h2' k0 k1 k2
    right
    exact ⟨(x / 2 - 1, y / 2 - 1, z / 2 - 1), by simp only [s3]; omega, {(2, 2, 2)}, by decide,
      (key _ _ (by simp only [add3, dbl, Prod.mk.injEq]; omega)).symm⟩

/-- **Every corner of the surface is a vertex of the complex.** -/
theorem corner_vertex (hB : IsBuild B k) {n : ℕ} {X : R3} (h : IsCorner (filled B n) X) : {X} ∈ spaceCells B (sV n) := by
  classical
  obtain ⟨T, hT, p, hp, rfl⟩ := corner_lattice hB h
  refine mem_image.mpr ⟨(T, {p}), mem_product.mpr ⟨List.mem_toFinset.mpr hT, cand_vert hp⟩, ?_⟩
  simp [poly_eq, hull]

/-- the five builds: V − E + F = 2 at every depth n -/
theorem surface_euler_five (n : ℕ) : ∀ x ∈ [(dodecahedron.body, 30), (icosahedron.body, 10), (cube.body, 12), (tetrahedron.body, 2),
    (octahedron.body, 4)], IsBuild x.1 x.2 ∧
    ((spaceCells x.1 (sV n)).card : ℤ) - (spaceCells x.1 (sE n)).card + (spaceCells x.1 (sF n)).card = 2 := by
  have f : ∀ {B : List Tet} {k : ℕ}, IsBuild B k → IsBuild B k ∧
    ((spaceCells B (sV n)).card : ℤ) - (spaceCells B (sE n)).card + (spaceCells B (sF n)).card = 2 := fun h => ⟨h, surface_euler h n⟩
  intro x hx
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hx
  rcases hx with rfl | rfl | rfl | rfl | rfl
  exacts [f build_dodecahedron, f build_icosahedron, f build_cube, f build_tetrahedron, f build_octahedron]

/-- check: the octahedron body has V, E, F = 30, 60, 32; control: V = 31 is refuted -/
theorem check_euler : (spaceCells octahedron.body (sV 0)).card = 30 ∧ (spaceCells octahedron.body (sE 0)).card = 60 ∧
    (spaceCells octahedron.body (sF 0)).card = 32 ∧ ¬ (spaceCells octahedron.body (sV 0)).card = 31 := by
  rw [surface_V build_octahedron, surface_E build_octahedron, surface_F build_octahedron]; norm_num

end HeptaCells

#print axioms HeptaCells.surface_V
#print axioms HeptaCells.surface_E
#print axioms HeptaCells.surface_F
#print axioms HeptaCells.surface_euler
#print axioms HeptaCells.surface_union
#print axioms HeptaCells.corner_vertex
#print axioms HeptaCells.check_euler
#print axioms HeptaCells.surface_euler_five
