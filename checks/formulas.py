import json,itertools,sys,collections
def bn(p,th,cnt,n):return (cnt*th+(1-th)*p)/(1+(n-1)*th)
K={'No relation':(1,0,0),'Parent/Child':(0,1,0),'Sibling':(.25,.5,.25),'Half-sibling':(.5,.5,0),'Grandparent/Grandchild':(.5,.5,0),'Uncle/Nephew':(.5,.5,0),'Cousin':(.75,.25,0)}
def geno(g,f,th,typed):# ordered pair prob -> unordered
    a,b=g;c=collections.Counter(typed);n=len(typed)
    x=bn(f[a],th,c[a],n);c[a]+=1;y=bn(f[b],th,c[b],n+1);return x*y*(1 if a==b else 2)
def rel(g,r,f,th,k):# relative only
    a,b=g;t=list(r);v=k[0]*geno(g,f,th,t)
    s=0
    for ibd in r:
        for x,y in ({(a,b),(b,a)}):
            if x==ibd:s+=.5*bn(f[y],th,t.count(y),2)
    v+=k[1]*s;v+=k[2]*(sorted(g)==sorted(r));return v
def case(z):
    f=z['f'];m=len(f);th=z['theta'];known=z['known'];con=[((x,y),e) for x,y,q,e in known if q];typed=[a for x,y,q,e in known for a in(x,y)]
    G=[(i,j) for i in range(m) for j in range(i,m)];tot=0
    for us in itertools.product(G,repeat=z['u']):
        pr=1;t=list(typed)
        for i,g in enumerate(us):
            if i==0 and z['ri']>=0:pr*=rel(g,known[z['ri']][:2],f,th,K[z['rel']])
            else:pr*=geno(g,f,th,t)
            t+=list(g)
        P=con+[(g,z['d']) for g in us]
        for R in z['reps']:
            S=set(R);q=1;seen=set()
            miss={}
            for (a,b),d in P:
                for al in {a,b}:
                    e=d*d if a==b else d
                    miss[al]=miss.get(al,1)*e
            for al,e in miss.items():q*=(1-e) if al in S else e
            di=[al for al in S if al not in miss]
            if di:
                for al in di:q*=z['c']*f[al]
            else:q*=1-z['c']
            pr*=q
        tot+=pr
    return tot
bad=collections.defaultdict(list);n=collections.Counter()
for l in open(sys.argv[1]):
    z=json.loads(l.replace('NaN','null'));k=(z['rel'],'theta' if z['theta'] else 'theta=0');n[k]+=1
    v=case(z)
    if z['v'] is None or abs(z['v']-v)>1e-8*v:bad[k].append((z,v))
for k in sorted(n):
    b=bad[k];q=[z['v']/v for z,v in b if z['v'] and v];print(*k,'| cases',n[k],'different',len(b),'NaN',sum(z['v'] is None for z,v in b),'ratio',('%.3g to %.3g'%(min(q),max(q)) if q else ''))
    for z,v in b[:2]:print('   ',json.dumps(z)[:520],'expected',v)
