import re,glob
for f in glob.glob('scripts/*.gd')+glob.glob('tests/*.gd'):
    L=open(f,encoding='utf8').read().split('\n')
    for i,l in enumerate(L[:-1]):
        m=re.match(r'(\t*)(if|elif|else|for|match|while)\b.*?: *(?:if|for)\b.*',l)
        if not m: continue
        # one-line statement containing a nested if
        if not re.search(r': *if\b',l): continue
        n=L[i+1]; ind=len(n)-len(n.lstrip('\t'))
        if ind==len(m.group(1)) and re.match(r'\t*(else|elif)\b',n): print(f"{f}:{i+1}: {l.strip()[:150]}  || {n.strip()[:60]}")
