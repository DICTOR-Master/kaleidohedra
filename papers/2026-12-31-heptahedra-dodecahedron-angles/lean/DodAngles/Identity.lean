module

public import HeptaFormula.DodBound

@[expose] public section

/-!
# The dodecahedron: `a(n) = F(n) - X(n)` with `X(n) ≥ 0` (Theorem 2 of the paper)

The bound `aw_dod_le` of `HeptaFormula.DodBound` covers every node of whole shell `n ≥ 1` off the axis by the vectors of
the finite set `R n`. Here the covering vectors are listed with repetition (`covL n`: the reduced pairs of the 12 axis
cones, the 6 mirror directions, the 12 corner rays kept, the reduced pairs of the 54 + 6 walls, and the triples with all
entries positive of the 36 full and 12 halved middle cones), and we prove:

* `covL_length`: the list has exactly `F(n)` entries (`fDb n`);
* `covL_ne`: no entry is the zero vector (no entry lies on the axis);
* `covL_present`: every entry points the same way round the axis as some node of whole shell `n` off the axis
  (the converse of `cover`: every listed ray is present);
* `aw_eq_classes`: hence `a(n)` is the number of direction classes of the list;
* `aw_add_X`: `a(n) + X(n) = F(n)`, with `X(n)` the length of the list less its number of classes, that is
  (`X_eq_sum`) the sum over the classes of (number of listed rays in the class − 1): the number of coincidences.

With Claude (Anthropic).
-/

open HeptaAngles HeptaFormula HeptaFormula.Dod

namespace DodAngles

macro "zvring'" : tactic => `(tactic| (
  simp only [lin3n, lin, zvAdd, zvZsmul, zpAdd, zpZsmul, Dod.comb, zvZero, Prod.mk.injEq]
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> push_cast <;> ring))

/-! ## Finite facts on the listed cones, checked by the kernel -/

/-- `U · w > 0`. -/
def pw (U w : ZV) : Bool := zpPos (zvDot U w)

/-- Some `w` has positive product with both vectors. -/
def nz2 (g : ZV × ZV) : Bool := [zvAdd g.1 g.2, g.1, g.2].any (fun w => pw g.1 w && pw g.2 w)

/-- Some `w` has positive product with all three vectors. -/
def nz3 (T : Tet) : Bool :=
  [zvAdd (zvAdd T.1 T.2.1) T.2.2, zvAdd T.1 T.2.1, zvAdd T.1 T.2.2, zvAdd T.2.1 T.2.2].any
    (fun w => pw T.1 w && pw T.2.1 w && pw T.2.2 w)

lemma cert_nz_ax : axisG.all nz2 = true := by decide +kernel
lemma cert_nz_reg : regG.all nz2 = true := by decide +kernel
lemma cert_nz_mid : midG.all nz2 = true := by decide +kernel
lemma cert_nz_bd : bdG.all (fun U => pw U U) = true := by decide +kernel
lemma cert_nz_edge : edgeG.all (fun U => pw U U) = true := by decide +kernel
lemma cert_nz_full : fullG.all nz3 = true := by decide +kernel
lemma cert_nz_half : halfG.all nz3 = true := by decide +kernel

/-- Each axis pair is two corners of a projected cone whose third corner (the axis corner) projects to 0. -/
lemma cert_ax_shape : axisG.all (fun g => PB.any (fun T =>
    (decide (g = (T.1, T.2.1)) && decide (T.2.2 = zvZero)) || (decide (g = (T.1, T.2.2)) && decide (T.2.1 = zvZero))))
    = true := by decide +kernel

/-- Each wall pair is two corners of a projected cone. -/
lemma cert_wall_shape : (regG ++ midG).all (fun g => PB.any (fun T =>
    decide (g = (T.1, T.2.1)) || decide (g = (T.1, T.2.2)) || decide (g = (T.2.1, T.2.2)))) = true := by
  decide +kernel

/-- Each listed corner ray is a corner of a projected cone. -/
lemma cert_corner_shape : (bdG ++ edgeG).all (fun U => PB.any (fun T =>
    decide (U = T.1) || decide (U = T.2.1) || decide (U = T.2.2))) = true := by decide +kernel

lemma cert_full_shape : fullG.all (fun T => PB.any (fun T2 => decide (T = T2))) = true := by decide +kernel

lemma cert_half_shape : halfG.all (fun T => PB.any (fun T2 => decide ((T.2.1, T.1, T.2.2) = T2))) = true := by
  decide +kernel

/-! ## The list of covering vectors -/

/-- The covering vectors of whole shell `n`, with repetition. -/
noncomputable def covL (n : ℕ) : List ZV :=
  axisG.flatMap (fun g => (sector (2 * n + 3) (presO n)).toList.map (Dod.comb g)) ++ bdG ++ edgeG ++
    regG.flatMap (fun g => (wallSec n).toList.map (Dod.comb g)) ++
    midG.flatMap (fun g => ((wallSec n).erase (1, 1)).toList.map (Dod.comb g)) ++
    fullG.flatMap (fun T => (posNC n).toList.map (lin3n T)) ++
    halfG.flatMap (fun T => (posNC n \ mirNC n).toList.map (lin3n T))

lemma len_fm {β γ : Type} (L : List γ) (f : γ → List β) (K : ℕ) (h : ∀ g, (f g).length = K) :
    (L.flatMap f).length = L.length * K := by
  induction L with
  | nil => simp
  | cons a l ih => rw [List.flatMap_cons, List.length_append, ih, h, List.length_cons]; ring

/-- **The list has exactly `F(n)` entries.** -/
theorem covL_length {n : ℕ} (hn : 1 ≤ n) : (covL n).length = fDb n := by
  obtain ⟨l1, l2, l3, l4, l5, l6, l7⟩ := lens
  have h11 : (1, 1) ∈ wallSec n := (HeptaFormula.Ico.mem_wallSec hn).mpr ⟨le_refl _, le_refl _, by norm_num, by unfold wallPres; omega⟩
  have hs : mirNC n ⊆ posNC n := Finset.filter_subset _ _
  have hMP : (mirNC n).card ≤ (posNC n).card := Finset.card_le_card hs
  unfold covL
  simp only [List.length_append]
  rw [len_fm _ _ _ (fun g => by rw [List.length_map, Finset.length_toList]),
    len_fm _ _ _ (fun g => by rw [List.length_map, Finset.length_toList]),
    len_fm _ _ _ (fun g => by rw [List.length_map, Finset.length_toList]),
    len_fm _ _ _ (fun g => by rw [List.length_map, Finset.length_toList]),
    len_fm _ _ _ (fun g => by rw [List.length_map, Finset.length_toList]),
    Finset.card_erase_of_mem h11, Finset.card_sdiff_of_subset hs, l1, l2, l3, l4, l5, l6, l7,
    card_sector_psi, card_wallSec hn]
  rw [card_mirNC_eq hn] at hMP ⊢
  have hP := two_card_posNC hn
  have hsq : 9 * n * n = 9 * (n * n) := by ring
  have hsq2 : 216 * n * n = 216 * (n * n) := by ring
  have hpar : (n * n) % 2 = n % 2 := by
    rcases Nat.mod_two_eq_zero_or_one n with h | h <;> simp [Nat.mul_mod, h]
  unfold fDb
  rw [hsq] at hP
  rw [hsq2]
  generalize n * n = N at hP hpar ⊢
  split_ifs <;> omega

/-- The covering set `R n` of the bound lies in the list. -/
lemma mem_covL_of_R {n : ℕ} {y : ZV} (h : y ∈ R n) : y ∈ covL n := by
  simp only [R, Rax, Rreg, Rmid, Rfull, Rhalf, Finset.mem_union, Finset.mem_biUnion, List.mem_toFinset,
    Finset.mem_image] at h
  simp only [covL, List.mem_append, List.mem_flatMap, List.mem_map, Finset.mem_toList]
  tauto

/-! ## No listed vector is zero -/

lemma ne_of_pos {X w : ZV} (h : 0 < ev (zvDot X w)) : X ≠ zvZero := by
  rintro rfl
  simp [zvDot, zvZero, zpMul, zpAdd, ev] at h

lemma ev_dot_comb (g : ZV × ZV) (p q : ℕ) (c : ZV) :
    ev (zvDot (Dod.comb g (p, q)) c) = p * ev (zvDot g.1 c) + q * ev (zvDot g.2 c) := by
  simp only [Dod.comb, zvDot, zvAdd, zvZsmul, ev_add, ev_mul, ev_zsmul]
  push_cast; ring

lemma comb_ne {g : ZV × ZV} (hg : nz2 g = true) {p q : ℕ} (hp : 1 ≤ p) (hq : 1 ≤ q) : Dod.comb g (p, q) ≠ zvZero := by
  obtain ⟨w, -, hw⟩ := List.any_eq_true.mp hg
  simp only [pw, Bool.and_eq_true, zpPos_iff] at hw
  refine ne_of_pos (w := w) ?_
  rw [ev_dot_comb]
  have hp' : (1 : ℝ) ≤ p := by exact_mod_cast hp
  have hq' : (1 : ℝ) ≤ q := by exact_mod_cast hq
  nlinarith [hw.1, hw.2]

lemma lin_ne {T : Tet} (hT : nz3 T = true) {t : ℕ × ℕ × ℕ} (h1 : 1 ≤ t.1) (h2 : 1 ≤ t.2.1) (h3 : 1 ≤ t.2.2) :
    lin3n T t ≠ zvZero := by
  obtain ⟨w, -, hw⟩ := List.any_eq_true.mp hT
  simp only [pw, Bool.and_eq_true, zpPos_iff] at hw
  refine ne_of_pos (w := w) ?_
  show 0 < ev (zvDot (lin T t.1 t.2.1 t.2.2) w)
  rw [ev_dot_lin]
  have h1' : (1 : ℝ) ≤ t.1 := by exact_mod_cast h1
  have h2' : (1 : ℝ) ≤ t.2.1 := by exact_mod_cast h2
  have h3' : (1 : ℝ) ≤ t.2.2 := by exact_mod_cast h3
  nlinarith [hw.1.1, hw.1.2, hw.2]

lemma corner_ne {U : ZV} (h : pw U U = true) : U ≠ zvZero := by
  simp only [pw, zpPos_iff] at h
  exact ne_of_pos h

lemma sec_pos {B : ℕ} {P : ℕ → Prop} [DecidablePred P] {pq : ℕ × ℕ} (h : pq ∈ sector B P) : 1 ≤ pq.1 ∧ 1 ≤ pq.2 := by
  simp only [sector, Finset.mem_filter] at h
  exact ⟨h.2.1, h.2.2.1⟩

lemma pos_pos {n : ℕ} {t : ℕ × ℕ × ℕ} (h : t ∈ posNC n) : 1 ≤ t.1 ∧ 1 ≤ t.2.1 ∧ 1 ≤ t.2.2 := by
  obtain ⟨a, b, c⟩ := t
  obtain ⟨h1, h2, h3, -⟩ := mem_posNC_mk.mp h
  exact ⟨h1, h2, h3⟩

/-- **No listed vector is zero.** -/
theorem covL_ne {n : ℕ} {y : ZV} (hy : y ∈ covL n) : y ≠ zvZero := by
  simp only [covL, List.mem_append, List.mem_flatMap, List.mem_map, Finset.mem_toList] at hy
  rcases hy with ((((((⟨g, hg, pq, hpq, rfl⟩ | h) | h) | ⟨g, hg, pq, hpq, rfl⟩) | ⟨g, hg, pq, hpq, rfl⟩) |
    ⟨T, hT, t, ht, rfl⟩) | ⟨T, hT, t, ht, rfl⟩)
  · exact comb_ne (List.all_eq_true.mp cert_nz_ax g hg) (sec_pos hpq).1 (sec_pos hpq).2
  · exact corner_ne (List.all_eq_true.mp cert_nz_bd y h)
  · exact corner_ne (List.all_eq_true.mp cert_nz_edge y h)
  · exact comb_ne (List.all_eq_true.mp cert_nz_reg g hg) (sec_pos hpq).1 (sec_pos hpq).2
  · have hpq' := (Finset.mem_erase.mp hpq).2
    exact comb_ne (List.all_eq_true.mp cert_nz_mid g hg) (sec_pos hpq').1 (sec_pos hpq').2
  · obtain ⟨h1, h2, h3⟩ := pos_pos ht
    exact lin_ne (List.all_eq_true.mp cert_nz_full T hT) h1 h2 h3
  · obtain ⟨h1, h2, h3⟩ := pos_pos (Finset.mem_sdiff.mp ht).1
    exact lin_ne (List.all_eq_true.mp cert_nz_half T hT) h1 h2 h3

/-! ## Every listed vector is present -/

lemma ncw {n a b c : ℕ} (h : NC n a b c) : (a, b, c) ∈ wcoef n := (wcoef_iff n a b c).mpr h

/-- A positive multiple of `y` is the projection of a node of whole shell `n`. -/
lemma node_of {n : ℕ} {T : Tet} (hT : T ∈ PB) {m : ℕ × ℕ × ℕ} (hm : m ∈ wcoef n) {y : ZV} (hy : y ≠ zvZero)
    {k : ℕ} (hk : 0 < k) (e : lin3n T m = zvZsmul k y) :
    ∃ X ∈ wnodes dodBody n, proj dA X ≠ zvZero ∧ sameDir (proj dA X) y := by
  rw [← PB_eq] at hT
  obtain ⟨T0, hT0, rfl⟩ := List.mem_map.mp hT
  refine ⟨lin3n T0 m, (mem_wnodes _ _ _).mpr ⟨T0, hT0, m, hm, rfl⟩, ?_⟩
  have ep : proj dA (lin3n T0 m) = zvZsmul k y := by
    rw [← e]; exact proj_lin dA T0 m.1 m.2.1 m.2.2
  rw [ep]
  have hs : sameDir (zvZsmul k y) y := sd_smul_left hk (sd_refl hy)
  exact ⟨(sd_ne hs).1, hs⟩

lemma presO_node {n p q : ℕ} (hp : 1 ≤ p) (hq : 1 ≤ q) (h : presO n (p + q)) :
    ∃ k r, 0 < k ∧ NC n (k * p) (k * q) r := by
  unfold presO at h
  rcases h with ⟨he, hle⟩ | ⟨ho, hle⟩
  · refine ⟨2, 2 * n + 2 - 2 * (p + q), by norm_num, ?_⟩
    unfold NC; omega
  · refine ⟨1, 2 * n + 3 - (p + q), one_pos, ?_⟩
    unfold NC odd1; omega

lemma ax_present {n : ℕ} {g : ZV × ZV} (hg : g ∈ axisG) {pq : ℕ × ℕ} (hpq : pq ∈ sector (2 * n + 3) (presO n)) :
    ∃ X ∈ wnodes dodBody n, proj dA X ≠ zvZero ∧ sameDir (proj dA X) (Dod.comb g pq) := by
  obtain ⟨p, q⟩ := pq
  obtain ⟨hp, hq, -, hpr⟩ := (mem_sector _ _ (presO_le n) p q).mp hpq
  have hy := comb_ne (List.all_eq_true.mp cert_nz_ax g hg) hp hq
  obtain ⟨k, r, hk, hNC⟩ := presO_node hp hq hpr
  obtain ⟨T, hT, hsh⟩ := List.any_eq_true.mp (List.all_eq_true.mp cert_ax_shape g hg)
  obtain ⟨T1, T2, T3⟩ := T
  simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at hsh
  rcases hsh with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
  · exact node_of hT (ncw hNC) hy hk (by zvring')
  · have hm : (k * p, r, k * q) ∈ wcoef n := wcoef_perm (ncw hNC) _ (by simp [perms3])
    exact node_of hT hm hy hk (by zvring')

lemma wall_present {n : ℕ} (hn : 1 ≤ n) {g : ZV × ZV} (hg : g ∈ regG ++ midG) (hnz : nz2 g = true) {pq : ℕ × ℕ}
    (hpq : pq ∈ wallSec n) : ∃ X ∈ wnodes dodBody n, proj dA X ≠ zvZero ∧ sameDir (proj dA X) (Dod.comb g pq) := by
  obtain ⟨p, q⟩ := pq
  obtain ⟨hp, hq, -, hpr⟩ := (HeptaFormula.Ico.mem_wallSec hn).mp hpq
  have hy := comb_ne hnz hp hq
  obtain ⟨k, hk, hNC⟩ := wall_if hn hp hq hpr
  obtain ⟨T, hT, hsh⟩ := List.any_eq_true.mp (List.all_eq_true.mp cert_wall_shape g hg)
  obtain ⟨T1, T2, T3⟩ := T
  simp only [Bool.or_eq_true, decide_eq_true_eq] at hsh
  rcases hsh with (rfl | rfl) | rfl
  · exact node_of hT (ncw hNC) hy hk (by zvring')
  · have hm : (k * p, 0, k * q) ∈ wcoef n := wcoef_perm (ncw hNC) _ (by simp [perms3])
    exact node_of hT hm hy hk (by zvring')
  · have hm : (0, k * p, k * q) ∈ wcoef n := wcoef_perm (ncw hNC) _ (by simp [perms3])
    exact node_of hT hm hy hk (by zvring')

lemma corner_present {n : ℕ} (hn : 1 ≤ n) {U : ZV} (hU : U ∈ bdG ++ edgeG) (hy : U ≠ zvZero) :
    ∃ X ∈ wnodes dodBody n, proj dA X ≠ zvZero ∧ sameDir (proj dA X) U := by
  have hNC : NC n (2 * n) 0 0 := by unfold NC; omega
  obtain ⟨T, hT, hsh⟩ := List.any_eq_true.mp (List.all_eq_true.mp cert_corner_shape U hU)
  obtain ⟨T1, T2, T3⟩ := T
  simp only [Bool.or_eq_true, decide_eq_true_eq] at hsh
  have hk : 0 < 2 * n := by omega
  rcases hsh with (rfl | rfl) | rfl
  · exact node_of hT (ncw hNC) hy hk (by zvring')
  · have hm : (0, 2 * n, 0) ∈ wcoef n := wcoef_perm (ncw hNC) _ (by simp [perms3])
    exact node_of hT hm hy hk (by zvring')
  · have hm : (0, 0, 2 * n) ∈ wcoef n := wcoef_perm (ncw hNC) _ (by simp [perms3])
    exact node_of hT hm hy hk (by zvring')

/-- **Every listed vector points the same way as a node of whole shell `n` off the axis.** -/
theorem covL_present {n : ℕ} (hn : 1 ≤ n) {y : ZV} (hy : y ∈ covL n) :
    ∃ X ∈ wnodes dodBody n, proj dA X ≠ zvZero ∧ sameDir (proj dA X) y := by
  have hy0 := covL_ne hy
  simp only [covL, List.mem_append, List.mem_flatMap, List.mem_map, Finset.mem_toList] at hy
  rcases hy with ((((((⟨g, hg, pq, hpq, rfl⟩ | h) | h) | ⟨g, hg, pq, hpq, rfl⟩) | ⟨g, hg, pq, hpq, rfl⟩) |
    ⟨T, hT, t, ht, rfl⟩) | ⟨T, hT, t, ht, rfl⟩)
  · exact ax_present hg hpq
  · exact corner_present hn (List.mem_append_left _ h) hy0
  · exact corner_present hn (List.mem_append_right _ h) hy0
  · exact wall_present hn (List.mem_append_left _ hg) (List.all_eq_true.mp cert_nz_reg g hg) hpq
  · exact wall_present hn (List.mem_append_right _ hg) (List.all_eq_true.mp cert_nz_mid g hg)
      (Finset.mem_erase.mp hpq).2
  · obtain ⟨T2, hT2, e⟩ := List.any_eq_true.mp (List.all_eq_true.mp cert_full_shape T hT)
    rw [← of_decide_eq_true e] at hT2
    obtain ⟨a, b, c⟩ := t
    have hm : (a, b, c) ∈ wcoef n := ncw (mem_posNC_mk.mp ht).2.2.2
    exact node_of hT2 hm hy0 one_pos (by zvring')
  · obtain ⟨T2, hT2, e⟩ := List.any_eq_true.mp (List.all_eq_true.mp cert_half_shape T hT)
    rw [← of_decide_eq_true e] at hT2
    obtain ⟨a, b, c⟩ := t
    have hm : (b, a, c) ∈ wcoef n :=
      wcoef_perm (ncw (mem_posNC_mk.mp (Finset.mem_sdiff.mp ht).1).2.2.2) _ (by simp [perms3])
    obtain ⟨T1, T2', T3⟩ := T
    exact node_of hT2 hm hy0 one_pos (by zvring')

/-! ## The identity -/

/-- The number of direction classes of the listed vectors (equal keys = same direction, `dirKey_eq_iff`). -/
noncomputable def classes (n : ℕ) : ℕ := ((covL n).map dirKey).toFinset.card

/-- **The coincidences `X(n)`**: the number of listed rays less the number of their classes. -/
noncomputable def X (n : ℕ) : ℕ := (covL n).length - classes n

theorem classes_le (n : ℕ) : classes n ≤ (covL n).length :=
  (List.toFinset_card_le _).trans (by rw [List.length_map])

/-- `a(n)` is the number of classes of the listed vectors. -/
theorem aw_eq_classes {n : ℕ} (hn : 1 ≤ n) : aw HeptaAngles.dodecahedron n = classes n := by
  change classCount (((wnodes dodBody n).toFinset).filter (fun X => proj dA X ≠ zvZero))
    (fun X Y => sameDir (proj dA X) (proj dA Y)) = _
  refine (classCount_eq_card_image _ _ (fun X => dirKey (proj dA X)) ?_).trans ?_
  · intro x hx y hy
    exact dirKey_eq_iff (Finset.mem_filter.mp hx).2 (Finset.mem_filter.mp hy).2
  · unfold classes
    congr 1
    ext key
    simp only [Finset.mem_image, Finset.mem_filter, List.mem_toFinset, List.mem_map]
    constructor
    · rintro ⟨X, ⟨hX, hX0⟩, rfl⟩
      obtain ⟨y, hy, hsd⟩ := cover hn X (Finset.mem_filter.mpr ⟨List.mem_toFinset.mpr hX, hX0⟩)
      exact ⟨y, mem_covL_of_R hy, ((dirKey_eq_iff hX0 (sd_ne hsd).2).mpr hsd).symm⟩
    · rintro ⟨y, hy, rfl⟩
      obtain ⟨X, hX, hX0, hsd⟩ := covL_present hn hy
      exact ⟨X, ⟨hX, hX0⟩, (dirKey_eq_iff hX0 (sd_ne hsd).2).mpr hsd⟩

/-- **Theorem 2 (exact model): `a(n) + X(n) = F(n)` for every whole shell `n ≥ 1`.** -/
theorem aw_add_X {n : ℕ} (hn : 1 ≤ n) : aw HeptaAngles.dodecahedron n + X n = fDb n := by
  rw [aw_eq_classes hn, ← covL_length hn]
  have := classes_le n
  unfold X
  omega

/-- The keys of the listed vectors, as a multiset: one key per listed ray, equal keys for rays of one class. -/
noncomputable def keysM (n : ℕ) : Multiset (List ℕ) := ((covL n).map dirKey : Multiset (List ℕ))

/-- `X(n)` is the sum over the classes of (number of listed rays in the class − 1). -/
theorem X_eq_sum (n : ℕ) : X n = ∑ k ∈ (keysM n).toFinset, ((keysM n).count k - 1) := by
  set M := keysM n
  have hsum : ∑ k ∈ M.toFinset, M.count k = Multiset.card M := Multiset.toFinset_sum_count_eq M
  have hpos : ∀ k ∈ M.toFinset, 1 ≤ M.count k := fun k hk =>
    Multiset.count_pos.mpr (Multiset.mem_toFinset.mp hk)
  have h2 : ∑ k ∈ M.toFinset, (M.count k - 1) + M.toFinset.card = ∑ k ∈ M.toFinset, M.count k := by
    rw [Finset.card_eq_sum_ones, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl (fun k hk => Nat.sub_add_cancel (hpos k hk))
  have hc : Multiset.card M = (covL n).length := by simp [M, keysM]
  have hf : M.toFinset = ((covL n).map dirKey).toFinset := by simp [M, keysM]
  unfold X classes
  rw [← hf]
  omega

end DodAngles
