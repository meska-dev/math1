"""Capture structures at 1024 and 2048 and verify the k=11 structural claims."""
import sys, json
sys.path.insert(0, '/workspace/research/a194696')
from fast2 import Fast
from sim_core import mk_edge, is_diag, opp_diag, branch_dirs

T = 2048; H = T // 2; S = T // 4
st = Fast([mk_edge((0, 0), (0, 1))])
snap = {}
added = [0, 1]
P = [0, 0]; A = [0, 0]
for t in range(2, T + 1):
    add = st.step()
    added.append(len(add))
    P.append(sum(1 for e in add if e[0][0] > 0))
    A.append(sum(1 for e in add if e[0][0] <= 0 <= e[1][0]))
    if t in (H, T):
        snap[t] = set(st.edges)
        print("captured", t, len(st.edges), flush=True)
json.dump({"added": added, "P": P, "A": A}, open("data2048.json", "w"))
A1 = snap[H]; B = snap[T]
def tr(E, dx, dy):
    return {tuple(sorted(((e[0][0]+dx, e[0][1]+dy), (e[1][0]+dx, e[1][1]+dy)))) for e in E}
emb = tr(A1, -S, H)
print("embedding tr(S(1024)) <= S(2048):", emb <= B, "|tr|=", len(emb), "|S(2048)|=", len(B), flush=True)
deg = {}; nbr = {}
for a, b in B:
    deg[a] = deg.get(a, 0) + 1; deg[b] = deg.get(b, 0) + 1; nbr[a] = b; nbr[b] = a
free_sites = []
for v, d in deg.items():
    if d != 1 or v == (0, 0):
        continue
    x, y = v
    if 2 * (x if x >= 0 else -x) > y:
        continue
    u = nbr[v]; dd = (v[0]-u[0], v[1]-u[1])
    fr = [e for e in (mk_edge(v, (v[0]+n[0], v[1]+n[1])) for n in branch_dirs(dd))
          if e not in B and not (is_diag(e) and opp_diag(e) in B)]
    if fr:
        free_sites.append((v, len(fr)))
print("stage 2048 free sites:", len(free_sites), sorted(free_sites)[:5], flush=True)
Hmax = max(max(a[1], b[1]) for a, b in B)
top = [e for e in B if max(e[0][1], e[1][1]) == Hmax]
print("front at 2048:", len(top), "max height", Hmax, flush=True)
print("added(2048) =", added[2048], " P(2048+n) for n=1..16:", [P[2048+n] for n in range(1, 17)], flush=True)
print("A(2048+n) for n=1..64 all zero:", all(A[2048+n] == 0 for n in range(1, 65)), flush=True)
