import re
HDR = re.compile(r'^\[(\w+)(.*)\]\s*$')
def parse(text):
    """Return list of sections: dict(kind, attrs(str), raw_header, props(list of (key, rawvalue)))"""
    lines = text.split('\n')
    secs=[]; cur=None; in_str=False; buf=None; key=None
    def count_q(s):
        n=0;i=0
        while i<len(s):
            if s[i]=='\\': i+=2; continue
            if s[i]=='"': n+=1
            i+=1
        return n
    for ln in lines:
        if buf is not None:
            buf.append(ln)
            if count_q(ln)%2==1:
                cur['props'].append((key,'\n'.join(buf))); buf=None
            continue
        m=HDR.match(ln)
        if m:
            cur={'kind':m.group(1),'hdr':ln,'props':[]}; secs.append(cur); continue
        if cur is None or not ln.strip(): continue
        k,_,v=ln.partition(' = ')
        if count_q(v)%2==1:
            buf=[ln]; key=k; 
            # store whole line later
            continue
        cur['props'].append((k,v))
    # fix multiline: the key stored with full text incl "key = " prefix
    for s in secs:
        s['props']=[(k, v[len(k)+3:] if v.startswith(k+' = ') else v) for k,v in s['props']]
    return secs
def hattr(hdr,name):
    m=re.search(r'(?<![\w])'+name+r'="([^"]*)"',hdr); return m.group(1) if m else None
    m=re.search(name+r'="([^"]*)"',hdr); return m.group(1) if m else None
def serialize(secs, head_extra=None):
    out=[]
    for s in secs:
        if out: out.append('')
        out.append(s['hdr'])
        for k,v in s['props']:
            out.append(f'{k} = {v}')
    return '\n'.join(out)+'\n'
