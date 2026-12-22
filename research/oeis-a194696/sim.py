"""Simulator for the D-toothpick wide triangle of the second kind (A194440/A194441),
following exactly the definitions of the merged statement OMA.S_oeis_a194693
(and of the pending A194696 statement).

Records per stage t:
  added(t) = number of elements added at stage t          (A194441(t))
  P(t)     = additions with smaller-x endpoint > 0        (the positive half)
  N(t)     = additions with larger-x endpoint < 0         (the negative half)
  A(t)     = additions touching the axis x = 0
and checks the reflection symmetry of the structure.
"""
from sim_core import mk_edge, is_diag, opp_diag, branch_dirs


class Structure:
    def __init__(self, edges=()):
        self.edges = set()
        self.adj = {}
        for e in edges:
            self.add(e)
        self.exposed = {v for v, nb in self.adj.items() if len(nb) == 1}

    def add(self, e):
        self.edges.add(e)
        a, b = e
        self.adj.setdefault(a, set()).add(b)
        self.adj.setdefault(b, set()).add(a)

    def deg(self, v):
        return len(self.adj.get(v, ()))

    def branchable(self, v):
        return v != (0, 0) and 2 * abs(v[0]) <= v[1] and self.deg(v) == 1

    def compute_added(self):
        raw = set()
        for v in self.exposed:
            if self.branchable(v):
                (u,) = self.adj[v]
                d = (v[0] - u[0], v[1] - u[1])
                for nd in branch_dirs(d):
                    raw.add(mk_edge(v, (v[0] + nd[0], v[1] + nd[1])))
        free = {e for e in raw
                if e not in self.edges and not (is_diag(e) and opp_diag(e) in self.edges)}
        return {e for e in free if not (is_diag(e) and opp_diag(e) in free)}

    def step(self):
        added = self.compute_added()
        touched = set()
        for e in added:
            touched.update(e)
            self.add(e)
        for v in touched:
            if self.deg(v) == 1:
                self.exposed.add(v)
            else:
                self.exposed.discard(v)
        return added


def reflected(e):
    return mk_edge((-e[0][0], e[0][1]), (-e[1][0], e[1][1]))


def run(stages, check_symmetry=True, keep=()):
    """Yield (t, S, added) for t = 0..stages, where S is the structure after stage t."""
    S = Structure()
    yield 0, S, set()
    S = Structure([mk_edge((0, 0), (0, 1))])
    yield 1, S, set(S.edges)
    for t in range(2, stages + 1):
        added = S.step()
        if check_symmetry:
            refl = {reflected(e) for e in S.edges}
            assert refl == S.edges, f"asymmetric at stage {t}"
        yield t, S, added


def classify(added):
    pos = sum(1 for e in added if e[0][0] > 0)
    neg = sum(1 for e in added if e[1][0] < 0)
    axis = sum(1 for e in added if e[0][0] == 0)
    return pos, neg, axis


if __name__ == "__main__":
    import sys, time
    stages = int(sys.argv[1]) if len(sys.argv) > 1 else 300
    t0 = time.time()
    print("t  added  P  N  A")
    for t, S, added in run(stages):
        if t == 0:
            continue
        p, n, a = classify(added)
        if t <= 40 or a != 0:
            print(f"{t:5d} {len(added):5d} {p:5d} {n:5d} {a:5d}")
    print("stages", stages, "edges", len(S.edges), "time", round(time.time() - t0, 1))
