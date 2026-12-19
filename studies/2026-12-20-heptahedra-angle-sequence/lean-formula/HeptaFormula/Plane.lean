import HeptaFormula.Octa

/-!
# Solids with the axis `(1, 1, 1)` and integer corners: the angle count as a count of lattice directions by sectors

For the tetrahedron and the cube every node is an integer vector `X = (a, b, c)`, and its projection across the axis
`(1, 1, 1)` is `x u1 + y u2` with `(x, y) = (a - c, b - c)` (`pxy`), `u1 = (2, -1, -1)`, `u2 = (-1, 2, -1)`. Two nodes have
the same angle exactly when their pairs `(x, y)` are positive multiples of each other (`SDI`, `sameDir_111`).

The plane is cut into sectors by a list `Ms` of integer matrices: `v` lies in the sector of `M` when `M v = (p, q)` has
`p > 0`, `q ≥ 0`. `secKey Ms v` = the sector of `v` and the pair `p : q` in lowest terms; it is a key for the direction
(`secKey_eq_iff`). When each `M` maps the projected nodes onto one and the same set `E` (the symmetry of the solid round
the axis, checked on the body pieces up to the order of their three corners: `Dp_map`, `Dp_map_inv`), the number of angles
is `(number of sectors) × (number of reduced pairs of the points of E with p > 0, q ≥ 0)`: `angleCount_111`.

With Claude (Anthropic).
-/

open HeptaAngles

namespace HeptaFormula

/-! ## Same direction for integer pairs -/

/-- `v'` is a positive rational multiple of `v`. -/
def SDI (v v' : ℤ × ℤ) : Prop := ∃ a b : ℤ, 0 < a ∧ 0 < b ∧ a * v'.1 = b * v.1 ∧ a * v'.2 = b * v.2

lemma sdi_iff (x y x' y' : ℤ) (h : ¬ (x = 0 ∧ y = 0)) :
    SDI (x, y) (x', y') ↔ (x * y' = y * x' ∧ 0 < x * x' + y * y') := by
  have N : 0 < x * x + y * y := by
    rcases not_and_or.mp h with hy | hz
    · linarith [mul_self_pos.mpr hy, mul_self_nonneg y]
    · linarith [mul_self_pos.mpr hz, mul_self_nonneg x]
  constructor
  · rintro ⟨a, b, ha, hb, e1, e2⟩
    simp only at e1 e2
    refine ⟨?_, ?_⟩
    · have h0 : a * (x * y' - y * x') = 0 := by linear_combination x * e2 - y * e1
      rcases mul_eq_zero.mp h0 with h1 | h1
      · omega
      · linarith
    · have h0 : a * (x * x' + y * y') = b * (x * x + y * y) := by linear_combination x * e1 + y * e2
      have h1 : 0 < a * (x * x' + y * y') := by rw [h0]; exact mul_pos hb N
      exact (mul_pos_iff_of_pos_left ha).mp h1
  · rintro ⟨hc, hd⟩
    exact ⟨x * x + y * y, x * x' + y * y', N, hd, by linear_combination (-y) * hc, by linear_combination x * hc⟩

abbrev Mat := ℤ × ℤ × ℤ × ℤ

def app (M : Mat) (v : ℤ × ℤ) : ℤ × ℤ := (M.1 * v.1 + M.2.1 * v.2, M.2.2.1 * v.1 + M.2.2.2 * v.2)

def det (M : Mat) : ℤ := M.1 * M.2.2.2 - M.2.1 * M.2.2.1

lemma sdi_app (M : Mat) {v v' : ℤ × ℤ} (h : SDI v v') : SDI (app M v) (app M v') := by
  obtain ⟨a, b, ha, hb, e1, e2⟩ := h
  refine ⟨a, b, ha, hb, ?_, ?_⟩
  · simp only [app]; linear_combination M.1 * e1 + M.2.1 * e2
  · simp only [app]; linear_combination M.2.2.1 * e1 + M.2.2.2 * e2

lemma sdi_of_app (M : Mat) (hM : det M ≠ 0) {v v' : ℤ × ℤ} (h : SDI (app M v) (app M v')) : SDI v v' := by
  obtain ⟨a, b, ha, hb, e1, e2⟩ := h
  simp only [app] at e1 e2
  refine ⟨a, b, ha, hb, ?_, ?_⟩
  · have h0 : det M * (a * v'.1 - b * v.1) = 0 := by
      simp only [det]; linear_combination M.2.2.2 * e1 - M.2.1 * e2
    rcases mul_eq_zero.mp h0 with h1 | h1
    · exact absurd h1 hM
    · linarith
  · have h0 : det M * (a * v'.2 - b * v.2) = 0 := by
      simp only [det]; linear_combination M.1 * e2 - M.2.2.1 * e1
    rcases mul_eq_zero.mp h0 with h1 | h1
    · exact absurd h1 hM
    · linarith

/-! ## Sectors -/

/-- `v` lies in the sector of `M`. -/
def inSec (M : Mat) (v : ℤ × ℤ) : Prop := 0 < (app M v).1 ∧ 0 ≤ (app M v).2

instance (M : Mat) (v : ℤ × ℤ) : Decidable (inSec M v) := inferInstanceAs (Decidable (_ ∧ _))

lemma inSec_sdi (M : Mat) {v v' : ℤ × ℤ} (h : SDI v v') : inSec M v ↔ inSec M v' := by
  obtain ⟨a, b, ha, hb, e1, e2⟩ := sdi_app M h
  unfold inSec
  rw [← mul_pos_iff_of_pos_left hb, ← e1, mul_pos_iff_of_pos_left ha, ← mul_nonneg_iff_of_pos_left hb, ← e2,
    mul_nonneg_iff_of_pos_left ha]

/-- The pair in lowest terms. -/
def redZ (w : ℤ × ℤ) : ℕ × ℕ := red (w.1.toNat, w.2.toNat)

lemma redZ_eq_iff (w w' : ℤ × ℤ) (h1 : 0 < w.1) (h2 : 0 ≤ w.2) (h1' : 0 < w'.1) (h2' : 0 ≤ w'.2) :
    redZ w = redZ w' ↔ SDI w w' := by
  unfold redZ
  rw [red_eq_iff _ _ _ _ (by omega) (by omega)]
  have c1 := Int.toNat_of_nonneg h1.le
  have c2 := Int.toNat_of_nonneg h2
  have c1' := Int.toNat_of_nonneg h1'.le
  have c2' := Int.toNat_of_nonneg h2'
  have : w.1.toNat * w'.2.toNat = w'.1.toNat * w.2.toNat ↔ w.1 * w'.2 = w'.1 * w.2 := by
    rw [← c1, ← c2, ← c1', ← c2']
    simp only [Int.toNat_natCast]
    exact_mod_cast Iff.rfl
  rw [this]
  constructor
  · intro e
    exact ⟨w.1 + w.2, w'.1 + w'.2, by omega, by omega, by linear_combination (-1 : ℤ) * e, by linear_combination e⟩
  · rintro ⟨a, b, ha, hb, e1, e2⟩
    have h0 : a * (w.1 * w'.2 - w'.1 * w.2) = 0 := by linear_combination w.1 * e2 - w.2 * e1
    rcases mul_eq_zero.mp h0 with h3 | h3
    · omega
    · linarith

/-- The key of a direction: its sector, and the reduced pair in the sector. -/
def secKey (Ms : List Mat) (v : ℤ × ℤ) : Option (Mat × ℕ × ℕ) :=
  (Ms.find? (fun M => decide (inSec M v))).map (fun M => (M, redZ (app M v)))

lemma secKey_some (Ms : List Mat) (v : ℤ × ℤ) (h : ∃ M ∈ Ms, inSec M v) :
    ∃ M ∈ Ms, inSec M v ∧ Ms.find? (fun M => decide (inSec M v)) = some M := by
  have hs : (Ms.find? (fun M => decide (inSec M v))).isSome := by
    rw [List.find?_isSome]
    obtain ⟨M, hM, hi⟩ := h
    exact ⟨M, hM, by simpa using hi⟩
  obtain ⟨M, hM⟩ := Option.isSome_iff_exists.mp hs
  exact ⟨M, List.mem_of_find?_eq_some hM, by simpa using List.find?_some hM, hM⟩

lemma secKey_eq {Ms : List Mat} {v : ℤ × ℤ} {M : Mat} (h : Ms.find? (fun M => decide (inSec M v)) = some M) :
    secKey Ms v = some (M, redZ (app M v)) := by
  simp [secKey, h]

theorem secKey_eq_iff (Ms : List Mat) (hdet : ∀ M ∈ Ms, det M ≠ 0) (v v' : ℤ × ℤ) (hv : ∃ M ∈ Ms, inSec M v)
    (hv' : ∃ M ∈ Ms, inSec M v') : secKey Ms v = secKey Ms v' ↔ SDI v v' := by
  obtain ⟨M, hM, hi, hf⟩ := secKey_some Ms v hv
  obtain ⟨M', hM', hi', hf'⟩ := secKey_some Ms v' hv'
  constructor
  · intro e
    rw [secKey_eq hf, secKey_eq hf', Option.some.injEq, Prod.mk.injEq] at e
    obtain ⟨rfl, e⟩ := e
    exact sdi_of_app M (hdet M hM) ((redZ_eq_iff _ _ hi.1 hi.2 hi'.1 hi'.2).mp e)
  · intro h
    have hp : (fun M => decide (inSec M v)) = (fun M => decide (inSec M v')) := by
      funext M; exact decide_eq_decide.mpr (inSec_sdi M h)
    rw [hp] at hf
    have hMM : M = M' := Option.some.inj (hf.symm.trans hf')
    subst hMM
    rw [hp.symm] at hf
    rw [secKey_eq hf, secKey_eq hf', (redZ_eq_iff _ _ hi.1 hi.2 hi'.1 hi'.2).mpr (sdi_app M h)]

lemma secKey_of (Ms : List Mat) (hdisj : ∀ v, ∀ M ∈ Ms, ∀ M' ∈ Ms, inSec M v → inSec M' v → M = M') {M : Mat}
    (hM : M ∈ Ms) {v : ℤ × ℤ} (hs : inSec M v) : secKey Ms v = some (M, redZ (app M v)) := by
  obtain ⟨M', hM', hi', hk'⟩ := secKey_some Ms v ⟨M, hM, hs⟩
  rw [secKey_eq hk', hdisj v M hM M' hM' hs hi']

/-- The keys of a set `S` of pairs lying between `Dout` and `Din`, when every sector map sends them onto one set
(`Eout`, `Ein`): all sectors, times the reduced pairs `R` of that set. -/
theorem secKey_image (Ms : List Mat) (hdisj : ∀ v, ∀ M ∈ Ms, ∀ M' ∈ Ms, inSec M v → inSec M' v → M = M')
    (S : Finset (ℤ × ℤ)) (Din Dout Ein Eout : ℤ × ℤ → Prop) (R : Finset (ℕ × ℕ))
    (hsub : ∀ v ∈ S, Din v) (hsup : ∀ v, Dout v → v ∈ S)
    (cover : ∀ v : ℤ × ℤ, v ≠ (0, 0) → ∃ M ∈ Ms, inSec M v)
    (inv1 : ∀ M ∈ Ms, ∀ v, Din v → Ein (app M v))
    (inv2 : ∀ M ∈ Ms, ∀ w, Eout w → ∃ v, Dout v ∧ app M v = w)
    (hR1 : ∀ w, Ein w → 0 < w.1 → 0 ≤ w.2 → redZ w ∈ R)
    (hR2 : ∀ r ∈ R, ∃ w, Eout w ∧ 0 < w.1 ∧ 0 ≤ w.2 ∧ redZ w = r) :
    (S.filter (fun v => v ≠ (0, 0))).image (secKey Ms) = (Ms.toFinset ×ˢ R).image some := by
  ext k
  simp only [Finset.mem_image, Finset.mem_filter, Finset.mem_product, List.mem_toFinset]
  constructor
  · rintro ⟨v, ⟨hv, h0⟩, rfl⟩
    obtain ⟨M, hM, hs⟩ := cover v h0
    exact ⟨(M, redZ (app M v)), ⟨hM, hR1 _ (inv1 M hM v (hsub v hv)) hs.1 hs.2⟩, (secKey_of Ms hdisj hM hs).symm⟩
  · rintro ⟨⟨M, r⟩, ⟨hM, hr⟩, rfl⟩
    obtain ⟨w, hw, h1, h2, rfl⟩ := hR2 r hr
    obtain ⟨v, hv, rfl⟩ := inv2 M hM w hw
    refine ⟨v, ⟨hsup v hv, ?_⟩, secKey_of Ms hdisj hM ⟨h1, h2⟩⟩
    rintro rfl
    simp [app] at h1

lemma card_secKey_image (Ms : List Mat) (hnd : Ms.Nodup) (R : Finset (ℕ × ℕ)) :
    ((Ms.toFinset ×ˢ R).image (some : Mat × ℕ × ℕ → Option (Mat × ℕ × ℕ))).card = Ms.length * R.card := by
  rw [Finset.card_image_of_injective _ (Option.some_injective _), Finset.card_product, List.toFinset_card_of_nodup hnd]

/-! ## The coefficient triples, and the order of the three corners of a piece -/

/-- `2k + o`, `k` a composition of `n`, `o` in the list `O` of corner offsets. -/
def MnL (O : List (ℕ × ℕ × ℕ)) (n : ℕ) (m : ℕ × ℕ × ℕ) : Prop :=
  ∃ k ∈ comps n, ∃ o ∈ O, m = (2 * k.1 + o.1, 2 * k.2.1 + o.2.1, 2 * k.2.2 + o.2.2)

lemma Mn_iff (n : ℕ) (m : ℕ × ℕ × ℕ) : Mn n m ↔ MnL offs n m := Iff.rfl
lemma MnO_iff (n : ℕ) (m : ℕ × ℕ × ℕ) : MnO n m ↔ MnL offsOut n m := Iff.rfl

lemma MnL_out {n : ℕ} {m : ℕ × ℕ × ℕ} (h : MnL offsOut n m) : MnL offs n m := by
  obtain ⟨k, hk, o, ho, e⟩ := h
  exact ⟨k, hk, o, List.mem_cons_of_mem _ ho, e⟩

/-- The six orders of a triple. -/
def perms3 {α : Type} (c : α × α × α) : List (α × α × α) :=
  [(c.1, c.2.1, c.2.2), (c.1, c.2.2, c.2.1), (c.2.1, c.1, c.2.2), (c.2.1, c.2.2, c.1), (c.2.2, c.1, c.2.1),
    (c.2.2, c.2.1, c.1)]

lemma perms3_symm {α : Type} {c c' : α × α × α} (h : c' ∈ perms3 c) : c ∈ perms3 c' := by
  obtain ⟨a, b, d⟩ := c
  simp only [perms3, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> simp [perms3]

/-- The offsets are closed under reordering. -/
def PermClosed (O : List (ℕ × ℕ × ℕ)) : Prop := ∀ o ∈ O, ∀ o' ∈ perms3 o, o' ∈ O

lemma permClosed_offs : PermClosed offs := by unfold PermClosed; decide
lemma permClosed_offsOut : PermClosed offsOut := by unfold PermClosed; decide

lemma MnL_perm {O : List (ℕ × ℕ × ℕ)} (hO : PermClosed O) {n : ℕ} {m : ℕ × ℕ × ℕ} (h : MnL O n m) :
    ∀ m' ∈ perms3 m, MnL O n m' := by
  obtain ⟨⟨a, b, c⟩, hk, ⟨o1, o2, o3⟩, ho, rfl⟩ := h
  rw [mem_comps] at hk
  simp only at hk
  intro m' hm'
  simp only [perms3, List.mem_cons, List.not_mem_nil, or_false] at hm'
  rcases hm' with rfl | rfl | rfl | rfl | rfl | rfl
  · exact ⟨(a, b, c), by rw [mem_comps]; simp only; omega, (o1, o2, o3), hO _ ho _ (by simp [perms3]), rfl⟩
  · exact ⟨(a, c, b), by rw [mem_comps]; simp only; omega, (o1, o3, o2), hO _ ho _ (by simp [perms3]), rfl⟩
  · exact ⟨(b, a, c), by rw [mem_comps]; simp only; omega, (o2, o1, o3), hO _ ho _ (by simp [perms3]), rfl⟩
  · exact ⟨(b, c, a), by rw [mem_comps]; simp only; omega, (o2, o3, o1), hO _ ho _ (by simp [perms3]), rfl⟩
  · exact ⟨(c, a, b), by rw [mem_comps]; simp only; omega, (o3, o1, o2), hO _ ho _ (by simp [perms3]), rfl⟩
  · exact ⟨(c, b, a), by rw [mem_comps]; simp only; omega, (o3, o2, o1), hO _ ho _ (by simp [perms3]), rfl⟩

/-- A projected piece: the pairs of its three corners. -/
abbrev Cone2 := (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)

def comb (m : ℕ × ℕ × ℕ) (c : Cone2) : ℤ × ℤ :=
  (m.1 * c.1.1 + m.2.1 * c.2.1.1 + m.2.2 * c.2.2.1, m.1 * c.1.2 + m.2.1 * c.2.1.2 + m.2.2 * c.2.2.2)

def mapC (M : Mat) (c : Cone2) : Cone2 := (app M c.1, app M c.2.1, app M c.2.2)

lemma app_comb (M : Mat) (m : ℕ × ℕ × ℕ) (c : Cone2) : app M (comb m c) = comb m (mapC M c) := by
  simp only [app, comb, mapC, Prod.mk.injEq]
  constructor <;> ring

lemma comb_perm (m : ℕ × ℕ × ℕ) {c c' : Cone2} (h : c' ∈ perms3 c) : ∃ m' ∈ perms3 m, comb m' c' = comb m c := by
  obtain ⟨m1, m2, m3⟩ := m
  obtain ⟨c1, c2, c3⟩ := c
  simp only [perms3, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl
  · exact ⟨(m1, m2, m3), by simp [perms3], rfl⟩
  · exact ⟨(m1, m3, m2), by simp [perms3], by simp only [comb, Prod.mk.injEq]; constructor <;> ring⟩
  · exact ⟨(m2, m1, m3), by simp [perms3], by simp only [comb, Prod.mk.injEq]; constructor <;> ring⟩
  · exact ⟨(m2, m3, m1), by simp [perms3], by simp only [comb, Prod.mk.injEq]; constructor <;> ring⟩
  · exact ⟨(m3, m1, m2), by simp [perms3], by simp only [comb, Prod.mk.injEq]; constructor <;> ring⟩
  · exact ⟨(m3, m2, m1), by simp [perms3], by simp only [comb, Prod.mk.injEq]; constructor <;> ring⟩

/-- The projected nodes of shell `n` of the pieces `B`. -/
def Dp (O : List (ℕ × ℕ × ℕ)) (n : ℕ) (B : List Cone2) (v : ℤ × ℤ) : Prop :=
  ∃ c ∈ B, ∃ m, MnL O n m ∧ v = comb m c

/-- `M` maps every piece of `B` to a piece of `B'`, up to the order of the corners. -/
def mapsTo (M : Mat) (B B' : List Cone2) : Bool :=
  B.all (fun c => B'.any (fun c' => decide (c' ∈ perms3 (mapC M c))))

/-- Every piece of `B'` is the image under `M` of a piece of `B`, up to the order of the corners. -/
def mapsOnto (M : Mat) (B B' : List Cone2) : Bool :=
  B'.all (fun c' => B.any (fun c => decide (c' ∈ perms3 (mapC M c))))

lemma Dp_map {O : List (ℕ × ℕ × ℕ)} (hO : PermClosed O) {M : Mat} {B B' : List Cone2} (h : mapsTo M B B' = true)
    {n : ℕ} {v : ℤ × ℤ} (hv : Dp O n B v) : Dp O n B' (app M v) := by
  obtain ⟨c, hc, m, hm, rfl⟩ := hv
  simp only [mapsTo, List.all_eq_true, List.any_eq_true, decide_eq_true_eq] at h
  obtain ⟨c', hc', hp⟩ := h c hc
  obtain ⟨m', hm', e⟩ := comb_perm m hp
  exact ⟨c', hc', m', MnL_perm hO hm m' hm', by rw [app_comb, e]⟩

lemma Dp_map_inv {O : List (ℕ × ℕ × ℕ)} (hO : PermClosed O) {M : Mat} {B B' : List Cone2}
    (h : mapsOnto M B B' = true) {n : ℕ} {w : ℤ × ℤ} (hw : Dp O n B' w) : ∃ v, Dp O n B v ∧ app M v = w := by
  obtain ⟨c', hc', m, hm, rfl⟩ := hw
  simp only [mapsOnto, List.all_eq_true, List.any_eq_true, decide_eq_true_eq] at h
  obtain ⟨c, hc, hp⟩ := h c' hc'
  obtain ⟨m', hm', e⟩ := comb_perm m (perms3_symm hp)
  exact ⟨comb m' c, ⟨c, hc, m', MnL_perm hO hm m' hm', rfl⟩, by rw [app_comb, e]⟩

/-! ## From the 3D model to the plane -/

abbrev IV := ℤ × ℤ × ℤ
abbrev IT := IV × IV × IV

def embV (v : IV) : ZV := ((v.1, 0), (v.2.1, 0), (v.2.2, 0))
def embT (t : IT) : Tet := (embV t.1, embV t.2.1, embV t.2.2)

/-- The plane coordinates of a vector: `(a, b, c) ↦ (a - c, b - c)`. -/
def pxy (X : ZV) : ℤ × ℤ := (X.1.1 - X.2.2.1, X.2.1.1 - X.2.2.1)

def cone2 (t : IT) : Cone2 := (pxy (embV t.1), pxy (embV t.2.1), pxy (embV t.2.2))

def lin3 (t : IT) (m : ℕ × ℕ × ℕ) : IV :=
  (m.1 * t.1.1 + m.2.1 * t.2.1.1 + m.2.2 * t.2.2.1, m.1 * t.1.2.1 + m.2.1 * t.2.1.2.1 + m.2.2 * t.2.2.2.1,
    m.1 * t.1.2.2 + m.2.1 * t.2.1.2.2 + m.2.2 * t.2.2.2.2)

lemma lin_emb (t : IT) (m1 m2 m3 : ℕ) : lin (embT t) m1 m2 m3 = embV (lin3 t (m1, m2, m3)) := by
  simp [lin, embT, embV, lin3, zvAdd, zvZsmul, zpAdd, zpZsmul]

lemma pxy_lin3 (t : IT) (m : ℕ × ℕ × ℕ) : pxy (embV (lin3 t m)) = comb m (cone2 t) := by
  simp only [pxy, embV, lin3, comb, cone2, Prod.mk.injEq]
  constructor <;> ring

/-- The axis `(1, 1, 1)`. -/
def ax111 : ZV := ((1, 0), (1, 0), (1, 0))

lemma proj_111 (v : IV) : proj ax111 (embV v)
    = embV (2 * (pxy (embV v)).1 - (pxy (embV v)).2, 2 * (pxy (embV v)).2 - (pxy (embV v)).1,
        - (pxy (embV v)).1 - (pxy (embV v)).2) := by
  obtain ⟨a, b, c⟩ := v
  simp only [proj, ax111, embV, pxy, zvSub, zvSmul, zvDot, zpSub, zpMul, zpAdd, Prod.mk.injEq]
  refine ⟨⟨by ring, by ring⟩, ⟨by ring, by ring⟩, ⟨by ring, by ring⟩⟩

lemma proj_111_ne (v : IV) : proj ax111 (embV v) ≠ zvZero ↔ pxy (embV v) ≠ (0, 0) := by
  rw [proj_111]
  generalize pxy (embV v) = w
  obtain ⟨x, y⟩ := w
  simp only [embV, zvZero, ne_eq, Prod.mk.injEq, and_true]
  omega

lemma sameDir_111 (v v' : IV) (h : pxy (embV v) ≠ (0, 0)) :
    sameDir (proj ax111 (embV v)) (proj ax111 (embV v')) ↔ SDI (pxy (embV v)) (pxy (embV v')) := by
  rw [proj_111, proj_111]
  generalize pxy (embV v) = w at h ⊢
  generalize pxy (embV v') = w'
  obtain ⟨x, y⟩ := w
  obtain ⟨x', y'⟩ := w'
  have hne : ¬ (x = 0 ∧ y = 0) := by
    rintro ⟨rfl, rfl⟩; exact h rfl
  rw [sdi_iff x y x' y' hne]
  have hQ : 0 < 2 * (x * x) + 2 * (y * y) - 2 * (x * y) := by
    have N : 0 < x * x + y * y := by
      rcases not_and_or.mp hne with hy | hz
      · linarith [mul_self_pos.mpr hy, mul_self_nonneg y]
      · linarith [mul_self_pos.mpr hz, mul_self_nonneg x]
    nlinarith [mul_self_nonneg (x - y)]
  have hN : 0 < x * x + y * y := by nlinarith [mul_self_nonneg (x - y)]
  simp only [sameDir, embV, zvCross, zvDot, zpSub, zpMul, zpAdd, zvZero, Prod.mk.injEq, mul_zero, zero_mul, add_zero,
    sub_zero, and_true, zpPos_int]
  constructor
  · rintro ⟨⟨c1, c2, c3⟩, hd⟩
    have hc : x * y' = y * x' := by linarith
    refine ⟨hc, ?_⟩
    have e : (2 * (x * x') + 2 * (y * y') - x * y' - y * x') * (x * x + y * y)
        = (x * x' + y * y') * (2 * (x * x) + 2 * (y * y) - 2 * (x * y)) := by
      linear_combination (y * y - x * x) * hc
    have h1 : 0 < (2 * (x * x') + 2 * (y * y') - x * y' - y * x') * (x * x + y * y) := by
      apply mul_pos _ hN; linarith
    rw [e] at h1
    exact (mul_pos_iff_of_pos_right hQ).mp h1
  · rintro ⟨hc, hd⟩
    refine ⟨⟨by linear_combination (3 : ℤ) * hc, by linear_combination (3 : ℤ) * hc, by linear_combination (3 : ℤ) * hc⟩, ?_⟩
    have e : (2 * (x * x') + 2 * (y * y') - x * y' - y * x') * (x * x + y * y)
        = (x * x' + y * y') * (2 * (x * x) + 2 * (y * y) - 2 * (x * y)) := by
      linear_combination (y * y - x * x) * hc
    have h1 : 0 < (2 * (x * x') + 2 * (y * y') - x * y' - y * x') * (x * x + y * y) := by
      rw [e]; exact mul_pos hd hQ
    have h2 := (mul_pos_iff_of_pos_right hN).mp h1
    linarith

lemma nodes_emb {BI : List IT} {n : ℕ} {X : ZV} (hX : X ∈ nodes (BI.map embT) n) :
    ∃ t ∈ BI, ∃ m, MnL offs n m ∧ X = embV (lin3 t m) := by
  obtain ⟨T, hT, k, hk, o, ho, rfl⟩ := (mem_nodes _ _ _).mp hX
  obtain ⟨t, ht, rfl⟩ := List.mem_map.mp hT
  exact ⟨t, ht, _, ⟨k, hk, o, ho, rfl⟩, lin_emb _ _ _ _⟩

lemma outer_emb {BI : List IT} {n : ℕ} {t : IT} (ht : t ∈ BI) {m : ℕ × ℕ × ℕ} (hm : MnL offsOut n m) :
    embV (lin3 t m) ∈ outerNodes (BI.map embT) n := by
  obtain ⟨k, hk, o, ho, rfl⟩ := hm
  rw [mem_outerNodes]
  exact ⟨embT t, List.mem_map_of_mem ht, k, hk, o, ho, lin_emb _ _ _ _⟩

/-- The angle count of a solid with axis `(1, 1, 1)` and integer body pieces `BI`, for a set `S` of nodes between the
outer corners and all corners of shell `n`: sectors times reduced pairs. -/
theorem angleCount_111 (BI : List IT) (n : ℕ) (S : Finset ZV) (hsub : ∀ X ∈ S, X ∈ nodes (BI.map embT) n)
    (hsup : ∀ X, X ∈ outerNodes (BI.map embT) n → X ∈ S)
    (Ms : List Mat) (hnd : Ms.Nodup) (hdet : ∀ M ∈ Ms, det M ≠ 0)
    (hdisj : ∀ v, ∀ M ∈ Ms, ∀ M' ∈ Ms, inSec M v → inSec M' v → M = M')
    (cover : ∀ v : ℤ × ℤ, v ≠ (0, 0) → ∃ M ∈ Ms, inSec M v)
    (B' : List Cone2) (h1 : ∀ M ∈ Ms, mapsTo M (BI.map cone2) B' = true)
    (h2 : ∀ M ∈ Ms, mapsOnto M (BI.map cone2) B' = true) (R : Finset (ℕ × ℕ))
    (hR1 : ∀ w, Dp offs n B' w → 0 < w.1 → 0 ≤ w.2 → redZ w ∈ R)
    (hR2 : ∀ r ∈ R, ∃ w, Dp offsOut n B' w ∧ 0 < w.1 ∧ 0 ≤ w.2 ∧ redZ w = r) :
    angleCount ax111 S = Ms.length * R.card := by
  have hk : ∀ X ∈ S.filter (fun X => proj ax111 X ≠ zvZero), ∀ Y ∈ S.filter (fun X => proj ax111 X ≠ zvZero),
      secKey Ms (pxy X) = secKey Ms (pxy Y) ↔ sameDir (proj ax111 X) (proj ax111 Y) := by
    intro X hX Y hY
    rw [Finset.mem_filter] at hX hY
    obtain ⟨t, -, m, -, rfl⟩ := nodes_emb (hsub X hX.1)
    obtain ⟨t', -, m', -, rfl⟩ := nodes_emb (hsub Y hY.1)
    have hx := (proj_111_ne _).mp hX.2
    have hy := (proj_111_ne _).mp hY.2
    rw [sameDir_111 _ _ hx]
    exact secKey_eq_iff Ms hdet _ _ (cover _ hx) (cover _ hy)
  unfold angleCount
  rw [classCount_eq_card_image _ _ (fun X => secKey Ms (pxy X)) hk]
  have himg : (S.filter (fun X => proj ax111 X ≠ zvZero)).image (fun X => secKey Ms (pxy X))
      = ((S.image pxy).filter (fun v => v ≠ (0, 0))).image (secKey Ms) := by
    ext k
    simp only [Finset.mem_image, Finset.mem_filter]
    constructor
    · rintro ⟨X, ⟨hX, h0⟩, rfl⟩
      obtain ⟨t, -, m, -, rfl⟩ := nodes_emb (hsub X hX)
      exact ⟨_, ⟨⟨_, hX, rfl⟩, (proj_111_ne _).mp h0⟩, rfl⟩
    · rintro ⟨v, ⟨⟨X, hX, rfl⟩, h0⟩, rfl⟩
      obtain ⟨t, -, m, -, rfl⟩ := nodes_emb (hsub X hX)
      exact ⟨_, ⟨hX, (proj_111_ne _).mpr h0⟩, rfl⟩
  rw [himg, secKey_image Ms hdisj (S.image pxy) (Dp offs n (BI.map cone2)) (Dp offsOut n (BI.map cone2))
    (Dp offs n B') (Dp offsOut n B') R ?_ ?_ cover ?_ ?_ hR1 hR2, card_secKey_image Ms hnd]
  · intro v hv
    obtain ⟨X, hX, rfl⟩ := Finset.mem_image.mp hv
    obtain ⟨t, ht, m, hm, rfl⟩ := nodes_emb (hsub X hX)
    exact ⟨cone2 t, List.mem_map_of_mem ht, m, hm, pxy_lin3 t m⟩
  · rintro v ⟨c, hc, m, hm, rfl⟩
    obtain ⟨t, ht, rfl⟩ := List.mem_map.mp hc
    exact Finset.mem_image.mpr ⟨_, hsup _ (outer_emb ht hm), pxy_lin3 t m⟩
  · intro M hM v hv
    exact Dp_map permClosed_offs (h1 M hM) hv
  · intro M hM w hw
    exact Dp_map_inv permClosed_offsOut (h2 M hM) hw

end HeptaFormula
