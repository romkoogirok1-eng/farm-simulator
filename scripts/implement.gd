extends Spatial
const B = preload("res://scripts/build.gd")
var kind = "cultivator"
var title = ""
var owner_v = null
var lowered = false
var on = false
var load_t = 0.0
var crop = 0
var body

func setup(k):
	kind = k
	title = {"plow": "Плуг", "cultivator": "Культиватор", "seeder": "Сівалка", "trailer": "Причіп"}[k]
	body = Spatial.new()
	add_child(body)
	var dark = Color(0.12, 0.12, 0.14)
	B.box(body, Vector3(0.15, 0.15, 1.8), dark, Vector3(0, 0.8, -0.9))
	if k == "trailer":
		B.box(body, Vector3(2.4, 1.3, 3.6), Color(0.1, 0.25, 0.4), Vector3(0, 1.5, 1.8))
		for x in [-1.3, 1.3]:
			B.wheel(body, 0.65, 0.4, Vector3(x, 0.65, 2.2))
		return
	var c = {"plow": Color(0.1, 0.2, 0.5), "cultivator": Color(0.6, 0.15, 0.05), "seeder": Color(0.15, 0.4, 0.15)}[k]
	B.box(body, Vector3(6, 0.2, 0.5), c, Vector3(0, 0.8, 0.2))
	for i in 9:
		B.box(body, Vector3(0.12, 0.7, 0.35), dark, Vector3(-2.8 + i * 0.7, 0.4, 0.4)).rotation.x = 0.35
	if k == "seeder":
		B.box(body, Vector3(5, 0.8, 0.9), c, Vector3(0, 1.3, 0.2))
		load_t = 100.0

func follow(delta):
	if owner_v:
		var hitch = owner_v.global_transform.xform(Vector3(0, 0, 2.2))
		if kind == "trailer":
			var axle = global_transform.xform(Vector3(0, 0, 2.2))
			var dir = axle - hitch
			dir.y = 0
			dir = dir.normalized()
			look_at_from_position(hitch, hitch - dir, Vector3.UP)
		else:
			global_transform = Transform(owner_v.global_transform.basis, hitch + owner_v.global_transform.basis.z * 1.2)
	if kind != "trailer":
		body.translation.y = lerp(body.translation.y, 0.0 if lowered or not owner_v else 0.7, delta * 5)
