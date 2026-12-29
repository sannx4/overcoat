import bpy, math, numpy as np
from pathlib import Path
PALETTE={
 "skin":("#b7835e",.62,0), "skin_shadow":("#9c684c",.68,0), "satin":("#242b29",.32,0),
 "satin_cuff":("#252c2a",.38,0),"collar":("#222925",.40,0),
 "hair":("#282421",.76,0),"trousers":("#383933",.74,0),"leather":("#322b26",.56,0),
 "sole":("#181b1a",.84,0),"ivory":("#d9c7a2",.55,0),"lip":("#765041",.68,0),
 "brass":("#a7824e",.34,.66),"steel":("#444b49",.35,.72),"darkmetal":("#272c2d",.43,.70),
 "wood":("#583c2b",.58,0), "sight":("#1d2222",.38,.65),"glass":("#3e655b",.24,.35)
}
def rgb(hex):return np.array([int(hex[i:i+2],16)/255 for i in (1,3,5)],dtype=np.float32)
def write_image(name,array,path,noncolor=False):
    h,w,_=array.shape
    im=bpy.data.images.new(name,width=w,height=h,alpha=True)
    im.colorspace_settings.name='Non-Color' if noncolor else 'sRGB'
    out=np.ones((h,w,4),dtype=np.float32);out[:,:,:3]=np.clip(array,0,1)
    im.pixels.foreach_set(out.ravel())
    im.filepath_raw=str(path);im.file_format='PNG';im.save();im.pack()
    return im
def texture_maps(group,meta,folder,stain=False,rough=False):
    size=1024 if group in ('skin','satin','trousers') else 512
    yy,xx=np.mgrid[0:size,0:size].astype(np.float32)
    xx/=size;yy/=size
    cols,rows=meta['grid']; u=(xx*cols)%1;v=(yy*rows)%1
    rng=np.random.default_rng(741+sum(map(ord,group)))
    noise=rng.normal(0,1,(size,size)).astype(np.float32)
    base=rgb(PALETTE[group][0])
    # Authored high-frequency weave and low-frequency plane/tone variation.
    low=np.sin(u*math.tau*2+np.sin(v*math.tau*1.6))*.025+np.cos(v*math.tau*3+u*math.tau)*.013
    if group in ('satin','satin_cuff'):
        stripes=(u*(8 if group=='satin' else 6))%1
        band=(stripes<.13)|((stripes>.20)&(stripes<.23))
        fine=np.sin(xx*size*math.pi/2)*np.sin(yy*size*math.pi/2)*.01
        col=base[None,None,:]+(low+fine+noise*.008)[:,:,None]
        light=rgb('#bdb18d')
        col=np.where(band[:,:,None],light[None,None,:]+(noise*.009+low*.45)[:,:,None],col)
        if stain:
            # Optional sparse dark burgundy marks, not default. Purely cosmetic.
            mask=np.zeros((size,size),bool)
            for cx,cy,r in [(.18,.23,.016),(.23,.29,.009),(.53,.39,.012),(.75,.65,.019),(.5,.15,.008)]:
                mask|=((xx-cx)**2+(yy-cy)**2<r*r*(.65+np.abs(noise)*.5))
            col=np.where(mask[:,:,None],rgb('#733c33')[None,None,:]+noise[:,:,None]*.012,col)
        rr=np.clip(.32+noise*.018+np.where(band,.025,0)+low*.4,.24,.49)
    else:
        col=base[None,None,:]+(low*.48+noise*.012)[:,:,None]
        # Fine roughness/wear varies by material; no metal values on textiles.
        rr=np.clip(PALETTE[group][1]+low+noise*.012,.18,.95)
    name=group+('_stained' if stain else '')
    color=write_image(name+"_albedo",col,folder/(name+"_albedo.png"))
    roughmap=write_image(name+"_roughness",np.repeat(rr[:,:,None],3,axis=2),folder/(name+"_roughness.png"),True) if rough else None
    return color,roughmap
def make_materials(parts,meta,folder):
    folder.mkdir(parents=True,exist_ok=True)
    mats={}
    for group in meta:
        color,roughness,metal=PALETTE[group]
        m=bpy.data.materials.new(group);m.use_nodes=True; p=m.node_tree.nodes.get('Principled BSDF')
        p.inputs['Base Color'].default_value=(*rgb(color),1)
        p.inputs['Roughness'].default_value=roughness;p.inputs['Metallic'].default_value=metal
        if group in ['skin','satin','satin_cuff','hair','trousers','leather','steel','darkmetal','wood']:
            im,rr=texture_maps(group,meta[group],folder,rough=group in ['satin','satin_cuff','skin','steel','darkmetal'])
            nd=m.node_tree.nodes.new('ShaderNodeTexImage');nd.image=im;nd.interpolation='Linear';nd.location=(-450,100)
            m.node_tree.links.new(nd.outputs['Color'],p.inputs['Base Color'])
            if rr:
                node=m.node_tree.nodes.new('ShaderNodeTexImage');node.image=rr;node.location=(-450,-200);m.node_tree.links.new(node.outputs['Color'],p.inputs['Roughness'])
        m.diffuse_color=(*rgb(color),1)
        if group in ['satin','satin_cuff']:
            p.inputs['Sheen Weight'].default_value=.16
        mats[group]=m
    for obj in parts:obj.data.materials.append(mats[obj['surface']])
    if 'satin' in meta:
        im,rr=texture_maps('satin',meta['satin'],folder,stain=True,rough=True)
        variant=mats['satin'].copy();variant.name="Optional satin - restrained stains";variant.use_fake_user=True
        for n in variant.node_tree.nodes:
            if n.type=='TEX_IMAGE':
                n.image=rr if 'roughness' in n.image.name else im
    return mats
