import math
from geometry import PARTS,rings,ellipsoid,mesh,tube
def model_face():
    rings("Angular head",[(0,-.003,1.529,.078,.067),(0,-.014,1.556,.103,.081),(0,-.008,1.599,.125,.099),(0,-.002,1.641,.136,.106),(0,.001,1.689,.134,.110),(0,.006,1.733,.135,.108),(0,.015,1.782,.122,.101),(0,.020,1.812,.094,.085)],"skin","head",16)
    # Distinct angular nose planes, deliberately stylized rather than cartoon.
    vs=[(-.025,-.104,1.711),(.025,-.104,1.711),(-.024,-.119,1.654),(.024,-.119,1.654),(0,-.153,1.650),(-.030,-.114,1.636),(.030,-.114,1.636),(0,-.134,1.633)]
    mesh("Sculpted nose bridge",vs,[(0,1,4),(0,4,2),(1,3,4),(2,4,5),(3,6,4),(5,4,7),(4,6,7),(5,7,6)],"skin_shadow","head")
    for side,label in [(-1,"L"),(1,"R")]:
        x=side*.061
        ellipsoid("Eye socket "+label,(x,-.0985,1.689),(.038,.011,.014),"skin_shadow","head",10,5)
        ellipsoid("Eye ivory "+label,(x,-.106,1.688),(.025,.006,.0045),"ivory","head",10,5)
        ellipsoid("Dark iris "+label,(x-side*.002,-.112,1.688),(.006,.003,.005),"hair","head",8,5)
        tube("Furrowed eyebrow "+label,[(side*.024,-.113,1.700),(side*.062,-.111,1.710),(side*.094,-.091,1.707)],[(.006,.005),(.008,.005),(.004,.004)],"hair","head",7)
        ellipsoid("Ear "+label,(side*.137,.003,1.657),(.021,.028,.044),"skin","head",10,6)
        ellipsoid("Ear recess "+label,(side*.156,-.018,1.656),(.008,.009,.025),"skin_shadow","head",8,5)
    tube("Firm mouth",[(-.043,-.097,1.596),(-.019,-.112,1.601),(0,-.116,1.599),(.019,-.112,1.601),(.043,-.097,1.596)],[(.003,.004),(.004,.004),(.004,.004),(.004,.004),(.003,.004)],"lip","head",6)
    # Hairline rises in front, falls around ears and behind; original swept crop.
    def hairfold(k,a):
        front=max(0,-math.sin(a)); back=max(0,math.sin(a))
        return (.002*math.sin(5*a+k), .002*math.sin(6*a), (front*.045-back*.022) if k==0 else (.008*math.sin(a*3+1)))
    rings("Swept angular hair",[(0,.014,1.724,.139,.11),(0,.018,1.786,.138,.113),(0,.019,1.834,.109,.096),(.017,.018,1.867,.047,.055)],"hair","head",16,hairfold)
    # Sideburns with clean asymmetric planes.
    for side in (-1,1):
        tube("Sideburn",[(side*.131,-.023,1.76),(side*.132,-.025,1.717),(side*.13,-.025,1.686)],[(.009,.012),(.010,.012),(.006,.006)],"hair","head",7)

    # Compact the head around the neck attachment for a more mature silhouette.
    for obj in PARTS:
        if obj["bone_hint"] == "head":
            for vertex in obj.data.vertices:
                vertex.co.x *= .92
                vertex.co.y *= .94
                vertex.co.z = 1.62 + (vertex.co.z - 1.62) * .85
            obj.data.update()
