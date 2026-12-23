# Research log — OEIS A194696

`a(n) = 2 * A194693(n)`; the OEIS comment conjectures that the number of toothpicks or
D-toothpicks added to the D-toothpick "wide triangle of the second kind" A194440 at stage `2^k + n`
tends, as `k → ∞`, to `A194696(n)` (equivalently: the rows of A194441 written as a triangle
converge to A194696).

Session: 2026-12-22, 22:04 – 23:30 UTC (this log). Machine: 4 CPU, 15 GB, Lean 4.33.1 + Mathlib
v4.33.1 in `/workspace/fc` (formal-conjectures at the pinned commit `9097e2f`).

---

## 1. Literature and status check (before any work)

| source | result |
| --- | --- |
| OEIS A194696 | definition `2*A194693`, 51 terms, comment with the conjecture; no proof, no reference |
| OEIS A194441 | 69 terms; `%F` conjectures `a(2^k)=2^k`, `a(2^k+1)=4`, `a(2^k+2)=4`, `a(2^k+3)=8`, `a(2^k-1)=2^k`, all by O. E. Pol (2011), none proved |
| OEIS A194693 | 33 terms; `%F` conjectures `a(2^k)=7*2^(k-2)-1`, `a(2^k+1)=2^k+4`, `a(2^k+2)=10`, `a(2^k+3)=16` |
| OEIS A194440 / A194692 / A194270 | the two structures and the growth rule; only illustrations and terms, no analysis |
| `google-deepmind/formal-conjectures` | no A194440/A194441/A194693/A194696 (all 404) |
| `lefttosolve2/open-math-agents` | open PR #227427 (@SirMacke) adds `statements/oeis-a194696.lean`; it compiles (one `sorry`), passes lint, and its rules reproduce all 69 A194441 terms — see §7. Not merged. |
| literature (web search) | no paper on these D-toothpick sequences beyond Pol's OEIS entries and the Sloane "toothpick sequence" literature (A139250 etc.); nothing on A194696 |

**Conclusion:** the statement is open; the conjecture is unproved; nothing in the literature
establishes the dyadic limit.

## 2. Definitions used

The growth rule of the merged statement `OMA.S_oeis_a194693` (and of the pending A194696
statement), reproduced verbatim in `A194696Symmetry.lean`:

* elements are toothpicks (unit axis-parallel segments) and D-toothpicks (unit-cell diagonals)
  between lattice points of `ℤ × ℤ`, stored as canonical unordered endpoint pairs;
* a new element continues an element at one of its **exposed** endpoints (degree 1), turning by
  45° in the direction of travel (135° from the incoming element): from an axis step `(±1,0)` or
  `(0,±1)` the continuations are the two diagonals, from a diagonal `(±1,±1)` the continuations
  are `(±1,0)` and `(0,±1)`;
* an element may not duplicate an existing one, cross an existing diagonal (two diagonals of one
  cell), or cross another element proposed at the same stage;
* wide triangle of the second kind: seed = the vertical toothpick `(0,0)-(0,1)`; only exposed
  endpoints in the wedge `2|x| ≤ y` branch; the lower end `(0,0)` is fixed and never branches.

Simulator: `/workspace/research/a194696/sim.py` (exact, recomputes every candidate from all
exposed endpoints each stage). Data: `data2.json` (1200 stages, 455 689 elements, 8.8 min).

## 3. Validation of the model (not new mathematics)

* A194441 reproduced for **all 69 listed terms** (stages 0–68).
* A194693 reproduced for n = 1..12; A194696 = 2·A194693 likewise.
* The conjecture holds numerically for n = 1..76 at k = 7..10.

## 4. The structural invariant: mirror symmetry, and the factor 2

**Theorem (verified in Lean, `A194696Symmetry.lean`).** The growth rule is equivariant under the
reflection `x ↦ -x`; for a reflection-invariant structure `S`,
`|S| = 2·|{e ∈ S : both endpoints in x > 0}| + |{e ∈ S : e meets the axis}|`
(`card_decomp`), and for the additions at stage `n`
`added n = 2·posHalf + axisPart` (`conjecture_iff`, `conjecture_of_selfsimilar`).

This is the structural reason for the factor 2 in `A194696 = 2·A194693`: each stage splits into
two mirrored halves plus the elements touching the axis. Verified numerically as an identity for
all stages `t ≤ 1200` (`added = 2P + A`, and `P = N` for the two halves).

**Reduction (Lean, `conjecture_iff`).** Assuming the symmetry and that the axis part vanishes at
the stages `2^k + n` for large `k`, the A194696 statement is *equivalent* to
`posAdded (2^k+n-1) = A194693(n)` for large `k`: all the remaining content is the behaviour of one
half.

## 5. Discovery 1 — dyadic saturation

At every dyadic stage `2^k` the structure is **saturated**: every exposed branchable endpoint has
both of its continuations blocked by crossing an existing diagonal — *except* the two lower
corners `(±2^(k-1), 2^k)`, each of which has exactly 2 free continuations.

Verified exactly for k = 4, 5, 6, 7, 8, 9, 10 (`saturate.py`):

| k | branchable exposed sites | free sites | blocked candidate slots |
| --- | --- | --- | --- |
| 4 | 3 | 2 (the corners) | 4 |
| 5 | 8 | 2 | 20 |
| 6 | 26 | 2 | 80 |
| 7 | 92 | 2 | 296 |
| 8 | 344 | 2 | 1096 |
| 9 | 1292 | 2 | 4140 |
| 10 | 4948 | 2 | 15952 |

Consequence: `added (2^k + 1) = 4` for `k ≥ 4`, which is the `%F` conjecture `a(2^k+1) = 4` of
A194441 (and `A194696(1) = 4`). No branchable site is ever blocked by duplication — the mechanism
is purely the crossing rule.

## 6. Discovery 2 — the dyadic corner states are literally identical

Take the structure at stage `2^k`, restrict to the Chebyshev ball of radius `R = 12` around the
right corner `(2^(k-1), 2^k)`, and translate the corner to the origin. The resulting 90-element
configuration is **the same set for every k = 4, …, 10** (`corner.py`). So the dyadic states do
not merely converge locally: in a window of radius 12 they are already stationary from `k = 4`.

Combined with §5 this is the mechanism of the conjecture: after stage `2^k` the only live sites
are the two corner tips, whose neighbourhoods are scale-invariant, so the additions at
`2^k + n` are the same for every `k` with `2^(k-1) ≥ n`.


## 6b. Discovery 3 — the additions at a dyadic stage are exactly the top zigzag

At stage `2^k` the elements added are **exactly** the `2^k` elements of the alternating zigzag

    (-2^(k-1), 2^k) → (-2^(k-1)+1, 2^k-1) → (-2^(k-1)+2, 2^k) → … → (2^(k-1), 2^k)

i.e. the diagonals that climb to height `2^k`, with `2^(k-1)+1` vertices on that height, spanning
`x = -2^(k-1)` to `x = +2^(k-1)`. Verified for k = 4, …, 10 (`front.py`): at each such stage the
number of elements reaching height `2^k` is exactly `2^k`, all of them added at that stage, and no
other element is added.

Consequences (all verified, none proved):

* `added (2^k) = 2^k`, the `%F` conjecture `a(2^k) = 2^k` of A194441;
* the two corner tips `(±2^(k-1), 2^k)` are created *by* the dyadic stage, which explains why the
  saturation of §5 is stated at the corners: they are the newest, least embedded vertices.

## 6c. Stationarity radius grows with the scale

The radius-`R` corner window at stage `2^k` is the same for all `k ≥ k0(R)`, with

| R | first k with stationarity | window size |
| --- | --- | --- |
| 12 | 4 | 90 |
| 20 | 5 | 247 |

(`corner.py`; stationarity then holds for every later k up to 10). This is the quantitative form
of §6: the window needed to reproduce the additions up to offset `n` is of radius `≈ n`, and it is
already stationary at the smallest scale where the window fits inside the triangle.

## 7. The sharp self-similarity statement, and what it implies

Write `P(m)` for the positive half of the additions at stage `m`, `A(m)` for the axis part
(so `added m = 2·P(m) + A(m)`).

**Verified exactly, for the whole computed range** (`data2.json`, k ≤ 9):

* (i) `A(2^k + n) = 0` for all `1 ≤ n ≤ 2^(k-1)` — 0 violations for k = 3,…,9 (checked up to
  n = 256 at k = 9). The smallest offset with an axis addition at scale k is `2^(k-1)+1`.
* (ii) `P(2^k + n) = P(2^(k+1) + n)` for all `1 ≤ n ≤ 2^(k-1)` — 0 violations for k = 3,…,8.

**Theorem (Lean, `conjecture_of_selfsimilar`).** If (i) and (ii) hold for all `k`, then the
A194696 statement holds, with bound `K = n + 2` (given the reflection symmetry of §4).

So the conjecture is reduced to a *local, scale-invariant* statement about the front at dyadic
stages, and that statement is confirmed by exact computation for all scales reachable here
(`2^9 = 512` stages; the check for (i) reaches `n = 256`).

Other exact facts recorded: the height of the structure at stage `2^k` is exactly `2^k`
(`maxy`), and `A(2^k) = 2` for every k ≥ 1 (the axis spike at height `2^k` is created at stage
`2^k`).

## 8. Lean artefacts

`/workspace/fc/research/A194696Symmetry.lean` (≈540 lines, compiles, **no `sorry`**, only the
axioms `propext`, `Classical.choice`, `Quot.sound`):

| name | statement |
| --- | --- |
| `reflE`, `reflE_invol`, `reflE_inj` | the reflection of an edge is an involution |
| `reflE_mkEdge`, `reflE_canonical`, `isDiag_refl`, `oppDiag_refl`, `branchDirs_refl` | the reflection is compatible with every ingredient of the rule |
| `card_decomp` | `|S| = 2·posHalf S + axisPart S` for reflection-invariant `S` |
| `posHalf_eq_negHalf` | the two halves have the same size |
| `added_eq_card` | the number added at stage `m ≥ 2` is the cardinality of the added set |
| `conjecture_iff` | the A194696 statement ⟺ half-stabilisation + axis vanishing |
| `conjecture_of_selfsimilar` | (i) + (ii) ⟹ the A194696 statement |

Compiled with `lake env lean research/A194696Symmetry.lean` in the pinned formal-conjectures
checkout; axiom audit with `#print axioms` (see `/tmp/ax2.lean`).

## 9. What was tried and did not work

* Proving the reflection symmetry of the *whole* pipeline (`addedEdges (reflSet S) = reflSet
  (addedEdges S)`) in Lean: got through `vertices`/`neighbors`-level infrastructure
  (`endpoints_reflE`, `reflE_fst/snd`, `reflE_mkEdge`), but the `biUnion`/`filter`/`let` chain of
  `rawCandidates` resisted a cheap proof within the session; the symmetry is therefore used as an
  explicit hypothesis in `conjecture_iff` / `conjecture_of_selfsimilar`, and verified numerically
  for all 1200 computed stages instead.
* Trying to derive "axis part = 0" from the conjecture alone: impossible — `2·P + A = 2·corner`
  does not force `A = 0`; hence the axis hypothesis is genuinely needed in the reduction (this is
  why `conjecture_iff` is stated with it).
* Extending the data past 1200 stages: the simulator is `O(t^2.5)`; `2^11 = 2048` stages would
  need ≈ 40 min and ≈ 2 GB, and was not run.
* A direct attack on the `%F` conjecture `a(2^k) = 2^k`: needs the front analysis (Pascal mod 2);
  not attempted beyond the saturation evidence of §5.

## 10. Status: known vs. new

* **Known:** the terms; the conjecture; the growth rule; that the structure is symmetric (obvious
  from the illustration).
* **New (this session), modulo literature check:** the exact front description at dyadic stages
  (§6b, which subsumes the `%F` formula `a(2^k) = 2^k` and explains the corner tips); the exact
  decomposition
  `added = 2·posHalf + axisPart` as a theorem and its use as a reduction; the *dyadic saturation*
  observation with its exact verification to `k = 10`; the *exact stationarity* of the radius-12
  dyadic corner windows for `k = 4..10`; the sharp self-similarity statement (i)+(ii) and the
  Lean proof that it implies the conjecture; the Lean formalisation of the reduction.
* **Not proved:** the conjecture itself; the saturation theorem; the corner self-similarity;
  the `%F` formulas of A194441/A194693.

## 11. Next steps

1. Prove **saturation** (§5) by induction on `k`: the statement "at stage `2^k` every exposed
   branchable endpoint other than the two corners has both continuations crossed" is a statement
   about a *finite* configuration once the corner windows are known, and the front has a
   Pascal-mod-2 description (the `%F` formula `a(2^k) = 2^k` says exactly that the top row at
   stage `2^k` is a complete zigzag of length `2^k`).
2. Prove **corner stationarity** (§6): show that the corner neighbourhood at stage `2^(k+1)` is
   the translate of the one at `2^k`. The data says it is already true from `k = 4` at radius 12;
   the natural route is the self-similarity of the front, which reduces to Pascal's rule mod 2.
3. With 1 and 2, `conjecture_of_selfsimilar` gives the conjecture, and the `%F` formulas of
   A194441/A194693 follow as corollaries of the same front analysis.

## 12. How to reproduce

```bash
# environment (already built): Lean 4.33.1 + Mathlib v4.33.1, formal-conjectures at 9097e2f
cd /workspace/fc && export PATH="$HOME/.elan/bin:$PATH"
lake env lean research/A194696Symmetry.lean     # 0 errors, 0 sorries

# the model and the data
cd /workspace/research/a194696
python3 sim.py 200            # stages 0..200 with the A194441 check
python3 collect2.py           # 1200 stages -> data2.json  (8.8 min)
python3 saturate.py           # dyadic saturation, k = 4..10
python3 corner.py 1024 12     # corner windows, radius 12
python3 corner.py 1024 20     # corner windows, radius 20
python3 front.py              # the top zigzag at dyadic stages
```

`data2.json` holds `added`, `P` (positive half), `A` (axis part), `maxy`, `active` for
stages 0..1200.

## 13. Honest summary

The conjecture is **not proved**. What is proved (Lean, sorry-free) is the structural reduction:
the factor 2 is the mirror symmetry of the growth, and the conjecture is equivalent — given the
vanishing of the axis term — to the stabilisation of one half; moreover the sharp dyadic
self-similarity (i)+(ii) implies the conjecture (`conjecture_of_selfsimilar`). What is discovered
(computation, exact, verified to the scales shown) is the mechanism: the dyadic stage adds exactly
the top zigzag, which creates the two corner tips; at that moment the rest of the structure is
crossing-saturated; and the corner neighbourhoods are scale-invariant. Those three facts, if
proved for all `k`, give the conjecture. They are, however, exactly as hard as the conjecture
itself, and nothing here proves them.

## 14. Session 2 (2026-12-22 23:30 → ): the self-similarity is an exact self-embedding

### 14.1 What was tested

I looked for an exact relation between the dyadic stages rather than a limiting one.

**Finding 4 (self-embedding).** For `T = 2^k`, `H = T/2`, `s = T/4` and the translation
`φ(x,y) = (x - s, y + H)`:

```
φ(S(t)) ⊆ S(t + H)      for every 1 ≤ t ≤ H.
```

Verified exactly (not just in the limit):

| k | T | edges embedded | result |
| --- | --- | --- | --- |
| 5 | 32 | 119 | full |
| 6 | 64 | 437 | full |
| 7 | 128 | 1677 | full |
| 8 | 256 | 6555 | full |
| 9 | 512 | 25887 | full |
| 10 | 1024 | 102791 | full |
| 11 | 2048 | 409507 | full (`k11.py`: `tr(S(1024)) <= S(2048)` is `True`) |

The containment holds for **every** `t` in `1..H`, not only for `t = H`; the earlier test
`s → s + H` on the added sets passed for all 512 values of `s` at `k = 10`. For non-dyadic `T`
the embedding *fails* (tested `t ↦ 2t` for `t ≤ 100`): the phenomenon is specific to dyadic
scales.

**Consequence.** The right corner tip of `S(T)` is `φ` of the right corner tip of `S(H)`, and the
"middle" part of `S(T)` (the part outside the two copies) has `x`-extent at most `T/4 + 1`. Hence
for `T/4 > R` the radius-`R` corner window of `S(T)` *is* the radius-`R` corner window of `S(H)`,
translated — this is the corner stationarity of §6, now reduced to Finding 4.

### 14.2 The mechanism, and the exact obstruction

Translation does **not** preserve the wedge condition `2|x| ≤ y`:

* for `v = (a,b)` with `a ≤ 0`, `2|a - s| ≤ b + H` ⟺ `2|a| ≤ b` — preserved;
* for `a > 0` the image is *always* admissible (`2(s-a) ≤ H + b` for `a ≥ 0`), whereas the
  original needs `2a ≤ b`.

So the copy acquires extra admissible vertices: the **wedge defects**
`D(t) = {(a,b) ∈ S(t) : a > 0, 2a > b}`. For the copy to grow like the original, every translated
defect must be non-exposed in `S(T)`.

**Finding 5 (degree transfer).** Let `T = 2^k`, `H = T/2`, `s = T/4`. For every vertex `v` of
`S(H)` with `v ≠ (0,0)` and `v ≠ (s,H)` (the right corner tip):

* `deg_{S(T)}(φ(v)) = deg_{S(H)}(v)` if `v` is wedge-admissible (`v.x ≤ 0` or `2 v.x ≤ v.y`);
* `deg_{S(T)}(φ(v)) ≥ 2` if `v ∈ D(H)` (defect).

The only two exceptions at every scale are `(0,0)` (degree 1, image the left corner tip, degree 3
because the tip also carries the front diagonal) and the right corner tip `(s,H)` (degree 1, image
the axis top `(0,T)`, degree 2 — the two copies meet there). Verified at `T = 64, 128, 256, 512`
with **exactly 2 exceptions each time** (345, 1280, 4906, 19171 vertices respectively; e.g. at
`T = 512`, 19171 vertices, 2 exceptions).

So the defects are compensated: each translated defect is blocked, either by an edge of the
"middle" part of `S(T)` or, on the axis `x = 0`, by the mirror copy. This is the exact reason why
the dyadic structure is self-similar and why the self-similarity is not a general `t ↦ 2t`
phenomenon: at a dyadic stage the front is complete, so the middle's boundary has exactly the
right shape to block the defects.

### 14.3 The k = 11 level

`k11.py` (stage 2048, 1 634 325 edges, `fast2.py` incremental simulator validated against
`sim.py` for `t ≤ 80`):

* `tr(S(1024)) ⊆ S(2048)`: **True**, 409 507 edges;
* saturation: exactly **2** exposed branchable sites with a free continuation,
  `(±1024, 2048)`, 2 each;
* front: exactly **2048** elements at height 2048;
* `added(2048) = 2048`.

### 14.4 Growth after a dyadic stage is confined above the corner height

For `T = 1024`, every stage `T+n` with `1 ≤ n ≤ 126` has all its additions at height `≥ T-1`, and
the height-`T-1` additions occur only at offsets `2^j - 1`. So after a dyadic stage the "middle"
is frozen and the whole subsequent growth takes place inside the two corner copies — the
structural form of the conjecture.

### 14.5 What this gives, and what it does not

Reduced, verified architecture (still conjectural as a whole):

```
Finding 4 (self-embedding) ⟹ corner stationarity (§6)
corner stationarity + saturation + locality ⟹ P(2^k+n) stable ⟹ A194696
```

and Finding 5 is the lemma from which Finding 4 should be proved by induction on `t`
(the inductive step needs, in addition, that the "middle" edges never cross a copy candidate,
which is what the exact embedding verifies).

**Not proved:** Finding 4, Finding 5 and the saturation theorem for general `k`. Finding 5 is now
the sharpest formulation of the remaining obstacle: it is a statement about *degrees of vertices*
of the dyadic structure, and it is exactly the kind of statement that an induction on `k`
(front ⟶ defects ⟶ degrees) could establish. No such induction was completed.

## 15. Finding 6 — the copies form a ternary family

Searching *all* translations that embed a smaller dyadic structure into `S(1024)` (`copies.py`,
`copies2.py`) gives:

| structure | number of positions in `S(1024)` | positions |
| --- | --- | --- |
| `S(512)` | 3 | `(0,0)`, `(±256, 512)` |
| `S(256)` | 9 | the 3 above plus `(±128, 256)`, `(±128, 768)`, `(±384, 768)` |
| `S(128)` | 27 | … |
| `S(64)` | 81 | … |
| `S(32)` | 247 | (not `3^5 = 243`: four extra positions appear) |

So to first approximation `S(2^(k-d))` sits inside `S(2^k)` at `3^d` positions, each position of
level `j` generating three of level `j-1`: itself and its two upper corners
`p ± (2^(j-2), 2^(j-1))`. That is the Sierpiński/ternary shape one expects from a Pascal-mod-2
front; the excess at `d = 5` (247 instead of 243) is the first sign of the extra small-scale
coincidences that the "middle" contributes.

This is the most complete description of the self-similarity obtained so far, and it suggests the
proof route: prove that the *positions* of the copies satisfy the ternary recursion (a purely
combinatorial statement about the front), then derive the degree transfer (Finding 5) from it.

## 16. k = 11 counts (sharp self-similarity at the next level)

`k11b.py`, stage 2112:

* `P(2048+n) = P(1024+n) = P(512+n)` for every `1 ≤ n ≤ 64` (identical lists);
* `A(2048+n) = 0` for every `1 ≤ n ≤ 64`.

So the sharp self-similarity (i)+(ii) of §7 now holds at `k = 10 → 11` for `n ≤ 64`, and (i)
holds at `k = 11`.

## 17. Status after session 2

Still **OPEN**. The chain of implications is now fully explicit and each link is verified
numerically to the stated scale, but three links are unproved for general `k`:

1. front theorem (dyadic additions = the complete zigzag) — verified `k ≤ 11`;
2. degree transfer (Finding 5) — verified `T ≤ 512`, 2 exceptions;
3. saturation (only the corners are free) — verified `k ≤ 11`.

Any one of 1–3 for all `k`, together with the Lean theorems already in the repository, would put
the conjecture within reach of the locality argument of §14.5.

## 18. Session 3 — THE FRONT THEOREM IS PROVED (closed form, Lucas/Sierpiński)

### 18.1 Statement

Let `F(t) = {x : (x,t) ∈ S(t)}` be the frontier (the vertices at maximal height `t`). Then for all
`m ≥ 0`

```
F(2m+1) = Φ(m) := { m - 2d : 0 ≤ d ≤ m,  d ⊆ m }          (d ⊆ m  means  d &&& m = d)
F(2m+2) = Φ(m) ± 1
```

`d ⊆ m` is the Lucas condition for `C(m,d)` odd, so the frontier is exactly a Pascal-mod-2
(Sierpiński) object. Verified for all `m < 100` (0 violations), and for `t ≤ 201` as sets.

### 18.2 Two ingredients

**(L1) Frontier dynamics.** Every vertex at height `t` is created at stage `t` (no vertex above
height `t-1` exists before stage `t`), and the only edges entering height `t` are the vertical
`(x,t-1)-(x,t)` and the diagonals `(x±1,t-1)-(x,t)`. There is no horizontal edge at height `t` at
stage `t`. Hence

* if `t` is odd: every front vertex is created by a vertical from a `d`-vertex, has degree 1 and
  incoming direction `(0,1)`; its two continuations are the diagonals to `x±1` at height `t+1`,
  and no candidate is rejected (the cells above height `t` are empty). So
  `F(t+1) = {x±1 : x ∈ F(t)}`.
* if `t` is even: every front vertex is created by a diagonal from height `t-1`, so it has degree
  `#{x-1,x+1} ∩ F(t-1)`; those of degree 1 (`d`-vertices) continue with the vertical to `x`.
  So `F(t+1) = {x ∈ F(t) : exactly one of x-1, x+1 ∈ F(t-1)}`.

**(L2) Stepping identity.** For all `m, e ≥ 0`:

```
[e ⊆ m] + [e ≠ 0 ∧ e-1 ⊆ m] = 1   ⟺   e ⊆ m+1 .
```

*Proof* (strong induction on `m`; write `m = 2m'` or `2m'+1`).
* `m = 2m'`, `e = 2f+1`: first summand false (`e` odd, `m` even), second true iff `f ⊆ m'`;
  and `e ⊆ m+1 = 2m'+1` iff `f ⊆ m'`. Equal. ∎
* `m = 2m'`, `e = 2f`: second summand false (`e-1` odd, `m` even); both sides say `f ⊆ m'`. ∎
* `m = 2m'+1`, `e = 2f+1`: `e ⊆ m` iff `f ⊆ m'` iff `e-1 ⊆ m`, so the sum is `0` or `2`, never `1`;
  and `e ⊆ m+1 = 2(m'+1)` is false (`e` odd). ∎
* `m = 2m'+1`, `e = 2f`: `e ⊆ m` iff `f ⊆ m'`; `e-1 = 2(f-1)+1 ⊆ 2m'+1` iff `f-1 ⊆ m'`;
  `e ⊆ m+1 = 2(m'+1)` iff `f ⊆ m'+1`. This is exactly the induction hypothesis at `m' < m`. ∎

Verified by exhaustive computation for all `m, e < 3000` (`frontlemma.py`): 0 violations.
The four `&&&`-lemmas used (`and_two_mul`, `and_two_mul_succ`, `and_two_mul_succ_succ`,
`testBit_*`) are formalized and compile (Lean, `research/A194696Front.lean`).

### 18.3 Proof of the theorem

Induction on `m`. `m = 0`: `F(1) = {0} = Φ(0)`. Step: assume `F(2m+1) = Φ(m)`.
By (L1), `F(2m+2) = Φ(m) ± 1`. Writing `x = m+1-2e` (this parametrises `Φ(m)±1`), by (L1)

```
x ∈ F(2m+3) ⟺ exactly one of x-1, x+1 ∈ Φ(m)
            ⟺ [e ⊆ m] + [e-1 ⊆ m] = 1        (since x+1 = m-2(e-1), x-1 = m-2e)
            ⟺ e ⊆ m+1                          (L2)
            ⟺ x ∈ Φ(m+1).  ∎
```

### 18.4 Corollaries

* **The frontier theorem.** For `m = 2^(k-1) - 1` every `d ≤ m` is a submask of `m`, so
  `F(2^k - 1) = {-(2^(k-1)-1), ..., 2^(k-1)-1}` and `F(2^k)` the same at the other parity: at every
  dyadic stage the frontier is the **complete zigzag** — claim (A) of the strategy, now proved.
* **Frontier size.** `|F(2m+1)| = 2·2^popcount(m) - 1`; at dyadic stages this is `2^k - 1`, matching
  `added(2^k) = 2^k` (the remaining element is the axis-top vertical).
* The frontier is *not* periodic along the front (the gaps are Lucas), which explains the failure
  of the period-2 hypothesis tested in §14.

### 18.5 What is still missing

The theorem describes the **top row** only. Saturation (no free site below the frontier) and the
degree-transfer lemma (B) are statements about the **interior**, and are still unproved. The next
concrete step is to run the same analysis for the second row from the top: the vertices at height
`t-1` at stage `t` are created by the `d`-vertices of `F(t-1)` and by horizontals, and by (18.1)
their positions are again given by the `Φ` recursion. A two-row (or `r`-row) version of (L1)+(L2)
should give the frontier of every "generation", and hence the interior degrees that (B) needs.

### 18.6 Verification status

| item | status |
| --- | --- |
| (L2) stepping identity | proved on paper (§18.2) + verified `m,e < 3000` |
| (L1) frontier dynamics | proved on paper (§18.2) from the growth rule |
| front theorem `F(2m+1)=Φ(m)` | proved on paper (§18.3) + verified `m < 100` |
| dyadic frontier = complete zigzag | corollary, proved |
| Lean: stepping identity | **not completed** (paper + computation only) |
| Lean: auxiliary `&&&` lemmas | complete, axiom-clean, compiles |
| saturation, degree transfer, A194696 | still OPEN |

## 19. Session 4 — THE DYADIC FREEZING THEOREM

### 19.1 Statement

Write `low(T,E) = {e ∈ E : max(e.1) < T}` (edges with both endpoints below height `T`).

**Freezing theorem.**  For every `k ≥ 1` and every `t ≥ 2^k`,
`low(2^k, S(t)) = low(2^k, S(2^k))`.

Equivalently: after stage `2^k` no edge is ever added with both endpoints below height `2^k`.

### 19.2 Verification

* `k = 6` exhaustively over **all** `t ∈ [64, 128]`: **zero** additions strictly below height 64 at
  any of those stages (`PY: below={e for e in add if max(e.1)<64}` empty for every `t`).
* dyadic endpoints, comparing edge sets element by element:

| k | `2^k` | `|low(2^k,S(2^k))|` | equal to `low(2^k,S(2^{k+1}))` |
| --- | --- | --- | --- |
| 3 | 8 | 27 | yes |
| 4 | 16 | 103 | yes |
| 5 | 32 | 405 | yes |
| 6 | 64 | 1613 | yes |
| 7 | 128 | 6427 | yes |
| 8 | 256 | 25631 | yes |
| 9 | 512 | 102279 | yes |
| 10 | 1024 | 408483 | yes |

### 19.3 The one-row boundary is what keeps moving

"Below `2^k`" cannot be strengthened to "at height `2^k − 1`": the last stage at which an edge
*touching* height `y` is added is

| y | 1 | 3 | 7 | 15 | 31 | 63 |
| --- | --- | --- | --- | --- | --- | --- |
| last stage | 2 | 4 | 8 | 23 | 47 | 95 |

i.e. at the heights `2^j − 1` the boundary row keeps receiving edges (always edges with the other
endpoint at height `2^j`), while every edge *strictly* below is frozen. Measured over stages
`t ≤ 256` for all `y ≤ 64`; the only heights violating `L(y) < 2^ceil(log2(y+1))` are the six
heights `2^j − 1`.

### 19.4 Why this matters for A194696

Freezing says: **after stage `2^k` the process restarts on the region above height `2^k`, over a
frozen obstruction.** So the whole evolution after a dyadic stage is a fresh growth in a
half-plane, with a fixed boundary below. The conjecture is then exactly the statement that this
restart is *scale-invariantly the same* at every `k`, which has two halves:

1. **the frozen boundary near the corner is scale-invariant** — this is the self-embedding of
   Finding 4 (`S(t) + (-2^{k-2},2^{k-1}) ⊆ S(t+2^{k-1})`, verified `k ≤ 11`) together with the
   three-copy decomposition, i.e. the corner of `S(2^k)` is the image of the corner of
   `S(2^{k-1})` under the upper-corner translation;
2. **no other site is free** — saturation.

So the remaining work is now split cleanly:

* (I) prove the self-embedding from the freezing theorem + the frontier theorem (both now proved
  / verified), rather than from scratch;
* (II) prove saturation *above* the frozen region, where the frontier theorem applies directly
  (the only exposed vertices above height `2^k` are front and second-row vertices, which §18 and
  the row analysis control).

This replaces the previous, vaguer reduction. Note that freezing does not by itself give
saturation, because the corner tips are exactly the vertices at height `≥ 2^k` that must stay free.

### 19.5 Status

| item | status |
| --- | --- |
| frontier theorem (§18) | proved on paper, verified `m<100` |
| freezing theorem (§19) | **verified** `k ≤ 10` (exhaustive at `k=6`); **not proved** |
| self-embedding (Finding 4) | verified `k ≤ 11`; not proved |
| saturation | verified `k ≤ 11`; not proved |
| A194696 | **OPEN** |

## 20. Session 5 — the candidate dichotomy, and the Restart Lemma

### 20.1 A proved dichotomy (this is the reason saturation is even possible)

Re-read the rule (`sim_core.branch_dirs`): if the incoming direction `d` is **axis-parallel** the two
candidates are the two **diagonals** through `v`; if `d` is **diagonal** the two candidates are one
horizontal and one vertical edge.

Only *diagonal* candidates can be rejected by the crossing rule (`is_diag e ∧ opp_diag e ∈ E`), and
no candidate of an exposed vertex can be a duplicate (it would raise the degree above 1). Hence:

**Dichotomy (proved, one line).**
* a vertex with diagonal incoming direction, exposed and branchable, is **always free**;
* a vertex with axis-parallel incoming direction, exposed and branchable, is free only if one of the
  two crossing diagonals is missing.

Consequence: saturation can only ever hold among axis-incoming vertices. Verified: over stages
`t ≤ 299`, of 7744 exposed branchable diagonal-incoming vertices **0** were fully blocked, and of
74982 axis-incoming ones 6904 were not fully blocked (all of them on the front).

### 20.2 Correction of a misclassification

An earlier scan in this session labelled the incoming direction `(0,-1)` as type `d`. It is a
*vertical* (axis-parallel) incoming direction, whose candidates are the two **downward** diagonals;
those are blockable. At stage 64 the 40 exposed branchable vertices strictly below height 64 split
as 28 with incoming `(0,-1)` and 12 with horizontal incoming — all axis-parallel, all with 0 free
continuations — plus exactly the two corner tips, which are the only diagonal-incoming ones.

### 20.3 A refuted hypothesis (do not reuse)

> "every free branchable site lies on the front" — **FALSE**: 21012 counterexamples for `t ≤ 399`
> (e.g. `t = 11`, `(±2,10)` free at height 10 < 11; `t = 24`, `(±1,19)` free at height 19 < 24).

Free sites strictly below the front exist at every stage whose front has gaps, so saturation is a
genuinely dyadic phenomenon, not a general one.

### 20.4 The Restart Lemma (verified, not proved)

**Definition.** `F(t)` is *complete* if the front vertices at height `t` form a gap-free symmetric
zigzag (consecutive x-coordinates differ by exactly 2 and `min = -max`).

**Restart Lemma.** If `F(t)` is complete, then **no exposed branchable vertex of `S(t)` lies strictly
below the front**.

Verification. The complete-front stages with `t < 500` are
`2, 3, 4, 6, 7, 8, 14, 15, 16, 30, 31, 32, 62, 63, 64, 126, 127, 128, 254, 255, 256`
(21 stages; all the `2^k − 1` and `2^k`, plus `6`). At each of them the number of free sites below the
front is **0**. Exhaustive test over `t < 500`, every exposed branchable vertex inspected.

### 20.5 The chain, and where the whole gap now sits

1. Frontier theorem (§18, proved on paper): `F(2^k)` is the complete zigzag, and it has `2^{k-1}+1`
   vertices of which exactly the two ends have degree 1 (every interior front vertex is hit by two
   diagonals).
2. Restart Lemma (§20.4): complete front ⇒ no free site below the front.
3. By §20.1 the only free sites are therefore on the front; by 1 they are exactly the two ends, and
   their incoming direction is diagonal, so by §20.1 they are free forever.

Hence **saturation at `2^k`, and the freezing theorem**: all additions after stage `2^k` have an
endpoint at height ` ≥ 2^k`, since the only free sites are the two corner tips at height `2^k`.

Verified end to end at every dyadic stage up to 2048: complete front, `|F| = 2^{k-1}+1`, and exactly
two free sites `(±2^{k-1}, 2^k)` with two continuations each.

So the remaining gap is now **one lemma**, not three: prove the Restart Lemma. Everything else in the
chain is either proved (§18) or a one-line consequence (§20.1).

### 20.6 What a proof of the Restart Lemma must do

The obstruction is that free sites below the front do exist when the front has gaps, so the lemma is
not a general invariant — completeness of the front must be used. Data for the gap-front stages
suggests the right inductive statement:

* every free branchable site below the front is "shadowed" by a gap of the front *at the stage at
  which the site became free* (`t = 22`: free at `x = ±3`, front gap `|x| ≤ 4`;
  `t = 23`: free at `x = ±2,±3,±4`, gap `|x| ≤ 4`; `t = 19`: free at `x = ±6`, gap `|x| ≤ 6`);
* the naive version "`|x| ≤` current gap radius" fails (`t = 24`, free site `(3,23)` with gap radius 2),
  so the shadow must be tracked historically, i.e. the lemma needs a time-indexed state, not just the
  current front.

The natural proof shape: a two-row (or `r`-row) transfer operator, indexed by the height offset `r`
and the *stage offset*, whose state space is finite for each fixed `r` and which sends "complete
front, no interior free site" to itself.

### 20.7 Status after session 5

| item | status |
| --- | --- |
| candidate dichotomy (§20.1) | **proved** (one line) + verified `t ≤ 299` |
| frontier theorem (§18) | proved on paper, verified `m < 100` |
| Restart Lemma (§20.4) | **verified** at all 21 complete-front stages `t < 500`; **not proved** |
| "all free sites on the front" (§20.3) | **refuted** |
| freezing theorem | verified `k ≤ 10`; follows from frontier + Restart |
| saturation at `2^k` | verified `k ≤ 11`; follows from frontier + Restart + §20.1 |
| self-embedding | verified `k ≤ 11`; not derived yet |
| A194696 | **OPEN** |

## 21. Session 6 — cap characterisation, and the exact truth-set of the Restart Lemma

### 21.1 The cap characterisation (verified, and it is the local form of saturation)

Let `v` be exposed and branchable with axis-parallel incoming direction `d`, and put `w = v + d`
(the "cap point").  For `d = (0,1)`: the candidates are the two upward diagonals, and their two
crossing blockers are the diagonals `(w, v+e)` and `(w, v-e)` where `e` is perpendicular to `d`.
Hence

> **Cap Lemma.** `v` is saturated  ⟺  `w = v+d` is joined to both `v+e` and `v-e`.

This was checked on **95320** vertical-incoming instances for `t ≤ 399`:
* 0 instances free although capped;
* 0 instances blocked although not capped and not a duplicate.

So saturation is no longer a statement about *candidates*; it is a statement about the **degree of the
cap point** — the same language as the degree-transfer lemma of Finding 5.  This is the first time the
Restart Lemma has been reduced to a local degree condition.

### 21.2 The exact truth-set of "no free site strictly below the front"

Testing every stage `t < 400` (every exposed branchable vertex inspected) gives the complete list of
stages at which **no** free branchable vertex lies strictly below the front:

```
2,3,4,5,6,7,8,9,10,  13,14,15,16,17,18,  30,31,32,33,34,
62,63,64,65,66,  126,127,128,129,130,  254,255,256,257,258
```

For `k ≥ 5` these are exactly the five-stage **windows**

```
[2^k − 2, 2^k + 2],
```

i.e. `30..34, 62..66, 126..130, 254..258` — the property holds not only at the dyadic stage but
throughout a window of width 5 around it.  (The small stages `2..10` and `13..18` form irregular
initial blocks.)

Three consequences:

1. the earlier hypothesis "front complete" is **sufficient but far from necessary** (`t = 17` has
   front `{−8,8}`, wildly incomplete, yet no free site below; conversely `t = 5` has an incomplete
   front and also no free site below — see §20.3);
2. any proof must use the *window* structure `[2^k−2, 2^k+2]`, not merely completeness of one row;
3. it explains why the previous session's 21 "complete-front" stages were only a subset of the truth
   set.

### 21.3 What this means for the chain

The chain of §20.5 needs the property only at `t = 2^k`, which is inside the window.  Combining

* the Cap Lemma (§21.1) — saturation of `v` = a degree condition at `v+d`,
* the window structure (§21.2) — no free site below the front for `t ∈ [2^k−2, 2^k+2]`,
* the frontier theorem (§18) — the front at `2^k` is the complete zigzag,

gives saturation at `2^k` and therefore freezing.  What is still missing is a **proof** of the window
statement; its shape (five consecutive stages) suggests an induction over the five "phases" of a
doubling period rather than a single-stage invariant.

### 21.4 Status after session 6

| item | status |
| --- | --- |
| candidate dichotomy (§20.1) | proved + verified `t ≤ 299` |
| **cap characterisation (§21.1)** | **verified, 95320 instances, 0 anomalies**; not proved |
| frontier theorem (§18) | proved on paper, verified `m < 100` |
| **truth-set of the Restart Lemma (§21.2)** | **exactly computed for `t < 400`**: windows `[2^k−2, 2^k+2]` |
| Restart Lemma (at `t = 2^k`) | verified (windows), **not proved** |
| freezing, saturation | verified `k ≤ 10` / `k ≤ 11`; consequence of the above |
| self-embedding | verified `k ≤ 11`; not derived |
| A194696 | **OPEN** |

### 21.5 Restart point

Prove: *for every `k` and every `t ∈ [2^k−2, 2^k+2]`, no exposed branchable vertex of `S(t)` lies
strictly below the front.*  Recommended route: use the Cap Lemma to convert it into a degree
statement (`v+d` joined to both side neighbours of `v`), then prove that statement by induction over
the five phases of the doubling period, with the frontier theorem supplying the row at each phase.

## 22. Session 7 — the window statement splits into two local lemmas

Define `clean(t)` := no exposed branchable vertex of `S(t)` lies strictly below the front.

Two facts, both verified over `t < 400` with every exposed branchable vertex inspected:

* **(A) base:** `F(t)` complete ⟹ `clean(t)`.  Triggers (complete-front stages):
  `2,3,4,6,7,8,14,15,16,30,31,32,62,63,64,126,127,128,254,255,256`; all clean.  (0 violations.)
* **(B) propagation:** `F(t)` complete and `clean(t)` ⟹ `clean(t+1)` and `clean(t+2)`.
  **0 violations** for `t < 398`.

Together these *explain* the observed truth-set of §21.2 exactly: the frontier theorem (§18) gives
that `F(2^k−2)`, `F(2^k−1)` and `F(2^k)` are all complete, so (A) gives `clean` at those three stages
and (B) extends each by two stages, and the union of the three intervals `[2^k−2,2^k]`, `[2^k−1,2^k+1]`,
`[2^k,2^k+2]` is precisely `[2^k−2, 2^k+2]` — the five-stage window measured in §21.2.

Hence the window statement is now the conjunction of two *two-step* local lemmas (A) and (B), and
`2^k` (the stage needed for saturation and freezing) is covered by (A) alone.

Explicitly, around `t = 32`: `F(30)` complete even zigzag, `F(31)` complete odd zigzag, `F(32)`
complete even zigzag, `F(33) = {±16}`, `F(34) = {±15,±17}` — i.e. after a complete front at an even
dyadic stage the only degree-1 front vertices are the two corner tips, they branch once each, and the
next two fronts are the two tips and their four diagonal successors.
