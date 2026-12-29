"""Isolate the existing Ar2 foliage card and reconnect its source alpha texture."""
import bpy
from pathlib import Path
root=Path.cwd()
pack=root/'3D assets/Models pack psx'
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=str(pack/'Models/models.fbx'))
o=bpy.data.objects['Ar2']
bpy.ops.object.select_all(action='DESELECT')
o.select_set(True)
bpy.context.view_layer.objects.active=o
o.location=(0,0,0)
bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
m=bpy.data.materials.new('Plants_03')
m.use_nodes=True
nodes=m.node_tree.nodes
shader=next(n for n in nodes if n.type=='BSDF_PRINCIPLED')
tex=nodes.new('ShaderNodeTexImage')
tex.image=bpy.data.images.load(str(pack/'Texture/Plants_03.png'))
m.node_tree.links.new(tex.outputs[0],shader.inputs['Base Color'])
m.node_tree.links.new(tex.outputs[1],shader.inputs['Alpha'])
o.data.materials.clear()
o.data.materials.append(m)
bpy.ops.export_scene.gltf(filepath=str(root/'game/assets/district/Ar2.glb'),use_selection=True)
