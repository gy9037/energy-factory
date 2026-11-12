import sys
from PIL import Image
def ink(path, x0, x1, y):
    im=Image.open(path).convert('L'); W,H=im.size
    px=[im.getpixel((x,y)) for x in range(int(x0),int(x1))]
    return sum(1 for a,b in zip(px,px[1:]) if abs(a-b)>51)
S="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-art-p2-r2/docs/verification/evidence/ui-layout/r3s1/suite-r3r9g14b7-r2/jobs"
cases=[("r3s4-shot-1280-day/screens/LAY-04-1280x720-100-day.png",12,252,580),
("r3s4-shot-1920-day/screens/LAY-04-1920x1080-150-day.png",12,364,940),
("r3s4-shot-1920-day/screens/FLOW-CANCEL-REPAIR-1920x1080-150-day.png",1503,1907,914),
("r3s4-shot-1280-day/screens/FLOW-CANCEL-REPAIR-1280x720-100-day.png",964,1267,588)]
for p,x0,x1,yb in cases:
    print(p.split('/')[-1], [ (d, ink(S+'/'+p,x0+2,x1-14,yb-d)) for d in (1,2,3,5,8,10,12,15)])
