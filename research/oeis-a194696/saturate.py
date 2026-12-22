"""At stage 2^k, which exposed branchable vertices have a free continuation?"""
from sim import run, mk_edge, is_diag, opp_diag, branch_dirs

STAGES = 1030
TARGETS = {2**k for k in range(4, 11)}
for t, S, add in run(STAGES, check_symmetry=False):
    if t in TARGETS:
        free_sites = []
        blocked = {"dup": 0, "cross": 0}
        for v in S.exposed:
            if not S.branchable(v):
                continue
            (u,) = S.adj[v]
            d = (v[0]-u[0], v[1]-u[1])
            cands = [mk_edge(v, (v[0]+nd[0], v[1]+nd[1])) for nd in branch_dirs(d)]
            fr = []
            for e in cands:
                if e in S.edges:
                    blocked["dup"] += 1
                elif is_diag(e) and opp_diag(e) in S.edges:
                    blocked["cross"] += 1
                else:
                    fr.append(e)
            if fr:
                free_sites.append((v, len(fr)))
        k = t.bit_length()-1
        print(f"stage {t} = 2^{k}: {len(free_sites)} exposed branchable sites with a free continuation")
        print("   sites:", sorted(free_sites)[:10], " corners would be", (-(2**(k-1)), 2**k), (2**(k-1), 2**k))
        print("   blocked candidate slots:", blocked)
