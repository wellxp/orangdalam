"""Extract a complete existing roadside tree from the original canopy."""
import bpy,bmesh
from pathlib import Path
dest=Path.cwd()/'game/assets/district'
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(dest/'frontage.glb'))
obj=bpy.data.objects['Canopy']
bm=bmesh.new()
bm.from_mesh(obj.data)
bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=.00001)
seen=set()
discard=[]
for vert in list(bm.verts):
    if vert in seen: continue
    group={vert}
    stack=[vert]
    while stack:
        v=stack.pop()
        for e in v.link_edges:
            w=e.other_vert(v)
            if w not in group:
                stack.append(w)
                group.add(w)
    seen.update(group)
    x,y,h=obj.matrix_world@(sum((v.co for v in group),vert.co*0)/len(group))
    if abs(x-14)>1.3 or abs(-y-7)>1.1: discard.extend(group)
bmesh.ops.delete(bm,geom=discard,context='VERTS')
bm.to_mesh(obj.data)
bm.free()
bpy.ops.object.select_all(action='DESELECT')
obj.select_set(True)
bpy.context.view_layer.objects.active=obj
obj.location.x-=14
obj.location.y+=7
bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
print('TREE',obj.dimensions)
bpy.ops.export_scene.gltf(filepath=str(dest/'StreetTree.glb'),use_selection=True,export_animations=False)
