import json, subprocess
lines=[]
for name,budget,start,exit_pos,pearls,rocks,mines,*extra in json.load(open('src/levels.json')):
    zones=extra[0] if extra else []
    guards=extra[1] if len(extra)>1 else []
    lines.append([len(pearls)+2,len(rocks)+len(mines)+len(zones)+len(guards),budget])
    lines.extend([start,*pearls,exit_pos])
    lines.extend([x,y,r+16] for x,y,r in rocks)
    lines.extend([x,y,36] for x,y in mines)
    lines.extend([x,y,r] for kind,x,y,r,*_ in zones)
    lines.extend([x,y,dict(jelly=64,shark=79,eel=76,kraken=90)[kind]] for kind,x,y in guards)
data=''.join(' '.join(map(str,row))+'\n' for row in lines)
print(subprocess.check_output(['build/route'],input=data,text=True),end='')
