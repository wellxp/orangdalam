"""Run in background from the project root. Preserve both original town exports."""
from pathlib import Path
import bpy,bmesh
from mathutils import Vector
root=Path.cwd()
dest=root/'game/assets/district'
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(dest/'frontage.glb'))
# Keep the central lots, but remove the old perimeter walls, fringe trees and dashes.
# New streets and continuous paving are shared with the in-game map.
for name in ['Arunika','Canopy']:
    o=bpy.data.objects[name]
    bm=bmesh.new()
    bm.from_mesh(o.data)
    discard=[]
    for face in bm.faces:
        x,y,z=o.matrix_world@face.calc_center_median()
        if name=='Arunika':
            if not (abs(x)<17 and (-9.5<-y<0 or 4<-y<14) and z>.055 and z<.16):
                discard.append(face)
        elif -y>18 or -y< -9.5 or abs(x)>18:
            discard.append(face)
    bmesh.ops.delete(bm,geom=discard,context='FACES')
    bm.to_mesh(o.data)
    bm.free()
bpy.ops.export_scene.gltf(filepath=str(dest/'central.glb'),export_animations=False)
for name in ['Street_Asphalt_6x6','Sidewalk_NoCurb_3m','Decal_BrokenLine_Straight','Building_Large_2']:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    src=next(root.glob('3D assets/Down*/Exports/glTF*/'+name+'.gltf'))
    bpy.ops.import_scene.gltf(filepath=str(src))
    for im in bpy.data.images:
        if max(im.size)>512: im.scale(512,512)
    bpy.ops.export_scene.gltf(filepath=str(dest/(name+'.glb')),export_animations=False)
