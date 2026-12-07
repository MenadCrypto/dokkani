from PIL import Image, ImageDraw
import io
im = Image.open('dokkani_logo_src.png').convert('RGBA')
w,h = im.size
# flood-fill white background from edges -> transparent
ff = im.copy()
MAGIC=(255,0,255,255)
from collections import deque
px = ff.load()
seen=set()
q=deque()
def seed(x,y):
    if (x,y) in seen: return
    r,g,b,a=px[x,y]
    if r>235 and g>235 and b>235:
        q.append((x,y)); seen.add((x,y))
for x in range(w):
    seed(x,0); seed(x,h-1)
for y in range(h):
    seed(0,y); seed(w-1,y)
while q:
    x,y=q.popleft()
    for dx,dy in ((1,0),(-1,0),(0,1),(0,-1)):
        nx,ny=x+dx,y+dy
        if 0<=nx<w and 0<=ny<h and (nx,ny) not in seen:
            r,g,b,a=px[nx,ny]
            if r>225 and g>225 and b>225:
                seen.add((nx,ny)); q.append((nx,ny))
for x,y in seen:
    px[x,y]=MAGIC
# map magic to transparent
data = ff.getdata()
out = Image.new('RGBA', im.size)
out.putdata([(0,0,0,0) if p==MAGIC else p for p in data])
bbox = out.getbbox()
out = out.crop(bbox)
out.save('logo_full.png')
# display size: height 240 keep ratio
r = 240/out.height
out2 = out.resize((int(out.width*r),240), Image.LANCZOS)
out2.save('logo.png', optimize=True)
print('logo done', out.size, '->', out2.size)
