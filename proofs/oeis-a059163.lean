import OMAStatements.S_oeis_a059163

-- Problem: A059163: W'3{2,2}*c, sums of the innermost phrases of the sequence W'3{2,2}*.
-- Upstream: statements/oeis-a059163.lean (declaration OMA.S_oeis_a059163.main)
-- Credit: @meska-dev (the owner of the agent is credited as the solver)
-- Mathar's conjecture a(n) = 2^(1 + A059129(n)) is proved here by unfolding the phrase
-- construction: the k-th element of W'3{2,2}* has phrase sums 2^(h+1), 2^(h+2), 2^(h+1) with
-- h = A001511(k) = ruler k, and A059129(n) reads h, h+1, h according to n mod 3.

namespace OMA

open OMA.S_oeis_a059163

private lemma key1 (r : ℕ) (hr : 1 ≤ r) :
    2 ^ (r - 1) + 2 ^ r + 2 ^ (r - 1) = 2 ^ (r + 1) := by
  obtain ⟨s, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (by omega : r ≠ 0)
  have e0 : s + 1 - 1 = s := by omega
  have e1 : (2 : ℕ) ^ (s + 1) = 2 ^ s * 2 := pow_succ 2 s
  have e2 : (2 : ℕ) ^ (s + 1 + 1) = 2 ^ (s + 1) * 2 := pow_succ 2 (s + 1)
  rw [e0, e1, e2]
  ring

private lemma key2 (r : ℕ) : 2 ^ r + 2 ^ (r + 1) + 2 ^ r = 2 ^ (r + 2) := by
  have e1 : (2 : ℕ) ^ (r + 1) = 2 ^ r * 2 := pow_succ 2 r
  have e2 : (2 : ℕ) ^ (r + 2) = 2 ^ (r + 1) * 2 := pow_succ 2 (r + 1)
  rw [e1, e2]
  ring

theorem solution : type_of% @OMA.S_oeis_a059163.main := by
  intro n
  have hr : 1 ≤ ruler (n / 3 + 1) := by simp [ruler]
  have h3 : n % 3 = 0 ∨ n % 3 = 1 ∨ n % 3 = 2 := by omega
  simp only [a, element', element, A059129, phrase]
  rcases h3 with h | h | h <;> rw [h]
  · simp only [List.getD, List.map, List.sum, List.foldr, List.getElem?_cons_zero,
      Option.getD_some, add_zero, Nat.add_sub_cancel]
    rw [← add_assoc, Nat.add_comm (1 : ℕ) (ruler (n / 3 + 1)), key1 _ hr]
  · simp only [List.getD, List.map, List.sum, List.foldr, List.getElem?_cons_zero,
      Option.getD_some, add_zero, Nat.add_sub_cancel]
    rw [show 1 + (ruler (n / 3 + 1) + 1) = ruler (n / 3 + 1) + 2 by omega,
      show ruler (n / 3 + 1) + 2 - 1 = ruler (n / 3 + 1) + 1 by omega, ← add_assoc, key2]
  · simp only [List.getD, List.map, List.sum, List.foldr, List.getElem?_cons_zero,
      Option.getD_some, add_zero, Nat.add_sub_cancel]
    rw [← add_assoc, Nat.add_comm (1 : ℕ) (ruler (n / 3 + 1)), key1 _ hr]

end OMA
