"""Incremental simulator tracking only exposed (degree-1) vertices."""
import sys
from sim_core import mk_edge, is_diag, opp_diag, branch_dirs


class Fast:
    __slots__ = ("edges", "deg", "nbr", "exposed")

    def __init__(self, seed=()):
        self.edges = set()
        self.deg = {}
        self.nbr = {}
        self.exposed = set()
        for e in seed:
            self.add(e)

    def add(self, e):
        a, b = e
        self.edges.add(e)
        self.deg[a] = self.deg.get(a, 0) + 1
        self.deg[b] = self.deg.get(b, 0) + 1
        self.nbr[a] = b
        self.nbr[b] = a
        for v in e:
            if self.deg[v] == 1:
                self.exposed.add(v)
            else:
                self.exposed.discard(v)

    def step(self):
        edges = self.edges
        cands = set()
        for v in self.exposed:
            if v == (0, 0):
                continue
            x, y = v
            if 2 * (x if x >= 0 else -x) > y:
                continue
            u = self.nbr[v]
            d = (v[0] - u[0], v[1] - u[1])
            for nd in branch_dirs(d):
                cands.add(mk_edge(v, (v[0] + nd[0], v[1] + nd[1])))
        free = set()
        for e in cands:
            if e in edges:
                continue
            if is_diag(e) and opp_diag(e) in edges:
                continue
            free.add(e)
        added = set()
        for e in free:
            if is_diag(e) and opp_diag(e) in free:
                continue
            added.add(e)
        for e in added:
            self.add(e)
        return added


def run(stages, seed=None):
    seed = [mk_edge((0, 0), (0, 1))] if seed is None else seed
    S = Fast(seed)
    yield 0, set()
    yield 1, set(S.edges)
    for t in range(2, stages + 1):
        yield t, S.step()


if __name__ == "__main__":
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 200
    seq = []
    for t, add in run(n):
        seq.append(len(add))
    print("added(1..25):", seq[1:26])
