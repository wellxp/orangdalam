"""Bake reusable MegaKit street parts. World origin is the asphalt surface."""
from pathlib import Path
import bpy,bmesh
from mathutils import Matrix,Vector
root=Path.cwd()
src=root/'3D assets/Downtown City MegaKit[Standard]/Exports/glTF (Godot)'
dst=root/'game/assets/district'
bpy.ops.wm.read_factory_settings(use_empty=True)
shared={}
def load(path):
    bpy.ops.import_scene.gltf(filepath=str(path))
    obj,=[o for o in bpy.context.selected_objects if o.type=='MESH']
    obj.data.transform(obj.matrix_world)
    obj.matrix_world=Matrix.Identity(4)
    for slot in obj.material_slots:
        slot.material=shared.setdefault(slot.material.name.split('.')[0],slot.material)
    return obj

for key in ['Street_2Lane_noSidewalk','Street_4WayIntersection','Street_TIntersection','Sidewalk_Straight_3m','Decal_ArrowStraight','Decal_DoubleYellow_Straight','Prop_Drain']:
    obj=load(src/(key+'.gltf'))
    obj.name=key
    # The red channel is a wear mask for kit shaders, not an albedo tint.
    for colors in list(obj.data.color_attributes): obj.data.color_attributes.remove(colors)
    processed=set()
    for face in obj.data.polygons:
        name=obj.material_slots[face.material_index].material.name
        for i in face.vertices:
            if i in processed: continue
            processed.add(i)
            v=obj.data.vertices[i]
            if 'StreetDecals' in name: v.co.z=.007
            elif key=='Prop_Drain': v.co.z*=.5
            else: v.co.z=(v.co.z+.15)*.32
    obj.data.update()
# Retain the original lamphouse and support footprint, replacing the pole.
lamp=load(dst/'Lamps.glb')
bm=bmesh.new()
bm.from_mesh(lamp.data)
def keep(v):
    x,y,z=v.co
    return abs(x-5)<.3 and -1.1<y<.6 and z>3.4
bmesh.ops.delete(bm,geom=[v for v in bm.verts if not keep(v)],context='VERTS')
for v in bm.verts:
    v.co.x=(v.co.x-5)*.76
    v.co.y=(v.co.y-.42)*.84
    v.co.z=3.64+(v.co.z-3.64)*.7
bm.to_mesh(lamp.data)
bm.free()
# Warm lens under a graphite housing. Retain the source head silhouette.
lamp.name='StreetLight'
colors=lamp.data.color_attributes[0]
for face in lamp.data.polygons:
    for loop in face.loop_indices:
        vertex=lamp.data.loops[loop].vertex_index
        color=colors.data[vertex if colors.domain=='POINT' else loop]
        if color.color[0]>.4:
            color.color=(1,.8,.45,1) if face.normal.z<.5 else (.085,.113,.125,1)
parts=[lamp]
for name,z,width,height in [('Metal_Column_Small_Bottom',0,.56,3.68),('Prop_Bollard',0,1.24,.74)]:
    o=load(src/(name+'.gltf'))
    o.scale=(width,width,height/o.dimensions.z)
    o.location.z=z
    parts.append(o)
bpy.ops.object.select_all(action='DESELECT')
for o in parts: o.select_set(True)
bpy.context.view_layer.objects.active=lamp
bpy.ops.object.join()
for im in bpy.data.images:
    if im.users and max(im.size)>1024: im.scale(1024,1024)
bpy.ops.export_scene.gltf(filepath=str(dst/'Streets.glb'),export_animations=False)
