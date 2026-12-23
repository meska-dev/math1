# OEIS A194696 — status: **OPEN (not solved)**

The conjecture is

> for every `n ≥ 1` there is `K` with `added(2^k + n) = 2·A194693(n)` for all `k ≥ K`,

where `added` counts the toothpicks/D-toothpicks added at stage `t` to the D-toothpick wide
triangle of the second kind A194440 (i.e. `added` is A194441, and the conjecture is
`A194441(2^k+n) → A194696(n)`).

**This directory does not contain a proof of the conjecture.** It contains:

| file | content |
| --- | --- |
| `RESEARCH_LOG.md` | full ledger: literature check, verified facts, discoveries, failed routes, the exact remaining obstacle |
| `A194696Symmetry.lean` | Lean 4 / Mathlib file, **compiles with no `sorry`**, only `propext`, `Classical.choice`, `Quot.sound`: the growth rule, the mirror-symmetry theorems, the factor-2 decomposition `card_decomp`, the reduction `conjecture_iff`, and `conjecture_of_selfsimilar` (dyadic self-similarity ⟹ the conjecture) |
| `sim.py`, `sim_core.py` | reference simulator of the rule (reproduces all 69 A194441 terms) |
| `fast2.py` | incremental simulator (validated against `sim.py`), reaches stage 2048 |
| `saturate.py`, `corner.py`, `front.py`, `k11.py`, `degtransfer.py` | the experiments behind Findings 1–5 |
| `data2.json`, `data2048.json` | per-stage `added`, positive half `P`, axis part `A` up to stages 1200 and 2048 |

## What is actually established

Proved in Lean (sorry-free): the growth is invariant under `x ↦ -x`, every stage splits as
`|S| = 2·(positive half) + (axis part)`, hence `added(t) = 2·P(t) + A(t)`; the A194696 statement is
equivalent to "`A` vanishes at the stages `2^k+n` and `P` stabilises"; and the sharp dyadic
self-similarity implies the statement.

Verified exactly by computation, up to the stated scale:

1. **Dyadic saturation** — at stage `2^k` the only exposed branchable endpoints with a free
   continuation are the two corner tips `(±2^(k-1), 2^k)` (verified `k = 4..11`; at `k = 11`:
   2 free sites out of ~32k, 2 continuations each).
2. **The dyadic additions are exactly the top zigzag** — `added(2^k) = 2^k`, all at height `2^k`
   (`k = 4..11`); this contains the `%F` conjecture `a(2^k) = 2^k` of A194441.
3. **Self-embedding (Finding 4)** — for `T = 2^k`, `H = T/2`, `s = T/4`:
   `S(t) + (-s, H) ⊆ S(t + H)` for **all** `1 ≤ t ≤ H` (verified `k = 5..11`; at `k = 11`,
   409 507 edges embedded in `S(2048)`). It fails for non-dyadic scales.
4. **Degree transfer (Finding 5)** — the mechanism behind 3: every vertex of `S(H)`, except
   `(0,0)` and the right corner tip, has the same degree after translation in `S(T)`, and the
   "wedge defects" `{a > 0, 2a > b}` (which translation would wrongly make admissible) are all
   blocked. Verified at `T = 64, 128, 256, 512` with exactly 2 exceptions each time.
5. `A(2^k + n) = 0` for `1 ≤ n ≤ 2^(k-1)` and `P(2^k+n) = P(2^(k+1)+n)` for `1 ≤ n ≤ 2^(k-1)`,
   verified for `k ≤ 11` (`n ≤ 64` at `k = 11`, `n ≤ 256` at `k = 9`).
6. **Ternary copy family** — `S(2^(k-d))` sits inside `S(2^k)` at `3^d` translations
   (3, 9, 27, 81 for `d = 1..4`; 247 instead of 243 at `d = 5`), each position generating itself
   and its two upper corners (`copies.py`, `copies2.py`).

7. **Dyadic freezing** — after stage `2^k` no edge is ever added with both endpoints below height
   `2^k` (verified `k ≤ 10`, exhaustive in `t` at `k = 6`): the process restarts on a fresh
   half-plane above a frozen obstruction.

## The remaining obstacle, precisely

Findings 4 and 5 are not proved for general `k`. Finding 5 is the sharp formulation: it is a
statement about the *degrees of the vertices of the dyadic structure*, and it should be reachable
by an induction on `k` in which the front theorem (2) gives the shape of the boundary and the
crossing rule gives the blocking of the defects. With 4 (or 5) and 1, corner stationarity and then
`conjecture_of_selfsimilar` would close the conjecture.

## Reproducing

```bash
python3 sim.py 200          # reproduces A194441 for 69 terms
python3 fast2.py 200        # incremental version, same output
python3 saturate.py         # Finding 1 (runs to 2^10)
python3 corner.py 1024 12   # radius-12 corner windows, k = 1..10
python3 front.py            # Finding 2
python3 k11.py              # Findings 1,2,3 at k = 11  (~6 min)
python3 degtransfer.py      # Finding 5 at T = 256, 512
```

Lean: from a checkout of `formal-conjectures` at commit `9097e2f90e66` with the Mathlib cache,
`lake env lean research/A194696Symmetry.lean` → 0 errors, 0 `sorry`.
