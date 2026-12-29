"""Original fictional visual-only props and hand mesh; Blender +Y is forward."""
import bpy, sys, json, math
from pathlib import Path
from mathutils import Vector
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(Path(__file__).parent))
from geometry import PARTS,reset,chamfer_box,tube,ellipsoid
from uv_layout import pack
from materials import make_materials
from build_hero import area,point

def model(variant):
    length,width,accent={"long_glass":(.44,.086,"steel"),"iron_sight":(.29,.079,"steel"),"brass_heavy":(.39,.112,"brass")}[variant]
    box=lambda name,c,d,m:chamfer_box(name,c,d,m,bevel=.45)
    # Deliberately imaginary sculptural receiver, with separate bevel planes.
    box("Lower receiver", (0,.075,-.013),(width,.25,.073),"darkmetal")
    tube("Tapered upper housing",[(0,-.066,.043),(0,.012,.043),(0,length*.57,.043),(0,length*.83,.042),(0,length,.037)],
         [(width*.43,.035),(width*.52,.044),(width*.46,.039),(width*.39,.033),(width*.31,.029)],accent,n=10)
    box("Front dark face",(0,length-.005,.035),(width*.58,.023,.049),"darkmetal")
    tube("Recessed visual muzzle",[(0,length-.009,.034),(0,length+.003,.034)],[(.016,.016),(.016,.016)],"sight",n=10)
    box("Rear inset", (0,-.064,.038),(width*.79,.035,.072),"darkmetal")
    for side in (-1,1):
        x=side*width*.49
        box("Recessed side panel", (x,.073,.039),(.009,.135,.024),"darkmetal")
        box("Decorative ivory line",(side*width*.53,.075,.052),(.003,.10,.005),"ivory")
        for i in range(4):
            box("Machined facet",(side*width*.435,.005+i*.018,.068),(.009,.008,.014),"steel")
    box("Brow rail",(0,.115,.086),(width*.55,.19,.015),"darkmetal")
    box("Front sight silhouette",(0,length*.79,.081),(.018,.025,.027),"sight")
    box("Ivory sight insert",(0,length*.78,.098),(.008,.013,.006),"ivory")
    if variant=="long_glass":
        tube("Fictional glass housing",[(0,.018,.117),(0,.046,.117),(0,.15,.117),(0,.191,.117)],[(.029,.029),(.022,.022),(.022,.022),(.028,.028)],"sight",n=12)
        tube("Tinted glass face",[(0,.018,.117),(0,.016,.117)],[(.018,.018),(.018,.018)],"glass",n=12)
        for y in (.051,.152):box("Sight mount",(0,y,.088),(.041,.035,.028),"steel")
    elif variant=="brass_heavy":
        box("Brass shoulder band",(0,length*.64,.013),(width*.99,.035,.122),"brass")
        box("Rear notched sight",(0,-.028,.093),(.048,.025,.023),"sight")
    else:
        for side in (-1,1):box("Rear sight wing",(side*.021,-.027,.086),(.013,.027,.025),"sight")
    tube("Tapered grip",[(0,-.012,-.038),(0,-.034,-.083),(0,-.055,-.155)],[(.031,.039),(.034,.041),(.031,.034)],"wood",n=10)
    box("Grip foot",(0,-.054,-.158),(.068,.071,.017),"darkmetal")
    tube("Guard silhouette",[(0,.04,-.025),(0,.086,-.060),(0,.073,-.10),(0,.005,-.11)],[(.009,.009)]*4,"darkmetal",n=8)
    # The right hand's palm, thumb and separated bent fingers enclose the grip.
    ellipsoid("Hand palm",(.034,-.049,-.101),(.039,.055,.052),"skin",n=12,slices=7)
    for i in range(3):
        z=-.087-i*.022
        tube("Curled finger "+str(i+1),[(.045,-.006,z),(.022,.011,z-.004),(-.016,.007,z-.004),(-.032,-.012,z-.006)],[(.012,.014),(.011,.012),(.010,.011),(.009,.010)],"skin",n=8)
    tube("Index finger",[(.047,-.016,-.057),(.049,.034,-.043),(.035,.067,-.043),(.015,.084,-.047)],[(.013,.013),(.011,.012),(.010,.010),(.009,.009)],"skin",n=9)
    tube("Thumb",[(.039,-.084,-.053),(.010,-.097,-.043),(-.022,-.085,-.057),(-.027,-.063,-.076)],[(.017,.017),(.015,.014),(.012,.012),(.010,.010)],"skin",n=9)
    tube("Muscular forearm",[(.060,-.211,-.203),(.056,-.169,-.171),(.044,-.109,-.126),(.036,-.073,-.108)],[(.063,.052),(.055,.044),(.034,.030),(.033,.029)],"skin",n=12)
    tube("Rolled striped satin cuff",[(.061,-.225,-.213),(.060,-.207,-.201),(.058,-.187,-.187)],[(.069,.057),(.070,.058),(.060,.048)],"satin_cuff",n=12)
    box("Cuff brass button",(.117,-.206,-.191),(.012,.015,.012),"brass")

def studio(variant):
    scene=bpy.context.scene
    mat=bpy.data.materials.new("Dark slate");mat.diffuse_color=(.035,.042,.040,1);mat.use_nodes=True
    mat.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(.035,.042,.040,1)
    bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.33));bpy.context.object.data.materials.append(mat)
    scene.world.use_nodes=True;scene.world.node_tree.nodes['Background'].inputs[0].default_value=(.16,.19,.18,1);scene.world.node_tree.nodes['Background'].inputs[1].default_value=.28
    area("Warm key",(.5,-.55,.8),38,(1,.76,.49),.65,(0,.05,0))
    area("Slate rim",(-.55,.25,.58),45,(.58,.78,.89),.50,(0,.05,0))
    area("Soft fill",(.65,.6,.25),20,(1,.91,.76),.6,(0,.05,0))
    dat=bpy.data.cameras.new("Prop preview");cam=bpy.data.objects.new("Prop preview",dat);bpy.context.collection.objects.link(cam);scene.camera=cam
    cam.data.type='ORTHO';cam.data.ortho_scale=.86;cam.location=(.8,-.85,.58);point(cam,(0,.09,-.035))
    scene.render.engine='CYCLES';scene.cycles.device='CPU';scene.cycles.samples=32;scene.cycles.use_denoising=False
    scene.render.resolution_x=640;scene.render.resolution_y=640;scene.render.resolution_percentage=100
    scene.render.threads_mode='FIXED';scene.render.threads=6
    scene.view_settings.view_transform='AgX';scene.view_settings.look='AgX - Medium High Contrast';scene.view_settings.exposure=.25
    scene.render.filepath=str(ROOT/f"art/previews/{variant}.png")
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/f"art/source/OVERCOAT_{variant}.blend"))
    bpy.ops.render.render(write_still=True)

def main():
    manifest={}
    for variant in ('long_glass','iron_sight','brass_heavy'):
        reset();model(variant);parts=list(PARTS);meta=pack(parts);make_materials(parts,meta,ROOT/f"art/textures/weapons/{variant}")
        bpy.ops.object.select_all(action='DESELECT')
        for obj in parts:obj.select_set(True);obj.data.calc_loop_triangles()
        bpy.context.view_layer.objects.active=parts[0]
        bpy.ops.export_scene.gltf(filepath=str(ROOT/f"game/assets/weapons/{variant}.glb"),export_format='GLB',use_selection=True,export_yup=True,export_animations=False)
        manifest[variant]={"parts":len(parts),"triangles":sum(len(p.data.loop_triangles) for p in parts),"uv_errors":sum(not (0<=l.uv.x<=1 and 0<=l.uv.y<=1) for p in parts for l in p.data.uv_layers.active.data)}
        assert manifest[variant]["uv_errors"]==0
        studio(variant)
    (ROOT/"art/weapon_asset_manifest.json").write_text(json.dumps(manifest,indent=2))
if __name__=='__main__':main()
