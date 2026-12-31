from PIL import Image
import numpy as np
from pathlib import Path
out=Path('game/assets/arena');out.mkdir(exist_ok=True,parents=True)
n=512;y,x=np.mgrid[0:n,0:n];rng=np.random.default_rng(475)
def noise(a,b):
    r=np.zeros((n,n))
    for scale,amp in [(2,1),(5,.6),(13,.3),(37,.13),(113,.07)]:
        for _ in range(3):
            k,l=rng.integers(-scale,scale+1,2); r+=amp*np.sin(2*np.pi*(k*x+l*y)/n+rng.uniform(0,6.28))
    return a+r*b
def write(name,base,rough,pattern,grease=0):
    tex=noise(0,3)+rng.normal(0,2,(n,n))
    grime=np.clip(noise(.2,.13),0,1)*grease
    rgb=np.stack([np.clip(v+tex+pattern-grime,0,255) for v in base],axis=-1).astype('uint8')
    Image.fromarray(rgb).save(out/(name+'.png'))
    rr=np.clip(rough+noise(0,3)+np.minimum(0,pattern)*.6,15,255).astype('uint8')
    Image.fromarray(rr).convert('RGB').save(out/(name+'_rough.png'))
# Seamlessly repeated staggered bricks with dark joints and worn edge.
row=y//32; bx=(x+(row%2)*48)%96; by=y%32
# 512 divisible by 64, use 64 width.
bx=(x+(row%2)*32)%64
edge=np.minimum(np.minimum(bx,63-bx),np.minimum(by,31-by))
brick=np.where(edge<2,-19,np.where(edge<4,3,0)) + 4*np.sin((x//64+row*13)*2.1)
write('brick',(73,58,49),220,brick,14)
pave=np.minimum(np.minimum(x%128,127-x%128),np.minimum(y%128,127-y%128))
write('paving',(48,53,52),195,np.where(pave<2,-35,np.where(pave<5,8,0)),19)
write('steel',(43,48,47),165,noise(0,3),18)
write('timber',(65,48,34),220,7*np.sin(x*.17+3*np.sin(y*.025))+np.where(x%128<3,-25,0),13)
write('stone',(63,60,53),232,noise(0,3),16)
# Translucent optical diffusion for Compatibility lamps, original procedural asset.
q=np.linspace(-1,1,128); xx,yy=np.meshgrid(q,q)
alpha=(np.maximum(0,1-np.sqrt(xx*xx+yy*yy))**2.8*178).astype('uint8')
rgba=np.stack([np.full_like(alpha,255),np.full_like(alpha,213),np.full_like(alpha,150),alpha],axis=-1)
Image.fromarray(rgba,'RGBA').save(out/'lamp_halo.png')
