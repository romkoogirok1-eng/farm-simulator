extends Spatial
const N = 12
const S = 3.0
const CROPS = [["Пшениця", 210, Color(0.72, 0.6, 0.27)], ["Ячмінь", 190, Color(0.68, 0.64, 0.35)],
	["Ріпак", 430, Color(0.75, 0.7, 0.1)], ["Кукурудза", 200, Color(0.35, 0.5, 0.18)],
	["Соняшник", 390, Color(0.8, 0.55, 0.08)], ["Соя", 420, Color(0.45, 0.45, 0.2)]]
const SOIL = [Color(0.5, 0.42, 0.22), Color(0.2, 0.12, 0.07), Color(0.33, 0.22, 0.12), Color(0.27, 0.19, 0.1)]
var state = []
var crop = []
var growth = []
var ground
var plants
var timer = 0.0

func _ready():
	var tile = CubeMesh.new()
	tile.size = Vector3(S, 0.05, S)
	ground = _multi(tile)
	var stalk = PrismMesh.new()
	stalk.size = Vector3(2.4, 1.2, 0.7)
	plants = _multi(stalk)
	for i in N * N:
		state.append(0)
		crop.append(0)
		growth.append(0.0)
	# частина полів уже дозріла
	if randf() < 0.4:
		var c = randi() % CROPS.size()
		for i in N * N:
			state[i] = 3
			crop[i] = c
			growth[i] = 1.0
	for i in N * N:
		refresh(i)

func _multi(mesh):
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.color_format = MultiMesh.COLOR_8BIT
	mm.mesh = mesh
	mm.instance_count = N * N
	var m = SpatialMaterial.new()
	m.vertex_color_use_as_albedo = true
	var n = MultiMeshInstance.new()
	n.multimesh = mm
	n.material_override = m
	add_child(n)
	return mm

func cell_pos(i):
	return Vector3((i % N) * S + S / 2, 0, (i / N) * S + S / 2)

func cell_at(p):
	var l = p - translation
	if l.x < 0 or l.z < 0 or l.x >= N * S or l.z >= N * S:
		return -1
	return int(l.z / S) * N + int(l.x / S)

func refresh(i):
	ground.set_instance_transform(i, Transform(Basis(), cell_pos(i)))
	ground.set_instance_color(i, SOIL[state[i]])
	var h = 0.15 + 0.85 * growth[i] if state[i] == 3 else 0.0
	var b = Basis().scaled(Vector3(1, h, 1) if h > 0 else Vector3.ZERO)
	plants.set_instance_transform(i, Transform(b, cell_pos(i) + Vector3(0, 0.6 * h, 0)))
	var green = Color(0.2, 0.42, 0.12)
	plants.set_instance_color(i, CROPS[crop[i]][2] if growth[i] >= 1.0 else green)

func _process(delta):
	timer += delta
	if timer < 2.0:
		return
	for i in N * N:
		if state[i] == 3 and growth[i] < 1.0:
			growth[i] = min(1.0, growth[i] + timer / 180.0)
			refresh(i)
	timer = 0.0
