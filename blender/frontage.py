"""Edit a separate copy of the town, retaining original shop geometry and materials."""
import bpy,bmesh
from mathutils import Vector
from pathlib import Path
assets=Path.cwd()/'game/assets'
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(assets/'town.glb'))
for name in ['Arunika','WARUNG IBU exterior','CETAK RANI exterior']:
    obj=bpy.data.objects[name]
    bm=bmesh.new()
    bm.from_mesh(obj.data)
    def remove(v):
        x,y,h=obj.matrix_world@v.co
        if name=='Arunika':
            return 4.18 < -y < 4.57 and h>.09 and abs(x)<17
        return abs(x-(-13.25 if x<0 else 8.75))<1.24 and 1.515<h<1.94 and 1.19<y<1.74
    bmesh.ops.delete(bm,geom=[v for v in bm.verts if remove(v)],context='VERTS')
    bm.to_mesh(obj.data)
    bm.free()
# Open two paths through the garden and keep the southern crowns clear of the street.
canopy=bpy.data.objects['Canopy']
for v in canopy.data.vertices:
    x,y,h=canopy.matrix_world@v.co
    if abs(x)<4 and 5<-y<12:
        v.co=canopy.matrix_world.inverted()@Vector((x*.58,y,h))
    if -y>17.8:
        v.co=canopy.matrix_world.inverted()@Vector((x,y-4,h))

# Collapse flat palette materials to one vertex-color surface per object.
palette=bpy.data.materials.new('Arunika palette')
palette.use_nodes=True
bsdf=next(n for n in palette.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
color=palette.node_tree.nodes.new('ShaderNodeVertexColor')
color.layer_name='Palette'
palette.node_tree.links.new(color.outputs[0],bsdf.inputs['Base Color'])
bsdf.inputs['Roughness'].default_value=.85
for obj in bpy.context.scene.objects:
    if obj.type!='MESH': continue
    mesh=obj.data
    colors=mesh.color_attributes.new(name='Palette',type='BYTE_COLOR',domain='CORNER')
    swatches=[tuple(c**.74 for c in m.diffuse_color) for m in mesh.materials]
    for face in mesh.polygons:
        for i in face.loop_indices: colors.data[i].color=swatches[face.material_index]
    mesh.materials.clear()
    mesh.materials.append(palette)
bpy.ops.export_scene.gltf(filepath=str(assets/'district/frontage.glb'),export_animations=False)
