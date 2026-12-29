"""Extract the original PSX models and retain the existing streetlights."""
import bpy, bmesh
from pathlib import Path
from mathutils import Vector
base=Path.cwd()
dest=base/'game/assets/district'
pack=base/'3D assets/Models pack psx'
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=str(pack/'Models/models.fbx'))
def export(o,key):
    bpy.ops.object.select_all(action='DESELECT')
    o.select_set(True)
    bpy.context.view_layer.objects.active=o
    bpy.ops.export_scene.gltf(filepath=str(dest/(key+'.glb')),use_selection=True,export_animations=False)
materials={}
for key in ['Arbol2','Arbol8','Arbol10','Arbol12','Arbol13','Ar14','Ar6','Ar10']:
    o=bpy.data.objects[key]
    for slot in o.material_slots:
        name=slot.material.name
        if name in ('Branch_02','Branch'): name='Branch_01'
        if name not in materials:
            mat=bpy.data.materials.new('PSX_'+name)
            mat.use_nodes=True
            nodes=mat.node_tree.nodes
            shader=next(n for n in nodes if n.type=='BSDF_PRINCIPLED')
            img=nodes.new('ShaderNodeTexImage')
            path=next((pack/'Texture').glob(name+'.*'))
            img.image=bpy.data.images.load(str(path))
            mat.node_tree.links.new(img.outputs['Color'],shader.inputs['Base Color'])
            if path.suffix=='.png':
                mat.node_tree.links.new(img.outputs['Alpha'],shader.inputs['Alpha'])
            materials[name]=mat
        slot.material=materials[name]
    o.data.transform(o.matrix_world)
    o.parent=None
    o.matrix_world.identity()
    points=[v.co for v in o.data.vertices]
    low=min(p.z for p in points)
    height=max(p.z for p in points)-low
    feet=[p for p in points if p.z<low+height*.04]
    anchor=sum(feet,Vector())/len(feet)
    if not key.startswith('Arbol'):
        for axis in [0,1]: anchor[axis]=(max(p[axis] for p in points)+min(p[axis] for p in points))*.5
    anchor.z=low
    for v in o.data.vertices: v.co=(v.co-anchor)/height
    o.data.update()
    export(o,key)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(dest/'central.glb'))
o=bpy.data.objects['Canopy']
bm=bmesh.new()
bm.from_mesh(o.data)
def lamp(v):
    x,y,h=o.matrix_world@v.co
    return min(abs(abs(x)-5),abs(abs(x)-17))<.3 and (-.6 < -y < 1.1 or 13.3 < -y < 15.1)
bmesh.ops.delete(bm,geom=[v for v in bm.verts if not lamp(v)],context='VERTS')
bm.to_mesh(o.data)
bm.free()
# Preserve pots, replace only green foliage in the original storefronts.
for obj in bpy.data.objects:
    if not obj.name.endswith(' exterior'): continue
    mesh=obj.data
    palette=mesh.color_attributes[0]
    remove=[]
    for face in mesh.polygons:
        x,y,h=obj.matrix_world@face.center
        r,g,b,_=palette.data[face.vertices[0] if palette.domain=='POINT' else face.loop_start].color
        if h<1.86 and g>max(r,b)*1.15 and min(abs(-y-z) for z in (-1.2,11.8))<.62:
            if any(abs(abs(x-c)-3.47)<.58 for c in (-11,0,11,-8,8)): remove.append(face.index)
    print('POTS',obj.name,len(remove))
    bm=bmesh.new()
    bm.from_mesh(mesh)
    bm.faces.ensure_lookup_table()
    bmesh.ops.delete(bm,geom=[bm.faces[i] for i in remove],context='FACES')
    bm.to_mesh(mesh)
    bm.free()
bpy.ops.export_scene.gltf(filepath=str(dest/'Plaza.glb'),export_animations=False)
