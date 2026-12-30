extends KinematicBody
const B = preload("res://scripts/build.gd")
var kind = "tractor"
var title = "Трактор"
var speed = 0.0
var max_speed = 12.0
var accel = 4.0
var fuel = 100.0
var active = false
var tool_node = null
var bunker = 0.0
var crop = 0
var wheels = []
var front = []
var engine
var spin = 0.0

func setup(k):
	kind = k
	var green = Color(0.12, 0.33, 0.1)
	var red = Color(0.5, 0.07, 0.05)
	var glass = Color(0.25, 0.4, 0.5)
	var big = k == "combine"
	if big:
		title = "Комбайн"
		max_speed = 8.0
		accel = 2.5
		B.box(self, Vector3(2.8, 1.8, 4.6), red, Vector3(0, 2.0, 0.4))
		B.box(self, Vector3(6, 0.6, 1.0), Color(0.7, 0.55, 0.1), Vector3(0, 0.8, -3.2))
		B.box(self, Vector3(0.4, 0.4, 3.2), red, Vector3(-1.9, 3.1, 0.8))
	else:
		B.box(self, Vector3(1.2, 0.9, 2.0), green, Vector3(0, 1.3, -0.9))
		B.box(self, Vector3(1.6, 0.5, 1.6), green, Vector3(0, 1.1, 0.8))
		B.box(self, Vector3(0.12, 1.1, 0.12), Color.black, Vector3(0.45, 2.2, -0.8))
	var cz = -1.4 if big else 0.7
	B.box(self, Vector3(1.6, 1.3, 1.4), glass, Vector3(0, 3.4 if big else 2.2, cz))
	B.box(self, Vector3(1.8, 0.15, 1.6), red if big else green, Vector3(0, 4.15 if big else 2.95, cz))
	for x in [-1.0, 1.0]:
		var f = B.wheel(self, 1.1 if big else 0.55, 0.6 if big else 0.35, Vector3(x * (1.7 if big else 0.95), 1.1 if big else 0.55, -1.4))
		var r = B.wheel(self, 0.7 if big else 1.0, 0.55, Vector3(x * (1.6 if big else 1.15), 0.7 if big else 1.0, 2.0 if big else 0.9))
		wheels += [f, r]
		front.append(r if big else f)
	var col = CollisionShape.new()
	var s = BoxShape.new()
	s.extents = Vector3(1.4, 0.8, 2.3)
	col.shape = s
	col.translation.y = 1.4
	add_child(col)
	engine = AudioStreamPlayer3D.new()
	engine.stream = _engine_sound()
	add_child(engine)
	engine.play()

func _engine_sound():
	var data = PoolByteArray()
	for i in 2206:
		var t = i / 22050.0
		data.append(int(45 * sin(TAU * 50 * t) + 25 * sin(TAU * 110 * t) + rand_range(-8, 8)) & 255)
	var a = AudioStreamSample.new()
	a.format = AudioStreamSample.FORMAT_8_BITS
	a.mix_rate = 22050
	a.data = data
	a.loop_mode = AudioStreamSample.LOOP_FORWARD
	a.loop_end = 2206
	return a

func drive(delta):
	var gas = 0.0
	var steer = 0.0
	if active and fuel > 0:
		gas = float(Input.is_key_pressed(KEY_W)) - float(Input.is_key_pressed(KEY_S))
	if active:
		steer = float(Input.is_key_pressed(KEY_A)) - float(Input.is_key_pressed(KEY_D))
	var target = gas * (max_speed if gas > 0 else max_speed * 0.4)
	var rate = accel if gas != 0 else 3.0
	if active and Input.is_key_pressed(KEY_SPACE):
		target = 0.0
		rate = 12.0
	speed = move_toward(speed, target, rate * delta)
	var turn = steer * clamp(speed / 5.0, -1, 1) * 1.1
	rotate_y(turn * delta)
	var v = move_and_slide(-global_transform.basis.z * speed, Vector3.UP)
	translation.y = 0
	if v.length() < abs(speed) * 0.3:
		speed *= 0.5
	spin = wrapf(spin - speed * delta, -PI, PI)
	var angle = steer * 0.45 * (-1 if kind == "combine" else 1)
	for w in wheels:
		w.rotation = Vector3(spin, angle if w in front else 0.0, 0)
	fuel = max(0, fuel - abs(gas) * delta * 0.25)
	engine.pitch_scale = 0.8 + abs(speed) / max_speed + abs(gas) * 0.2
	engine.unit_db = 0 if active else -30
