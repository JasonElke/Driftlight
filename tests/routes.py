import json, subprocess
lines=[]
for name,budget,start,exit_pos,pearls,rocks,mines in json.load(open('src/levels.json')):
    lines.append([len(pearls)+2,len(rocks)+len(mines),budget])
    lines.extend([start,*pearls,exit_pos])
    lines.extend([x,y,r+16] for x,y,r in rocks)
    lines.extend([x,y,36] for x,y in mines)
data=''.join(' '.join(map(str,row))+'\n' for row in lines)
print(subprocess.check_output(['build/route'],input=data,text=True),end='')
