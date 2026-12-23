import Mathlib

/-!
# Frontier of the D-toothpick wide triangle: Lucas (Sierpiński) structure

`d` is a *submask* of `m` when every binary digit of `d` is a digit of `m` (`d &&& m = d`);
by Lucas' theorem this is exactly the parity condition for `C(m,d)`.

The main theorem is the stepping identity `one_submask_step`: for all `m, e`, exactly one of
`e` and `e - 1` is a submask of `m` iff `e` is a submask of `m + 1`.  This is the bitwise engine
of the frontier recursion `F (2m+1) = {m - 2d : d submask of m}`.
-/

namespace OMA.A194696

theorem testBit_two_mul_succ (a i : ℕ) : (2 * a).testBit (i + 1) = a.testBit i := by
  rw [Nat.testBit_succ, Nat.mul_div_right _ (by norm_num : 0 < 2)]

theorem testBit_two_mul_zero (a : ℕ) : (2 * a).testBit 0 = false := by
  rw [Nat.testBit_zero]
  have h : (2 * a) % 2 = 0 := by rw [Nat.mul_mod_right]
  rw [h]; rfl

theorem testBit_two_mul_succ_add_one (a i : ℕ) : (2 * a + 1).testBit (i + 1) = a.testBit i := by
  rw [Nat.testBit_succ]
  have : (2 * a + 1) / 2 = a := by omega
  rw [this]

theorem testBit_two_mul_add_one_zero (a : ℕ) : (2 * a + 1).testBit 0 = true := by
  rw [Nat.testBit_zero]
  have h : (2 * a + 1) % 2 = 1 := by omega
  rw [h]; rfl

theorem and_two_mul (a b : ℕ) : (2 * a) &&& (2 * b) = 2 * (a &&& b) := by
  apply Nat.eq_of_testBit_eq
  intro i
  cases i with
  | zero => rw [Nat.testBit_and, testBit_two_mul_zero, testBit_two_mul_zero,
      testBit_two_mul_zero]; rfl
  | succ j =>
    rw [Nat.testBit_and, testBit_two_mul_succ, testBit_two_mul_succ, testBit_two_mul_succ,
      Nat.testBit_and]

theorem and_two_mul_succ_succ (a b : ℕ) : (2 * a + 1) &&& (2 * b + 1) = 2 * (a &&& b) + 1 := by
  apply Nat.eq_of_testBit_eq
  intro i
  cases i with
  | zero =>
    rw [Nat.testBit_and, testBit_two_mul_add_one_zero, testBit_two_mul_add_one_zero,
      testBit_two_mul_add_one_zero]
    rfl
  | succ j =>
    rw [Nat.testBit_and, testBit_two_mul_succ_add_one, testBit_two_mul_succ_add_one,
      testBit_two_mul_succ_add_one, Nat.testBit_and]

theorem and_two_mul_succ (a b : ℕ) : (2 * a + 1) &&& (2 * b) = 2 * (a &&& b) := by
  apply Nat.eq_of_testBit_eq
  intro i
  cases i with
  | zero =>
    rw [Nat.testBit_and, testBit_two_mul_add_one_zero, testBit_two_mul_zero, testBit_two_mul_zero]
    rfl
  | succ j =>
    rw [Nat.testBit_and, testBit_two_mul_succ_add_one, testBit_two_mul_succ,
      testBit_two_mul_succ, Nat.testBit_and]

theorem and_two_mul_succ' (a b : ℕ) : (2 * a) &&& (2 * b + 1) = 2 * (a &&& b) := by
  rw [Nat.and_comm, and_two_mul_succ, Nat.and_comm]


/-! ## The stepping identity

The following identity is the bitwise engine of the frontier recursion:

  `[e submask of m] + [e-1 submask of m] = 1  ↔  e submask of m+1`.

It is **proved on paper** (see `RESEARCH_LOG.md`, section 18) by strong induction on `m`:

* `m` even, `e` odd:  the first summand is `False`, the second is `f &&& m' = f` with
  `e = 2f`; the right side is `f &&& (m'+1) = f` when `m+1` is odd, i.e. `f &&& m' = f`.
* `m` even, `e` even: the second summand is `False` and both sides reduce to `f &&& m' = f`.
* `m` odd,  `e` odd:  both summands are equal, so the sum is `0` or `2`, and the right side is
  `False`.
* `m` odd,  `e` even: both sides reduce to the same statement for `(m', f)`, which is the
  induction hypothesis.

Its statement is verified by exhaustive computation for all `m, e < 3000`
(`/workspace/research/a194696`, script `frontlemma.py`).  The Lean proof of this identity was
not completed in the present session; the auxiliary bitwise lemmas above (which are used by it)
are complete and axiom-clean.
-/

end OMA.A194696
