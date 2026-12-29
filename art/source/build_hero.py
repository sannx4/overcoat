"""Run: blender -b --factory-startup --python art/source/build_hero.py -- [--render]"""
import bpy, sys, math, json
from pathlib import Path
from mathutils import Vector
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(Path(__file__).parent))
from geometry import PARTS,reset
from hero_body import model_body
from hero_face import model_face
from hero_shirt import shirt
from uv_layout import pack
from materials import make_materials
from rig import rig_hero
def point(obj,aim):
    obj.rotation_euler=(Vector(aim)-obj.location).to_track_quat('-Z','Y').to_euler()
def area(name,pos,energy,color,size,target):
    dat=bpy.data.lights.new(name,'AREA');dat.energy=energy;dat.color=color;dat.shape='DISK';dat.size=size
    o=bpy.data.objects.new(name,dat);bpy.context.collection.objects.link(o);o.location=pos;point(o,target);return o
def studio():
    scene=bpy.context.scene
    floor=bpy.data.materials.new("Studio floor");floor.diffuse_color=(.045,.052,.047,1);floor.use_nodes=True
    bs=floor.node_tree.nodes['Principled BSDF'];bs.inputs['Base Color'].default_value=(.035,.043,.038,1);bs.inputs['Roughness'].default_value=.82
    bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.005));bpy.context.object.name="Studio Ground";bpy.context.object.data.materials.append(floor)
    scene.world.use_nodes=True;scene.world.node_tree.nodes['Background'].inputs[0].default_value=(.10,.13,.12,1);scene.world.node_tree.nodes['Background'].inputs[1].default_value=.25
    area("Amber soft key",(-2.7,-3.4,3.8),365,(1,.70,.40),3.0,(0,0,1.12))
    area("Ivory face fill",(1.8,-2.2,2.4),84,(.85,.92,1),2.2,(0,0,1.40))
    area("Cool rim",(1.25,1.65,2.75),360,(.56,.78,.8),2.0,(0,0,1.2))
    dat=bpy.data.cameras.new("Hero Preview");cam=bpy.data.objects.new("Hero Preview",dat);bpy.context.collection.objects.link(cam);scene.camera=cam
    cam.data.type='ORTHO';cam.data.ortho_scale=2.2;cam.location=(1.2,-4.2,1.6);point(cam,(0,0,.96))
    scene.render.engine='CYCLES';scene.cycles.device='CPU';scene.cycles.samples=48;scene.cycles.use_denoising=False
    scene.render.resolution_x=540;scene.render.resolution_y=960;scene.render.resolution_percentage=100;scene.render.image_settings.file_format='PNG'
    scene.render.threads_mode='FIXED';scene.render.threads=8
    scene.view_settings.view_transform='AgX';scene.view_settings.look='AgX - Medium High Contrast';scene.view_settings.exposure=-.15
    return cam
def export_parts(parts,rig,path):
    bpy.ops.object.select_all(action='DESELECT')
    rig.select_set(True)
    for o in parts:o.select_set(True)
    bpy.context.view_layer.objects.active=rig
    bpy.ops.export_scene.gltf(filepath=str(path),export_format='GLB',use_selection=True,export_animations=True,export_animation_mode='ACTIONS',export_yup=True)
def main():
    reset()
    model_body();model_face();shirt()
    parts=list(PARTS); meta=pack(parts)
    make_materials(parts,meta,ROOT/"art/textures/hero")
    rig,idle,aim=rig_hero(parts)
    asset=ROOT/"game/assets/characters/anonymous_hero.glb"
    export_parts(parts,rig,asset)
    triangles=0;verts=0;weight_errors=0;uv_errors=0
    for part in parts:
        part.data.calc_loop_triangles();triangles+=len(part.data.loop_triangles);verts+=len(part.data.vertices)
        weight_errors+=sum(abs(sum(g.weight for g in v.groups)-1)>.002 for v in part.data.vertices)
        uv_errors+=sum(not (0<=l.uv.x<=1 and 0<=l.uv.y<=1) for l in part.data.uv_layers.active.data)
    bounds=[tuple(v.co) for p in parts for v in p.data.vertices]
    report=dict(triangles=triangles,vertices=verts,mesh_parts=len(parts),bones=len(rig.data.bones),weight_errors=weight_errors,uv_out_of_range=uv_errors,
        bounds_min=[min(v[i] for v in bounds) for i in range(3)],bounds_max=[max(v[i] for v in bounds) for i in range(3)],charts=meta)
    assert not weight_errors and not uv_errors
    (ROOT/"art/hero_asset_manifest.json").write_text(json.dumps(report,indent=2))
    cam=studio();scene=bpy.context.scene
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/"art/source/OVERCOAT_Hero.blend"))
    if '--render' in sys.argv:
        previews=ROOT/"art/previews";previews.mkdir(exist_ok=True)
        scene.render.filepath=str(previews/"hero_three_quarter.png");bpy.ops.render.render(write_still=True)
        cam.location=(0,-4.2,1.3);point(cam,(0,0,.94))
        scene.render.filepath=str(previews/"hero_front.png");bpy.ops.render.render(write_still=True)
        # Close face image (visible planes, no generated paintover).
        cam.data.ortho_scale=.64;cam.location=(.45,-2.7,1.78);point(cam,(0,0,1.58))
        scene.render.filepath=str(previews/"hero_face.png");bpy.ops.render.render(write_still=True)
        # Aim study tests arm/shoulder deformation in editable source.
        rig.animation_data.action=aim;scene.frame_set(24)
        cam.data.ortho_scale=2.2;cam.location=(1.8,-4,1.7);point(cam,(0,-.07,.95))
        scene.render.filepath=str(previews/"hero_aim_pose.png");bpy.ops.render.render(write_still=True)
if __name__=='__main__':main()
