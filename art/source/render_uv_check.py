"""Non-destructive checker QA render from the packed editable hero Blender source."""
import bpy,sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
bpy.ops.wm.open_mainfile(filepath=str(ROOT/'art/source/OVERCOAT_Hero.blend'))
for mat in bpy.data.materials:
    if mat.name not in ('skin','satin','satin_cuff','trousers','leather'): continue
    nodes=mat.node_tree.nodes
    check=nodes.new('ShaderNodeTexChecker')
    check.inputs['Color1'].default_value=(.12,.14,.14,1)
    check.inputs['Color2'].default_value=(.72,.74,.71,1)
    check.inputs['Scale'].default_value=36
    uv=nodes.new('ShaderNodeTexCoord')
    mat.node_tree.links.new(uv.outputs['UV'],check.inputs['Vector'])
    mat.node_tree.links.new(check.outputs['Color'],nodes['Principled BSDF'].inputs['Base Color'])
scene=bpy.context.scene
scene.cycles.samples=24;scene.cycles.use_denoising=False
scene.render.filepath=str(ROOT/'art/previews/hero_uv_checker.png')
bpy.ops.render.render(write_still=True)
