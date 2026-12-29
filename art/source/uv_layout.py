"""Deterministic packed UV charts: unique rectangles per part, caps use separate subcharts."""
import math
def pack(parts):
    groups={}
    for obj in parts:groups.setdefault(obj['surface'],[]).append(obj)
    metadata={}
    for group,objects in groups.items():
        cols=math.ceil(math.sqrt(len(objects)));rows=math.ceil(len(objects)/cols)
        charts=[]
        for i,obj in enumerate(objects):
            col=i%cols; row=i//cols
            x,y=col/cols,row/rows; w,h=1/cols,1/rows
            margin=min(w,h)*.025
            box=(x+margin,y+margin,w-2*margin,h-2*margin)
            bx,by,bw,bh=box
            layer=obj.data.uv_layers.active
            caps=[p.index for p in obj.data.polygons if len(p.vertices)>4]
            # Side strip occupies lower 78%; first and second cap use upper half-width charts.
            for poly in obj.data.polygons:
                if poly.index in caps:
                    j=caps.index(poly.index)
                    n=max(2,len(caps)); bx2=bx+bw*j/n; by2=by+bh*.82; w2=bw/n*.95; h2=bh*.17
                else:
                    bx2,by2,w2,h2=bx,by,bw,bh*.78
                for li in poly.loop_indices:
                    u,v=layer.data[li].uv;layer.data[li].uv=(bx2+max(0,min(1,u))*w2,by2+max(0,min(1,v))*h2)
            charts.append({"part":obj.name,"rect":[round(a,6) for a in box]})
        metadata[group]={"grid":[cols,rows],"charts":charts}
    return metadata
