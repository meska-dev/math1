import sys
sys.path.insert(0,'/workspace/research/a194696')
from fast2 import Fast
from sim_core import mk_edge
st=Fast([mk_edge((0,0),(0,1))]); snap={}
for t in range(2,1025):
    st.step()
    if t in (32,1024): snap[t]=set(st.edges)
B=snap[1024]; verts={p for e in B for p in e}
def find(E):
    test=sorted(E)[:12]; out=[]
    for dx,dy in verts:
        if all(tuple(sorted(((e[0][0]+dx,e[0][1]+dy),(e[1][0]+dx,e[1][1]+dy)))) in B for e in test):
            if all(tuple(sorted(((e[0][0]+dx,e[0][1]+dy),(e[1][0]+dx,e[1][1]+dy)))) in B for e in E):
                out.append((dx,dy))
    return sorted(out)
r=find(snap[32]); print("S(32) embeds in S(1024) at", len(r), "translations (3^5 = 243)")
print(r[:10], "...")
