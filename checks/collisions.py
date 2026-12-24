"""How often do two replicates of a simulated two-person stain have different types but the same Java hash (fault B1)?"""
import csv, random
def text(s):
    h = 0
    for c in s: h = (31*h + ord(c)) & 0xffffffff
    return h
def code(types):
    h = 1
    for a in types: h = (31*h + 161 + text(a)) & 0xffffffff
    return h
def table(path):
    rows = list(csv.reader(open(path))); out = {}
    for j, name in enumerate(rows[0][1:], 1):
        d = {}
        for r in rows[1:]:
            try: v = float(r[j])
            except (ValueError, IndexError): continue
            if v > 0: d[r[0]] = v
        if d: out[name] = d
    return out
assert code(['13', '15']) == code(['12', '25'])
random.seed(1)
for name, path in (('NFI', 'work/lrmixstudio/src/test/resources/testfiles/frequencies_NFI.csv'), ('ESX17', 'work/euroformix/inst/examples/ESX17_freq.csv')):
    F = table(path)
    for drop in (.3, .5):
        n = 20000; hit = 0
        for _ in range(n):
            w = False
            for d in F.values():
                al = random.choices(list(d), list(d.values()), k=4)
                a, b = (tuple(sorted({x for x in al if random.random() > drop}, key=float)) for _ in (1, 2))
                w |= a != b and code(a) == code(b)
            hit += w
        print(f'{name}: {len(F)} loci, drop-out {drop}: {hit} of {n} simulated stains contain a colliding pair')
