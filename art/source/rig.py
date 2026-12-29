import bpy,math
from mathutils import Quaternion
def rig_hero(parts):
    data=bpy.data.armatures.new("OVERCOAT_Hero_Rig"); rig=bpy.data.objects.new("HeroRig",data);bpy.context.collection.objects.link(rig)
    bpy.context.view_layer.objects.active=rig;rig.select_set(True);bpy.ops.object.mode_set(mode='EDIT')
    def bone(name,head,tail,parent=None):
        b=data.edit_bones.new(name);b.head=head;b.tail=tail
        if parent:b.parent=data.edit_bones[parent]
        return b
    bone("root",(0,0,0),(0,0,.4))
    bone("pelvis",(0,0,.85),(0,0,1.00),"root")
    bone("spine",(0,0,1.00),(0,0,1.25),"pelvis")
    bone("chest",(0,0,1.25),(0,0,1.43),"spine")
    bone("neck",(0,0,1.43),(0,0,1.55),"chest")
    bone("head",(0,0,1.55),(0,0,1.85),"neck")
    for sign,tag in [(-1,'L'),(1,'R')]:
        s=lambda v:v*sign
        bone("upper_arm."+tag,(s(.246),0,1.43),(s(.331),0,1.176),"chest")
        bone("forearm."+tag,(s(.331),0,1.176),(s(.36),-.01,.974),"upper_arm."+tag)
        bone("hand."+tag,(s(.36),-.01,.974),(s(.365),-.018,.84),"forearm."+tag)
        bone("thigh."+tag,(s(.10),0,.86),(s(.116),.01,.48),"pelvis")
        bone("shin."+tag,(s(.116),.01,.48),(s(.112),.018,.14),"thigh."+tag)
        bone("foot."+tag,(s(.112),.018,.14),(s(.112),-.12,.045),"shin."+tag)
    bpy.ops.object.mode_set(mode='OBJECT')
    def blend(a,b,t):t=max(0,min(1,t));return [(a,1-t),(b,t)]
    for obj in parts:
        hint=obj['bone_hint']
        groups={}
        for v in obj.data.vertices:
            z=v.co.z
            if hint in ('torso','shirt'):
                weights=blend('spine','chest',(z-1.13)/.20) if z>1.06 else blend('pelvis','spine',(z-.88)/.18)
            elif hint.startswith('leg.'):
                tag=hint[-1];weights=blend('shin.'+tag,'thigh.'+tag,(z-.41)/.16)
            elif hint.startswith('forearm.'):
                tag=hint[-1]; weights=blend('hand.'+tag,'forearm.'+tag,(z-.95)/.07) if z<1.02 else blend('forearm.'+tag,'upper_arm.'+tag,(z-1.13)/.09)
            elif hint.startswith('upper_arm.'):
                tag=hint[-1];weights=blend('forearm.'+tag,'upper_arm.'+tag,(z-1.14)/.10) if z<1.24 else blend('upper_arm.'+tag,'chest',(z-1.36)/.15*.32)
            else:weights=[(hint or 'root',1)]
            for bn,w in weights:
                if w<=.0001:continue
                if bn not in groups:groups[bn]=obj.vertex_groups.new(name=bn)
                groups[bn].add([v.index],w,'REPLACE')
        mod=obj.modifiers.new('Weighted anatomy','ARMATURE');mod.object=rig;obj.parent=rig
    rig.animation_data_create()
    for p in rig.pose.bones:p.rotation_mode='XYZ'
    def pose(name,values):
        # One editable action per pose. Actions are exported; target imports in rest pose to keep hit volumes stable.
        action=bpy.data.actions.new(name);action.use_fake_user=True;rig.animation_data.action=action
        for frame,settings in values:
            for p in rig.pose.bones:p.rotation_euler=(0,0,0)
            for b,rot in settings.items():rig.pose.bones[b].rotation_euler=rot
            for p in rig.pose.bones:
                if p.name!='root':p.keyframe_insert(data_path='rotation_euler',frame=frame,group=p.name)
        rig.animation_data.action=None
        for p in rig.pose.bones:p.rotation_euler=(0,0,0)
        return action
    idle=pose("Hero_Idle",[(1,{}),(30,{"chest":(.008,0,.005),"head":(-.012,.018,0)}),(60,{})])
    aim=pose("Hero_Aim_Study",[(1,{}),(24,{"upper_arm.L":(-.84,0,-.08),"upper_arm.R":(-.84,0,.08),"forearm.L":(-.58,0,0),"forearm.R":(-.58,0,0),"head":(-.06,0,0)}),(48,{"upper_arm.L":(-.84,0,-.08),"upper_arm.R":(-.84,0,.08),"forearm.L":(-.58,0,0),"forearm.R":(-.58,0,0),"head":(-.06,0,0)})])
    return rig,idle,aim
