import csv,random,math,sys
src=open('checks/formulas.py').read().split('bad=collections')[0];sys.argv=['x','x'];ns={};exec(src,ns);case=ns['case'];orig=ns['rel']
def buggy(g,r,f,th,k):
    v=orig(g,r,f,th,k)
    return 2*v if (k==(.75,.25,0) and g[0]==g[1] and r[0]!=r[1] and g[0] not in r) else v
R=list(csv.reader(open('work/lrmixstudio/src/test/resources/testfiles/frequencies_NFI.csv')));F={}
for j,h in enumerate(R[0][1:],1):
    x=[float(r[j]) for r in R[1:] if j<len(r) and r[j].replace('.','').replace('E-','').isdigit() and float(r[j])>0]
    if x:s=sum(x);F[h]=[q/s for q in x]
random.seed(3);out=[]
for t in range(20):
    a=b=0
    for l,f in F.items():
        g=lambda:tuple(sorted(random.choices(range(len(f)),f,k=2)));S,V=g(),g()
        st=sorted({x for x in S+V if random.random()>.1})
        # pool alleles nobody carries
        keep=sorted(set(st)|set(S)|set(V));ix={x:i for i,x in enumerate(keep)};ff=[f[x] for x in keep]+[1-sum(f[x] for x in keep)]
        # pooled class used as the program does ("-other")
        z=lambda:dict(f=ff,theta=0,c=.05,d=.1,u=1,rel='Cousin',ri=0,known=[[ix[S[0]],ix[S[1]],0,.1],[ix[V[0]],ix[V[1]],1,.1]],reps=[[ix[x] for x in st]])
        ns['rel']=orig;p=case(z());ns['rel']=buggy;q=case(z());a+=math.log10(q/p);b=max(b,q/p)
    out.append((a,b))
out.sort();print('loci',len(F),'log10 LR lowered by: median %.2f, max %.2f; largest single-locus factor %.2f'%(out[10][0],out[-1][0],max(b for a,b in out)))
