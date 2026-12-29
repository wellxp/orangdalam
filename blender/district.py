"""Run with Blender in background from project root."""
import bpy, math, glob
from pathlib import Path
from mathutils import Matrix,Vector
root=Path.cwd()
out=root/'game/assets/district'
def source(pattern):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    return str(next(root.glob('3D assets/'+pattern)))
def save(name,animated=False):
    bpy.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_animations=animated,export_animation_mode='SCENE',export_frame_range=True,export_force_sampling=True)
def material(obj,image):
    mat=bpy.data.materials.new('Fabric')
    mat.use_nodes=True
    nodes=mat.node_tree.nodes
    tex=nodes.new('ShaderNodeTexImage')
    tex.image=bpy.data.images.load(str(image))
    shader=next(n for n in nodes if n.type=='BSDF_PRINCIPLED')
    mat.node_tree.links.new(tex.outputs[0],shader.inputs['Base Color'])
    obj.data.materials.clear()
    obj.data.materials.append(mat)
for idx,key in enumerate(['01','Female_04','03','Female_09','10','17_Police']):
    name='Character_'+key
    path=source('Char*/Models/*/'+name+'.fbx')
    bpy.ops.import_scene.fbx(filepath=path)
    a=next(iter(bpy.data.objects[o.name] for o in bpy.context.scene.objects if o.type=='ARMATURE'))
    mesh=next(o for o in bpy.context.scene.objects if o.type=='MESH')
    material(mesh,Path(path).parents[2]/'Textures'/(name+'.png'))
    scene=bpy.context.scene
    scene.frame_set(1)
    a.animation_data_clear()
    a.scale*=1.78/(max((mesh.matrix_world@v.co).z for v in mesh.data.vertices)-min((mesh.matrix_world@v.co).z for v in mesh.data.vertices))
    bpy.context.view_layer.update()
    a.location.z-=min((mesh.matrix_world@Vector(v)).z for v in mesh.bound_box)
    scene.frame_start=1
    scene.frame_end=25
    rest={b.name:((a.matrix_world@b.matrix).to_quaternion(),b.matrix_basis.to_quaternion()) for b in a.pose.bones}
    for f in range(1,scene.frame_end+1):
        scene.frame_set(f)
        phase=(f-1)*math.pi/12
        for side,s in [('Left',1),('Right',-1)]:
            for part,angle in [('Arm',-.43),('UpLeg',.56),('Leg',0),('ForeArm',0)]:
                b=next(b for b in a.pose.bones if b.name.endswith(side+part))
                base,initial=rest[b.name]
                swing=angle*math.sin(phase)*s
                if part=='Leg': swing=-.68*max(0,s*math.cos(phase))*abs(math.sin(phase*2))
                if part=='ForeArm': swing=.25
                rot=Matrix.Rotation(swing,3,'X')
                if part=='Arm': rot=rot@Matrix.Rotation(1.39*s,3,'Y')
                b.rotation_mode='QUATERNION'
                b.rotation_quaternion=initial@base.inverted()@rot.to_quaternion()@base
                b.keyframe_insert('rotation_quaternion',frame=f)
    scene.frame_set(1)
    save(name,True)
for name in ['NormalCar1','Taxi','SUV']:
    bpy.ops.wm.obj_import(filepath=source('Real*/OBJ/'+name+'.obj'))
    bpy.ops.object.select_all(action='SELECT')
    bpy.context.view_layer.objects.active=bpy.context.selected_objects[0]
    bpy.ops.object.join()
    o=bpy.context.object
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    if o.dimensions.y>o.dimensions.x:o.rotation_euler.z+=math.pi/2
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    o.scale*=4.25/o.dimensions.x
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    save(name)
for name in ['Building_Small_1','Building_Medium_2_001','Prop_ACUnit','Prop_Bollard','Decal_Crosswalk','Prop_ManholeCover','Prop_Planter_Single']:
    bpy.ops.import_scene.gltf(filepath=source('Down*/Exports/glTF*/'+name+'.gltf'))
    for im in bpy.data.images:
        if max(im.size)>512: im.scale(512,512)
    save(name)
