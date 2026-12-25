"""Original pixel scenery for the 20 x 12 sandbox. Run from project root."""
import math, random, struct, zlib
from pathlib import Path

dest = Path('assets/meadow')
dest.mkdir(parents=True, exist_ok=True)
rng = random.Random(95)
r = rng.randint
def canvas(w,h):
    global pixels
    pixels = [['00000000']*w for _ in range(h)]
def put(x,y,c):
    if 0 <= y < len(pixels) and 0 <= x < len(pixels[0]):
        pixels[y][x] = c+'ff' if len(c)==6 else c
def oval(x,y,w,h,c):
    for j in range(-h,h+1):
        a = int(w*math.sqrt(1-(j/(h+.4))**2)+.3)
        for i in range(-a,a+1):
            put(x+i,y+j,c)
def save(name,scale=1):
    def chunk(t,b):
        return struct.pack('>I',len(b))+t+b+struct.pack('>I',zlib.crc32(t+b))
    raw = b''.join((b'\0'+b''.join(bytes.fromhex(c)*scale for c in row))*scale for row in pixels)
    head = struct.pack('>IIBBBBB',len(pixels[0])*scale,len(pixels)*scale,8,6,0,0,0)
    (dest/(name+'.png')).write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',head)+chunk(b'IDAT',zlib.compress(raw))+chunk(b'IEND',b''))

canvas(640,400)
# Distant, cool forest canopy around the sunlit clearing.
oval(320,200,500,500,'14233a')
for y in range(-16,430,13):
    for x in range(-16,665,18):
        x,y0=x+r(-5,5),y+r(-5,5)
        if abs(x-320)<130 and abs(y0-200)<70: continue
        for i,c in enumerate(['122339','173446','19434b','20544e','296254']):
            for j in range(4):
                oval(x+r(-7,7),y0-i*3+r(-2,2),r(5,10)-i,7-i,c)
        for _ in range(8):
            oval(x+r(-10,10),y0-r(10,16),1,0,'36735b')
for y in range(120,280):
    for x in range(176,464):
        d=min(y-120,(x-176)*2,(464-x)*2,(280-y)*2)+r(-1,1)
        v=math.sin(x*.075+y*.03)+math.cos(y*.19)+math.sin(x*.03-y*.09)
        put(x,y,'31684d' if d<4 else '498751' if d<9 else '65a553' if v<-.85 else '7db953' if v>1.45 else '71af50')
for _ in range(640):
    x,y=r(178,461),r(128,277)
    oval(x,y,r(1,3),0,rng.choice(['81bd57','68a64c','65a253']))
    if r(0,3): continue
    for i,j in [(0,0),(-1,-1),(2,0),(2,-1),(3,-2)]:
        put(x+i,y+j,'529548' if j==0 else 'a8d75c')
for _ in range(60):
    x,y=r(181,458),r(127,274)
    if 210<x<430 and 141<y<258: continue
    for j in range(r(1,3)):
        x+=r(-4,4)
        y+=r(-2,2)
        oval(x,y,2,0,'457d47')
        oval(x,y-2,1,0,rng.choice(['fff5be','ffb051','fff9e1']))
        put(x,y-1,'ffcf52')
save('glade')

# Broken strata and grass fringe; vertical edges meet the horizontal caps.
canvas(320,192)
def ledge(length,vertical,offset):
    def p(x,y,c):
        if 0<=y<16 and 0<=x<length:
            if vertical: put(offset+y,x+16,c)
            else: put(x,offset+y,c)
    x=0
    while x<length:
        w=r(6,16)
        mid=r(7,12)
        for i in range(w):
            t=4+int(math.sin((i+x)*.65)*1.4)+(i==0)
            for j in range(16):
                k=(i+(j//4)+(1 if j>mid else 0))%w
                rock=['28283f','40334b','634555','916059','cb8864','ebaa73']
                idx=0 if j==15 or k==0 else 1 if k>w-3 or j>=13 else 2 if k>w-5 or j>mid else 3 if k>2 else 4
                if j==mid and k<w-2: idx=1
                if j==mid-1 and k<3: idx=4
                if j==mid+1 and 1<k<w-4: idx=4
                c=rock[idx]
                if j<=t+1: c=['214039','93bf43','bcdc55','77b63d','548f39','397342','25383b','25383b'][j] if j<t+1 else '302740'
                p(x+i,j,c)
        x+=w
    for _ in range(length//16):
        x=r(1,length-2)
        for j in range(3,r(6,13)):
            p(x,j,'265044')
            p(x+1,j,'4c903f')
            if j%3==0: p(x-1,j,'81bb47')
for off in (0,304): ledge(160,True,off)
for off in (0,176): ledge(320,False,off)
save('cliffs')
canvas(24,24)
for dx,dy,w,h,c in [(0,1,11,10,'244337bb'),(0,0,11,10,'28223b'),(0,0,10,9,'77505a'),(0,-1,10,8,'d79061'),(0,0,9,8,'ffdf89'),(0,0,8,7,'301f39'),(0,1,7,6,'110f25'),(0,5,5,1,'372747')]:
    oval(11+dx,11+dy,w,h,c)
for a in range(0,360,45):
    for d in (9,10):
        put(11+round(d*math.cos(math.radians(a))),11+round((d-1)*math.sin(math.radians(a))),'684351')
save('pocket')
canvas(22,22)
for x in range(5):
    for a in [0,1]:
        for b in [0,1]:
            for u,v in [(x,0),(0,x),(x,1),(1,x)]:
                put(21-u if a else u,21-v if b else v,'40304a' if min(u,v)==0 else 'fff399')
save('focus')
canvas(16,6)
oval(8,2,7,2,'153b3480')
save('shade')
