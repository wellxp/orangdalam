extends Node
# Contributors do not have the licensed models. alat/siapkan.gd collects them
# from the released game into one local file, and this lends them to the project.
# Does nothing in the released game or when the models are in the project.

const PACK="res://aset.pck"

func _init():
	if not OS.has_feature("editor") or ResourceLoader.exists("res://assets/district/Fleet.glb"): return
	if FileAccess.file_exists(PACK): ProjectSettings.load_resource_pack(ProjectSettings.globalize_path(PACK),false)
	else: push_error("Model 3D belum ada. Ikuti langkah di CONTRIBUTING.md.")
