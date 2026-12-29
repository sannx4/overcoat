from geometry import rings,ellipsoid,tube,chamfer_box
def model_body():
    # Skin under the independently modelled shirt. Real scale, no collision geometry.
    rings("Base Torso",[(0,0,.82,.17,.083),(0,0,.98,.176,.093),(0,0,1.14,.19,.103),(0,0,1.32,.229,.107),(0,0,1.42,.225,.09),(0,0,1.49,.082,.069)],"skin","torso",14)
    rings("Neck",[(0,0,1.39,.085,.07),(0,0,1.50,.075,.069),(0,-.004,1.575,.071,.063)],"skin","neck",12)
    rings("Tailored waist and pelvis",[(0,0,.79,.175,.098),(0,0,.86,.195,.107),(0,0,.93,.182,.102)],"trousers","pelvis",14)
    for sign,name in [(-1,"L"),(1,"R")]:
        def x(v):return sign*v
        arm="upper_arm."+name;fore="forearm."+name;hand="hand."+name
        rings("Upper arm "+name,[(x(.329),0,1.12,.064,.068),(x(.312),0,1.20,.093,.087),(x(.29),0,1.32,.106,.091),(x(.247),0,1.42,.079,.074)],"skin",arm,10)
        rings("Exposed sculpted forearm "+name,[(x(.36),-.013,.965,.049,.045),(x(.353),-.008,1.025,.062,.057),(x(.345),.003,1.11,.082,.071),(x(.333),.004,1.175,.072,.068),(x(.329),.002,1.205,.062,.062)],"skin",fore,12)
        rings("Palm "+name,[(x(.364),-.018,.843,.041,.022),(x(.36),-.012,.875,.047,.029),(x(.358),-.008,.932,.051,.032),(x(.36),-.01,.974,.043,.038)],"skin",hand,10)
        # Individual tapered, slightly curled fingers and a shorter thumb.
        for i in range(4):
            pos=.327+i*.021;length=[.061,.076,.071,.054][i]
            tube("Finger %s %d"%(name,i),[(x(pos),-.013,.867),(x(pos+.004),-.020,.84),(x(pos+.006),-.031,.867-length),(x(pos+.003),-.036,.858-length)],[(.012,.011),(.011,.01),(.009,.009),(.006,.006)],"skin",hand,7)
        tube("Thumb "+name,[(x(.322),-.013,.936),(x(.302),-.023,.911),(x(.295),-.037,.88),(x(.309),-.041,.864)],[(.017,.015),(.015,.014),(.012,.011),(.008,.008)],"skin",hand,7)
        rings("Pleated trouser leg "+name,[(x(.112),.018,.12,.083,.078),(x(.112),.016,.22,.091,.083),(x(.112),.012,.39,.092,.087),(x(.12),.012,.50,.105,.095),(x(.116),0,.68,.119,.103),(x(.105),0,.855,.11,.108)],"trousers","leg."+name,12,lambda k,a:(.003*__import__('math').sin(a*3+k),.004*__import__('math').sin(a*4-k),0))
        rings("Leather boot "+name,[(x(.114),-.061,.016,.09,.143),(x(.114),-.06,.048,.092,.143),(x(.114),-.034,.085,.089,.117),(x(.112),.005,.131,.084,.077),(x(.112),.014,.199,.081,.074)],"leather","foot."+name,12)
        rings("Boot sole "+name,[(x(.114),-.061,.003,.092,.146),(x(.114),-.061,.023,.094,.147)],"sole","foot."+name,12)
    rings("Leather belt",[(0,0,.895,.188,.108),(0,0,.937,.186,.107)],"leather","pelvis",16)
    chamfer_box("Brass belt clasp",(0,-.112,.916),(.055,.015,.036),"brass","pelvis")
