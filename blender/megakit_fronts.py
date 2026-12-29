"""Bake modular Downtown facades without modifying the kit or Plaza.glb.
Run in background Blender from the project root after landscape.py.
"""
from pathlib import Path
from math import pi
import bpy,bmesh
from mathutils import Matrix,Vector
root=Path.cwd()
kit=root/'3D assets/Downtown City MegaKit[Standard]/Exports/glTF (Godot)'
dest=root/'game/assets/district'
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(dest/'Plaza.glb'))
town=list(bpy.context.scene.objects)
titles=['WARUNG IBU','RUMAH','CETAK RANI','PT ARUNIKA','BALAI KOTA']
sources={}
shared={}
def module(key):
    if key in sources: return sources[key]
    bpy.ops.import_scene.gltf(filepath=str(kit/(key+'.gltf')))
    obj,=[o for o in bpy.context.selected_objects if o.type=='MESH']
    obj.data.transform(obj.matrix_world)
    for slot in obj.material_slots:
        name=slot.material.name.split('.')[0]
        slot.material=shared.setdefault(name,slot.material)
    sources[key]=obj
    return obj

def add(key,x,y,h,angle=0,w=1,d=1,s=1):
    src=module(key)
    o=bpy.data.objects.new(key,src.data)
    bpy.context.collection.objects.link(o)
    o.matrix_world=Matrix.Translation((cx+x,-front+y,h+.035))@Matrix.Rotation(angle*pi/2,4,'Z')@Matrix.Diagonal((w,d,s,1))
    parts.append(o)

def keep_detail(face):
    a,b,h=old.matrix_world@face.calc_center_median()
    x=abs(a-cx)
    out=-b-front
    # Keep complete faces belonging to pots, counters, canopies and the flag.
    coords=[old.matrix_world@v.co for v in face.verts]
    if idx==4 and a-cx>4.49 and out>.8: return True
    if h<2.4 and any(-v.y-front<.5 or abs(v.x-cx)>4.03 for v in coords): return False
    if 3.04<x<3.94 and out>.8 and h<.73 and all(abs(v.x-cx)>3 for v in coords): return True
    if idx in (0,2) and ((out>.52 and 1.0<x<3.55 and h<1.99) or (2.49<h<3.45 and out>.08 and x<4.01)): return True
    return False

for obj in town:
    if obj.name in titles: bpy.data.objects.remove(obj,do_unlink=True)
for idx,(cx,front) in enumerate([(-11,-2.45),(0,-2.45),(11,-2.45),(-8,10.55),(8,10.55)]):
    old=bpy.data.objects[titles[idx]+' exterior']
    bm=bmesh.new()
    bm.from_mesh(old.data)
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if not keep_detail(f)],context='FACES')
    if idx in (0,2):
        # Pull the awning back to expose the serving counter from above.
        for v in bm.verts:
            if v.co.z>2.45: v.co.y+=.44
    bm.to_mesh(old.data)
    bm.free()
    parts=[old]
    frame=['Wooden','Trim','Metal_Single','Metal_Single','Trim'][idx]
    door=[1,3,2,2,1][idx]
    window=['Trim_FirstFloor_Window_001','Brick_Window_Trim_Single','Metal_FirstFloor_Window','Metal_FullWindow','Trim_Window'][idx]
    wall=['Trim_Plain_3','Brick_Plain_3','Metal_Plain_3','Metal_Plain_3','Trim_Plain_3'][idx]
    column=['Brick_Column_Small','Brick_Column_Small','Metal_Column_Small_Bottom','Metal_Column_Small_Bottom','Trim_Column_Bottom'][idx]
    cornice=['Trim','Brick','Metal','Metal','Trim'][idx]
    add('DoorFrame_'+frame,0,0,0)
    add('Door_'+str(door),.5,.105,0)
    for side in [-1,1]:
        for u in [1.75,3.25]: add(window,side*u,0,0,w=.75)
        for u in [1,3,5]: add(wall if u!=3 else window,side*4,u,0,side)
        for u in [1,3]: add(wall,side*u,6,0,2)
        for u in [1,3.91]:
            scale=.64 if idx==4 else 1
            add(column,side*u,-.09,0,w=scale,d=scale)
    # Upper cornice wraps all four edges.
    for rot,n in [(0,4),(2,4),(-1,3),(1,3)]:
        for j in range(n):
            u=j*2-n+1
            x,y={0:(u,0),2:(u,6),-1:(-4,u+3),1:(4,u+3)}[rot]
            add('Cornice_'+cornice+'_Center',x,y,3,rot,s=.55)
    # Slate mansard with one-metre setbacks and a flat central cap.
    roof_h=[.55,.81,.51,.48,.76][idx]
    for x,y,r in [(-3,0,0),(4,1,1),(3,6,2),(-4,5,-1)]:
        add('Roof_Slate_Corner',x,y,3.55,r,s=roof_h)
    for x in [-1,1]:
        add('Roof_Slate_Window_1' if idx in (1,4) else 'Roof_Slate_Center',x,0,3.55,s=roof_h)
        add('Roof_Slate_Center',x,6,3.55,2,s=roof_h)
    for side in [-1,1]: add('Roof_Slate_Center',4*side,3,3.55,side,s=roof_h)
    for x in [-1,1]: add('Roof_2x2',x,3,3.75+3*roof_h)
    add('Entrance_Concrete_2x1',0,0,0,w=1.0 if idx in (0,2) else 1.3,d=1.15,s=.16)
    add('Stairs_Entrance_Concrete',0,-1.15,0,w=1.0 if idx in (0,2) else 1.3,d=.34,s=.16)
    bpy.ops.object.select_all(action='DESELECT')
    for o in parts: o.select_set(True)
    bpy.context.view_layer.objects.active=old
    bpy.ops.object.join()
    # Remove duplicates in the material slots created by joined kit sections.
    bpy.ops.object.material_slot_remove_unused()
for o in sources.values(): bpy.data.objects.remove(o,do_unlink=True)
# Use blue-grey recesses behind the original transparent glass.
for name,rgba in [('MI_FakeInterior',(.065,.117,.156,1)),('MI_Glass',(.045,.115,.163,1))]:
    bsdf=next(n for n in shared[name].node_tree.nodes if n.type=='BSDF_PRINCIPLED')
    bsdf.inputs['Base Color'].default_value=rgba
for im in bpy.data.images:
    if im.users and max(im.size)>512: im.scale(512,512)
print('KIT',sorted(sources))
bpy.ops.export_scene.gltf(filepath=str(dest/'DowntownPlaza.glb'),export_animations=False)
