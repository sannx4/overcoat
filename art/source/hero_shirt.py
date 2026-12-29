import math
from geometry import rings, tube,mesh,chamfer_box,ellipsoid
def shirt():
    def folds(k,a):
        return (.008*math.sin(a*5+k*.8),.007*math.sin(a*6+k*.7),.004*math.sin(a*3))
    rings("Pinstripe satin shirt",[(0,0,.932,.197,.101),(0,-.004,1.035,.195,.107),(0,-.009,1.17,.205,.117),(0,-.012,1.29,.244,.123),(0,-.004,1.39,.263,.107),(0,.001,1.46,.229,.091),(0,-.001,1.505,.091,.078)],"satin","shirt",16,folds)
    # Folded collar and front placket are separate cloth panels.
    for s in (-1,1):
        v=[(s*.078,-.056,1.51),(s*.123,-.089,1.472),(s*.154,-.127,1.405),(s*.082,-.139,1.424),(s*.026,-.101,1.482)]
        mesh("Pointed lapel",v,[(0,1,2,3,4)],"collar","chest",[( (0,0),(1,0),(1,1),(.3,1),(0,.7))])
    tube("Tailored button placket",[(0,-.107,.94),(0,-.126,1.08),(0,-.136,1.20),(0,-.134,1.32),(0,-.111,1.44)],[(.016,.009)]*5,"collar","shirt",8)
    for z,y in [(1.04,-.128),(1.145,-.142),(1.25,-.145),(1.36,-.133)]:
        ellipsoid("Small dark shirt button",(0,y,z),(.009,.004,.009),"leather","chest" if z>1.18 else "spine",8,5)
    for s,name in [(-1,"L"),(1,"R")]:
        arm="upper_arm."+name
        rings("Fitted rolled sleeve "+name,[(s*.334,0,1.166,.08,.082),(s*.325,0,1.204,.105,.095),(s*.295,.0,1.313,.117,.108),(s*.255,.003,1.421,.105,.093),(s*.225,0,1.456,.070,.07)],"satin",arm,12,lambda k,a:(.006*math.sin(a*4+k),.004*math.cos(a*5+k),.008*math.sin(a)))
        rings("Turned cuff fold "+name,[(s*.334,0,1.167,.084,.085),(s*.329,0,1.182,.104,.1),(s*.326,0,1.204,.108,.100),(s*.322,0,1.218,.1,.095)],"satin_cuff",arm,12)
        tube("Cuff seam "+name,[(s*.334,.086,1.177),(s*.334,.060,1.17),(s*.334,-.064,1.173)],[(.003,.003)]*3,"collar",arm,6)
