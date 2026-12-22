"""Efficient prototype of the D-toothpick 'wide triangle of the second kind'
model used in statements/oeis-a194693.lean."""

def mk_edge(u, v):
    return (u, v) if (u[0] < v[0] or (u[0] == v[0] and u[1] <= v[1])) else (v, u)

def is_diag(e):
    return e[0][0] != e[1][0] and e[0][1] != e[1][1]

def opp_diag(e):
    return mk_edge((e[0][0], e[1][1]), (e[1][0], e[0][1]))

def branch_dirs(d):
    if d[0] == 0:
        return [(1, d[1]), (-1, d[1])]
    if d[1] == 0:
        return [(d[0], 1), (d[0], -1)]
    return [(d[0], 0), (0, d[1])]


class Structure:
    def __init__(self, edges=()):
        self.edges = set()
        self.adj = {}
        for e in edges:
            self.add(e)
        self.exposed = {v for v, nb in self.adj.items() if len(nb) == 1}

    def add(self, e):
        self.edges.add(e)
        for a, b in (e, (e[1], e[0])):
            self.adj.setdefault(a, set()).add(b)

    def degree(self, v):
        return len(self.adj.get(v, ()))

    def candidates_from(self, v):
        """raw candidate edges branching from exposed vertex v"""
        nb = self.adj[v]
        (u,) = nb
        d = (v[0] - u[0], v[1] - u[1])
        return [mk_edge(v, (v[0] + nd[0], v[1] + nd[1])) for nd in branch_dirs(d)]

    def branchable(self, v):
        return (v != (0, 0)) and (2 * abs(v[0]) <= v[1]) and self.degree(v) == 1

    def compute_added(self):
        raw = set()
        for v in list(self.exposed):
            if self.branchable(v):
                raw |= set(self.candidates_from(v))
        free = {e for e in raw
                if e not in self.edges and not (is_diag(e) and opp_diag(e) in self.edges)}
        added = {e for e in free if not (is_diag(e) and opp_diag(e) in free)}
        return added

    def step(self):
        added = self.compute_added()
        touched = set()
        for e in added:
            touched.add(e[0]); touched.add(e[1])
            self.add(e)
        # refresh degrees of all vertices incident to new edges
        for v in touched:
            if self.degree(v) == 1:
                self.exposed.add(v)
            else:
                self.exposed.discard(v)
        return added


def run(stages):
    """yield (structure, added edges) per stage; stage 0 = empty"""
    S = Structure()
    yield S, set()
    S.step()  # stage 1: the seed is added explicitly below
    # rebuild properly: stage 1 places the seed
    S = Structure([mk_edge((0, 0), (0, 1))])
    yield S, set(S.edges)
    for _ in range(2, stages + 1):
        yield S, S.step()
