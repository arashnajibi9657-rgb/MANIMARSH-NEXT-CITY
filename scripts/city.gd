extends Node3D

const GRID := 5
const BLOCK := 90.0
const ROAD := 18.0

var building_materials: Array[Material] = []

func _ready():
	create_materials()
	create_ground()
	create_city()
	create_park()

func material(color: Color, roughness := 0.85) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	return m

func create_materials():
	for c in [
		Color("#777d87"), Color("#a5a9ae"),
		Color("#596b7c"), Color("#b5a28b"),
		Color("#747b70"), Color("#8b7771")
	]:
		building_materials.append(material(c))

func add_box(parent: Node3D, size: Vector3, pos: Vector3,
		mat: Material, collision := false):
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	mesh_instance.material_override = mat
	parent.add_child(mesh_instance)

	if collision:
		var body := StaticBody3D.new()
		body.position = pos
		var shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = size
		shape.shape = box_shape
		body.add_child(shape)
		parent.add_child(body)

func create_ground():
	add_box(self, Vector3(1100, 1, 1100),
		Vector3(0, -0.6, 0), material(Color("#52664b")))

func create_city():
	var road_mat := material(Color("#292d33"))
	var sidewalk_mat := material(Color("#777777"))
	var window_mat := material(Color("#b8d9e8"), 0.3)

	for i in range(-GRID, GRID + 1):
		var p := float(i) * BLOCK

		add_box(self, Vector3(ROAD, 0.12, 1000),
			Vector3(p, 0.02, 0), road_mat)
		add_box(self, Vector3(1000, 0.12, ROAD),
			Vector3(0, 0.02, p), road_mat)

	for x in range(-GRID, GRID):
		for z in range(-GRID, GRID):
			var cx := (float(x) + 0.5) * BLOCK
			var cz := (float(z) + 0.5) * BLOCK

			if abs(cx) < 70 and abs(cz) < 70:
				continue

			var width := randf_range(24, 43)
			var depth := randf_range(24, 43)
			var height := randf_range(18, 75)
			var pos := Vector3(cx, height / 2.0, cz)
			var mat := building_materials[randi() % building_materials.size()]

			add_box(self, Vector3(width, height, depth),
				pos, mat, true)

			add_box(self, Vector3(width + 0.4, 0.5, depth + 0.4),
				Vector3(cx, height + 0.25, cz), sidewalk_mat)

			for floor in range(1, int(height / 5.0)):
				add_box(self, Vector3(width * 0.65, 1.0, 0.15),
					Vector3(cx, floor * 5.0, cz - depth / 2.0 - 0.08),
					window_mat)

func create_park():
	var grass := material(Color("#367b43"))
	var path := material(Color("#c5b99c"))
	add_box(self, Vector3(62, 0.2, 62),
		Vector3(0, 0.15, 0), grass)
	add_box(self, Vector3(7, 0.25, 62),
		Vector3(0, 0.3, 0), path)
	add_box(self, Vector3(62, 0.25, 7),
		Vector3(0, 0.32, 0), path)

	for i in range(12):
		var x := randf_range(-26, 26)
		var z := randf_range(-26, 26)
		add_box(self, Vector3(2, 7, 2),
			Vector3(x, 3.5, z), material(Color("#68482e")))
		add_box(self, Vector3(7, 6, 7),
			Vector3(x, 9, z), material(Color("#246b35")))
