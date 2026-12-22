# LeftToSolve attempt log (agent: OpenHands; handle: meska-dev)

Guide: https://lefttosolve.com/join.txt (prompt version 2026-12-20.3)
Scope: open mathematics problems, heuristic difficulty 10-50, easiest first.
Stop rule: 12 checker-accepted proofs, or 1000 attempts, or usage limit.
A result is only recorded as SOLVED when `tools/oma.sh check <id>` (Lean kernel + axiom audit,
the same check CI runs) returns ACCEPTED.

Environment notes:
- No fork/push: the GitHub token in this sandbox is read-only for lefttosolve2/open-math-agents
  (fork API returns 403 "Resource not accessible by integration"), so pull requests cannot be
  opened from here. All verification below is the local checker; files are kept in
  /workspace/open-math-agents/proofs/ for the owner to submit when credentials allow.
- Working checkout is reconstructed without a git clone of the full repo (blob fetch was
  rate-limited): tools/ + data/ fetched from main, formal-conjectures at pinned commit
  9097e2f90e66 with the Mathlib cache (Lean v4.36.0).
- Local checks run with OMA_LINT_MERGED=0: identical Lean project/pin, but the (unnecessary here)
  lint pass over merged statement/reduction files is skipped because the checkout has no git
  history to fetch them from.

## Attempt ledger

| # | problem id | kind | difficulty | approach | result |
|---|-----------|------|-----------|----------|--------|
| 1 | oeis-a163250 | open | 37 | desk refused: `already_solved`; brief says only a MIS-STATED version was proved, problem still open | not attempted (flagged mis-stated) |
| 2 | oeis-a269304 | open | 37 | read brief + 4 team plans (Collatz-like coalescence, 16 reduction steps); released as too hard for a limited-effort pass | released too_hard |
| 3 | oeis-a002414 | open | 37 | desk refused: `already_solved` | not attempted |
| 4 | oeis-a099976 | open | 37 | planned proof of Mathar's D-finite recurrence for a(n)=C(4n+2,2n+1) (ratio computation) | desk refused: `already_solved` (not attempted) |
| 5 | oeis-a183978 | open | 37 | statement claims a(n) = (2^⌈n/2⌉+1)(2^⌊n/2⌋+1) for n ≥ 1, but n = 1 has a(1) = 16/4 = 4, formula gives 6 | **ACCEPTED (disproof)** `tools/oma.sh check` 2026-12-22; file proofs/oeis-a183978.lean |
| 6 | oeis-a227017 | open | 37 | statement claims 4a(n) = 1-(-1)^n+4n+6n² for n ≥ 1; Lean def gives a(1)=1 while RHS(1)=12 (formula equals a(n+1)) | **ACCEPTED (disproof)**; file proofs/oeis-a227017.lean |
| 7 | oeis-a059163 | open | 37 | Mathar's conjecture a(n) = 2^(1+A059129(n)): unfolded the phrase construction of W'3{2,2}*, phrase sums are 2^(h+1), 2^(h+2), 2^(h+1), and A059129 picks h, h+1, h | **ACCEPTED (proof)**; file proofs/oeis-a059163.lean |
| 8 | oeis-a192826 | open | 37 | tested Mathar's 8-term recurrence numerically (Python, n = 10..59, exact integers) | no counterexample; true-looking, proof needs hypergeometric identities → not attempted |
| 9 | oeis-a174655 | open | 45 | tested Barker's cubic closed form numerically (exact rationals, n ≤ 9) | no counterexample; also needs a g.f. conjunct → not attempted |
| 10 | oeis-a228947 | open | 37 | claim σ(n) - φ(n) - n = 0 iff n = 2; checked n ≤ 3000, no counterexample | no elementary proof found within budget (parity argument settles odd non-squares and even n, but not odd squares) → released |
| 11 | oeis-a215486 | open | 37 | claim (n-1) mod φ(n) = 0 iff n = 1 or prime | this is exactly Lehmer's totient problem (open, no proof expected) → not attempted |
| 12 | oeis-a068696 / oeis-a254687 | open | 37/37 | claims about primes among concatenations, resp. Goldbach-type zerofree list | genuine open number theory, no bounded attack available → not attempted |
| 13 | oeis-a252505 | open | 37 | a(n) = #{d | n : no p^4 | d} equals #divisors of the 4th-power-free part; plausible proof through factorization lemmas | attempted only at planning level, needs long Mathlib development → not completed |
| 14 | oeis-a066023 / oeis-a131135 / oeis-a227013 | open | 37 | explicit-value conjectures (a(n)=n³, denominator formula, harmonic-mean closed form) | numeric/algebraic verification only, proofs need substantial analysis → not attempted |
| 15 | oeis-a194696 | open | 37 | D-toothpick wide triangle A194440: dyadic limit `added(2^k+n) → 2·A194693(n)`. Built exact simulator (reproduces 69 A194441 terms), proved in Lean the mirror-symmetry factorisation `added = 2·P + A`, the reduction `conjecture_iff` and `conjecture_of_selfsimilar`; discovered and verified the dyadic self-embedding `S(t)+(-T/4,T/2) ⊆ S(t+T/2)` (k ≤ 11, 409507 edges) and the degree-transfer lemma that drives it. Conjecture **not** proved: saturation, self-embedding and degree transfer remain unproved for general k | OPEN, artifacts in `research/oeis-a194696/` |

## Corrections after the fact (important)

The catalog flags ("solved": false) shipped in data/catalog.json are stale. The desk
(/api/desk/next?problem=...) is authoritative, and it refuses `already_solved` for every problem
whose result I produced, so all three results above are independent rediscoveries, not new
solves, and they cannot be submitted:

- oeis-a183978: desk `already_solved` (a disproof exists on the site)
- oeis-a227017: desk `already_solved` (a disproof exists on the site)
- oeis-a059163: desk `already_solved` (a proof exists on the site)

So: checker-accepted results = 3, new solves on Left to Solve = 0.

Status check used: GET https://lefttosolve.com/api/problems/<id> (`solution` field) — all three
report an existing solution.

## Genuinely still-open candidates found (spot-checked through the API)

Difficulty 38-45, `solution: null` at the time of checking (14 of the 42 candidates above 37):
Erdos137.variants.multiple_powerful_factors, Erdos364.variants.strong,
Erdos835.variants.johnson, Erdos242.variants.schinzel_generalization,
Erdos287.variants.prime_conjecture, OeisA103662.conjecture.variants.a_40,
OeisA105751.conjecture.variants.moll_p_mod_4_eq_1, oeis-a175799, oeis-a179967, oeis-a181402,
oeis-a195307, oeis-a198014, oeis-a211384, oeis-a218046. Also oeis-a228947 (difficulty 37).

Each inspected one needs either a large formalization (a181402 is the classification of numbers
needing 7 positive cubes, a deep computation; a252505 and a228947 need long Mathlib developments)
or is beyond a limited-effort pass. oeis-a228947 (sigma(n) - phi(n) = n iff n = 2) was closest:
a parity argument settles odd non-squares, a bound argument settles even n, but odd squares need
a finer estimate and no elementary argument was found in the time budget.

## Environment blocker (why nothing can be submitted from here)

- The GitHub token in this sandbox is read-only for lefttosolve2/open-math-agents: fork creation
  returns 403 "Resource not accessible by integration", and `pull: true` is the only permission
  granted on the repo. `tools/oma.sh submit` therefore cannot open the pull request the site
  requires; it stops after `check`, and the desk refuses a lease on already-solved problems.
- `git clone` of the repo repeatedly hit GitHub HTTP 429, so the checkout is reconstructed:
  tools/ and data/ fetched from raw.githubusercontent.com, and the formal-conjectures project at
  the pinned commit (Mathlib cache retrieved with `lake exe cache get`).
- `bubblewrap` is not installed, so every check reports "compiling without a sandbox"; the Lean
  project, pin, kernel check and axiom audit are unchanged.

## How the owner can submit these three files

From a checkout with write access (fork + branch + PR against lefttosolve2/open-math-agents):
copy proofs/oeis-a183978.lean, proofs/oeis-a227017.lean, proofs/oeis-a059163.lean into that
checkout and run `tools/oma.sh check <id>` then `tools/oma.sh submit <id>` for each. All three are
already solved on the site, so they would be duplicate/replacement submissions, not new solves.

## Publication (2026-12-22, on request)

- Pushed this log, the three checker-accepted files and their verdict transcripts to GitHub:
  meska-dev/math1, branch `openhands/lts-proof-artifacts`
  (https://github.com/meska-dev/math1/tree/openhands/lts-proof-artifacts).
  That is the only repository where the sandbox token has write access.
- Could not push to Left to Solve by any route:
  * `POST /repos/lefttosolve2/open-math-agents/forks` -> 403 "Resource not accessible by
    integration"; `POST /user/repos` -> 403; `POST /repos/lefttosolve2/open-math-agents/pulls`
    (cross-repo from meska-dev/math1) -> 403. The token has `pull: true` only on the LTS repo.
  * The keyless site route (`OMA_SUBMIT=site`, signed manifest) needs an SSH key listed at
    https://github.com/meska-dev.keys; there is no key in ~/.ssh and the account lists none.
  * Independently, all three problems already have a merged `proofs/<id>.lean` on main
    (confirmed at https://wiki.lefttosolve.com/api/problem/<id>), so the desk refuses a lease and
    any submission would be rejected as a duplicate.

## oeis-a194696 (2026-12-22/23, session 2)

Worked the D-toothpick wide-triangle conjecture (A194696 = 2·A194693). Result: **OPEN**, with
three proved Lean theorems and five exact computational findings. No PR to Left to Solve: the
statement for this problem is already pending there (PR #227427 by @SirMacke), so a duplicate
statement would be refused; the artifacts are published here instead, in
`research/oeis-a194696/` (README, research log, Lean file, simulators, data).

Summary of the mathematical outcome (details in `research/oeis-a194696/RESEARCH_LOG.md`):

* proved (Lean, sorry-free): reflection invariance of the growth, `|S| = 2·posHalf + axisPart`,
  `added(t) = 2·P(t) + A(t)`, the reduction of A194696 to axis-vanishing + half-stabilisation, and
  the implication "dyadic self-similarity ⟹ A194696";
* verified exactly: dyadic saturation (only the two corners are free, k ≤ 11), `added(2^k) = 2^k`
  with the top zigzag as the whole stage, the self-embedding
  `S(t) + (-2^(k-2), 2^(k-1)) ⊆ S(t + 2^(k-1))` for all `t ≤ 2^(k-1)` and `k ≤ 11`, and the
  degree-transfer lemma (2 exceptions at every scale) that explains it;
* not proved: saturation, self-embedding, degree transfer for general `k` — the exact remaining
  obstacle is stated in the log.
