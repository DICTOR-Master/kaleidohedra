module

public import Mathlib
public import DictoHeptahedra.Halves

@[expose] public section
/-!
# Every tetrahedron cut at three corners by a third tiles space (Corollary 2 of #126)

For a tetrahedron `O, X₁, X₂, X₃`, the piece `cutTet` keeps `O` and cuts each outer corner `Xᵢ` by the plane parallel to the
opposite face a third of the way along its edges: the points whose barycentric coordinate at each `Xᵢ` is at most `2/3`. It is
the first half (`half1`) of the parallelepiped with edges `(2/3)(Xᵢ - O)` (Halves.lean), its point reflection is the second half,
and the lattice translates of the two halves cover space with disjoint interiors (the strict parts).

With Claude (Anthropic).
-/

namespace DictoHeptahedraProof

variable {V : Type*} [AddCommGroup V] [Module ℝ V]

/-- The tetrahedron `O, X₁, X₂, X₃` with its three outer corners cut at a third (kept corner `O`). -/
def cutTet (O X₁ X₂ X₃ : V) : Set V :=
  {x | ∃ l₁ l₂ l₃ : ℝ, 0 ≤ l₁ ∧ 0 ≤ l₂ ∧ 0 ≤ l₃ ∧ l₁ + l₂ + l₃ ≤ 1 ∧ l₁ ≤ 2 / 3 ∧ l₂ ≤ 2 / 3 ∧ l₃ ≤ 2 / 3 ∧
    x = O + l₁ • (X₁ - O) + l₂ • (X₂ - O) + l₃ • (X₃ - O)}

/-- **The cut tetrahedron is a half parallelepiped.** -/
theorem cutTet_eq_half1 (O X₁ X₂ X₃ : V) :
    cutTet O X₁ X₂ X₃ = half1 O ((2 / 3 : ℝ) • (X₁ - O)) ((2 / 3 : ℝ) • (X₂ - O)) ((2 / 3 : ℝ) • (X₃ - O)) := by
  ext x; constructor
  · rintro ⟨l₁, l₂, l₃, h1, h2, h3, h4, h5, h6, h7, rfl⟩
    refine ⟨3 / 2 * l₁, 3 / 2 * l₂, 3 / 2 * l₃, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith,
      by linarith, ?_⟩
    simp only [pt]; module
  · rintro ⟨s, t, r, h1, h2, h3, h4, h5, h6, h7, rfl⟩
    refine ⟨2 / 3 * s, 2 / 3 * t, 2 / 3 * r, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith,
      by linarith, ?_⟩
    simp only [pt]; module

/-- The lattice vector with integer coordinates `i, j, k`. -/
def latv (a b c : V) (i j k : ℤ) : V := (i : ℝ) • a + (j : ℝ) • b + (k : ℝ) • c

/-- **Cover**: if every point has coordinates `s, t, r`, every point lies in a lattice translate of one of the two halves. -/
theorem halves_cover (o a b c : V) (hspan : ∀ x : V, ∃ s t r : ℝ, x = pt o a b c s t r) (x : V) :
    ∃ i j k : ℤ, x - latv a b c i j k ∈ half1 o a b c ∪ half2 o a b c := by
  obtain ⟨s, t, r, rfl⟩ := hspan x
  refine ⟨⌊s⌋, ⌊t⌋, ⌊r⌋, ?_⟩
  rw [← par_eq_union]
  refine ⟨Int.fract s, Int.fract t, Int.fract r, Int.fract_nonneg s, (Int.fract_lt_one s).le, Int.fract_nonneg t,
    (Int.fract_lt_one t).le, Int.fract_nonneg r, (Int.fract_lt_one r).le, ?_⟩
  simp only [pt, latv, Int.fract]; module

/-- The strict parts (interiors in coordinates) of the two halves. -/
def open1 (o a b c : V) : Set V :=
  {x | ∃ s t r : ℝ, 0 < s ∧ s < 1 ∧ 0 < t ∧ t < 1 ∧ 0 < r ∧ r < 1 ∧ s + t + r < 3 / 2 ∧ x = pt o a b c s t r}
def open2 (o a b c : V) : Set V :=
  {x | ∃ s t r : ℝ, 0 < s ∧ s < 1 ∧ 0 < t ∧ t < 1 ∧ 0 < r ∧ r < 1 ∧ 3 / 2 < s + t + r ∧ x = pt o a b c s t r}

lemma int_eq_of_frac {i i' : ℤ} {s s' : ℝ} (h : (i : ℝ) + s = i' + s') (h1 : 0 < s) (h2 : s < 1) (h3 : 0 < s')
    (h4 : s' < 1) : i = i' := by
  have hlt : ((i - i' : ℤ) : ℝ) < 1 := by push_cast; linarith
  have hgt : (-1 : ℝ) < ((i - i' : ℤ) : ℝ) := by push_cast; linarith
  have a1 : i - i' < 1 := by exact_mod_cast hlt
  have a2 : -1 < i - i' := by exact_mod_cast hgt
  omega

/-- Two translated strict parts that meet have the same lattice vector and the same parameters. -/
lemma same_cell (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    {i j k i' j' k' : ℤ} {s t r s' t' r' : ℝ}
    (h : latv a b c i j k + pt o a b c s t r = latv a b c i' j' k' + pt o a b c s' t' r')
    (hs : 0 < s ∧ s < 1) (ht : 0 < t ∧ t < 1) (hr : 0 < r ∧ r < 1)
    (hs' : 0 < s' ∧ s' < 1) (ht' : 0 < t' ∧ t' < 1) (hr' : 0 < r' ∧ r' < 1) :
    i = i' ∧ j = j' ∧ k = k' ∧ s = s' ∧ t = t' ∧ r = r' := by
  have h0 : latv a b c i j k + pt o a b c s t r - (latv a b c i' j' k' + pt o a b c s' t' r') = 0 := sub_eq_zero.mpr h
  have : ((i : ℝ) + s - (i' + s')) • a + ((j : ℝ) + t - (j' + t')) • b + ((k : ℝ) + r - (k' + r')) • c = 0 := by
    rw [← h0]; simp only [latv, pt]; module
  obtain ⟨e1, e2, e3⟩ := hind _ _ _ this
  have hi := int_eq_of_frac (i := i) (i' := i') (s := s) (s' := s') (by linarith) hs.1 hs.2 hs'.1 hs'.2
  have hj := int_eq_of_frac (i := j) (i' := j') (s := t) (s' := t') (by linarith) ht.1 ht.2 ht'.1 ht'.2
  have hk := int_eq_of_frac (i := k) (i' := k') (s := r) (s' := r') (by linarith) hr.1 hr.2 hr'.1 hr'.2
  subst hi hj hk
  exact ⟨rfl, rfl, rfl, by linarith, by linarith, by linarith⟩

/-- **Disjoint**: strict parts of a first and a second half never meet, wherever they are translated. -/
theorem disjoint12 (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    (x : V) (i j k i' j' k' : ℤ) (h1 : x - latv a b c i j k ∈ open1 o a b c) (h2 : x - latv a b c i' j' k' ∈ open2 o a b c) :
    False := by
  obtain ⟨s, t, r, a1, a2, a3, a4, a5, a6, a7, e⟩ := h1
  obtain ⟨s', t', r', b1, b2, b3, b4, b5, b6, b7, e'⟩ := h2
  have h : latv a b c i j k + pt o a b c s t r = latv a b c i' j' k' + pt o a b c s' t' r' := by
    rw [← e, ← e']; abel
  obtain ⟨-, -, -, rfl, rfl, rfl⟩ := same_cell o a b c hind h ⟨a1, a2⟩ ⟨a3, a4⟩ ⟨a5, a6⟩ ⟨b1, b2⟩ ⟨b3, b4⟩ ⟨b5, b6⟩
  linarith

/-- **Disjoint**: strict parts of two translates of the same half meet only if the translates are the same. -/
theorem disjoint11 (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    (x : V) (i j k i' j' k' : ℤ) (h1 : x - latv a b c i j k ∈ open1 o a b c) (h2 : x - latv a b c i' j' k' ∈ open1 o a b c) :
    i = i' ∧ j = j' ∧ k = k' := by
  obtain ⟨s, t, r, a1, a2, a3, a4, a5, a6, a7, e⟩ := h1
  obtain ⟨s', t', r', b1, b2, b3, b4, b5, b6, b7, e'⟩ := h2
  have h : latv a b c i j k + pt o a b c s t r = latv a b c i' j' k' + pt o a b c s' t' r' := by
    rw [← e, ← e']; abel
  obtain ⟨h₁, h₂, h₃, -⟩ := same_cell o a b c hind h ⟨a1, a2⟩ ⟨a3, a4⟩ ⟨a5, a6⟩ ⟨b1, b2⟩ ⟨b3, b4⟩ ⟨b5, b6⟩
  exact ⟨h₁, h₂, h₃⟩

theorem disjoint22 (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    (x : V) (i j k i' j' k' : ℤ) (h1 : x - latv a b c i j k ∈ open2 o a b c) (h2 : x - latv a b c i' j' k' ∈ open2 o a b c) :
    i = i' ∧ j = j' ∧ k = k' := by
  obtain ⟨s, t, r, a1, a2, a3, a4, a5, a6, a7, e⟩ := h1
  obtain ⟨s', t', r', b1, b2, b3, b4, b5, b6, b7, e'⟩ := h2
  have h : latv a b c i j k + pt o a b c s t r = latv a b c i' j' k' + pt o a b c s' t' r' := by
    rw [← e, ← e']; abel
  obtain ⟨h₁, h₂, h₃, -⟩ := same_cell o a b c hind h ⟨a1, a2⟩ ⟨a3, a4⟩ ⟨a5, a6⟩ ⟨b1, b2⟩ ⟨b3, b4⟩ ⟨b5, b6⟩
  exact ⟨h₁, h₂, h₃⟩

/-- **Corollary 2 (every tetrahedron).** For a tetrahedron `O, X₁, X₂, X₃` (edges from `O` independent and spanning), the lattice
translates of the cut tetrahedron and of its point reflection cover space; the second half is that point reflection. -/
theorem corollary2_cover (O X₁ X₂ X₃ : V)
    (hspan : ∀ x : V, ∃ l₁ l₂ l₃ : ℝ, x = O + l₁ • (X₁ - O) + l₂ • (X₂ - O) + l₃ • (X₃ - O)) (x : V) :
    ∃ i j k : ℤ, x - latv ((2 / 3 : ℝ) • (X₁ - O)) ((2 / 3 : ℝ) • (X₂ - O)) ((2 / 3 : ℝ) • (X₃ - O)) i j k ∈
      cutTet O X₁ X₂ X₃ ∪ refl O ((2 / 3 : ℝ) • (X₁ - O)) ((2 / 3 : ℝ) • (X₂ - O)) ((2 / 3 : ℝ) • (X₃ - O)) ''
        cutTet O X₁ X₂ X₃ := by
  rw [cutTet_eq_half1, ← half2_eq_refl]
  refine halves_cover _ _ _ _ (fun y => ?_) x
  obtain ⟨l₁, l₂, l₃, rfl⟩ := hspan y
  exact ⟨3 / 2 * l₁, 3 / 2 * l₂, 3 / 2 * l₃, by simp only [pt]; module⟩

theorem corollary2_indep (O X₁ X₂ X₃ : V)
    (hind : ∀ l₁ l₂ l₃ : ℝ, l₁ • (X₁ - O) + l₂ • (X₂ - O) + l₃ • (X₃ - O) = 0 → l₁ = 0 ∧ l₂ = 0 ∧ l₃ = 0) :
    ∀ s t r : ℝ, s • ((2 / 3 : ℝ) • (X₁ - O)) + t • ((2 / 3 : ℝ) • (X₂ - O)) + r • ((2 / 3 : ℝ) • (X₃ - O)) = 0 →
      s = 0 ∧ t = 0 ∧ r = 0 := by
  intro s t r h
  simp only [smul_smul] at h
  obtain ⟨e1, e2, e3⟩ := hind _ _ _ h
  exact ⟨by linarith, by linarith, by linarith⟩

end DictoHeptahedraProof
