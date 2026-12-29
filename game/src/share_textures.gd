@tool
extends EditorScenePostImport

# Only share byte-identical imported resources. Each GLB and extracted PNG
# remains editable independently. Reimport the GLB after changing textures.
const SHARED={
	"Building_Medium_2_001": "Building_Small_1",
	"Prop_Planter_Single": "Building_Small_1",
	"Prop_Bollard": "Building_Small_1",
	"Prop_ManholeCover": "Prop_ACUnit"
}

func _post_import(scene:Node) -> Object:
	var stem=get_source_file().get_file().get_basename()
	var checked={}
	for instance in scene.find_children("*","MeshInstance3D",true,false):
		var mesh:Mesh=instance.mesh
		for i in mesh.get_surface_count():
			var material=mesh.surface_get_material(i)
			if not material is BaseMaterial3D: continue
			for slot in BaseMaterial3D.TEXTURE_MAX:
				var texture=material.get_texture(slot)
				if not texture: continue
				var path=texture.resource_path
				if not checked.has(path):
					checked[path]=texture
					var candidate=path.replace("/"+stem+"_T_","/"+SHARED[stem]+"_T_")
					if candidate==path or not FileAccess.file_exists(candidate+".import"): continue
					var a=ConfigFile.new()
					var b=ConfigFile.new()
					if a.load(path+".import")!=OK or b.load(candidate+".import")!=OK: continue
					var first=FileAccess.get_sha256(a.get_value("remap","path",""))
					if first!="" and first==FileAccess.get_sha256(b.get_value("remap","path","")):
						var shared=load(candidate)
						if shared: checked[path]=shared
				if checked[path]!=texture: material.set_texture(slot,checked[path])
	return scene
