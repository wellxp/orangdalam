"""Run with blender -b -t 6 -P build.py. Coordinates are Godot X,Y,Z."""
import bpy, math, random, os
from mathutils import Vector
from math import sin,cos,pi
rng=random.Random(47)
root=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
mats={}
def material(hex):
 if hex not in mats:
  m=bpy.data.materials.new(hex);m.diffuse_color=tuple((int(hex[i:i+2],16)/255)**2.2 for i in (0,2,4))+(1,)
  m.use_nodes=True;m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=m.diffuse_color
  mats[hex]=m
 return mats[hex]
v=[]; f=[];colors=[]
def shape(points,faces,col):
 o=len(v);v.extend((x,-z,y) for x,y,z in points)
 for face in faces:f.append(tuple(o+i for i in face));colors.append(col)
def flush(name,bevel=0):
 mesh=bpy.data.meshes.new(name);mesh.from_pydata(v,[],f);mesh.update()
 obj=bpy.data.objects.new(name,mesh);scene.collection.objects.link(obj)
 pal=list(dict.fromkeys(colors))
 for col in pal:mesh.materials.append(material(col))
 for p,col in zip(mesh.polygons,colors):p.material_index=pal.index(col)
 if bevel:
  mod=obj.modifiers.new('Soft edges','BEVEL');mod.width=bevel;mod.segments=1
 v.clear();f.clear();colors.clear();return obj
def box(x,y,z,w,h,d,col,ang=0):
 shape([(x+i*w/2,y+j*h/2*cos(ang)-k*d/2*sin(ang),z+j*h/2*sin(ang)+k*d/2*cos(ang)) for i,j,k in [(-1,-1,1),(1,-1,1),(1,-1,-1),(-1,-1,-1),(-1,1,1),(1,1,1),(1,1,-1),(-1,1,-1)]],[(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],col)
def ball(x,y,z,w,h,d,col,n=8):
 pts=[];faces=[]
 for j in range(4):
  a=(j-1.5)*.88
  for i in range(n):
   t=(i+j*.45)*2*pi/n;pts.append((x+w*cos(t)*cos(a),y+h*sin(a),z+d*sin(t)*cos(a)))
 for j in range(3):
  for i in range(n):
   a=j*n+i;b=j*n+(i+1)%n;faces.extend([(a,a+n,b),(b,a+n,b+n)])
 faces.extend([tuple(range(n)),tuple(reversed(range(3*n,4*n)))])
 shape(pts,faces,col)
def text(x,y,z,size,t,col):
 font=bpy.data.curves.new(t,'FONT');font.body=t;font.align_x='CENTER';font.align_y='CENTER';font.size=size;font.extrude=.016;font.offset=.008
 obj=bpy.data.objects.new(t,font);scene.collection.objects.link(obj);obj.location=x,-z,y;obj.rotation_euler.x=pi/2;font.materials.append(material(col))
 bpy.context.view_layer.objects.active=obj;obj.select_set(True);bpy.ops.object.convert(target='MESH');obj.select_set(False)
dark='21334A';milk='FFF0C5';wood='88452A';orange='E45932';green='428A4A';gold='FFBB36';teal='168C8C'
def tree(x,z,s):
 box(x,1.3*s,z,.41*s,2.6*s,.41*s,wood)
 for a,b,c,r,col in [(0,2.95,0,1.65,'277959'),(-.85,3.7,0,1.15,'51A449'),(.8,3.65,.2,1.1,'76B939'),(0,4.45,0,1.05,'96C942')]:
  ball(x+a*s,b*s,z+c*s,r*s,r*s,r*s,col)
def pot(x,z):
 box(x,.32,z,.69,.62,.69,'C35B37');box(x,.62,z,.8,.14,.8,'EF9052')
 for i in range(5):ball(x+cos(i*1.26)*.3,.93,z+sin(i*1.26)*.3,.25,.35+rng.random()*.4,.23,[green,'85BC40'][i%2])
def house(x,z,name,col,roof,kind):
 w=8;front=z+2.55
 box(x,.14,z+.4,8.8,.28,6.4,'C5BDA7');box(x,.38,z+.4,8.45,.22,6.15,milk)
 box(x,2,z,8,3.1,5,col);box(x,.78,z,8.06,.66,5.06,roof)
 box(x,3.53,z,9,.24,6.5,wood)
 for k in [-1,1]:
  box(x,4.24,z+k*1.7,9.35,.16,3.86,roof,k*.385)
  for i in range(-15,16):box(x+i*.3,4.34,z+k*1.7,.085,.08,3.84,roof,k*.385)
  for j in range(1,7):box(x,5.03-.22*j,z+k*.54*j,9.37,.075,.1,roof)
 box(x,5,z,9.62,.23,.28,roof)
 shape([(x+a,3.5,z+b) for a,b in [(-4,-2.5),(-4,2.5),(4,-2.5),(4,2.5)]]+[(x-4,4.92,z),(x+4,4.92,z)],[(0,1,4),(3,2,5)],col)
 for k in (-1,1):
  a=x+2.35*k
  box(a,2,front,2,1.75,.14,milk);box(a,2,front+.09,1.81,1.54,.13,dark)
  for j in (-1,1):
   box(a+j*.43,2,front+.17,.76,1.34,.04,'52889A')
   box(a+j*.43,2.36,front+.2,.75,.29,.04,'9DD4D4')
  box(a,1.09,front+.14,2.21,.14,.47,wood)
  box(x+k*3.7,1.96,front+.64,.22,3.12,.22,milk)
  pot(x+k*3.47,front+1.25)
  for u in [-1,1]:
   box(x+k*4.02,2,z+u, .1,1.45,1.25,dark);box(x+k*4.09,2,z+u,.08,1.26,1.09,'6BA4BC')
 box(x,1.61,front,1.57,2.36,.18,wood);box(x,1.59,front+.1,1.29,2.19,.1,'B46936');box(x,2,front+.16,1,1.02,.05,dark);box(x+.48,1.41,front+.2,.12,.12,.12,gold)
 box(x,.16,front+1.2,2.72,.32,.8,'DFCCA7')
 if kind in (0,2):
  for j in range(16):
   a=x-3.75+j*.5;b=milk if j%2 else roof
   box(a,3.06,front+.83,.5,.13,1.94,b,.31);box(a,2.69,front+1.73,.5,.3,.1,b)
  for k in (-1,1):
   a=x+k*2.25;box(a,.92,front+1,2.4,1,.68,wood);box(a,1.46,front+1,2.55,.11,.82,milk)
   for i in range(6):
    b=rng.choice([gold,'E34830','8AC23B',teal])
    if kind==0:ball(a-1+.4*i,1.68,front+1,.21,.23,.21,b)
    else:box(a-1+.4*i,1.68,front+1,.29,.39,.32,b)
 if kind==4:
  for a in (-3,-1,1,3):box(x+a,2,front+.83,.38,3.08,.38,milk)
  box(x+4.65,2.7,front+1,.09,5.4,.09,dark)
  for j in range(2):box(x+5.56,5.1-j*.53,front+1,1.8,.53,.06,['E43430','FFFFFF'][j])
 box(x,3.99,front+.95,5.8,1,.2,milk);box(x,3.99,front+1.07,5.6,.85,.08,dark)
 text(x,3.99,front+1.14,.56,name,milk)
 flush(name+' exterior',.027)
box(0,-.22,0,150,.4,130,'91BD57')
for z in [-5,9]:
 box(0,.01,z,58,.08,10,'C6B88F')
 for i in range(-26,27):box(i,.066,z+4.65,.96,.09,.63,'F0DCB7')
for z in [2,16]:
 box(0,0,z,90,.05,4,'525E68')
 for i in range(-22,23):box(i*2,.036,z,1.1,.02,.105,milk)
 for k in [-1,1]:box(0,.033,z+k*1.76,90,.02,.075,milk)
for x in range(-31,32,2):
 for z in [-10,4.38]:
  if abs(x)<5 and z>0:continue
  box(x,.5,z,1.98,.78,.21,'E8CE99');box(x,.97,z,2,.18,.32,wood)
for i in range(480):
 x=rng.uniform(-32,32);z=rng.uniform(-23,26)
 if -10<z<18:continue
 box(x,.02,z,.22,.06,.22,rng.choice(['EFD45A','689F37','B3D856']))
flush('Arunika')
for k,args in enumerate([(-11,-5,'WARUNG IBU','FAC56C','CE4930'),(0,-5,'RUMAH','FFE3A0','C95331'),(11,-5,'CETAK RANI','8FD6C4',teal),(-8,8,'PT ARUNIKA','E9A656','374E69'),(8,8,'BALAI KOTA','FFF2CF','A3382B')]):house(*args,k)
for z in [-15,-11.7,21,25]:
 for x in range(-32,33,4):tree(x+rng.random(),z,rng.uniform(.9,1.65))
for x in [-21,-16.7,-5.5,5.5,16.7,21]:
 for z in [-6,-3]:tree(x,z,rng.uniform(.78,1.13))
for x in [-17,-14,14,17]:
 for z in [7,10]:tree(x,z,1)
for x in [-17,-5,5,17]:
 for z in [-.42,13.5]:
  box(x,1.84,z,.115,3.65,.115,dark);box(x,3.67,z+.49,.13,.15,1.08,dark);box(x,3.6,z+1,.46,.2,.9,gold)
for i in range(26):
 x=rng.uniform(-3,3);z=rng.uniform(6,11)
 ball(x,.47,z,.72,.56,.75,rng.choice([green,'7AB638','56A63C']))
for x in [-2,2]:tree(x,10,.65)
flush('Canopy')
for x,z in [(-2.36,-.71),(13.1,-.45),(-10.5,12.65)]:
 for k in [-1,1]:
  ball(x+k*.66,.4,z,.36,.36,.15,dark);ball(x+k*.66,.4,z,.21,.21,.17,'AAC4C7')
 box(x,.68,z,1.65,.38,.46,orange);box(x-.23,.95,z,1.18,.18,.45,dark);box(x+.63,1,z,.25,.71,.36,orange);box(x+.65,1.32,z,.11,.13,.77,dark);box(x+.81,1.15,z,.09,.19,.25,milk)
flush('Scooters',.04)
def export(name):
 bpy.ops.export_scene.gltf(filepath=root+'/game/assets/'+name+'.glb',export_apply=True,export_format='GLB',use_selection=True)
bpy.ops.object.select_all(action='SELECT');export('town');bpy.ops.object.select_all(action='DESELECT')
def piece(name,x,y,z):
 o=flush(name,.035);o.location=(x,-z,y);o.select_set(True)
box(0,.22,0,.66,.66,.4,'197AAB');box(0,.37,-.24,.49,.54,.22,'C4762E');box(0,.13,-.24,.46,.15,.23,gold)
box(0,.44,.21,.14,.18,.04,milk);piece('Torso',0,.65,0)
skin='EEA66C'
box(0,.31,0,.69,.66,.61,skin);box(0,.6,-.04,.76,.26,.7,dark);box(0,.69,0,.8,.23,.73,'D6332B');box(0,.58,.32,.81,.1,.53,'FC523A')
for k in [-1,1]:box(.164*k,.31,.31,.078,.128,.04,dark)
box(0,.15,.31,.14,.036,.025,wood);piece('Head',0,1.16,0)
for k,side in [(-1,'L'),(1,'R')]:
 box(0,-.16,0,.19,.34,.32,'186D9E');box(0,-.42,0,.18,.23,.24,skin);piece('Arm'+side,.408*k,1.15,0)
 box(0,-.26,0,.265,.53,.33,dark);box(0,-.55,.05,.28,.17,.45,milk);piece('Leg'+side,.167*k,.67,0)
export('hero')
for o in bpy.context.selected_objects:o.location.y-=1.5
bpy.ops.wm.save_as_mainfile(filepath=root+'/blender/Arunika.blend',compress=True)
