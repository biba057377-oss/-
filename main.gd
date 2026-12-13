extends Node3D

const SAVE = "user://save.cfg"
const RECIPES = {
	"hatchet": ["Топор", {"wood": 30, "stone": 10}],
	"pick": ["Кирка", {"wood": 30, "stone": 15}],
	"pistol": ["Пистолет", {"wood": 20, "stone": 30}],
	"rifle": ["Автомат", {"wood": 60, "stone": 60}],
	"ammo": ["Патроны x20", {"stone": 10}],
	"med": ["Бинт", {"berries": 3}],
}
const NAMES = {"wood": "дер.", "stone": "кам.", "berries": "ягод"}
const GUNS = {"pistol": [34, 0.35, 12, 0.03], "rifle": [25, 0.11, 30, 0.015]}

var res = {"wood": 0, "stone": 0, "berries": 0, "ammo": 0}
var own = {"hand": true}
var mag = {"pistol": 0, "rifle": 0}
var walls = []
var hp = 100.0
var food = 100.0
var water = 100.0
var held = "hand"
var cooldown = 0.0
var reloading = 0.0
var player
var cam
var view
var ui
var hud
var menu
var bag
var info
var msg
var knob
var shot
var buttons = {}
var wolves = []
var cache = {}
var fire_id = -1
var move_id = -1
var look_id = -1
var move_start = Vector2.ZERO
var move_vec = Vector2.ZERO
var save_timer = 0.0

func _ready():
	Engine.max_fps = 60
	get_viewport().scaling_3d_scale = 0.8
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.55, 0.7, 0.85)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.65, 0.65, 0.7)
	env.fog_enabled = true
	env.fog_light_color = env.background_color
	env.fog_density = 0.012
	var we = WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	add_child(sun)
	solid(Vector3(0, -0.5, 0), Vector3(120, 1, 120), "", Color(0.32, 0.45, 0.2))
	solid(Vector3(30, -0.45, 30), Vector3(18, 1, 18), "water", Color(0.15, 0.4, 0.65))
	for i in 80:
		spawn("tree")
	for i in 35:
		spawn("stone")
	for i in 25:
		spawn("berry")
	player = CharacterBody3D.new()
	var cs = CollisionShape3D.new()
	cs.shape = CapsuleShape3D.new()
	cs.shape.radius = 0.4
	cs.shape.height = 1.8
	player.add_child(cs)
	player.position = Vector3(0, 1, 0)
	cam = Camera3D.new()
	cam.position.y = 0.7
	cam.far = 90
	player.add_child(cam)
	view = Node3D.new()
	cam.add_child(view)
	add_child(player)
	for i in 4:
		spawn_wolf()
	shot = AudioStreamPlayer.new()
	shot.stream = make_shot()
	add_child(shot)
	load_game()
	make_ui()
	equip(held)
	show_screen(menu)

func part(parent, pos, size, color, round = false):
	var key = str(size, color, round)
	if not cache.has(key):
		var m
		if round:
			m = CylinderMesh.new()
			m.top_radius = size.x
			m.bottom_radius = size.y
			m.height = size.z
			m.radial_segments = 8
			m.rings = 1
		else:
			m = BoxMesh.new()
			m.size = size
		var mat = StandardMaterial3D.new()
		mat.albedo_color = color
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
		m.material = mat
		cache[key] = m
	var mi = MeshInstance3D.new()
	mi.mesh = cache[key]
	mi.position = pos
	mi.visibility_range_end = 70.0
	if size == Vector3(120, 1, 120):
		mi.visibility_range_end = 0.0
	parent.add_child(mi)
	return mi

func body_at(pos, size, kind, life):
	var b = StaticBody3D.new()
	b.position = pos
	var cs = CollisionShape3D.new()
	cs.shape = BoxShape3D.new()
	cs.shape.size = size
	b.add_child(cs)
	b.set_meta("kind", kind)
	b.set_meta("life", life)
	add_child(b)
	return b

func solid(pos, size, kind, color, life = 5):
	var b = body_at(pos, size, kind, life)
	part(b, Vector3.ZERO, size, color)
	return b

func spawn(kind):
	var p = Vector3(randf_range(-55, 55), 0, randf_range(-55, 55))
	if p.length() < 6 or p.distance_to(Vector3(30, 0, 30)) < 13:
		p = Vector3(-p.x - 8, 0, -p.z - 8)
	if kind == "tree":
		var t = body_at(p + Vector3(0, 2, 0), Vector3(0.6, 4, 0.6), kind, 5)
		part(t, Vector3.ZERO, Vector3(0.2, 0.35, 4), Color(0.4, 0.27, 0.15), true)
		part(t, Vector3(0, 2, 0), Vector3(0.0, 1.8, 2.6), Color(0.13, 0.32, 0.14), true)
		part(t, Vector3(0, 3.3, 0), Vector3(0.0, 1.3, 2.2), Color(0.17, 0.38, 0.17), true)
	elif kind == "stone":
		var s = body_at(p + Vector3(0, 0.6, 0), Vector3(1.4, 1.2, 1.4), kind, 5)
		part(s, Vector3.ZERO, Vector3(0.5, 0.95, 1.2), Color(0.5, 0.5, 0.52), true)
	else:
		var bush = body_at(p + Vector3(0, 0.4, 0), Vector3(0.8, 0.8, 0.8), kind, 1)
		part(bush, Vector3.ZERO, Vector3(0.3, 0.45, 0.6), Color(0.2, 0.45, 0.18), true)
		for i in 3:
			part(bush, Vector3(i * 0.2 - 0.2, 0.35, 0.1), Vector3(0.12, 0.12, 0.12), Color(0.8, 0.1, 0.2))

func spawn_wolf():
	var a = randf() * TAU
	var w = body_at(Vector3(cos(a), 0, sin(a)) * randf_range(30, 50) + Vector3(0, 0.6, 0), Vector3(0.7, 1.0, 1.4), "wolf", 100)
	var fur = Color(0.33, 0.3, 0.28)
	part(w, Vector3(0, 0, 0.1), Vector3(0.5, 0.5, 1.1), fur)
	part(w, Vector3(0, 0.3, -0.6), Vector3(0.38, 0.38, 0.4), fur)
	part(w, Vector3(0, 0.22, -0.9), Vector3(0.2, 0.18, 0.25), Color(0.15, 0.13, 0.12))
	for x in [-0.18, 0.18]:
		for z in [-0.3, 0.5]:
			part(w, Vector3(x, -0.4, z), Vector3(0.13, 0.4, 0.13), fur)
	wolves.append(w)

func make_shot():
	var data = PackedByteArray()
	for i in 3000:
		data.append(int(randf_range(-110, 110) * pow(1.0 - i / 3000.0, 3)) & 255)
	var s = AudioStreamWAV.new()
	s.data = data
	s.mix_rate = 22050
	return s

func equip(item):
	held = item
	reloading = 0.0
	for c in view.get_children():
		c.queue_free()
	var g = Node3D.new()
	g.position = Vector3(0.28, -0.28, -0.55)
	view.add_child(g)
	var metal = Color(0.18, 0.19, 0.2)
	var wood = Color(0.45, 0.26, 0.12)
	var skin = Color(0.75, 0.56, 0.42)
	part(g, Vector3(0, -0.12, 0.18), Vector3(0.09, 0.09, 0.3), skin)
	if item == "rifle":
		part(g, Vector3(0, 0, 0), Vector3(0.07, 0.11, 0.4), metal)
		part(g, Vector3(0, -0.04, 0.3), Vector3(0.06, 0.1, 0.24), wood)
		part(g, Vector3(0, -0.01, -0.28), Vector3(0.075, 0.08, 0.18), wood)
		part(g, Vector3(0, 0.02, -0.5), Vector3(0.018, 0.018, 0.34), metal, true).rotation.x = PI / 2
		part(g, Vector3(0, -0.15, -0.08), Vector3(0.05, 0.2, 0.09), metal).rotation.x = -0.35
		part(g, Vector3(0, -0.11, 0.12), Vector3(0.05, 0.13, 0.06), wood).rotation.x = 0.3
		part(g, Vector3(0, 0.08, -0.62), Vector3(0.015, 0.07, 0.015), metal)
		part(g, Vector3(0, 0.075, 0.1), Vector3(0.05, 0.04, 0.03), metal)
	elif item == "pistol":
		part(g, Vector3(0, 0.02, -0.05), Vector3(0.06, 0.08, 0.28), metal)
		part(g, Vector3(0, -0.09, 0.05), Vector3(0.055, 0.17, 0.08), wood).rotation.x = 0.25
		part(g, Vector3(0, 0.07, -0.17), Vector3(0.012, 0.025, 0.015), metal)
	elif item == "hatchet" or item == "pick":
		part(g, Vector3(0, 0.08, 0), Vector3(0.045, 0.55, 0.045), wood)
		var head = Vector3(0.05, 0.16, 0.2) if item == "hatchet" else Vector3(0.06, 0.06, 0.45)
		part(g, Vector3(0, 0.32, -0.05), head, Color(0.55, 0.56, 0.58))
		g.rotation.x = -0.3

func box_style(color, radius):
	var s = StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(radius)
	s.set_border_width_all(3)
	s.border_color = Color(1, 1, 1, 0.35)
	return s

func label(parent, text, pos, size, font = 26):
	var l = Label.new()
	l.text = text
	l.position = pos
	l.size = size
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font)
	parent.add_child(l)
	return l

func button(parent, id, text, anchor, offset, size, color = Color(0.1, 0.1, 0.1, 0.55), radius = 16):
	var p = Panel.new()
	p.add_theme_stylebox_override("panel", box_style(color, radius))
	parent.add_child(p)
	p.anchor_left = anchor.x
	p.anchor_right = anchor.x
	p.anchor_top = anchor.y
	p.anchor_bottom = anchor.y
	p.offset_left = offset.x
	p.offset_top = offset.y
	p.offset_right = offset.x + size.x
	p.offset_bottom = offset.y + size.y
	label(p, text, Vector2.ZERO, size)
	buttons[id] = p
	return p

func screen(dim):
	var c = ColorRect.new()
	c.color = Color(0.06, 0.05, 0.04, dim)
	ui.add_child(c)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c

func make_ui():
	ui = CanvasLayer.new()
	add_child(ui)
	hud = screen(0.0)
	info = label(hud, "", Vector2(24, 16), Vector2(420, 150), 28)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	msg = label(hud, "", Vector2(440, 90), Vector2(400, 40))
	var cross = label(hud, "+", Vector2.ZERO, Vector2.ZERO, 32)
	cross.set_anchors_preset(Control.PRESET_CENTER)
	cross.position -= Vector2(9, 22)
	var stick = button(hud, "stick", "", Vector2(0, 1), Vector2(60, -270), Vector2(220, 220), Color(0, 0, 0, 0.25), 110)
	buttons.erase("stick")
	knob = Panel.new()
	knob.add_theme_stylebox_override("panel", box_style(Color(1, 1, 1, 0.4), 45))
	knob.size = Vector2(90, 90)
	knob.position = Vector2(65, 65)
	stick.add_child(knob)
	button(hud, "fire", "БИТЬ", Vector2(1, 1), Vector2(-220, -250), Vector2(170, 170), Color(0.7, 0.25, 0.1, 0.7), 85)
	button(hud, "jump", "ПРЫЖОК", Vector2(1, 1), Vector2(-390, -150), Vector2(130, 130), Color(0.1, 0.1, 0.1, 0.55), 65)
	button(hud, "reload", "ЗАРЯД", Vector2(1, 1), Vector2(-390, -300), Vector2(120, 120), Color(0.1, 0.1, 0.1, 0.55), 60)
	button(hud, "swap", "СМЕНА", Vector2(1, 1), Vector2(-190, -390), Vector2(120, 120), Color(0.1, 0.1, 0.1, 0.55), 60)
	button(hud, "bag", "РЮКЗАК", Vector2(1, 0), Vector2(-200, 20), Vector2(170, 80))
	button(hud, "menu", "МЕНЮ", Vector2(1, 0), Vector2(-390, 20), Vector2(170, 80))
	button(hud, "wall", "СТЕНА 20 дер.", Vector2(0.5, 1), Vector2(-230, -100), Vector2(220, 80))
	button(hud, "use", "ЕСТЬ / БИНТ", Vector2(0.5, 1), Vector2(10, -100), Vector2(220, 80))
	menu = screen(0.75)
	var title = label(menu, "РЖАВЧИНА", Vector2.ZERO, Vector2.ZERO, 80)
	title.anchor_right = 1
	title.offset_top = 80
	title.offset_bottom = 200
	button(menu, "play", "ИГРАТЬ", Vector2(0.5, 0), Vector2(-180, 260), Vector2(360, 100), Color(0.65, 0.25, 0.1))
	button(menu, "new", "НОВАЯ ИГРА", Vector2(0.5, 0), Vector2(-180, 390), Vector2(360, 100))
	button(menu, "exit", "ВЫХОД", Vector2(0.5, 0), Vector2(-180, 520), Vector2(360, 100))
	bag = screen(0.85)
	label(bag, "КРАФТ", Vector2(40, 20), Vector2(300, 70), 44)
	var i = 0
	for id in RECIPES:
		var cost = ""
		for r in RECIPES[id][1]:
			cost += "%d %s  " % [RECIPES[id][1][r], NAMES[r]]
		button(bag, "make_" + id, RECIPES[id][0] + "\n" + cost, Vector2(0.5, 0), Vector2(-420 + (i % 2) * 430, 130 + (i / 2) * 150), Vector2(410, 130))
		i += 1
	button(bag, "close", "ЗАКРЫТЬ", Vector2(1, 0), Vector2(-230, 20), Vector2(200, 80))

func show_screen(s):
	for c in [hud, menu, bag]:
		c.visible = c == s
	move_id = -1
	look_id = -1
	fire_id = -1
	move_vec = Vector2.ZERO
	knob.position = Vector2(65, 65)

func say(text):
	msg.text = text

func _input(e):
	if e is InputEventScreenTouch:
		if e.pressed:
			for id in buttons:
				var b = buttons[id]
				if b.is_visible_in_tree() and b.get_global_rect().has_point(e.position):
					b.modulate = Color(1.6, 1.6, 1.6)
					create_tween().tween_property(b, "modulate", Color.WHITE, 0.2)
					if id == "fire":
						fire_id = e.index
						look_id = e.index
					press(id)
					return
			if not hud.visible:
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
				knob.position = Vector2(65, 65)
			if e.index == look_id:
				look_id = -1
			if e.index == fire_id:
				fire_id = -1
	elif e is InputEventScreenDrag:
		if e.index == move_id:
			move_vec = ((e.position - move_start) / 100.0).limit_length(1.0)
			knob.position = Vector2(65, 65) + move_vec * 65
		elif e.index == look_id:
			player.rotate_y(-e.relative.x * 0.005)
			cam.rotation.x = clamp(cam.rotation.x - e.relative.y * 0.005, -1.4, 1.4)

func press(id):
	say("")
	if id == "play":
		show_screen(hud)
	elif id == "new":
		DirAccess.remove_absolute(SAVE)
		get_tree().reload_current_scene()
	elif id == "exit":
		save_game()
		get_tree().quit()
	elif id == "menu":
		save_game()
		show_screen(menu)
	elif id == "bag":
		show_screen(bag)
	elif id == "close":
		show_screen(hud)
	elif id.begins_with("make_"):
		craft(id.substr(5))
	elif id == "fire":
		attack()
	elif id == "jump" and player.is_on_floor():
		player.velocity.y = 7
	elif id == "reload" and GUNS.has(held) and res.ammo > 0 and mag[held] < GUNS[held][2]:
		reloading = 1.5
	elif id == "swap":
		var list = own.keys()
		equip(list[(list.find(held) + 1) % list.size()])
	elif id == "wall":
		if res.wood < 20:
			say("Нужно 20 дерева")
			return
		res.wood -= 20
		var p = player.position - player.global_transform.basis.z * 3
		walls.append([Vector3(p.x, 1.5, p.z), snapped(player.rotation.y, PI / 2)])
		add_wall(walls[-1])
	elif id == "use":
		if res.berries > 0 and food < 90:
			res.berries -= 1
			food = min(100.0, food + 20)
		elif own.has("med") and hp < 100:
			own.erase("med")
			hp = min(100.0, hp + 50)
			if held == "med":
				equip("hand")
		else:
			say("Нечего использовать")

func craft(id):
	if id != "ammo" and own.has(id):
		say("Уже есть")
		bag_note("Уже есть")
		return
	var cost = RECIPES[id][1]
	for r in cost:
		if res[r] < cost[r]:
			bag_note("Не хватает ресурсов")
			return
	for r in cost:
		res[r] -= cost[r]
	if id == "ammo":
		res.ammo += 20
	else:
		own[id] = true
	bag_note("Готово: " + RECIPES[id][0])
	save_game()

func bag_note(text):
	var l = bag.get_node_or_null("note")
	if l == null:
		l = label(bag, "", Vector2(340, 30), Vector2(600, 60))
		l.name = "note"
	l.text = text

func add_wall(w):
	var b = solid(w[0], Vector3(3, 3, 0.3), "wall", Color(0.55, 0.38, 0.2), 10)
	b.rotation.y = w[1]
	b.set_meta("data", w)

func attack():
	if cooldown > 0 or reloading > 0:
		return
	var gun = GUNS.get(held)
	var reach = 3.5
	var spread = 0.0
	cooldown = 0.45
	if gun:
		if mag[held] <= 0:
			press("reload")
			if reloading <= 0:
				say("Нет патронов")
			return
		mag[held] -= 1
		cooldown = gun[1]
		reach = 80.0
		spread = gun[3]
		shot.play()
		cam.rotation.x = min(1.4, cam.rotation.x + 0.012)
		view.position.z = 0.08
	else:
		view.rotation.x = -0.6
	var from = cam.global_position
	var b = cam.global_transform.basis
	var dir = (-b.z + b.x * randf_range(-spread, spread) + b.y * randf_range(-spread, spread)).normalized()
	var q = PhysicsRayQueryParameters3D.create(from, from + dir * reach, 0xFFFFFFFF, [player.get_rid()])
	var hit = get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty() or hit.collider.is_queued_for_deletion():
		return
	var t = hit.collider
	var kind = t.get_meta("kind")
	if kind == "wolf":
		var life = t.get_meta("life") - (gun[0] if gun else (30 if held != "hand" else 15))
		t.set_meta("life", life)
		say("Волк: %d" % max(life, 0))
		if life <= 0:
			wolves.erase(t)
			t.queue_free()
			res.berries += 3
			say("Добыто мясо +3 еды")
			spawn_wolf()
		return
	if kind == "water":
		water = 100.0
		say("Ты напился")
		return
	if gun or kind == "":
		return
	if kind == "tree":
		res.wood += 12 if held == "hatchet" else 4
	elif kind == "stone":
		res.stone += 9 if held == "pick" else 3
	elif kind == "berry":
		res.berries += 2
	var left = t.get_meta("life") - 1
	t.set_meta("life", left)
	if left <= 0:
		t.queue_free()
		if kind == "wall":
			walls.erase(t.get_meta("data"))
		else:
			spawn(kind)

func _physics_process(delta):
	if not hud.visible:
		return
	cooldown -= delta
	view.position.z = lerp(view.position.z, 0.0, delta * 12)
	view.rotation.x = lerp(view.rotation.x, 0.6 if reloading > 0 else 0.0, delta * 10)
	if reloading > 0:
		reloading -= delta
		if reloading <= 0:
			var n = min(GUNS[held][2] - mag[held], res.ammo)
			mag[held] += n
			res.ammo -= n
	if fire_id >= 0 and (held == "rifle" or held in ["hand", "hatchet", "pick"]):
		attack()
	var dir = player.global_transform.basis * Vector3(move_vec.x, 0, move_vec.y)
	player.velocity.x = dir.x * 6
	player.velocity.z = dir.z * 6
	player.velocity.y -= 20 * delta
	player.move_and_slide()
	for w in wolves:
		var to = player.position - w.position
		to.y = 0
		var d = to.length()
		if d < 18 and d > 1.3:
			w.position += to / d * 3.5 * delta
			w.rotation.y = atan2(-to.x, -to.z)
		elif d <= 1.3:
			hp -= 12 * delta
	food = max(0.0, food - delta * 0.3)
	water = max(0.0, water - delta * 0.4)
	if food <= 0 or water <= 0:
		hp -= delta * 2
	if hp <= 0:
		hp = 100.0
		food = 100.0
		water = 100.0
		player.position = Vector3(0, 1, 0)
		say("Ты погиб и возродился")
	save_timer += delta
	if save_timer > 15:
		save_timer = 0.0
		save_game()
	var names = {"hand": "Руки", "hatchet": "Топор", "pick": "Кирка", "pistol": "Пистолет", "rifle": "Автомат", "med": "Бинт"}
	var ammo = "  %d/%d" % [mag[held], res.ammo] if GUNS.has(held) else ""
	info.text = "HP %d  Еда %d  Вода %d\nДерево %d  Камень %d  Ягоды %d\n%s%s" % [hp, food, water, res.wood, res.stone, res.berries, names[held], ammo]
	buttons.fire.get_child(0).text = "ОГОНЬ" if GUNS.has(held) else "БИТЬ"

func save_game():
	var c = ConfigFile.new()
	for k in ["res", "own", "mag", "walls", "hp", "food", "water", "held"]:
		c.set_value("s", k, get(k))
	c.save(SAVE)

func load_game():
	var c = ConfigFile.new()
	if c.load(SAVE) != OK:
		return
	for k in ["res", "own", "mag", "walls", "hp", "food", "water", "held"]:
		set(k, c.get_value("s", k, get(k)))
	for w in walls:
		add_wall(w)

func _notification(what):
	if what == NOTIFICATION_APPLICATION_PAUSED and ui:
		save_game()
