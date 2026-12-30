extends Reference
# Побудова моделей із простих форм

static func mat(c):
	var m = SpatialMaterial.new()
	m.albedo_color = c
	m.roughness = 0.8
	return m

static func part(parent, mesh, c, pos):
	var n = MeshInstance.new()
	n.mesh = mesh
	n.material_override = mat(c)
	n.translation = pos
	parent.add_child(n)
	return n

static func box(parent, size, c, pos):
	var m = CubeMesh.new()
	m.size = size
	return part(parent, m, c, pos)

static func wheel(parent, r, w, pos):
	var pivot = Spatial.new()
	pivot.translation = pos
	parent.add_child(pivot)
	for d in [[r, w, Color(0.06, 0.06, 0.06)], [r * 0.55, w + 0.04, Color(0.75, 0.65, 0.2)]]:
		var m = CylinderMesh.new()
		m.top_radius = d[0]
		m.bottom_radius = d[0]
		m.height = d[1]
		m.radial_segments = 14
		part(pivot, m, d[2], Vector3.ZERO).rotation.z = PI / 2
	box(pivot, Vector3(w + 0.06, r, 0.12), Color(0.2, 0.2, 0.2), Vector3.ZERO)
	return pivot

static func solid(parent, size, c, pos):
	var body = StaticBody.new()
	body.translation = pos
	parent.add_child(body)
	box(body, size, c, Vector3.ZERO)
	var col = CollisionShape.new()
	var s = BoxShape.new()
	s.extents = size / 2
	col.shape = s
	body.add_child(col)
