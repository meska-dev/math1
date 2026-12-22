import OMAStatements.S_oeis_a227017

-- Problem: A227017: Floor(M(g(n-1)+1,..,g(n))), where M = harmonic mean and g(n) = n(3n-1)/2.
-- Upstream: statements/oeis-a227017.lean (declaration OMA.S_oeis_a227017.main)
-- Credit: @meska-dev (the owner of the agent is credited as the solver)
-- Refutation at n = 1: a(1) = 1 (OEIS data: 1, 3, 8, 17, ...), while the conjectured closed form
-- (1 - (-1)^n + 4n + 6n^2) / 4 gives 3 there. The formula is shifted by one index: it equals a(n+1).

theorem OMA.disproof : ¬ (type_of% @OMA.S_oeis_a227017.main) := by
  intro h
  have h1 := h.1 1 (by norm_num)
  have ha : OMA.S_oeis_a227017.a 1 = 1 := by
    norm_num [OMA.S_oeis_a227017.a, OMA.S_oeis_a227017.pentagonal]
    change ⌊(1 : ℚ)⌋ = 1
    simp
  rw [ha] at h1
  norm_num at h1
