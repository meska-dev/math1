"""Test the degree-transfer lemma at scale T."""
import sys
sys.path.insert(0,'/workspace/research/a194696')
from fast2 import Fast
from sim_core import mk_edge
for T in (256, 512):
    H=T//2; s=T//4
    st=Fast([mk_edge((0,0),(0,1))]); d1=None; d2=None
    for t in range(2,T+1):
        st.step()
        if t==H: d1=dict(st.deg)
        if t==T: d2=dict(st.deg)
    bad=[]
    for v,d in d1.items():
        w=(v[0]-s, v[1]+H); d2v=d2.get(w,0)
        defect = (v[0]>0 and 2*v[0]>v[1])
        if defect:
            if d2v<2: bad.append(("defect-not-blocked",v,d,w,d2v))
        else:
            if d2v!=d: bad.append(("degree-changed",v,d,w,d2v))
    print(f"T={T}: violations {len(bad)} of {len(d1)}:", bad[:4], flush=True)
