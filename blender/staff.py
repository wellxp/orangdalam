"""Bake one 24 fps motion strip per supplied Characters_psx rig, from project root.
0-1 stride, 1-2 sit down, 2-4 type, 4-5 look up, 5-8 eat. Godot also plays 1-2 backwards.
"""
from pathlib import Path
from math import sin, cos, pi
from mathutils import Vector, Matrix, Quaternion
import sys
import bpy

root=Path.cwd()
pack=root/'3D assets/Characters_psx'
out=root/'game/assets/staff'
out.mkdir(exist_ok=True)
keys=['Female_14','06','02','Female_13','30_Female','29','Female_07','32',
      '19_Female_Police','19_Police','23_Female_Doctor','25_Doctor',
      '20_Police','20_Female_Police','31_Female','05','Female_06','04',
      # People with a name but no desk: rivals, brokers, candidates and Ibu.
      '14','08','30','32_Female','Female_05','12','29_Female','Female_10','Female_15',
      '07','33_Female','13','15','11','Female_12','Female_02','16','31']
# Bake only some: blender -b --python blender/staff.py -- 14 08
if '--' in sys.argv: keys=sys.argv[sys.argv.index('--')+1:]

def ease(t):
    t=min(1,max(0,t))
    return t*t*(3-2*t)

def rot(axis,radians):
    return Matrix.Rotation(radians,3,axis).to_quaternion()

for key in keys:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    name='Character_'+key
    src=next((pack/'Models').glob('*/'+name+'.fbx'))
    bpy.ops.import_scene.fbx(filepath=str(src))
    scene=bpy.context.scene
    scene.render.fps=24
    scene.frame_set(1)
    arm=next(o for o in scene.objects if o.type=='ARMATURE')
    mesh=next(o for o in scene.objects if o.type=='MESH')
    mat=bpy.data.materials.new(name)
    mat.use_nodes=True
    nodes=mat.node_tree.nodes
    tex=nodes.new('ShaderNodeTexImage')
    tex.image=bpy.data.images.load(str(pack/'Textures'/(name+'.png')))
    shader=next(n for n in nodes if n.type=='BSDF_PRINCIPLED')
    mat.node_tree.links.new(tex.outputs[0],shader.inputs['Base Color'])
    mesh.data.materials.clear()
    mesh.data.materials.append(mat)
    arm.animation_data_clear()
    heights=[(mesh.matrix_world@v.co).z for v in mesh.data.vertices]
    arm.scale*=1.76/(max(heights)-min(heights))
    bpy.context.view_layer.update()
    arm.location.z-=min((mesh.matrix_world@Vector(v)).z for v in mesh.bound_box)
    bpy.context.view_layer.update()
    scene.frame_start=1
    scene.frame_end=193
    bones={b.name.split(':')[-1]:b for b in arm.pose.bones}
    rest={k:((arm.matrix_world@b.matrix).to_quaternion(), b.matrix_basis.to_quaternion(),
             (arm.matrix_world@b.head), (arm.matrix_world@b.tail)) for k,b in bones.items()}
    hip=bones['Hips']
    origin=hip.location.copy()
    parent=arm.matrix_world@hip.bone.matrix_local
    drop=rest['LeftUpLeg'][2].z-.584
    def pose(key,q,parent_q=Quaternion()):
        base,initial,_,_=rest[key]
        b=bones[key]
        b.rotation_mode='QUATERNION'
        b.rotation_quaternion=initial@base.inverted()@parent_q.inverted()@q@base
        b.keyframe_insert('rotation_quaternion',frame=f)
    def point(key,direction):
        return (rest[key][3]-rest[key][2]).rotation_difference(Vector(direction))
    for f in range(1,194):
        scene.frame_set(f)
        t=(f-1)/24
        cycle=2*pi*t if t<1 else 0
        bend=ease((t-1)/.64)
        seated=ease((t-1)/.85)
        typing=seated*(1-ease(t-4))
        bite=ease((t-5.3)/.95)*(1-ease((t-6.65)/.94))
        hip.location=origin+parent.to_3x3().inverted()@Vector((0,0,-drop*bend+.022*sin(cycle)**2))
        hip.keyframe_insert('location',frame=f)
        lean=.21*bite+.11*typing+.25*sin(pi*bend)+.018*typing*sin(pi*t)
        upper=rot('X',lean)
        pose('Spine',upper)
        pose('Head',rot('Z',.08*sin(2*pi*t)*typing)@rot('X',.22*typing+.36*bite),upper)
        for side,s in [('Left',1),('Right',-1)]:
            # Bend knees while bringing the thigh from vertical to horizontal.
            thigh=rot('X',-.51*sin(cycle)*s).slerp(point(side+'UpLeg',(.03*s,-1,-.09)),bend)
            shin=rot('X',-.51*sin(cycle)*s+.65*max(0,s*cos(cycle))*abs(sin(2*cycle))).slerp(point(side+'Leg',(0,.08,-1)),bend)
            pose(side+'UpLeg',thigh)
            pose(side+'Leg',shin,thigh)
            pose(side+'Foot',shin.slerp(Quaternion(),bend),shin)
            reach=seated
            keypress=sin(8*pi*t+s*1.25)*typing
            arm_key=side+'Arm'
            fore_key=side+'ForeArm'
            a=rot('X',.42*sin(cycle)*s)@rot('Y',1.39*s)
            elbow=a@rot('X',-.23)
            # Aim both wrists toward the key rows; alternate hands and fingers.
            a=a.slerp(point(arm_key,(-.045*s,-.52,-1)),reach)
            target=(-.24*s,-1,-.08+.055*keypress+.05*(1-typing))
            if side=='Right' and bite:
                a=a.slerp(point(arm_key,(.24,-1,-.46)),bite)
                target=Vector(target).lerp(Vector((.34,.34,.84)),bite)
            elbow=elbow.slerp(point(fore_key,target),reach)
            hand=elbow.slerp(point(side+'Hand',(-.14*s,-1,-.30+.13*keypress)),reach)
            if side=='Right' and bite:
                hand=hand.slerp(point(side+'Hand',(.44,.76,.25)),bite)
            pose(arm_key,a,upper)
            pose(fore_key,elbow,a)
            pose(side+'Hand',hand,elbow)
            index=side+'HandIndex1'
            if index in bones: pose(index,rot('X',.25*typing+.18*keypress)@hand,hand)
    scene.frame_set(1)
    bpy.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_animations=True,
        export_animation_mode='SCENE',export_frame_range=True,export_force_sampling=True)
