"""Original authored low-poly geometry utilities, coordinates: Blender X across, -Y front, Z up."""
import bpy, math
from mathutils import Vector
PARTS=[]
def reset():
    bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
    for d in (bpy.data.meshes,bpy.data.materials,bpy.data.armatures,bpy.data.images):
        for item in list(d):
            if item.users==0: d.remove(item)
    PARTS.clear()
def mesh(name, verts, faces, mat, bone=None, uv=None):
    data=bpy.data.meshes.new(name); data.from_pydata(verts,[],faces); data.update()
    obj=bpy.data.objects.new(name,data); bpy.context.collection.objects.link(obj)
    obj['surface']=mat
    obj['bone_hint']=bone or ''
    PARTS.append(obj)
    # UVs remain per-face-loop, so wrap seams can occupy independent chart borders.
    layer=data.uv_layers.new(name="UVMap")
    for i,poly in enumerate(data.polygons):
        poly.use_smooth=False
        coords=uv[i] if uv else [(0.1,0.1),(0.9,0.1),(0.9,0.9),(0.1,0.9)]
        for j,li in enumerate(poly.loop_indices): layer.data[li].uv=coords[j%len(coords)]
    return obj
def rings(name, sections, mat, bone=None, n=12, perturb=None):
    """sections: (x,y,z, half_width, half_depth); closed tapered elliptical planes."""
    vs=[]; fs=[]; uv=[]
    L=len(sections)
    for k,(x,y,z,rx,ry) in enumerate(sections):
        for j in range(n):
            a=math.tau*j/n
            dx,dy,dz=(perturb(k,a) if perturb else (0,0,0))
            vs.append((x+(rx+dx)*math.cos(a), y+(ry+dy)*math.sin(a),z+dz))
    for k in range(L-1):
        for j in range(n):
            m=(j+1)%n
            fs.append((k*n+j,k*n+m,(k+1)*n+m,(k+1)*n+j))
            uv.append(((j/n,k/(L-1)),((j+1)/n,k/(L-1)),((j+1)/n,(k+1)/(L-1)),(j/n,(k+1)/(L-1))))
    # Small separate cap bands, border of each chart.
    for k,reverse in [(0,True),(L-1,False)]:
        ids=list(range(n-1,-1,-1)) if reverse else list(range(n))
        fs.append(tuple(k*n+j for j in ids))
        uv.append(tuple((.5+.44*math.cos(math.tau*j/n),.5+.44*math.sin(math.tau*j/n)) for j in ids))
    return mesh(name,vs,fs,mat,bone,uv)
def ellipsoid(name, center, radii, mat, bone=None, n=10, slices=6):
    x,y,z=center;rx,ry,rz=radii
    sec=[]
    for i in range(slices):
        a=-math.pi/2+math.pi*(i+.02)/(slices-1+.04)
        sec.append((x,y,z+rz*math.sin(a),max(.0005,rx*math.cos(a)),max(.0005,ry*math.cos(a))))
    return rings(name,sec,mat,bone,n)
def chamfer_box(name, center, dims, mat, bone=None, bevel=.18):
    x,y,z=center; a,b,c=[v/2 for v in dims]; q=min(a,b,max(.001,min(a,b)*bevel))
    xy=[(a-q,b),(a,b-q),(a,-b+q),(a-q,-b),(-a+q,-b),(-a,-b+q),(-a,b-q),(-a+q,b)]
    # reverse clockwise outline to outward normals
    xy=list(reversed(xy)); vs=[]
    for zz,scale in [(z-c,.85),(z-c*0.72,1),(z+c*.72,1),(z+c,.85)]:
        vs += [(x+xx*scale,y+yy*scale,zz) for xx,yy in xy]
    fs=[tuple(reversed(range(8)))]; uv=[tuple((.5+.45*math.cos(i*math.tau/8),.5+.45*math.sin(i*math.tau/8)) for i in range(8))]
    for k in range(3):
        for j in range(8):
            m=(j+1)%8;fs.append((k*8+j,k*8+m,(k+1)*8+m,(k+1)*8+j));uv.append(((j/8,k/3),((j+1)/8,k/3),((j+1)/8,(k+1)/3),(j/8,(k+1)/3)))
    fs.append(tuple(range(24,32)));uv.append(tuple((.5+.45*math.cos(i*math.tau/8),.5+.45*math.sin(i*math.tau/8)) for i in range(8)))
    return mesh(name,vs,fs,mat,bone,uv)
def tube(name, points, radii, mat, bone=None,n=8):
    """Faceted tube with parallel-transport-like local frames; used for fingers and trim."""
    vs=[]; fs=[]; uv=[]; P=[Vector(p) for p in points]
    last=None
    for i,p in enumerate(P):
        tangent=(P[min(i+1,len(P)-1)]-P[max(i-1,0)]).normalized()
        ref=last if last is not None else Vector((1,0,0))
        u=ref-tangent*ref.dot(tangent)
        if u.length<.001: u=Vector((0,1,0))-tangent*tangent.y
        u.normalize(); v=tangent.cross(u).normalized();last=u
        a,b=radii[i]
        for j in range(n):
            t=j*math.tau/n;vs.append(tuple(p+u*a*math.cos(t)+v*b*math.sin(t)))
    for i in range(len(P)-1):
        for j in range(n):
            k=(j+1)%n;fs.append((i*n+j,i*n+k,(i+1)*n+k,(i+1)*n+j));uv.append(((j/n,i/(len(P)-1)),((j+1)/n,i/(len(P)-1)),((j+1)/n,(i+1)/(len(P)-1)),(j/n,(i+1)/(len(P)-1))))
    fs+=[tuple(reversed(range(n))),tuple(range((len(P)-1)*n,len(P)*n))]
    uv += [tuple((.5+.45*math.cos(j*math.tau/n),.5+.45*math.sin(j*math.tau/n)) for j in range(n))]*2
    return mesh(name,vs,fs,mat,bone,uv)
