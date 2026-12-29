import bpy,os
from mathutils import Vector
s=bpy.context.scene
s.render.engine='CYCLES';s.cycles.samples=24;s.cycles.use_denoising=False
s.world=bpy.data.worlds.new('Sky');s.world.color=(.62,.78,1)
bpy.ops.object.light_add(type='SUN',location=(-8,-8,15));sun=bpy.context.object;sun.data.energy=3;sun.data.angle=.13;sun.rotation_euler=Vector((7,4,-10)).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.camera_add(location=(6,-24,24));s.camera=bpy.context.object;s.camera.rotation_euler=(Vector((0,-3,1))-s.camera.location).to_track_quat('-Z','Y').to_euler()
s.camera.data.type='ORTHO';s.camera.data.ortho_scale=36;s.render.resolution_x=1440;s.render.resolution_y=810
s.view_settings.view_transform='Khronos PBR Neutral'
s.render.filepath='//Arunika.png';bpy.ops.render.render(write_still=True)
