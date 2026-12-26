"""Read Build 21 colorprobe files. No external packages. Coordinates in guest pixels."""
import argparse, json, math, statistics, struct
from pathlib import Path

COLORS = [(255,0,0),(0,255,0),(0,0,255),(255,128,0),(26,217,140),(242,51,115),(128,)*3,(255,)*3]
GRAY = [0,4,12,32,64,128,192,255]
# CSS Color 4 matrices via D65 XYZ, rows applied to column-vector RGB
S2P = ((.822461969,.177538031,0),(.033194199,.966805801,0),(.017082631,.072397441,.910519929))
P2S = ((1.224940176,-.224940176,0),(-.042056955,1.042056955,0),(-.019637555,-.078636046,1.098273601))

def decode(x):
    return x/12.92 if abs(x)<=.04045 else math.copysign(((abs(x)+.055)/1.055)**2.4,x)

def encode(x):
    return 12.92*x if abs(x)<=.0031308 else math.copysign(1.055*abs(x)**(1/2.4)-.055,x)

def matrix(m,v):
    return tuple(sum(a*b for a,b in zip(row,v)) for row in m)

def clip(x):
    return min(1,max(x,0))

def model(space,linear):
    out=[]
    for src,colors in [('sRGB',COLORS),('P3',COLORS),('sRGB',[(x,)*3 for x in GRAY])]:
        for c in colors:
            v=tuple(decode(x/255) for x in c)
            if src=='P3' and space!='P3':
                v=matrix(P2S,v)
                if space=='bounded-sRGB':
                    v=tuple(map(clip,v))
            if src=='sRGB' and space=='P3':
                v=matrix(S2P,v)
            out.append(v if linear else tuple(map(encode,v)))
    return out

def errors(a,b):
    return [abs(x-y) for p,q in zip(a,b) for x,y in zip(p,q)]

def classify(samples):
    ranks=[]
    for space in ('P3','extended-sRGB','bounded-sRGB'):
        for linear in (False,True):
            err=errors(samples,model(space,linear))
            ranks.append((math.sqrt(statistics.mean(x*x for x in err)),max(err),space+(' linear' if linear else ' encoded')))
    ranks.sort()
    rms,peak,name=ranks[0]
    return (name if rms<.012 and peak<.035 and ranks[1][0]-rms>.008 else 'inconclusive'),ranks

def read(path,w,h,fmt,box):
    left,right,*ys=box
    if not (0<=left<right<=w and right-left>=80 and 2<=ys[0]<ys[1]<ys[2]<h-2):
        raise ValueError('Check strip bounds and three row centers in guest pixels')
    bpp={'RGBA16F':8,'BGRA8':4}[fmt]
    if path.stat().st_size!=w*h*bpp:
        raise ValueError('Expected tightly packed Build 21 raw data')
    out=[]
    with path.open('rb') as f:
        for y in ys:
            for i in range(8):
                x=int(left+(right-left)*(i+.5)/8)
                patch=[]
                for j in range(y-2,y+3):
                    f.seek(((j*w)+x-2)*bpp)
                    buf=f.read(5*bpp)
                    if bpp==8:
                        patch.extend(t[:3] for t in struct.iter_unpack('<4e',buf))
                    else:
                        patch.extend((r/255,g/255,b/255) for b,g,r,_ in struct.iter_unpack('4B',buf))
                if any(not math.isfinite(v) for p in patch for v in p):
                    raise ValueError('Nonfinite sample')
                out.append(tuple(map(statistics.median,zip(*patch))))
    return out

def report(path,box):
    info=json.loads(path.read_text())
    if info['v']!=2:
        raise ValueError('Expected v2 metadata')
    def capture(stage,fmt):
        name=Path(info['files'][stage]).name
        return read(path.with_name(name), info['width'],info['height'],fmt,box)
    src=capture('src',info['src_format'])
    post=capture('post','BGRA8')
    result,ranks=classify(src)
    print('Source hypothesis',result,'|',info['src_format'],'| mode',info['color_mode'])
    for rms,peak,name in ranks:
        print(f'{name:24} RMS {rms:.5f}   max {peak:.5f}')
    for i,label in [(0,'sRGB red'),(8,'P3 red'),(9,'P3 green'),(16,'black'),(21,'gray 128'),(23,'white')]:
        print(label,tuple(round(x,5) for x in src[i]),'->',tuple(round(255*x) for x in post[i]))
    fn=encode if info['src_format']=='RGBA16F' and info['color_mode']=='linear' else float
    expected=[tuple(fn(clip(x)) for x in row) for row in src]
    print('Channels outside 0..1',sum(x<-.001 or x>1.001 for p in src for x in p))
    print('Max post error vs Build 21 in byte codes',round(255*max(errors(post,expected)),2))
    print('Test chart only. Validate guest profile separately. Post is before Core Animation.')
    return result

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('frame',type=Path)
    p.add_argument('coordinates',nargs=5,type=int,help='left right y_sRGB y_P3 y_gray')
    args=p.parse_args()
    report(args.frame,args.coordinates)
