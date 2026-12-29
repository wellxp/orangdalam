extends StaticBody3D

# Blender motion strip in seconds: stride 0..1, sit 1..2, typing 2..4,
# look up 4..5. Sample on the physics clock so menus freeze the whole pose.
enum Activity { WORK, RISE, OUTBOUND, GREET, RETURN, SIT }
var activity=Activity.WORK
var elapsed=0.0
var stride=0.0
var attention=0.0
var speed:float
var work_time:float
var animator:AnimationPlayer
var talk
var chair:Node3D
var chair_body:StaticBody3D
var seat:Vector3
var route:Array[Vector3]=[]
var waypoint=0
var seated=1.0
var idle_phase:float
var display:ShaderMaterial
var chair_offset:float

func monitor(point:Vector3,tint:Color):
	# The recessed screen of the 0.82 scale OFFICE CRT faces negative Z.
	var screen=MeshInstance3D.new()
	var quad=QuadMesh.new()
	quad.size=Vector2(.39,.309)
	screen.mesh=quad
	screen.position=point+Vector3(0,.248,-.2075)
	screen.rotation.y=PI
	screen.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	display=ShaderMaterial.new()
	display.shader=preload("res://src/terminal.gdshader")
	display.set_shader_parameter("department",tint)
	screen.material_override=display
	get_parent().add_child(screen)

func setup(key:String,desk:Vector3,index:int,location:int,seat_mesh:Node3D,seat_hit:StaticBody3D):
	var actor=(load("res://assets/staff/Character_"+key+".glb") as PackedScene).instantiate()
	add_child(actor)
	animator=actor.find_child("AnimationPlayer",true,false)
	animator.play("Armature")
	animator.pause()
	talk=preload("res://src/talk.gd").attach(self,actor)
	var hit=CollisionShape3D.new()
	hit.shape=CapsuleShape3D.new()
	hit.shape.height=1.72
	hit.shape.radius=.26
	hit.position.y=.87
	add_child(hit)
	chair=seat_mesh
	chair_body=seat_hit
	chair_offset=chair.position.z-chair_body.position.z
	seat=desk+Vector3(0,.008,-.91)
	# Parallel lanes keep both employees clear of desks and each other.
	var inner=-.52 if index==0 else .52
	route=[desk+Vector3(0,.008,-1.06),Vector3(inner,.008,desk.z-1.06),Vector3(inner,.008,1.32)]
	speed=1.12+.045*((location+index)%5)
	idle_phase=fmod(location*.31+index*.84,2.0)
	work_time=9.0+float((location+index*3)%5)
	elapsed=work_time-(2.1 if index==location%2 else 8.8)
	sit_pose(1.0)
	animator.seek(2.0+idle_phase,true)

func sit_pose(t:float):
	seated=smoothstep(0.0,.64,t)
	var roll=smoothstep(.64,1.0,t)
	var pulled=seat-Vector3(0,0,.65)
	position=route[0].lerp(pulled,seated).lerp(seat,roll)
	var chair_z=lerpf(pulled.z,seat.z,roll)-.025
	chair.position.z=chair_z+chair_offset
	chair_body.position.z=chair_z
	rotation.y=0.0

func change(next:Activity):
	activity=next
	elapsed=0.0

func advance(dt:float,visitor:Vector3,at_counter:bool):
	if dt<=0: return
	var delta=visitor-position
	delta.y=0
	var talking=at_counter or delta.length()<1.25
	talk.reach=.8 if activity==Activity.WORK else 1.0
	talk.goal=1.0 if talking and (activity==Activity.GREET or activity==Activity.WORK and attention>.6) else 0.0
	match activity:
		Activity.WORK:
			attention=move_toward(attention,1.0 if talking else 0.0,dt*3.2)
			if attention>0:
				animator.seek(4.0+attention,true)
				return
			elapsed+=dt
			animator.seek(2.0+fmod(elapsed+idle_phase,2.0),true)
			display.set_shader_parameter("phase",fmod(elapsed*.28+idle_phase,.64))
			if elapsed>=work_time and visitor.distance_to(seat-Vector3(0,0,.8))>1.15:
				change(Activity.RISE)
		Activity.RISE,Activity.SIT:
			var rising=activity==Activity.RISE
			# A player behind a chair has priority over its backward travel.
			if rising and visitor.distance_to(seat-Vector3(0,0,.7))<.85: return
			elapsed=minf(elapsed+dt/1.15,1.0)
			var t=1.0-elapsed if rising else elapsed
			sit_pose(t)
			animator.seek(1.0+t,true)
			if elapsed>=1.0:
				waypoint=1
				change(Activity.OUTBOUND if rising else Activity.WORK)
		Activity.OUTBOUND,Activity.RETURN:
			var direction=route[waypoint]-position
			if direction.length()<.001:
				animator.seek(0,true)
				if activity==Activity.RETURN and waypoint==0:
					rotation.y=lerp_angle(rotation.y,0,1-exp(-dt*12))
					if absf(wrapf(rotation.y,-PI,PI))<.05: change(Activity.SIT)
				elif waypoint==2:
					change(Activity.GREET)
				else:
					waypoint+=1 if activity==Activity.OUTBOUND else -1
				return
			var step=position.move_toward(route[waypoint],dt*speed)
			var blocked=step.distance_to(visitor)<.86 and step.distance_to(visitor)<position.distance_to(visitor)
			var aim=delta if blocked else direction
			rotation.y=lerp_angle(rotation.y,atan2(aim.x,aim.z),1-exp(-dt*13))
			if blocked or absf(wrapf(rotation.y-atan2(aim.x,aim.z),-PI,PI))>.65:
				animator.seek(0,true)
				return
			stride=fmod(stride+position.distance_to(step)/1.75,1.0)
			position=step
			animator.seek(stride,true)
		Activity.GREET:
			animator.seek(0,true)
			var heading=atan2(delta.x,delta.z) if talking else 0.0
			rotation.y=lerp_angle(rotation.y,heading,1-exp(-dt*8))
			elapsed+=dt
			if elapsed>=2.2:
				waypoint=1
				change(Activity.RETURN)
