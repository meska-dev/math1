import json, time
from sim import run

STAGES = 1200
added=[0]*(STAGES+1); P=[0]*(STAGES+1); A=[0]*(STAGES+1)
maxy=[0]*(STAGES+1); active=[0]*(STAGES+1)
t0=time.time()
for t, S, add in run(STAGES):
    if t==0: continue
    added[t]=len(add)
    P[t]=sum(1 for e in add if e[0][0]>0)
    A[t]=sum(1 for e in add if e[0][0]<=0<=e[1][0])
    maxy[t]=max((p[1] for p in S.adj), default=0)
    active[t]=sum(1 for v in S.exposed if S.branchable(v))
print("done", STAGES, "in", round(time.time()-t0,1), "s; edges", len(S.edges))
json.dump({"added":added,"P":P,"A":A,"maxy":maxy,"active":active}, open("data2.json","w"))
