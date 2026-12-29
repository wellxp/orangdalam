"""Build the scooter everybody in Arunika rides, in metres, front towards -Y.
Run from the project root: blender -b --python blender/motor.py
Objects: Body, WheelFront, WheelRear, Box (courier) and Helmet.
"""
from pathlib import Path
from math import sin,cos,pi,copysign
import bpy,bmesh
from mathutils import Vector,Matrix

out=Path.cwd()/'game/assets/district/Scooter.glb'
bpy.ops.wm.read_factory_settings(use_empty=True)
MATS={}
def mat(name,color,rough,metal=0,glow=0):
    m=bpy.data.materials.new(name); m.use_nodes=True
    b=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
    b.inputs['Base Color'].default_value=(*color,1); b.inputs['Roughness'].default_value=rough; b.inputs['Metallic'].default_value=metal
    if glow:
        b.inputs['Emission Color'].default_value=(*color,1); b.inputs['Emission Strength'].default_value=glow
    MATS[name]=m
mat('Paint',(.8,.8,.8),.28)
mat('Trim',(.022,.024,.028),.62)
mat('Seat',(.012,.012,.014),.85)
mat('Metal',(.42,.44,.46),.38,.7)
mat('Glass',(1,.93,.74),.15,0,.6)
mat('RearLights',(.55,.018,.008),.3)
mat('Plate',(.86,.86,.84),.6)
mat('Rubber',(.012,.012,.013),.9)
mat('Mirror',(.45,.55,.62),.1,.6)

class Part:
    def __init__(s,name): s.bm=bmesh.new(); s.name=name; s.used=[]
    def slot(s,key):
        if key not in s.used: s.used.append(key)
        return s.used.index(key)
    def loft(s,rings,key,sides=14,power=2.6,cap=True,smooth=True):
        """rings: (centre xyz, half width, half height, tilt) ; the ring stands in the XZ plane, tilted about X."""
        rows=[]
        for c,w,h,tilt in rings:
            row=[]
            for i in range(sides):
                a=2*pi*i/sides
                x=copysign(abs(cos(a))**(2/power),cos(a))*w; z=copysign(abs(sin(a))**(2/power),sin(a))*h
                row.append(s.bm.verts.new(Vector(c)+Vector((x,-sin(tilt)*z,cos(tilt)*z))))
            rows.append(row)
        k=s.slot(key)
        for a,b in zip(rows,rows[1:]):
            for i in range(sides):
                f=s.bm.faces.new((a[i],a[(i+1)%sides],b[(i+1)%sides],b[i])); f.material_index=k; f.smooth=smooth
        if cap:
            for row in (rows[0],rows[-1]):
                f=s.bm.faces.new(row); f.material_index=k
    def tube(s,points,r,key,sides=8):
        pts=[Vector(p) for p in points]; rows=[]
        for i,p in enumerate(pts):
            d=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized()
            u=d.orthogonal().normalized(); v=d.cross(u)
            rows.append([s.bm.verts.new(p+(u*cos(2*pi*j/sides)+v*sin(2*pi*j/sides))*(r[i] if isinstance(r,list) else r)) for j in range(sides)])
        k=s.slot(key)
        for a,b in zip(rows,rows[1:]):
            for i in range(sides):
                f=s.bm.faces.new((a[i],a[(i+1)%sides],b[(i+1)%sides],b[i])); f.material_index=k; f.smooth=True
        for row in (rows[0],rows[-1]): s.bm.faces.new(row).material_index=k
    def box(s,c,size,key,tilt=0,bevel=.012):
        m=Matrix.Translation(c)@Matrix.Rotation(tilt,4,'X')@Matrix.Diagonal((*size,1))
        g=bmesh.ops.create_cube(s.bm,size=1,matrix=m)
        fs={f for v in g['verts'] for f in v.link_faces}; k=s.slot(key)
        for f in fs: f.material_index=k
        if bevel: 
            r=bmesh.ops.bevel(s.bm,geom=list({e for f in fs for e in f.edges}),offset=bevel,segments=2,affect='EDGES')
            for f in r['faces']: f.material_index=k
    def ring(s,profile,key,sides=22):
        """Turn (radius, x) pairs around the X axis."""
        k=s.slot(key); rows=[]
        for i in range(sides):
            a=2*pi*i/sides
            rows.append([s.bm.verts.new((x,cos(a)*r,sin(a)*r)) for r,x in profile])
        n=len(profile)
        for i in range(sides):
            for j in range(n):
                f=s.bm.faces.new((rows[i][j],rows[(i+1)%sides][j],rows[(i+1)%sides][(j+1)%n],rows[i][(j+1)%n])); f.material_index=k; f.smooth=True
    def done(s,at=(0,0,0)):
        bmesh.ops.recalc_face_normals(s.bm,faces=s.bm.faces)
        me=bpy.data.meshes.new(s.name); s.bm.to_mesh(me); s.bm.free()
        for key in s.used: me.materials.append(MATS[key])
        o=bpy.data.objects.new(s.name,me); o.location=at; bpy.context.collection.objects.link(o); return o

FRONT=-.70; REAR=.58; R=.285
def wheel(name,y):
    p=Part(name)
    p.ring([(R,-.02),(R,.02),(R-.018,.046),(R-.06,.05),(R-.075,.03),(R-.075,-.03),(R-.06,-.05),(R-.018,-.046)],'Rubber')
    p.ring([(R-.07,-.034),(R-.07,.034),(R-.1,.03),(R-.1,-.03)],'Metal')
    p.ring([(.05,-.045),(.05,.045),(.012,.045),(.012,-.045)],'Metal',12)
    for i in range(5):
        a=2*pi*i/5
        for lean in (-.16,.16):
            p.tube([(0,cos(a)*.04,sin(a)*.04),(0,cos(a+lean)*(R-.085),sin(a+lean)*(R-.085))],.012,'Metal',6)
    p.ring([(.1,.05),(.1,.056),(.055,.056),(.055,.05)],'Metal',16)
    return p.done((0,y,R))
wheel('WheelFront',FRONT); wheel('WheelRear',REAR)

b=Part('Body')
# Tail: narrow at the back, wide under the seat, down to the footboard.
b.loft([((0,.90,.76),.045,.035,0),((0,.80,.725),.105,.075,0),((0,.62,.68),.135,.115,0),((0,.40,.62),.15,.15,0),((0,.20,.56),.145,.17,0),((0,.08,.50),.12,.17,0)],'Paint')
# Dark lower half with the engine.
b.loft([((0,.60,.50),.075,.06,0),((0,.38,.44),.10,.11,0),((0,.16,.38),.11,.11,0)],'Trim')
# Seat: a step for the passenger.
b.loft([((0,.84,.825),.075,.025,0),((0,.70,.835),.125,.04,0),((0,.50,.825),.14,.045,0),((0,.38,.79),.145,.045,0),((0,.20,.77),.13,.045,0),((0,.05,.745),.075,.035,0)],'Seat')
b.tube([(-.10,.70,.80),(-.105,.88,.83),(0,.96,.835),(.105,.88,.83),(.10,.70,.80)],.013,'Metal')
# Footboard and the spine under it.
b.box((0,-.13,.315),(.34,.46,.05),'Trim')
b.box((0,-.13,.27),(.26,.44,.06),'Paint',0,.02)
for x in (-.11,0,.11): b.box((x,-.13,.343),(.05,.38,.008),'Seat',0,0)
# Leg shield: leans back towards the rider, with a dark inside.
b.loft([((0,-.36,.30),.15,.045,1.2),((0,-.42,.46),.18,.05,1.25),((0,-.44,.64),.185,.055,1.3),((0,-.43,.80),.15,.055,1.35),((0,-.41,.90),.10,.045,1.4)],'Paint',16,3)
b.loft([((0,-.375,.36),.13,.03,1.2),((0,-.385,.62),.15,.03,1.3),((0,-.375,.84),.10,.03,1.35)],'Trim',14,3)
# Nose with the turn signals, pointing down to the wheel.
b.loft([((0,-.44,.80),.115,.07,0),((0,-.52,.74),.115,.085,0),((0,-.60,.67),.085,.065,0),((0,-.655,.62),.035,.025,0)],'Paint')
for x in (-1,1): b.loft([((x*.112,-.485,.755),.012,.03,0),((x*.108,-.55,.72),.014,.032,0),((x*.08,-.605,.685),.01,.014,0)],'Glass',8)
# Head: cowl, lamp, dial, bar with grips, levers and mirrors.
b.loft([((0,-.33,.985),.11,.045,0),((0,-.41,1.0),.135,.07,0),((0,-.49,.985),.12,.07,0),((0,-.54,.965),.085,.05,0)],'Paint')
b.loft([((0,-.525,.965),.088,.045,0),((0,-.56,.955),.07,.034,0)],'Glass',12)
b.box((0,-.355,1.045),(.13,.09,.02),'Trim',.35)
for x in (-1,1):
    b.tube([(x*.10,-.40,1.0),(x*.21,-.36,1.02),(x*.36,-.30,1.015)],[.018,.016,.016],'Trim')
    b.tube([(x*.235,-.35,1.02),(x*.365,-.298,1.015)],.024,'Seat',10)
    b.tube([(x*.20,-.405,1.015),(x*.34,-.365,1.01)],.007,'Metal',6)
    b.tube([(x*.19,-.38,1.02),(x*.25,-.40,1.13),(x*.285,-.39,1.19)],.007,'Trim',6)
    b.loft([((x*.29,-.405,1.21),.055,.034,0),((x*.29,-.38,1.21),.058,.036,0)],'Trim',12)
    b.loft([((x*.29,-.379,1.21),.048,.028,0),((x*.29,-.375,1.21),.047,.027,0)],'Mirror',12)
# Fork and front mudguard.
for x in (-1,1): b.tube([(x*.075,-.53,.62),(x*.078,-.645,.36),(x*.07,FRONT,R)],.017,'Metal')
def guard(y,z0,r,w,a0,a1,key,n=8):
    k=b.slot(key); rows=[]
    for i in range(n+1):
        a=a0+(a1-a0)*i/n
        rows.append([b.bm.verts.new((x*w,y+cos(a)*(r-d),z0+sin(a)*(r-d))) for x,d in ((-1,.035),(-.8,.004),(0,0),(.8,.004),(1,.035),(.8,.02),(-.8,.02))])
    for p,q in zip(rows,rows[1:]):
        for i in range(7):
            f=b.bm.faces.new((p[i],p[(i+1)%7],q[(i+1)%7],q[i])); f.material_index=k; f.smooth=True
    for row in (rows[0],rows[-1]): b.bm.faces.new(row).material_index=k
guard(FRONT,R,R+.05,.072,.12*pi,.93*pi,'Paint')
guard(REAR,R,R+.055,.075,.10*pi,.62*pi,'Trim')
# Swing arm with gearbox on the left, muffler with its shield on the right.
b.loft([((-.115,.12,.33),.035,.075,0),((-.12,.35,.31),.04,.08,0),((-.115,.62,.29),.032,.06,0)],'Metal',12,3)
b.tube([(.10,.10,.24),(.115,.28,.22),(.13,.42,.27)],.02,'Metal')
b.tube([(.135,.36,.265),(.14,.46,.285),(.145,.78,.36),(.145,.84,.375)],[.03,.055,.052,.03],'Trim',12)
b.box((.192,.62,.33),(.02,.24,.075),'Metal',.22)
b.tube([(-.10,.60,.32),(-.105,.70,.62)],.022,'Metal')
# Tail lamp, plate and its bracket.
b.loft([((0,.845,.735),.09,.032,0),((0,.905,.745),.06,.022,0)],'RearLights',12)
b.box((0,.85,.60),(.06,.03,.2),'Trim',.35)
b.box((0,.905,.535),(.2,.012,.10),'Plate',.35,0)
b.box((0,FRONT-.0+.03,.775),(.17,.01,.07),'Plate',-.35,0) if False else None
# Side stand.
b.tube([(-.09,.06,.26),(-.15,.14,.05)],.011,'Metal',6)
b.done()

c=Part('Box')
c.box((0,.74,1.07),(.46,.42,.40),'Paint',0,.03)
c.box((0,.74,1.275),(.48,.44,.05),'Trim',0,.02)
c.box((0,.74,.865),(.36,.36,.03),'Metal',0,0)
c.done()

h=Part('Helmet')
h.loft([((0,0,-.10),.112,.128,pi/2),((0,.004,-.04),.128,.146,pi/2),((0,.006,.03),.13,.148,pi/2),((0,.008,.09),.108,.124,pi/2),((0,.01,.13),.06,.07,pi/2),((0,.01,.142),.012,.014,pi/2)],'Paint',16,2.1)
h.loft([((0,-.105,-.03),.10,.05,0),((0,-.152,-.028),.075,.044,0)],'Trim',14,2.8)
h.done()
bpy.ops.export_scene.gltf(filepath=str(out),export_animations=False,export_apply=True)
print('SEGITIGA',sum(len(p.vertices)-2 for o in bpy.data.objects for p in o.data.polygons))
