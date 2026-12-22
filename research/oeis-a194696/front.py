"""Shape of the top front at dyadic stages: edges reaching height 2^k."""
from sim import run

TARGETS = {2**k for k in range(4, 11)}
for t, S, add in run(1024, check_symmetry=False):
    if t in TARGETS:
        top = [e for e in S.edges if max(e[0][1], e[1][1]) == t]
        verts = sorted({p for e in top for p in e if p[1] == t})
        xs = [p[0] for p in verts]
        print(f"stage {t}: {len(top)} elements reach height {t}; "
              f"{len(verts)} vertices at that height; x from {min(xs)} to {max(xs)}")
        # how many of the top elements were added at this stage?
        print(f"   of these, {len([e for e in top if e in add])} were added at stage {t}")
        if t <= 32:
            print("   top edges:", sorted(top))
