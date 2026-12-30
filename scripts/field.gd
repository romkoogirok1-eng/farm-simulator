extends Spatial
const N = 12
const S = 3.0
const CROPS = [["Pshenytsya", 210, Color(0.72, 0.6, 0.27)], ["Yachmin", 190, Color(0.68, 0.64, 0.35)],
	["Ripak", 430, Color(0.75, 0.7, 0.1)], ["Kukurudza", 200, Color(0.35, 0.5, 0.18)],
	["Sonyashnyk", 390, Color(0.8, 0.55, 0.08)], ["Soya", 420, Color(0.45, 0.45, 0.2)]]
const SOIL = [Color(0.5, 0.42, 0.22), Color(0.2, 0.12, 0.07), Color(0.33, 0.22, 0.12), Color(0.27, 0.19, 0.1)]
var state = []
var crop = []
var growth = []
var ground_mesh
var plants_mesh
var timer = 0.0
var dirty = false

func _ready():
	var m = SpatialMaterial.new()
	m.vertex_color_use_as_albedo = true
	ground_mesh = MeshInstance.new()
	ground_mesh.material_override = m
	add_child(ground_mesh)
	plants_mesh = MeshInstance.new()
	plants_mesh.material_override = m
	add_child(plants_mesh)
	for i in N * N:
		state.append(0)
		crop.append(0)
		growth.append(0.0)
	if randf() < 0.45:
		var c = randi() % CROPS.size()
		for i in N * N:
			state[i] = 3
			crop[i] = c
			growth[i] = 1.0
	_rebuild()

func cell_pos(i):
	return Vector3((i % N) * S + S / 2, 0, (i / N) * S + S / 2)

func cell_at(p):
	var l = p - translation
	if l.x < 0 or l.z < 0 or l.x >= N * S or l.z >= N * S:
		return -1
	return int(l.z / S) * N + int(l.x / S)

func refresh(i):
	dirty = true

func _rebuild():
	var st_g = SurfaceTool.new()
	st_g.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_p = SurfaceTool.new()
	st_p.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hs = S * 0.5
	var green = Color(0.2, 0.42, 0.12)
	for i in N * N:
		var c = cell_pos(i)
		var sc = SOIL[state[i]]
		st_g.add_color(sc)
		st_g.add_normal(Vector3.UP)
		st_g.add_vertex(c + Vector3(-hs, 0.02, -hs))
		st_g.add_color(sc)
		st_g.add_normal(Vector3.UP)
		st_g.add_vertex(c + Vector3(hs, 0.02, -hs))
		st_g.add_color(sc)
		st_g.add_normal(Vector3.UP)
		st_g.add_vertex(c + Vector3(hs, 0.02, hs))
		st_g.add_color(sc)
		st_g.add_normal(Vector3.UP)
		st_g.add_vertex(c + Vector3(-hs, 0.02, -hs))
		st_g.add_color(sc)
		st_g.add_normal(Vector3.UP)
		st_g.add_vertex(c + Vector3(hs, 0.02, hs))
		st_g.add_color(sc)
		st_g.add_normal(Vector3.UP)
		st_g.add_vertex(c + Vector3(-hs, 0.02, hs))
		if state[i] == 3:
			var h = 0.25 + 1.05 * growth[i]
			var pc = CROPS[crop[i]][2] if growth[i] >= 1.0 else green
			for off in [-0.9, 0.0, 0.9]:
				st_p.add_color(pc)
				st_p.add_normal(Vector3.FORWARD)
				st_p.add_vertex(c + Vector3(-1.35, 0.02, off))
				st_p.add_color(pc)
				st_p.add_normal(Vector3.FORWARD)
				st_p.add_vertex(c + Vector3(0.0, h, off))
				st_p.add_color(pc)
				st_p.add_normal(Vector3.FORWARD)
				st_p.add_vertex(c + Vector3(1.35, 0.02, off))
				st_p.add_color(pc)
				st_p.add_normal(Vector3.BACK)
				st_p.add_vertex(c + Vector3(1.35, 0.02, off))
				st_p.add_color(pc)
				st_p.add_normal(Vector3.BACK)
				st_p.add_vertex(c + Vector3(0.0, h, off))
				st_p.add_color(pc)
				st_p.add_normal(Vector3.BACK)
				st_p.add_vertex(c + Vector3(-1.35, 0.02, off))
	ground_mesh.mesh = st_g.commit()
	plants_mesh.mesh = st_p.commit()
	dirty = false

func _process(delta):
	timer += delta
	if timer >= 2.0:
		for i in N * N:
			if state[i] == 3 and growth[i] < 1.0:
				growth[i] = min(1.0, growth[i] + timer / 180.0)
				dirty = true
		timer = 0.0
	if dirty:
		_rebuild()
