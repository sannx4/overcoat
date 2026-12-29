import bpy,sys
from pathlib import Path
from mathutils import Vector
ROOT=Path(__file__).resolve().parents[2]
scene=bpy.context.scene;cam=scene.camera
scene.cycles.use_denoising=False;scene.cycles.samples=32
def shot(name,pos,look,scale):
    cam.location=pos;cam.rotation_euler=(Vector(look)-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.ortho_scale=scale
    scene.render.filepath=str(ROOT/"art/previews"/(name+".png"));bpy.ops.render.render(write_still=True)
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/"art/source/OVERCOAT_Hero.blend"))
shot('hero_three_quarter',(1.2,-4.2,1.6),(0,0,.96),2.2)
shot('hero_front',(0,-4.2,1.3),(0,0,.94),2.2)
shot('hero_face',(.45,-2.7,1.78),(0,0,1.58),.64)
rig=bpy.data.objects['HeroRig'];rig.animation_data.action=bpy.data.actions['Hero_Aim_Study'];scene.frame_set(24)
shot('hero_aim_pose',(1.8,-4,1.7),(0,-.07,.95),2.2)
