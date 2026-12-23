"""Find every translation that embeds S(512), S(256), S(128) into S(1024)."""
import sys
sys.path.insert(0,'/workspace/research/a194696')
from fast2 import Fast
from sim_core import mk_edge
st=Fast([mk_edge((0,0),(0,1))]); snap={}
for t in range(2,1025):
    st.step()
    if t in (64,128,256,512,1024): snap[t]=set(st.edges)
B=snap[1024]
verts=set()
for a,b in B:
    verts.add(a); verts.add(b)
def find(E):
    test=sorted(E)[:12]
    out=[]
    for p in verts:
        dx,dy=p
        ok=True
        for e in test:
            t=tuple(sorted(((e[0][0]+dx,e[0][1]+dy),(e[1][0]+dx,e[1][1]+dy))))
            if t not in B: ok=False; break
        if ok:
            if all(tuple(sorted(((e[0][0]+dx,e[0][1]+dy),(e[1][0]+dx,e[1][1]+dy)))) in B for e in E):
                out.append((dx,dy))
    return out
for L in (512,256,128,64):
    r=find(snap[L])
    print(f"S({L}) embeds in S(1024) at {len(r)} translations: {sorted(r)[:12]}")
