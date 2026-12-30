extends Spatial
const B = preload("res://scripts/build.gd")
const Field = preload("res://scripts/field.gd")
const Vehicle = preload("res://scripts/vehicle.gd")
const Implement = preload("res://scripts/implement.gd")
const SELL = Vector3(-40, 0, 130)
const FUEL = Vector3(40, 0, 130)
var fields = []
var vehicles = []
var tools = []
var current = 0
var money = 10000.0
var cab = false
var cam
var sun
var hud
var day = 0.3
var msg = ""

func _ready():
	randomize()
	_world()
	for d in [["tractor", Vector3(0, 0, 115)], ["combine", Vector3(12, 0, 118)]]:
		var v = Vehicle.new()
		add_child(v)
		v.setup(d[0])
		v.translation = d[1]
		vehicles.append(v)
	var x = -18
	for k in ["cultivator", "plow", "seeder", "trailer"]:
		var t = Implement.new()
		add_child(t)
		t.setup(k)
		t.translation = Vector3(x, 0, 142)
		tools.append(t)
		x += 8
	vehicles[0].active = true
	cam = Camera.new()
	cam.far = 550
	add_child(cam)
	cam.current = true
	hud = Label.new()
	hud.rect_position = Vector2(16, 12)
	var layer = CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)

func _world():
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.53, 0.75, 0.92)
	env.ambient_light_color = Color(0.75, 0.78, 0.85)
	env.ambient_light_energy = 0.8
	env.fog_enabled = true
	env.fog_color = Color(0.53, 0.75, 0.92)
	env.fog_depth_begin = 180
	env.fog_depth_end = 520
	var we = WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight.new()
	sun.shadow_enabled = false
	add_child(sun)
	B.box(self, Vector3(600, 0.1, 600), Color(0.2, 0.33, 0.12), Vector3(0, -0.1, 0))
	for i in 5:
		var p = -102 + i * 48
		B.box(self, Vector3(8, 0.04, 200), Color(0.35, 0.28, 0.18), Vector3(p, -0.03, -6))
		B.box(self, Vector3(200, 0.04, 8), Color(0.35, 0.28, 0.18), Vector3(-6, -0.025, p))
	B.box(self, Vector3(240, 0.05, 10), Color(0.12, 0.12, 0.13), Vector3(0, -0.02, 130))
	for i in 16:
		var f = Field.new()
		f.translation = Vector3(-96 + (i % 4) * 48, 0, -96 + (i / 4) * 48)
		add_child(f)
		fields.append(f)
	B.solid(self, Vector3(14, 6, 10), Color(0.4, 0.42, 0.45), Vector3(28, 3, 158))
	B.solid(self, Vector3(8, 14, 8), Color(0.6, 0.6, 0.62), Vector3(SELL.x, 7, 145))
	B.solid(self, Vector3(3, 2.5, 2), Color(0.6, 0.1, 0.08), Vector3(FUEL.x, 1.25, 141))
	for i in 8:
		var p = Vector3(-110 + i * 30, 2, 185)
		B.solid(self, Vector3(8, 4, 7), Color(0.72, 0.68, 0.58), p)
		var roof = PrismMesh.new()
		roof.size = Vector3(9, 3, 8)
		B.part(self, roof, Color(0.4, 0.15, 0.1), p + Vector3(0, 3.5, 0))
	var cone = CylinderMesh.new()
	cone.top_radius = 0
	cone.bottom_radius = 2.5
	cone.height = 7
	cone.radial_segments = 8
	for i in 180:
		var a = randf() * TAU
		var r = rand_range(200, 280)
		B.part(self, cone, Color(0.08, rand_range(0.18, 0.28), 0.08), Vector3(cos(a) * r, 3.5, sin(a) * r))
	B.box(self, Vector3(60, 0.06, 40), Color(0.1, 0.25, 0.38), Vector3(150, -0.01, 40))

func cur():
	return vehicles[current]

func trailer_near(pos, dist):
	for t in tools:
		if t.kind == "trailer" and t.global_transform.xform(Vector3(0, 0, 1.8)).distance_to(pos) < dist:
			return t
	return null

func _unhandled_key_input(e):
	if not e.pressed or e.echo:
		return
	var v = cur()
	var t = v.tool_node
	match e.scancode:
		KEY_E:
			v.active = false
			current = (current + 1) % vehicles.size()
			cur().active = true
		KEY_C: cab = not cab
		KEY_R:
			if t:
				t.owner_v = null
				t.lowered = false
				t.on = false
				v.tool_node = null
			elif v.kind == "tractor":
				var hitch = v.global_transform.xform(Vector3(0, 0, 2.5))
				for o in tools:
					if o.global_transform.origin.distance_to(hitch) < 6:
						o.owner_v = v
						v.tool_node = o
						break
		KEY_X:
			if t: t.lowered = not t.lowered
		KEY_V:
			if v.kind == "combine": v.set_meta("on", not v.get_meta("on") if v.has_meta("on") else true)
			elif t: t.on = not t.on
		KEY_K:
			if t and t.kind == "seeder": t.crop = (t.crop + 1) % Field.CROPS.size()
		KEY_F: _service(v)
		KEY_T: _unload(v)
		KEY_F5: _save()
		KEY_F9: _load()

func _service(v):
	var p = v.global_transform.origin
	if p.distance_to(FUEL) < 14:
		var cost = (100 - v.fuel) * 3
		if money >= cost:
			money -= cost
			v.fuel = 100.0
			msg = "Zapravleno za %d" % cost
	elif v.tool_node and v.tool_node.kind == "seeder" and p.distance_to(Vector3(28, 0, 150)) < 20 and money >= 500:
		money -= 500
		v.tool_node.load_t = 100.0
		msg = "Nasinnya zavantazheno (-500)"

func _unload(v):
	if v.kind == "combine":
		var tr = trailer_near(v.global_transform.origin, 9)
		if tr and v.bunker > 0 and (tr.load_t == 0 or tr.crop == v.crop):
			var amount = min(v.bunker, 20 - tr.load_t)
			tr.crop = v.crop
			tr.load_t += amount
			v.bunker -= amount
			msg = "Vyvantazheno %.1f t" % amount
	elif v.tool_node and v.tool_node.kind == "trailer" and v.global_transform.origin.distance_to(SELL) < 16:
		var tr = v.tool_node
		var gain = tr.load_t * Field.CROPS[tr.crop][1]
		money += gain
		tr.load_t = 0.0
		msg = "Prodano na %d" % gain

func _work(t):
	for i in 9:
		var p = t.global_transform.xform(Vector3(-2.8 + i * 0.7, 0, 0.3))
		for f in fields:
			var c = f.cell_at(p)
			if c < 0:
				continue
			var s = f.state[c]
			if t.kind == "plow" and s != 1 and s != 3:
				f.state[c] = 1
			elif t.kind == "cultivator" and s < 2:
				f.state[c] = 2
			elif t.kind == "seeder" and s == 2 and t.load_t > 0:
				f.state[c] = 3
				f.crop[c] = t.crop
				f.growth[c] = 0.0
				t.load_t = max(0, t.load_t - 0.2)
			else:
				continue
			f.refresh(c)

func _harvest(v):
	for i in 9:
		var p = v.global_transform.xform(Vector3(-2.8 + i * 0.7, 0, -3.2))
		for f in fields:
			var c = f.cell_at(p)
			if c >= 0 and f.state[c] == 3 and f.growth[c] >= 1 and v.bunker < 12 and (v.bunker == 0 or v.crop == f.crop[c]):
				v.crop = f.crop[c]
				v.bunker = min(12, v.bunker + 0.08)
				f.state[c] = 0
				f.refresh(c)

func _physics_process(delta):
	for v in vehicles:
		v.drive(delta)
	for t in tools:
		t.follow(delta)
		if t.owner_v and t.lowered and t.on and abs(t.owner_v.speed) > 0.5:
			_work(t)
	var combine = vehicles[1]
	if combine.has_meta("on") and combine.get_meta("on") and abs(combine.speed) > 0.5:
		_harvest(combine)

func _process(delta):
	var v = cur()
	var xf = v.global_transform
	if cab:
		var h = 3.7 if v.kind == "combine" else 2.5
		var z = -2.2 if v.kind == "combine" else 0.1
		cam.global_transform = Transform(xf.basis, xf.xform(Vector3(0, h, z)))
	else:
		var want = xf.xform(Vector3(0, 7, 13))
		cam.translation = cam.translation.linear_interpolate(want, min(1, delta * 4))
		cam.look_at(xf.origin + Vector3(0, 2, 0), Vector3.UP)
	day = fmod(day + delta / 600.0, 1.0)
	sun.rotation = Vector3(-PI * clamp(sin(day * PI), 0.08, 1) * 0.45, day * TAU, 0)
	sun.light_energy = clamp(sin(day * PI) * 1.2, 0.1, 1.0)
	_hud(v)

func _hud(v):
	var vname = "Kombayn" if v.kind == "combine" else "Traktor"
	var s = "%s | %d km/h | RPM %d | Gear %s | Fuel %d%% | Money %d\n" % [vname, abs(v.speed) * 3.6,
		800 + abs(v.speed) / v.max_speed * 1500, "R" if v.speed < -0.1 else str(int(abs(v.speed) / v.max_speed * 4) + 1), v.fuel, money]
	if v.kind == "combine":
		s += "Bunker %.1f/12 t %s | Zhatka %s\n" % [v.bunker, Field.CROPS[v.crop][0], "ON" if v.has_meta("on") and v.get_meta("on") else "off"]
	elif v.tool_node:
		var t = v.tool_node
		s += "%s | down: %s | on: %s | load %.1f %s\n" % [t.kind.capitalize(), t.lowered, t.on, t.load_t, Field.CROPS[t.crop][0]]
	var p = v.global_transform.origin
	s += "Pos %d,%d | Elevator -40,130 | Zapravka 40,130 | Nasinnya 28,150\n" % [p.x, p.z]
	s += "WASD, Space, C camera, E tekhnika, R zchepka, X opustyty, V uvimknuty, K kultura,\nF zapravka/nasinnya, T vyvantazhyty/prodaty, F5 save, F9 load\n" + msg
	hud.text = s

func _save():
	var d = {"money": money, "vehicles": [], "tools": [], "fields": []}
	for v in vehicles:
		d.vehicles.append([var2str(v.transform), v.fuel, v.bunker, v.crop])
	for t in tools:
		d.tools.append([var2str(t.transform), t.load_t, t.crop, vehicles.find(t.owner_v)])
	for f in fields:
		d.fields.append([f.state, f.crop, f.growth])
	var file = File.new()
	file.open("user://save.json", File.WRITE)
	file.store_string(to_json(d))
	file.close()
	msg = "Gru zberezheno"

func _load():
	var file = File.new()
	if file.open("user://save.json", File.READ) != OK:
		return
	var d = parse_json(file.get_as_text())
	file.close()
	money = d.money
	for i in vehicles.size():
		var v = vehicles[i]
		v.transform = str2var(d.vehicles[i][0])
		v.fuel = d.vehicles[i][1]
		v.bunker = d.vehicles[i][2]
		v.crop = int(d.vehicles[i][3])
		v.speed = 0.0
		v.tool_node = null
	for i in tools.size():
		var t = tools[i]
		var a = d.tools[i]
		t.transform = str2var(a[0])
		t.load_t = a[1]
		t.crop = int(a[2])
		t.owner_v = null
		if int(a[3]) >= 0:
			t.owner_v = vehicles[int(a[3])]
			t.owner_v.tool_node = t
	for i in fields.size():
		var f = fields[i]
		for c in f.state.size():
			f.state[c] = int(d.fields[i][0][c])
			f.crop[c] = int(d.fields[i][1][c])
			f.growth[c] = d.fields[i][2][c]
			f.refresh(c)
	msg = "Gru zavantazheno"
