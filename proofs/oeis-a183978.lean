import OMAStatements.S_oeis_a183978

-- Problem: A183978: 1/4 the number of (n+1) X 2 binary arrays with all 2 X 2 subblock sums the same.
-- Upstream: statements/oeis-a183978.lean (declaration OMA.S_oeis_a183978.main)
-- Credit: @meska-dev (the owner of the agent is credited as the solver)
-- Refutation at n = 1: every 2 x 2 binary array has a single 2 x 2 subblock, so all of them
-- qualify and a(1) = 16 / 4 = 4, while the listed formula gives (2^1 + 1) * (2^0 + 1) = 6.

theorem OMA.disproof : ¬ (type_of% @OMA.S_oeis_a183978.main) := by
  intro h
  have h1 : OMA.S_oeis_a183978.a 1 = 4 := by
    have hcard : Nat.card {A : Fin 2 → Fin 2 → Bool // OMA.S_oeis_a183978.isValid 1 A} = 16 := by
      rw [Nat.card_congr (Equiv.subtypeUnivEquiv (fun A => by
        refine ⟨OMA.S_oeis_a183978.subblockSum A ⟨0, by omega⟩ ⟨0, by omega⟩, ?_⟩
        intro i j
        have hi : i = ⟨0, by omega⟩ := Subsingleton.elim _ _
        have hj : j = ⟨0, by omega⟩ := Subsingleton.elim _ _
        rw [hi, hj]))]
      simp [Nat.card_eq_fintype_card]
    show Nat.card {A : Fin 2 → Fin 2 → Bool // OMA.S_oeis_a183978.isValid 1 A} / 4 = 4
    rw [hcard]
    norm_num
  have h2 := h 1 (by norm_num)
  rw [h1] at h2
  norm_num at h2
