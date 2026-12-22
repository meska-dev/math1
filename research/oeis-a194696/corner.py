"""Do the dyadic corner states converge locally?

For each k, look at the structure at stage 2^k near the right corner c_k = (2^(k-1), 2^k),
translate it to the origin, and compare across k (Chebyshev ball of radius R).
"""
import sys
from sim import run

def window(S, c, R):
    out = set()
    for e in S.edges:
        if max(abs(e[0][0]-c[0]), abs(e[0][1]-c[1]), abs(e[1][0]-c[0]), abs(e[1][1]-c[1])) <= R:
            out.add(((e[0][0]-c[0], e[0][1]-c[1]), (e[1][0]-c[0], e[1][1]-c[1])))
    return frozenset(out)

STAGES = int(sys.argv[1]) if len(sys.argv) > 1 else 1024
R = int(sys.argv[2]) if len(sys.argv) > 2 else 12
snaps = {}
for t, S, add in run(STAGES, check_symmetry=False):
    if t >= 1 and (t & (t-1)) == 0 and t >= 2:
        k = t.bit_length()-1
        snaps[k] = window(S, (2**(k-1), 2**k), R)
ks = sorted(snaps)
print("k:", ks)
for a, b in zip(ks, ks[1:]):
    same = snaps[a] == snaps[b]
    print(f"  window(k={a}) == window(k={b}) ? {same}  sizes {len(snaps[a])},{len(snaps[b])}")
print("edge counts in window:", {k: len(snaps[k]) for k in ks})
# also: does the window at stage 2^k+1 look the same across k?
