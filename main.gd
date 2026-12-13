extends Node3D

var player: CharacterBody3D
var cam: Camera3D
var sun: DirectionalLight3D
var info: Label
var stick: ColorRect
var knob: ColorRect
var buttons = {}
var move_id = -1
var look_id = -1
var move_start = Vector2.ZERO
var move_vec = Vector2.ZERO
var wood = 0
var stone = 0
var hp = 100.0
var food = 100.0
var hatchet = false
var time = 0.0

func _ready():
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.55, 0.7, 0.85)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.6, 0.6, 0.65)
	env.ambient_light_energy = 0.6
	var we = WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	add_child(sun)
	box(Vector3(0, -0.5, 0), Vector3(120, 1, 120), Color(0.32, 0.45, 0.2), "")
	for i in 90:
		spawn("tree")
	for i in 40:
		spawn("stone")
	for i in 30:
		spawn("berry")
	player = CharacterBody3D.new()
	var shape = CollisionShape3D.new()
	var capsule = CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 1.8
	shape.shape = capsule
	player.add_child(shape)
	player.position = Vector3(0, 1, 0)
	cam = Camera3D.new()
	cam.position.y = 0.7
	player.add_child(cam)
	add_child(player)
	make_ui()

func box(pos, size, color, kind):
	var body = StaticBody3D.new()
	body.position = pos
	var mesh = MeshInstance3D.new()
	var bm = BoxMesh.new()
	bm.size = size
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	bm.material = mat
	mesh.mesh = bm
	body.add_child(mesh)
	var cs = CollisionShape3D.new()
	var bs = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	body.add_child(cs)
	body.set_meta("kind", kind)
	body.set_meta("hits", 5)
	add_child(body)
	return body

func spawn(kind):
	var p = Vector3(randf_range(-55, 55), 0, randf_range(-55, 55))
	if p.length() < 5:
		p.x += 10
	if kind == "tree":
		var trunk = box(p + Vector3(0, 2, 0), Vector3(0.6, 4, 0.6), Color(0.4, 0.27, 0.15), kind)
		var leaves = MeshInstance3D.new()
		var cone = CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 1.8
		cone.height = 3.5
		cone.radial_segments = 8
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(0.13, 0.32, 0.14)
		cone.material = mat
		leaves.mesh = cone
		leaves.position.y = 2.8
		trunk.add_child(leaves)
	elif kind == "stone":
		box(p + Vector3(0, 0.6, 0), Vector3(1.4, 1.2, 1.4), Color(0.5, 0.5, 0.52), kind)
	else:
		box(p + Vector3(0, 0.4, 0), Vector3(0.8, 0.8, 0.8), Color(0.75, 0.15, 0.25), kind)

func make_ui():
	var ui = CanvasLayer.new()
	add_child(ui)
	info = Label.new()
	info.position = Vector2(30, 20)
	info.add_theme_font_size_override("font_size", 30)
	ui.add_child(info)
	var cross = ColorRect.new()
	cross.set_anchors_preset(Control.PRESET_CENTER)
	cross.position = Vector2(-3, -3)
	cross.size = Vector2(6, 6)
	ui.add_child(cross)
	stick = panel(ui, Control.PRESET_BOTTOM_LEFT, Vector2(60, -260), Vector2(200, 200), "")
	knob = panel(stick, Control.PRESET_TOP_LEFT, Vector2(60, 60), Vector2(80, 80), "")
	buttons["hit"] = panel(ui, Control.PRESET_BOTTOM_RIGHT, Vector2(-240, -240), Vector2(180, 180), "БИТЬ")
	buttons["wall"] = panel(ui, Control.PRESET_BOTTOM_RIGHT, Vector2(-450, -160), Vector2(180, 100), "СТЕНА\n20 дерева")
	buttons["craft"] = panel(ui, Control.PRESET_TOP_RIGHT, Vector2(-240, 30), Vector2(200, 100), "ТОПОР\n30д + 10к")

func panel(parent, preset, offset, size, text):
	var r = ColorRect.new()
	r.color = Color(0, 0, 0, 0.35)
	parent.add_child(r)
	r.set_anchors_preset(preset)
	r.position += offset
	r.size = size
	var l = Label.new()
	l.text = text
	l.size = size
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 26)
	r.add_child(l)
	return r

func _input(e):
	if e is InputEventScreenTouch:
		if e.pressed:
			for b in buttons:
				if buttons[b].get_global_rect().has_point(e.position):
					press(b)
					return
			if e.position.x < get_viewport().get_visible_rect().size.x * 0.4:
				move_id = e.index
				move_start = e.position
			else:
				look_id = e.index
		else:
			if e.index == move_id:
				move_id = -1
				move_vec = Vector2.ZERO
				knob.position = Vector2(60, 60)
			if e.index == look_id:
				look_id = -1
	elif e is InputEventScreenDrag:
		if e.index == move_id:
			move_vec = ((e.position - move_start) / 100.0).limit_length(1.0)
			knob.position = Vector2(60, 60) + move_vec * 60
		elif e.index == look_id:
			player.rotate_y(-e.relative.x * 0.005)
			cam.rotation.x = clamp(cam.rotation.x - e.relative.y * 0.005, -1.4, 1.4)

func press(b):
	if b == "craft" and not hatchet and wood >= 30 and stone >= 10:
		wood -= 30
		stone -= 10
		hatchet = true
	elif b == "wall" and wood >= 20:
		wood -= 20
		var dir = -player.global_transform.basis.z
		var wall = box(player.position + dir * 3, Vector3(3, 3, 0.3), Color(0.55, 0.38, 0.2), "wall")
		wall.position.y = 1.5
		wall.rotation.y = snapped(player.rotation.y, PI / 2)
	elif b == "hit":
		hit()

func hit():
	var from = cam.global_position
	var to = from - cam.global_transform.basis.z * 3.5
	var q = PhysicsRayQueryParameters3D.create(from, to, 0xFFFFFFFF, [player.get_rid()])
	var res = get_world_3d().direct_space_state.intersect_ray(q)
	if res.is_empty():
		return
	var t = res.collider
	var kind = t.get_meta("kind")
	if kind == "":
		return
	var power = 2 if hatchet else 1
	if kind == "tree":
		wood += 5 * power
	elif kind == "stone":
		stone += 3 * power
	elif kind == "berry":
		food = min(100.0, food + 25)
		t.set_meta("hits", 1)
	var left = t.get_meta("hits") - 1
	t.set_meta("hits", left)
	if left <= 0:
		t.queue_free()
		if kind != "wall":
			spawn(kind)

func _physics_process(delta):
	var dir = player.global_transform.basis * Vector3(move_vec.x, 0, move_vec.y)
	player.velocity.x = dir.x * 6
	player.velocity.z = dir.z * 6
	player.velocity.y = 0.0 if player.is_on_floor() else player.velocity.y - 20 * delta
	player.move_and_slide()
	time += delta
	sun.light_energy = clamp(0.6 + sin(time / 60.0) * 0.7, 0.1, 1.2)
	food = max(0.0, food - delta * 0.4)
	if food <= 0:
		hp -= delta * 3
	if hp <= 0:
		hp = 100
		food = 100
		wood = 0
		stone = 0
		hatchet = false
		player.position = Vector3(0, 1, 0)
	info.text = "HP %d   Еда %d\nДерево %d   Камень %d%s" % [hp, food, wood, stone, "\nТопор есть" if hatchet else ""]
