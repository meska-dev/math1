"""Verification of the stepping identity and of the closed-form frontier."""
import sys
sys.path.insert(0,'/workspace/research/a194696')
from fast2 import Fast
from sim_core import mk_edge

def Phi(m):
    return {m - 2*d for d in range(m+1) if (d & m) == d}

bad=[]
for m in range(3000):
    for e in range(3000):
        lhs = (1 if (e & m)==e else 0) + (1 if (e>=1 and ((e-1)&m)==e-1) else 0)
        if (lhs==1) != ((e & (m+1))==e):
            bad.append((m,e))
print("stepping identity violations for m,e<3000:", len(bad))

st=Fast([mk_edge((0,0),(0,1))]); front={1:{0}}
for t in range(2,202):
    st.step()
    H=max(max(a[1],b[1]) for a,b in st.edges)
    front[t]={p[0] for e in st.edges for p in e if p[1]==H}
bad2=[m for m in range(100) if front[2*m+1]!=Phi(m)]
print("front formula F(2m+1)=Phi(m) violations for m<100:", len(bad2))
