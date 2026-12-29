"""Export the Quaternius OBJ fleet in metres, retaining wheel pivots and paint."""
from pathlib import Path
import bpy
from mathutils import Vector, Matrix
root=Path.cwd()
src=root/'3D assets/Realistic Car Pack - Nov 2018/OBJ'
out=root/'game/assets/district/Fleet.glb'
bpy.ops.wm.read_factory_settings(use_empty=True)
def material(name,roughness):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    bs=m.node_tree.nodes.get('Principled BSDF')
    bs.inputs['Roughness'].default_value=roughness
    col=m.node_tree.nodes.new('ShaderNodeVertexColor')
    col.layer_name='Paint'
    m.node_tree.links.new(col.outputs[0],bs.inputs['Base Color'])
    return m
paint=material('Paint',.39)
brakes=material('RearLights',.32)
for file in sorted(src.glob('*.obj')):
    bpy.ops.wm.obj_import(filepath=str(file))
    parts=list(bpy.context.selected_objects)
    model=bpy.data.objects.new(file.stem,None)
    bpy.context.collection.objects.link(model)
    points=[o.matrix_world@v.co for o in parts for v in o.data.vertices]
    lo=Vector(min(p[i] for p in points) for i in range(3))
    hi=Vector(max(p[i] for p in points) for i in range(3))
    anchor=(hi+lo)*.5
    anchor.z=lo.z
    for o in parts:
        mesh=o.data
        is_wheel='Wheel' in o.name
        mesh.transform(o.matrix_world)
        o.matrix_world=Matrix.Identity(4)
        for v in mesh.vertices:
            v.co-=anchor
            v.co.x*=min(1,1.76/(hi.x-lo.x))
        if is_wheel:
            pivot=Vector((min(v.co[i] for v in mesh.vertices)+max(v.co[i] for v in mesh.vertices))*.5 for i in range(3))
            mesh.transform(Matrix.Translation(-pivot))
            o.location=pivot
        part=next((s for s in ['FrontLeftWheel','FrontRightWheel','BackWheels'] if s in o.name),'Body')
        o.name=file.stem+'_'+part
        o.parent=model
        colors=mesh.color_attributes.new(name='Paint',type='BYTE_COLOR',domain='CORNER')
        indices=[]
        for face in mesh.polygons:
            mat=mesh.materials[face.material_index]
            key=mat.name.split('.')[0]
            rgba=mat.diffuse_color
            if key=='Windows': rgba=(.026,.058,.082,1)
            if key=='Headlights': rgba=(1,.85,.54,1)
            if key=='TailLights': rgba=(.55,.018,.008,1)
            for i in face.loop_indices: colors.data[i].color=rgba
            indices.append(int(key=='TailLights'))
        mesh.materials.clear()
        mesh.materials.append(paint)
        if any(indices): mesh.materials.append(brakes)
        for f,i in zip(mesh.polygons,indices): f.material_index=i
bpy.ops.export_scene.gltf(filepath=str(out),export_animations=False)
