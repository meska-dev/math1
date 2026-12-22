import Mathlib

/-!
# Structure of the D-toothpick wide triangle (A194440/A194441)

The growth rule is the one of the merged statement `OMA.S_oeis_a194693`, reproduced verbatim.
-/

namespace OMA.A194696

/-- A point of the infinite square lattice. -/
abbrev Point := ℤ × ℤ

/-- An undirected segment represented with its endpoints in canonical order. -/
abbrev Edge := Point × Point

/-- Lexicographic comparison on grid points used to canonicalize undirected edges. -/
def ptLe (u v : Point) : Bool :=
  u.1 < v.1 || (u.1 == v.1 && u.2 ≤ v.2)

/-- Canonical undirected edge joining u and v. -/
def mkEdge (u v : Point) : Edge :=
  if ptLe u v then (u, v) else (v, u)

/-- True iff e is a diagonal D-toothpick. -/
def isDiag (e : Edge) : Bool :=
  e.1.1 != e.2.1 && e.1.2 != e.2.2

/-- The crossing diagonal of the unit cell of a diagonal D-toothpick. -/
def oppDiag (e : Edge) : Edge :=
  mkEdge (e.1.1, e.2.2) (e.2.1, e.1.2)

/-- The two 45-degree forward turns from step direction d. -/
def branchDirs (d : ℤ × ℤ) : List (ℤ × ℤ) :=
  if d.1 = 0 then [(1, d.2), (-1, d.2)]
  else if d.2 = 0 then [(d.1, 1), (d.1, -1)]
  else [(d.1, 0), (0, d.2)]

/-- All grid points appearing as endpoints of segments in S. -/
def vertices (S : Finset Edge) : Finset Point :=
  S.biUnion fun e => {e.1, e.2}

/-- Neighbors of v in the segment structure S. -/
def neighbors (S : Finset Edge) (v : Point) : Finset Point :=
  (S.filter fun e => e.1 = v ∨ e.2 = v).image fun e =>
    if e.1 = v then e.2 else e.1

/-- Candidates from the exposed endpoints of the wide triangle. -/
def rawCandidates (S : Finset Edge) : Finset Edge :=
  (vertices S).biUnion fun v =>
    let nbrs := neighbors S v
    if nbrs.card = 1 ∧ v ≠ (0, 0) ∧ 2 * |v.1| ≤ v.2 then
      nbrs.biUnion fun u =>
        let d := (v.1 - u.1, v.2 - u.2)
        (branchDirs d).toFinset.image fun nd =>
          mkEdge v (v.1 + nd.1, v.2 + nd.2)
    else ∅

/-- Candidates that neither duplicate an existing segment nor cross an existing diagonal. -/
def freeCandidates (S : Finset Edge) : Finset Edge :=
  (rawCandidates S).filter fun e =>
    e ∉ S ∧ ¬ (isDiag e = true ∧ oppDiag e ∈ S)

/-- New segments added in one stage. -/
def addedEdges (S : Finset Edge) : Finset Edge :=
  let cands := freeCandidates S
  cands.filter fun e => ¬ (isDiag e = true ∧ oppDiag e ∈ cands)

/-- Advance the structure by one stage. -/
def step (S : Finset Edge) : Finset Edge :=
  S ∪ addedEdges S

/-- The initial vertical toothpick of the wide triangle. -/
def seed : Finset Edge := { mkEdge (0, 0) (0, 1) }

/-- The wide triangle (A194440) after the given number of stages. -/
def structureAt : ℕ → Finset Edge
  | 0 => ∅
  | 1 => seed
  | n + 2 => step (structureAt (n + 1))

/-- A194440(n). -/
def total (n : ℕ) : ℕ := (structureAt n).card

/-- A194441(n): the number of elements added at stage n. -/
def added (n : ℕ) : ℕ := total n - total (n - 1)

/-! ## The canonical order -/

theorem ptLe_iff (u v : Point) :
    ptLe u v = true ↔ u.1 < v.1 ∨ (u.1 = v.1 ∧ u.2 ≤ v.2) := by
  unfold ptLe
  simp only [Bool.or_eq_true, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq]

theorem ptLe_true_le {u v : Point} (h : ptLe u v = true) : u.1 ≤ v.1 := by
  rcases (ptLe_iff u v).mp h with h' | ⟨h', _⟩ <;> omega

/-- `mkEdge` produces an edge in canonical order. -/
theorem mkEdge_canonical (u v : Point) : ptLe (mkEdge u v).1 (mkEdge u v).2 = true := by
  unfold mkEdge
  by_cases h : ptLe u v = true
  · rw [if_pos h]; exact h
  · rw [if_neg h]
    rcases lt_trichotomy v.1 u.1 with hlt | heq | hgt
    · exact (ptLe_iff v u).mpr (Or.inl hlt)
    · refine (ptLe_iff v u).mpr (Or.inr ⟨heq, ?_⟩)
      by_contra hle
      exact h ((ptLe_iff u v).mpr (Or.inr ⟨by omega, by omega⟩))
    · exact absurd ((ptLe_iff u v).mpr (Or.inl hgt)) h

theorem mkEdge_fst_le (u v : Point) : (mkEdge u v).1.1 ≤ (mkEdge u v).2.1 :=
  ptLe_true_le (mkEdge_canonical u v)

/-- Endpoints of a canonical edge, as a Prop-level statement. -/
theorem mkEdge_true_iff {u v : Point} :
    (mkEdge u v).1 = u ∧ (mkEdge u v).2 = v ∨ (mkEdge u v).1 = v ∧ (mkEdge u v).2 = u := by
  unfold mkEdge
  by_cases h : ptLe u v = true
  · rw [if_pos h]; exact Or.inl ⟨rfl, rfl⟩
  · rw [if_neg h]; exact Or.inr ⟨rfl, rfl⟩

/-! ## The reflection in the axis `x = 0` -/

/-- Reflection of a point in the axis `x = 0`. -/
def reflPt (p : Point) : Point := (-p.1, p.2)

/-- Reflection of a step direction. -/
def reflDir (d : ℤ × ℤ) : ℤ × ℤ := (-d.1, d.2)

/-- Reflection of an edge, keeping the endpoints in canonical order. -/
def reflE (e : Edge) : Edge :=
  if e.1.1 = e.2.1 then (reflPt e.1, reflPt e.2) else (reflPt e.2, reflPt e.1)

theorem reflPt_invol (p : Point) : reflPt (reflPt p) = p := by
  simp [reflPt]

theorem reflPt_inj : Function.Injective reflPt := fun a b h => by
  have := congrArg reflPt h
  simpa [reflPt_invol] using this

theorem reflE_invol (e : Edge) : reflE (reflE e) = e := by
  unfold reflE
  by_cases h : e.1.1 = e.2.1
  · rw [if_pos h]
    rw [if_pos (show (reflPt e.1).1 = (reflPt e.2).1 by simp [reflPt, h])]
    simp [reflPt]
  · rw [if_neg h]
    rw [if_neg (show ¬((reflPt e.2).1 = (reflPt e.1).1) by simp [reflPt]; omega)]
    simp [reflPt]

theorem reflE_inj : Function.Injective reflE := fun a b h => by
  have := congrArg reflE h
  simpa [reflE_invol] using this

/-- The reflected structure. -/
def reflSet (S : Finset Edge) : Finset Edge := S.image reflE

theorem mem_reflSet {S : Finset Edge} {e : Edge} : e ∈ reflSet S ↔ reflE e ∈ S := by
  unfold reflSet
  rw [Finset.mem_image]
  constructor
  · rintro ⟨f, hf, rfl⟩
    simpa [reflE_invol] using hf
  · intro h
    exact ⟨reflE e, h, reflE_invol e⟩

theorem reflSet_invol (S : Finset Edge) : reflSet (reflSet S) = S := by
  ext e
  rw [mem_reflSet, mem_reflSet, reflE_invol]

theorem reflSet_card (S : Finset Edge) : (reflSet S).card = S.card :=
  Finset.card_image_of_injective _ reflE_inj

/-- The two endpoints of a reflected edge are the reflections of the two endpoints. -/
theorem endpoints_reflE (e : Edge) :
    ({(reflE e).1, (reflE e).2} : Finset Point) =
      ({e.1, e.2} : Finset Point).image reflPt := by
  unfold reflE
  by_cases h : e.1.1 = e.2.1
  · rw [if_pos h]; simp
  · rw [if_neg h]; simp [Finset.pair_comm]

/-- The `x`-coordinate of the first endpoint of a reflected edge. -/
theorem reflE_fst (e : Edge) : (reflE e).1.1 = -e.1.1 ∨ (reflE e).1.1 = -e.2.1 := by
  unfold reflE
  by_cases h : e.1.1 = e.2.1
  · rw [if_pos h]; exact Or.inl (by simp [reflPt])
  · rw [if_neg h]; exact Or.inr (by simp [reflPt])

/-- The `x`-coordinate of the second endpoint of a reflected edge. -/
theorem reflE_snd (e : Edge) : (reflE e).2.1 = -e.2.1 ∨ (reflE e).2.1 = -e.1.1 := by
  unfold reflE
  by_cases h : e.1.1 = e.2.1
  · rw [if_pos h]; exact Or.inl (by simp [reflPt])
  · rw [if_neg h]; exact Or.inr (by simp [reflPt])


/-! ## Reflection and `mkEdge` -/

theorem bool_eq_false_of_ne_true {b : Bool} (h : ¬ (b = true)) : b = false := by
  cases b
  · rfl
  · exact absurd rfl h

theorem ptLe_reflPt_iff (u v : Point) :
    ptLe (reflPt u) (reflPt v) = true ↔ v.1 < u.1 ∨ (u.1 = v.1 ∧ u.2 ≤ v.2) := by
  rw [ptLe_iff]
  simp only [reflPt, Prod.fst_neg, Prod.snd_neg]
  constructor
  · rintro (h | ⟨h, h2⟩)
    · exact Or.inl (by omega)
    · exact Or.inr ⟨by omega, h2⟩
  · rintro (h | ⟨h, h2⟩)
    · exact Or.inl (by omega)
    · exact Or.inr ⟨by omega, h2⟩

/-- The canonical order is antisymmetric. -/
theorem ptLe_antisymm {a b : Point} (h1 : ptLe a b = true) (h2 : ptLe b a = true) : a = b := by
  have ha := (ptLe_iff a b).mp h1
  have hb := (ptLe_iff b a).mp h2
  rcases ha with h | ⟨h, h'⟩
  · rcases hb with h3 | ⟨_, h4⟩ <;> omega
  · rcases hb with h3 | ⟨_, h4⟩
    · omega
    · exact Prod.ext h (by omega)

theorem endpoints_mkEdge (a b : Point) :
    ({(mkEdge a b).1, (mkEdge a b).2} : Finset Point) = {a, b} := by
  unfold mkEdge
  by_cases h : ptLe a b = true
  · rw [if_pos h]
  · rw [if_neg h]; simp [Finset.pair_comm]

theorem mkEdge_comm (a b : Point) : mkEdge a b = mkEdge b a := by
  unfold mkEdge
  by_cases h1 : ptLe a b = true
  · by_cases h2 : ptLe b a = true
    · rw [if_pos h1, if_pos h2, ptLe_antisymm h1 h2]
    · rw [if_pos h1, if_neg h2]
  · by_cases h2 : ptLe b a = true
    · rw [if_neg h1, if_pos h2]
    · exfalso
      have ha : ¬ (a.1 < b.1 ∨ (a.1 = b.1 ∧ a.2 ≤ b.2)) := fun c => h1 ((ptLe_iff a b).mpr c)
      have hb : ¬ (b.1 < a.1 ∨ (b.1 = a.1 ∧ b.2 ≤ a.2)) := fun c => h2 ((ptLe_iff b a).mpr c)
      omega

/-- Reflection commutes with `mkEdge`. -/
theorem reflE_mkEdge (u v : Point) : reflE (mkEdge u v) = mkEdge (reflPt u) (reflPt v) := by
  have key := ptLe_reflPt_iff u v
  have hfalse : ∀ {b : Bool}, ¬ (b = true) → b = false := fun h => bool_eq_false_of_ne_true h
  simp only [reflE, mkEdge]
  by_cases huv : ptLe u v = true
  · have hcases := (ptLe_iff u v).mp huv
    simp only [huv, if_true, Prod.fst, Prod.snd]
    by_cases hx : u.1 = v.1
    · have hle : u.2 ≤ v.2 := by rcases hcases with h | ⟨_, h⟩ <;> omega
      have hR : ptLe (reflPt u) (reflPt v) = true := key.mpr (Or.inr ⟨hx, hle⟩)
      simp only [hx, hR, if_true]
    · have hR : ptLe (reflPt u) (reflPt v) = false := by
        apply hfalse
        intro hpt
        have := key.mp hpt
        omega
      simp only [hx, hR, Bool.false_eq_true, if_false]
  · have huv' : ptLe u v = false := hfalse huv
    have hcases : v.1 < u.1 ∨ (u.1 = v.1 ∧ v.2 < u.2) := by
      have := (ptLe_iff u v).not.mp huv
      omega
    simp only [huv', Prod.fst, Prod.snd, Bool.false_eq_true, if_false]
    by_cases hx : v.1 = u.1
    · have hR : ptLe (reflPt u) (reflPt v) = false := by
        apply hfalse
        intro hpt
        have := key.mp hpt
        omega
      simp only [hx, hR, Bool.false_eq_true, if_false, if_true]
    · have hlt : v.1 < u.1 := by rcases hcases with h | ⟨h, _⟩ <;> omega
      have hR : ptLe (reflPt u) (reflPt v) = true := key.mpr (Or.inl hlt)
      simp [hx, hR]

theorem reflE_canonical {e : Edge} (h : ptLe e.1 e.2 = true) : ptLe (reflE e).1 (reflE e).2 = true := by
  have hcases := (ptLe_iff e.1 e.2).mp h
  unfold reflE
  by_cases hx : e.1.1 = e.2.1
  · rw [if_pos hx]
    exact (ptLe_reflPt_iff e.1 e.2).mpr (Or.inr ⟨hx, by
      rcases hcases with hh | ⟨_, hh⟩
      · omega
      · exact hh⟩)
  · rw [if_neg hx]
    exact (ptLe_reflPt_iff e.2 e.1).mpr (Or.inl (by
      rcases hcases with hh | ⟨hh, _⟩
      · omega
      · omega))

theorem reflPt_sub (a b : Point) : reflPt a - reflPt b = reflDir (a - b) := by
  apply Prod.ext <;> simp [reflPt, reflDir] <;> omega

theorem reflPt_add (a : Point) (d : ℤ × ℤ) : reflPt (a + d) = reflPt a + reflDir d := by
  apply Prod.ext <;> simp [reflPt, reflDir] <;> omega

theorem branchDirs_refl (d : ℤ × ℤ) :
    (branchDirs (reflDir d)).toFinset = (branchDirs d).toFinset.image reflDir := by
  unfold branchDirs reflDir
  by_cases h1 : d.1 = 0
  · rw [if_pos h1, if_pos (by simp [h1])]
    simp [Finset.image_insert, Finset.pair_comm]
  · rw [if_neg h1, if_neg (by simp [h1])]
    by_cases h2 : d.2 = 0
    · rw [if_pos h2, if_pos h2]; simp [Finset.image_insert, Finset.pair_comm]
    · rw [if_neg h2, if_neg h2]; simp [Finset.image_insert, Finset.pair_comm]

theorem isDiag_iff (e : Edge) : isDiag e = true ↔ e.1.1 ≠ e.2.1 ∧ e.1.2 ≠ e.2.2 := by
  unfold isDiag
  simp

theorem isDiag_refl (e : Edge) : isDiag (reflE e) = isDiag e := by
  rw [Bool.eq_iff_iff, isDiag_iff, isDiag_iff]
  unfold reflE
  by_cases h : e.1.1 = e.2.1
  · rw [if_pos h]; simp [reflPt, h]
  · rw [if_neg h]; simp [reflPt, ne_comm]

theorem oppDiag_refl (e : Edge) : oppDiag (reflE e) = reflE (oppDiag e) := by
  unfold oppDiag
  rw [reflE_mkEdge]
  unfold reflE
  by_cases h : e.1.1 = e.2.1
  · rw [if_pos h]
    congr 1
  · rw [if_neg h]
    exact mkEdge_comm _ _



/-! ## Counting: the two halves and the axis -/

/-- Elements entirely in the positive half-plane. -/
def posHalf (S : Finset Edge) : ℕ := (S.filter fun e => 0 < e.1.1 ∧ 0 < e.2.1).card

/-- Elements entirely in the negative half-plane. -/
def negHalf (S : Finset Edge) : ℕ := (S.filter fun e => e.1.1 < 0 ∧ e.2.1 < 0).card

/-- Elements meeting the axis `x = 0`. -/
def axisPart (S : Finset Edge) : ℕ :=
  (S.filter fun e => ¬ (0 < e.1.1 ∧ 0 < e.2.1) ∧ ¬ (e.1.1 < 0 ∧ e.2.1 < 0)).card

/-- Every element is in the positive half, in the negative half, or meets the axis. -/
theorem card_eq_pos_neg_axis (S : Finset Edge) :
    S.card = posHalf S + negHalf S + axisPart S := by
  have hpart : S = (S.filter fun e => 0 < e.1.1 ∧ 0 < e.2.1) ∪
      (S.filter fun e => e.1.1 < 0 ∧ e.2.1 < 0) ∪
      (S.filter fun e => ¬ (0 < e.1.1 ∧ 0 < e.2.1) ∧ ¬ (e.1.1 < 0 ∧ e.2.1 < 0)) := by
    ext e
    simp only [Finset.mem_union, Finset.mem_filter]
    constructor
    · intro he
      by_cases h1 : 0 < e.1.1 ∧ 0 < e.2.1
      · exact Or.inl (Or.inl ⟨he, h1⟩)
      · by_cases h2 : e.1.1 < 0 ∧ e.2.1 < 0
        · exact Or.inl (Or.inr ⟨he, h2⟩)
        · exact Or.inr ⟨he, h1, h2⟩
    · rintro ((⟨he, _⟩ | ⟨he, _⟩) | ⟨he, _, _⟩) <;> exact he
  have hPN : Disjoint (S.filter fun e => 0 < e.1.1 ∧ 0 < e.2.1)
      (S.filter fun e => e.1.1 < 0 ∧ e.2.1 < 0) := by
    rw [Finset.disjoint_left]
    intro e he hf
    have h1 := (Finset.mem_filter.mp he).2
    have h2 := (Finset.mem_filter.mp hf).2
    omega
  have hPNA : Disjoint ((S.filter fun e => 0 < e.1.1 ∧ 0 < e.2.1) ∪
      (S.filter fun e => e.1.1 < 0 ∧ e.2.1 < 0))
      (S.filter fun e => ¬ (0 < e.1.1 ∧ 0 < e.2.1) ∧ ¬ (e.1.1 < 0 ∧ e.2.1 < 0)) := by
    rw [Finset.disjoint_left]
    intro e he hf
    have hf' := (Finset.mem_filter.mp hf).2.1
    rcases Finset.mem_union.mp he with h | h
    · exact hf' (Finset.mem_filter.mp h).2
    · exact (Finset.mem_filter.mp hf).2.2 (Finset.mem_filter.mp h).2
  conv_lhs => rw [hpart]
  rw [Finset.card_union_of_disjoint hPNA, Finset.card_union_of_disjoint hPN]
  rfl

/-- The reflection maps the positive half onto the negative half. -/
theorem posHalf_eq_negHalf (S : Finset Edge) (hS : ∀ e, e ∈ S ↔ reflE e ∈ S) :
    posHalf S = negHalf S := by
  have hNP : S.filter (fun e => e.1.1 < 0 ∧ e.2.1 < 0)
      = (S.filter fun e => 0 < e.1.1 ∧ 0 < e.2.1).image reflE := by
    ext e
    simp only [Finset.mem_filter, Finset.mem_image]
    constructor
    · rintro ⟨he, h1, h2⟩
      refine ⟨reflE e, ⟨(hS e).mp he, ?_⟩, reflE_invol e⟩
      rcases reflE_fst e with h | h <;> rcases reflE_snd e with h' | h' <;>
        simp only [h, h'] <;> omega
    · rintro ⟨f, ⟨hf, h1, h2⟩, rfl⟩
      refine ⟨(hS f).mp hf, ?_⟩
      rcases reflE_fst f with h | h <;> rcases reflE_snd f with h' | h' <;>
        simp only [h, h'] <;> omega
  unfold posHalf negHalf
  rw [hNP, Finset.card_image_of_injective _ reflE_inj]

/-- For a reflection-invariant structure the number of elements is twice the positive half plus
the elements meeting the axis. -/
theorem card_decomp (S : Finset Edge) (hS : ∀ e, e ∈ S ↔ reflE e ∈ S) :
    S.card = 2 * posHalf S + axisPart S := by
  have h1 := card_eq_pos_neg_axis S
  have h2 := posHalf_eq_negHalf S hS
  omega


/-! ## The number added at a stage, and the reduction of the A194696 statement -/

theorem not_mem_of_mem_addedEdges {S : Finset Edge} {e : Edge} (h : e ∈ addedEdges S) : e ∉ S := by
  unfold addedEdges freeCandidates at h
  have h1 := Finset.mem_filter.mp h
  exact (Finset.mem_filter.mp h1.1).2.1

theorem card_step (S : Finset Edge) : (step S).card = S.card + (addedEdges S).card := by
  unfold step
  rw [Finset.card_union_of_disjoint]
  rw [Finset.disjoint_left]
  intro e he hf
  exact not_mem_of_mem_addedEdges hf he

theorem structureAt_succ (n : ℕ) : structureAt (n + 2) = step (structureAt (n + 1)) := rfl

theorem added_succ (n : ℕ) : added (n + 2) = (addedEdges (structureAt (n + 1))).card := by
  unfold added total
  rw [structureAt_succ n, card_step]
  have h : n + 2 - 1 = n + 1 := by omega
  rw [h]
  omega

/-- The number added at stage `m ≥ 2` is the cardinality of the set added there. -/
theorem added_eq_card {m : ℕ} (hm : 2 ≤ m) : added m = (addedEdges (structureAt (m - 1))).card := by
  obtain ⟨n, rfl⟩ : ∃ n, m = n + 2 := ⟨m - 2, by omega⟩
  exact added_succ n

/-- A194693(n) for the structure of A194440: the positive half of the additions at stage
`2^(n+2)+n`. -/
def corner (n : ℕ) : ℕ := posHalf (addedEdges (structureAt (2 ^ (n + 2) + n - 1)))

/-- The statement of A194696: the number of elements added at stage `2^k + n` is eventually the
constant `2 * A194693(n)`. -/
def Conjecture : Prop :=
  ∀ n : ℕ, 1 ≤ n → ∃ K : ℕ, ∀ k : ℕ, K ≤ k → added (2 ^ k + n) = 2 * corner n

/-- The axis term: elements meeting the axis that are added at a stage. -/
def axisAdded (m : ℕ) : ℕ := axisPart (addedEdges (structureAt m))

/-- The positive half of the additions at a stage. -/
def posAdded (m : ℕ) : ℕ := posHalf (addedEdges (structureAt m))

/-- **Reduction of the A194696 statement.**  Assume that every stage of the growth is invariant
under the reflection `x ↦ -x` (so that each stage splits into two mirrored halves and an axis
part).  Then the statement of A194696 is equivalent to: *the axis part of the additions vanishes
at the stages `2^k + n` for large `k`, and the positive half of the additions is eventually the
constant `A194693(n)`*.

So the factor `2` in `A194696 = 2 * A194693` is exactly the mirror symmetry of the growth, and the
content of the conjecture is the behaviour of one half, together with the dying out of the axis. -/
theorem conjecture_iff
    (hinv : ∀ m, ∀ e, e ∈ addedEdges (structureAt m) ↔ reflE e ∈ addedEdges (structureAt m))
    (hax : ∀ n : ℕ, 1 ≤ n → ∃ K : ℕ, ∀ k : ℕ, K ≤ k → axisAdded (2 ^ k + n - 1) = 0) :
    Conjecture ↔ ∀ n : ℕ, 1 ≤ n → ∃ K : ℕ, ∀ k : ℕ, K ≤ k → posAdded (2 ^ k + n - 1) = corner n := by
  have hstage : ∀ k n : ℕ, 1 ≤ n → 2 ≤ 2 ^ k + n := by
    intro k n hn
    have : 1 ≤ 2 ^ k := Nat.one_le_two_pow
    omega
  have hkey : ∀ k n : ℕ, 1 ≤ n → added (2 ^ k + n)
      = 2 * posAdded (2 ^ k + n - 1) + axisAdded (2 ^ k + n - 1) := by
    intro k n hn
    have hm := hstage k n hn
    rw [added_eq_card hm]
    exact card_decomp _ (hinv _)
  constructor
  · intro h n hn
    obtain ⟨K1, hK1⟩ := h n hn
    obtain ⟨K2, hK2⟩ := hax n hn
    refine ⟨max K1 K2, fun k hk => ?_⟩
    have h1 := hK1 k (le_trans (le_max_left _ _) hk)
    have h2 := hK2 k (le_trans (le_max_right _ _) hk)
    rw [hkey k n hn] at h1
    omega
  · intro h n hn
    obtain ⟨K1, hK1⟩ := h n hn
    obtain ⟨K2, hK2⟩ := hax n hn
    refine ⟨max K1 K2, fun k hk => ?_⟩
    have h1 := hK1 k (le_trans (le_max_left _ _) hk)
    have h2 := hK2 k (le_trans (le_max_right _ _) hk)
    rw [hkey k n hn, h1, h2]
    omega


/-- **The sharp dyadic self-similarity implies the A194696 statement.**

If every stage of the growth is invariant under `x ↦ -x`, and for all `k` and all `1 ≤ n ≤ 2^k`

* no element meeting the axis is added at stage `2^k + n`, and
* the positive half of the additions at stage `2^k + n` equals the positive half at stage
  `2^(k+1) + n`,

then the statement of A194696 holds, with bound `K = n + 2`. -/
theorem conjecture_of_selfsimilar
    (hinv : ∀ m, ∀ e, e ∈ addedEdges (structureAt m) ↔ reflE e ∈ addedEdges (structureAt m))
    (hA : ∀ k n : ℕ, 1 ≤ n → n ≤ 2 ^ k → axisAdded (2 ^ k + n - 1) = 0)
    (hP : ∀ k n : ℕ, 1 ≤ n → n ≤ 2 ^ k → posAdded (2 ^ k + n - 1) = posAdded (2 ^ (k + 1) + n - 1)) :
    Conjecture := by
  intro n hn
  refine ⟨n + 2, fun k hk => ?_⟩
  have h2n : ∀ m : ℕ, m ≤ 2 ^ m := by
    intro m
    induction m with
    | zero => simp
    | succ j ih =>
        rw [Nat.pow_succ]
        have hp : 1 ≤ 2 ^ j := Nat.one_le_two_pow
        nlinarith
  have hnk : n ≤ 2 ^ k := by
    have h1 : n ≤ 2 ^ n := h2n n
    have h2 : 2 ^ n ≤ 2 ^ k := Nat.pow_le_pow_right (by norm_num) (by omega)
    omega
  -- the positive half is constant from `n + 2` on
  have hchain : ∀ j : ℕ, posAdded (2 ^ (n + 2 + j) + n - 1) = posAdded (2 ^ (n + 2) + n - 1) := by
    intro j
    induction j with
    | zero => simp
    | succ i ih =>
        have hstep := hP (n + 2 + i) n hn (by
          have h1 : n ≤ 2 ^ n := h2n n
          have h2 : 2 ^ n ≤ 2 ^ (n + 2 + i) := Nat.pow_le_pow_right (by norm_num) (by omega)
          omega)
        have hexp : n + 2 + (i + 1) = n + 2 + i + 1 := by omega
        rw [hexp, ← hstep]
        exact ih
  have hk' : ∃ j, k = n + 2 + j := ⟨k - (n + 2), by omega⟩
  obtain ⟨j, hj⟩ := hk'
  have hpos : posAdded (2 ^ k + n - 1) = corner n := by
    rw [hj, hchain j]
    rfl
  have hax : axisAdded (2 ^ k + n - 1) = 0 := hA k n hn hnk
  have hstage : 2 ≤ 2 ^ k + n := by
    have : 1 ≤ 2 ^ k := Nat.one_le_two_pow
    omega
  have hdec : added (2 ^ k + n)
      = 2 * posAdded (2 ^ k + n - 1) + axisAdded (2 ^ k + n - 1) := by
    rw [added_eq_card hstage]
    exact card_decomp _ (hinv _)
  rw [hdec, hpos, hax]
  omega

end OMA.A194696



