extends Node3D

const SAVE = "user://save2.cfg"
const CFG = "user://settings.cfg"
# имя, урон, пауза, магазин, разброс, дробь, дальность, авто, длина, приклад, магазин-вид, оптика, верстак, дерево, металл, тон
const GUNS = {
	"ak": ["Автомат", 30, 0.13, 30, 0.025, 1, 80, true, 0.6, 1, 1, 0, 3, 200, 50, 1.0],
	"carbine": ["Карабин", 25, 0.11, 30, 0.012, 1, 90, true, 0.62, 1, 1, 0, 3, 100, 60, 1.2],
	"smg": ["ПП", 22, 0.09, 30, 0.03, 1, 60, true, 0.36, 1, 1, 0, 3, 50, 40, 1.5],
	"drum": ["Барабанный ПП", 24, 0.12, 20, 0.03, 1, 60, true, 0.45, 1, 2, 0, 2, 100, 30, 1.1],
	"scrapsmg": ["Кустарный ПП", 20, 0.1, 24, 0.04, 1, 50, true, 0.34, 0, 1, 0, 2, 60, 25, 1.4],
	"semi": ["Полуавтомат", 40, 0.3, 16, 0.012, 1, 90, false, 0.65, 1, 1, 0, 2, 150, 40, 0.9],
	"bolt": ["Болтовка", 90, 1.4, 4, 0.002, 1, 150, false, 0.8, 1, 0, 1, 3, 100, 80, 0.7],
	"revolver": ["Револьвер", 30, 0.35, 8, 0.03, 1, 50, false, 0.26, 0, 2, 0, 1, 50, 10, 1.1],
	"magnum": ["Магнум", 55, 0.5, 6, 0.02, 1, 60, false, 0.3, 0, 2, 0, 2, 50, 30, 0.8],
	"pistol": ["Пистолет", 34, 0.18, 14, 0.025, 1, 50, false, 0.24, 0, 0, 0, 2, 30, 25, 1.3],
	"pump": ["Помповик", 14, 0.9, 6, 0.07, 9, 30, false, 0.6, 1, 0, 0, 2, 150, 40, 0.55],
	"double": ["Двустволка", 15, 0.3, 2, 0.09, 10, 25, false, 0.5, 1, 0, 0, 1, 150, 15, 0.5],
	"crossbow": ["Арбалет", 60, 0.4, 1, 0.01, 1, 50, false, 0.45, 1, 3, 0, 1, 200, 10, 2.5],
	"bow": ["Лук", 40, 0.7, 1, 0.02, 1, 45, false, 0.05, 0, 3, 0, 0, 200, 0, 3.0],
	"compound": ["Блочный лук", 60, 0.9, 1, 0.01, 1, 60, false, 0.08, 0, 3, 0, 2, 100, 40, 2.8],
	"rocket": ["Ракетница", 250, 1.5, 1, 0.005, 1, 100, false, 0.8, 0, 0, 0, 3, 300, 200, 0.3],
	"flame": ["Огнемёт", 6, 0.08, 100, 0.12, 3, 8, true, 0.5, 0, 2, 0, 2, 100, 40, 0.4],
}
const ITEMS = {
	"rock": "Булыжник", "torch": "Факел", "hatchet": "Топор", "pick": "Кирка",
	"mhatchet": "Метал. топор", "mpick": "Метал. кирка", "machete": "Мачете", "plan": "План стройки",
	"med": "Бинт", "vest": "Деревянная броня", "plate": "Стальная броня", "hazmat": "Защитный костюм", "wb1": "Верстак 1", "wb2": "Верстак 2", "wb3": "Верстак 3",
}
# цена, секунды, нужный верстак
const RECIPES = {
	"torch": [{"wood": 30}, 2, 0], "hatchet": [{"wood": 200, "stone": 100}, 4, 0], "pick": [{"wood": 200, "stone": 100}, 4, 0],
	"plan": [{"wood": 20}, 2, 0], "med": [{"cloth": 4}, 3, 0], "ammo": [{"metal": 10, "sulfur": 5}, 3, 0],
	"wb1": [{"wood": 500, "stone": 100, "scrap": 50}, 6, 0], "wb2": [{"metal": 500, "scrap": 500}, 8, 1], "wb3": [{"metal": 1000, "scrap": 1250}, 10, 2],
	"vest": [{"wood": 300, "cloth": 30}, 5, 0], "plate": [{"metal": 200, "cloth": 50}, 8, 2], "hazmat": [{"cloth": 100, "scrap": 100}, 6, 1],
	"mhatchet": [{"wood": 100, "metal": 75}, 5, 1], "mpick": [{"wood": 100, "metal": 75}, 5, 1], "machete": [{"wood": 50, "metal": 50}, 4, 1],
}
const RES = {"wood": "Дерево", "stone": "Камень", "metal": "Металл", "sulfur": "Сера", "cloth": "Ткань", "meat": "Мясо", "scrap": "Скрап", "ammo": "Патроны"}
const HELD = {"ak": "ak_style_rifle", "semi": "sar_style_rifle", "smg": "smg_style", "drum": "smg_style", "scrapsmg": "smg_style",
	"revolver": "revolver", "magnum": "revolver", "double": "double_barrel", "crossbow": "crossbow", "bow": "hunting_bow", "compound": "hunting_bow",
	"hatchet": "stone_hatchet", "mhatchet": "metal_hatchet", "pick": "stone_pickaxe", "mpick": "metal_pickaxe", "plan": "wooden_hammer", "med": "medkit"}
const TEX = {"wood": "weathered_wood", "metal": "rusted_metal", "stone": "stone", "cloth": "rough_cloth", "leather": "worn_leather", "skin": "rawhide"}
# имя, здоровье, скорость, урон в сек, дальность зрения, цвет, размер
const MOBS = {
	"wolf": ["Волк", 100, 3.8, 12, 18, Color(0.33, 0.3, 0.28), 1.0],
	"bear": ["Медведь", 300, 3.2, 25, 16, Color(0.3, 0.17, 0.09), 1.7],
	"boar": ["Кабан", 120, 3.0, 8, 10, Color(0.22, 0.17, 0.15), 0.9],
	"deer": ["Олень", 80, 5.0, 0, 14, Color(0.65, 0.45, 0.25), 1.2],
	"guard": ["Часовой", 150, 2.2, 7, 24, Color(0.15, 0.35, 0.55), 1.0],
}
const PLACES = {"Склад": Vector3(-35, 0, 25), "Заправка": Vector3(35, 0, -10), "Реактор": Vector3(10, 0, -40)}
const GLB_HELD = {"ak": "ak", "semi": "sar", "drum": "thompson", "revolver": "revolver", "magnum": "revolver", "double": "shotgun_double", "pump": "shotgun_waterpipe",
	"crossbow": "crossbow", "bow": "bow", "compound": "bow", "hatchet": "stone_hatchet", "mhatchet": "hatchet", "pick": "stone_pickaxe", "mpick": "pickaxe",
	"rock": "rock", "torch": "torch", "med": "bandage", "plan": "building_plan"}
const PIECES = ["Фундамент", "Стена", "Проём", "Дверь", "Потолок"]
const OPTIONS = {
	"tex": ["Текстуры", ["выкл", "низкие", "высокие"], [0, 32, 256]],
	"scale": ["Разрешение 3D", ["50%", "75%", "100%"], [0.5, 0.75, 1.0]],
	"dist": ["Дальность", ["ближняя", "средняя", "дальняя"], [45.0, 70.0, 130.0]],
	"fps": ["Лимит FPS", ["30", "60", "90"], [30, 60, 90]],
	"rate": ["Рейт добычи", ["x1", "x100", "x1000000"], [1, 100, 1000000]],
	"sound": ["Звук", ["выкл", "тихо", "громко"], [-80.0, -14.0, 0.0]],
}

var cfg = {"tex": 1, "scale": 1, "dist": 1, "fps": 1, "rate": 2, "sound": 2}
var res = {"wood": 0, "stone": 0, "metal": 0, "sulfur": 0, "cloth": 0, "meat": 0, "scrap": 0, "ammo": 0}
var own = {"rock": 1, "torch": 1}
var mag = {}
var walls = []
var queue = []
var sounds = {}
var mats = {}
var meshes = []
var pack = {}
var nodes = {}
var glb_mats = []
var noise
var craft_screen
var settings
var tab = 0
var piece = 0
var clock = 0.0
var swing = 0.0
var flash
var hp = 100.0
var food = 100.0
var water = 100.0
var held = "rock"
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
	load_glb()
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
	for z in [[Vector3(0, 0.02, -45), Vector3(120, 0.02, 30), Color(0.9, 0.93, 0.96)], [Vector3(-46, 0.03, 8), Vector3(28, 0.02, 70), Color(0.82, 0.7, 0.42)],
			[Vector3(0, 0.04, 8), Vector3(100, 0.02, 4), Color(0.22, 0.22, 0.23)], [Vector3(0, 0.02, 56), Vector3(120, 0.02, 8), Color(0.88, 0.8, 0.55)]]:
		part(self, z[0], z[1], z[2])
	for place in PLACES:
		monument(place, PLACES[place])
	for i in 80:
		spawn("tree")
	for i in 35:
		spawn("stone")
	for kind in ["metal", "sulfur", "barrel"]:
		for i in 12:
			spawn(kind)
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
	for t in ["wolf", "wolf", "wolf", "bear", "bear", "boar", "boar", "boar", "deer", "deer", "deer", "guard", "guard", "guard", "guard"]:
		spawn_mob(t)
	for k in ["shot", "chop", "craft", "click", "reload", "wolf", "step"]:
		var p = AudioStreamPlayer.new()
		p.stream = make_sound(k)
		p.max_polyphony = 4
		add_child(p)
		sounds[k] = p
	var c = ConfigFile.new()
	if c.load(CFG) == OK:
		for k in cfg:
			cfg[k] = c.get_value("s", k, cfg[k])
	var fresh = not FileAccess.file_exists(SAVE)
	load_game()
	if fresh:
		player.position = Vector3(0, 1, 52)
	make_ui()
	apply_settings()
	equip(held)
	show_screen(menu)

func opt(k):
	return OPTIONS[k][2][cfg[k]]

func apply_settings():
	Engine.max_fps = opt("fps")
	get_viewport().scaling_3d_scale = opt("scale")
	cam.far = opt("dist") + 20
	AudioServer.set_bus_volume_db(0, opt("sound"))
	var tex = null
	if opt("tex") > 0:
		var n = FastNoiseLite.new()
		n.frequency = 0.08
		var img = n.get_seamless_image(opt("tex"), opt("tex"))
		img.adjust_bcs(1.6, 0.5, 1.0)
		img.generate_mipmaps()
		tex = ImageTexture.create_from_image(img)
	for m in mats.values():
		m.albedo_texture = tex
	noise = tex
	for m in glb_mats:
		m.albedo_texture = tex
	for key in pack:
		skin_pack(key)
	for m in meshes:
		if is_instance_valid(m):
			m.visibility_range_end = opt("dist")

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
		if not mats.has(color):
			var mat = StandardMaterial3D.new()
			mat.albedo_color = color
			mat.albedo_texture = noise
			mat.uv1_triplanar = true
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
			mats[color] = mat
		m.material = mats[color]
		cache[key] = m
	var mi = MeshInstance3D.new()
	mi.mesh = cache[key]
	mi.position = pos
	if size.x < 100:
		mi.visibility_range_end = opt("dist")
		meshes.append(mi)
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
	for place in PLACES.values():
		if p.distance_to(place) < 11:
			p.z += 18
	if kind == "tree":
		var t = body_at(p + Vector3(0, 2, 0), Vector3(0.6, 4, 0.6), kind, 5)
		var names = ["pine_0_near", "pine_1_near", "pine_2_near", "birch_0_near", "birch_1_near", "beech_0_near"]
		glb(t, names[randi() % names.size()], Vector3(0, -2, 0), 0.7, randf() * TAU)
	elif kind == "stone":
		var s = body_at(p + Vector3(0, 0.6, 0), Vector3(1.4, 1.2, 1.4), kind, 5)
		model(s, "stone_ore", Vector3.ZERO, 3.3)
	elif kind == "metal" or kind == "sulfur":
		var o = body_at(p + Vector3(0, 0.5, 0), Vector3(1.2, 1.0, 1.2), kind, 5)
		model(o, kind + "_ore", Vector3.ZERO, 2.8)
	elif kind == "barrel":
		var br = body_at(p + Vector3(0, 0.6, 0), Vector3(0.8, 1.2, 0.8), kind, 3)
		glb(br, ["barrel", "barrel_blue", "barrel_fuel"][randi() % 3], Vector3(0, -0.6, 0), 1.2)
	else:
		var bush = body_at(p + Vector3(0, 0.4, 0), Vector3(0.8, 0.8, 0.8), kind, 1)
		glb(bush, "bush_0", Vector3(0, -0.4, 0), 0.55)
		for i in 3:
			part(bush, Vector3(i * 0.2 - 0.2, 0.35, 0.1), Vector3(0.12, 0.12, 0.12), Color(0.8, 0.1, 0.2))

func monument(title, p):
	var concrete = Color(0.55, 0.54, 0.5)
	for w in [[Vector3(0, 2, -6), Vector3(12, 4, 0.4)], [Vector3(-6, 2, 0), Vector3(0.4, 4, 12)], [Vector3(6, 2, 0), Vector3(0.4, 4, 12)], [Vector3(-4, 2, 6), Vector3(4, 4, 0.4)], [Vector3(4, 2, 6), Vector3(4, 4, 0.4)]]:
		solid(p + w[0], w[1], "", concrete)
	for i in 4:
		crate(p + Vector3(-4.2 + i * 2.8, 0.5, -4.5))
	var sign = Label3D.new()
	sign.text = title
	sign.font_size = 200
	sign.position = p + Vector3(0, 4.8, 6)
	add_child(sign)
	if title == "Реактор":
		part(self, p + Vector3(0, 5, -2), Vector3(1.8, 2.6, 10), Color(0.7, 0.7, 0.68), true)
		part(self, p + Vector3(0, 0.05, 0), Vector3(22, 0.02, 22), Color(0.45, 0.55, 0.2))

func crate(pos):
	var c = solid(pos, Vector3(1.2, 1.0, 1.0), "crate", Color(0.5, 0.38, 0.18), 1)
	c.get_child(1).queue_free()
	glb(c, "crate_military" if randf() < 0.3 else "crate", Vector3(0, -0.5, 0))

func spawn_mob(type):
	var d = MOBS[type]
	var k = d[6]
	var at
	if type == "guard":
		at = PLACES.values()[randi() % PLACES.size()] + Vector3(randf_range(-9, 9), 0, randf_range(8, 12))
	else:
		var a = randf() * TAU
		at = Vector3(cos(a), 0, sin(a)) * randf_range(25, 52)
	var h = 0.9 if type == "guard" else 0.6 * k
	var size = Vector3(0.7, 1.8, 0.6) if type == "guard" else Vector3(0.7, 1.0, 1.4) * k
	var w = body_at(at + Vector3(0, h, 0), size, "wolf", d[1])
	w.set_meta("type", type)
	var col = d[5]
	if type != "guard":
		glb(w, "stag" if type == "deer" else type, Vector3(0, -h, 0), 1.15, PI)
		wolves.append(w)
		return
	if type == "guard":
		part(w, Vector3(0, 0.15, 0), Vector3(0.55, 0.75, 0.3), col)
		part(w, Vector3(0, 0.7, 0), Vector3(0.32, 0.32, 0.32), Color(0.75, 0.56, 0.42))
		part(w, Vector3(0.28, 0.2, -0.4), Vector3(0.08, 0.1, 0.8), Color(0.15, 0.15, 0.16))
		part(w, Vector3(0, 0.9, 0), Vector3(0.38, 0.12, 0.38), col)
		for x in [-0.15, 0.15]:
			part(w, Vector3(x, -0.55, 0), Vector3(0.18, 0.7, 0.2), Color(0.2, 0.22, 0.25))
	else:
		part(w, Vector3(0, 0, 0.1) * k, Vector3(0.5, 0.5, 1.1) * k, col)
		part(w, Vector3(0, 0.3, -0.6) * k, Vector3(0.38, 0.38, 0.4) * k, col)
		part(w, Vector3(0, 0.22, -0.9) * k, Vector3(0.2, 0.18, 0.25) * k, Color(0.15, 0.13, 0.12))
		if type == "deer":
			for x in [-0.2, 0.2]:
				part(w, Vector3(x, 0.65, -0.6) * k, Vector3(0.05, 0.45, 0.05) * k, Color(0.8, 0.75, 0.6))
		for x in [-0.18, 0.18]:
			for z in [-0.3, 0.5]:
				part(w, Vector3(x, -0.4, z) * k, Vector3(0.13, 0.4, 0.13) * k, col)
	wolves.append(w)

func armor():
	return 0.55 if own.has("plate") else (0.3 if own.has("vest") else (0.15 if own.has("hazmat") else 0.0))

func make_sound(kind):
	var p = {"shot": [0.18, 0, 1.0], "chop": [0.1, 180, 0.6], "craft": [0.3, 660, 0.0], "click": [0.04, 900, 0.0], "reload": [0.12, 300, 0.7], "wolf": [0.5, 110, 0.4], "step": [0.07, 70, 0.8]}[kind]
	var data = PackedByteArray()
	var count = int(p[0] * 22050)
	for i in count:
		var t = i / 22050.0
		var v = sin(t * TAU * p[1]) * (1.0 - p[2]) + randf_range(-1, 1) * p[2]
		data.append(int(v * 100 * pow(1.0 - float(i) / count, 2)) & 255)
	var w = AudioStreamWAV.new()
	w.data = data
	w.mix_rate = 22050
	return w

func play(k, pitch = 1.0):
	sounds[k].pitch_scale = pitch
	sounds[k].play()

func load_glb():
	for file in ["trees", "weap", "props", "barrels", "animals"]:
		var scene = load("res://assets/glb/%s.glb" % file).instantiate()
		for c in scene.get_children():
			nodes[str(c.name)] = c
			scene.remove_child(c)
			c.owner = null
		scene.free()

func all_meshes(n, out):
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		all_meshes(c, out)
	return out

func bounds(n, at = Transform3D.IDENTITY):
	var t = at * n.transform
	var box = AABB()
	var found = false
	if n is MeshInstance3D:
		box = t * n.mesh.get_aabb()
		found = true
	for c in n.get_children():
		var b = bounds(c, t)
		if b.has_volume():
			box = box.merge(b) if found else b
			found = true
	return box

# ground=true: ставит низ модели по центру в pos
func glb(parent, id, pos, scale = 1.0, yaw = 0.0, ground = true):
	var n = nodes[id].duplicate()
	n.position = Vector3.ZERO
	var holder = Node3D.new()
	holder.add_child(n)
	if ground:
		var b = bounds(n)
		n.position = -Vector3(b.get_center().x, b.position.y, b.get_center().z)
	holder.scale = Vector3.ONE * scale
	holder.rotation.y = yaw
	holder.position = pos
	for mi in all_meshes(n, []):
		mi.visibility_range_end = opt("dist")
		meshes.append(mi)
		for i in mi.mesh.get_surface_count():
			var m = mi.mesh.surface_get_material(i)
			if m is BaseMaterial3D and not m in glb_mats:
				m.vertex_color_use_as_albedo = true
				m.cull_mode = BaseMaterial3D.CULL_DISABLED
				m.uv1_triplanar = true
				m.uv1_scale = Vector3(2, 2, 2)
				m.albedo_texture = noise
				glb_mats.append(m)
	parent.add_child(holder)
	return holder

func pack_mat(key):
	if not pack.has(key):
		var m = StandardMaterial3D.new()
		m.uv1_triplanar = true
		m.uv1_scale = Vector3(2, 2, 2)
		m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		pack[key] = m
		skin_pack(key)
	return pack[key]

func skin_pack(key):
	var flat = {"wood": Color(0.45, 0.28, 0.14), "metal": Color(0.3, 0.3, 0.32), "stone": Color(0.5, 0.5, 0.5), "cloth": Color(0.6, 0.55, 0.45), "leather": Color(0.4, 0.25, 0.15), "skin": Color(0.7, 0.5, 0.38)}
	var m = pack[key]
	m.albedo_texture = null
	m.albedo_color = flat[key]
	if opt("tex") > 0:
		var img = load("res://assets/textures/%s.png" % TEX[key]).get_image()
		if img.is_compressed():
			img.decompress()
		var size = 128 if opt("tex") < 100 else 512
		img.resize(size, size)
		img.generate_mipmaps()
		m.albedo_texture = ImageTexture.create_from_image(img)
		m.albedo_color = Color.WHITE

func model(parent, id, pos, scale = 1.0, rot = Vector3.ZERO):
	var mi = MeshInstance3D.new()
	mi.mesh = load("res://assets/models/rust_%s.obj" % id)
	for i in mi.mesh.get_surface_count():
		var src = mi.mesh.surface_get_material(i)
		var key = src.resource_name if src else ""
		mi.set_surface_override_material(i, pack_mat(key if TEX.has(key) else "metal"))
	mi.rotation = rot
	mi.scale = Vector3.ONE * scale
	mi.position = pos - mi.basis * mi.mesh.get_aabb().get_center()
	mi.visibility_range_end = opt("dist")
	meshes.append(mi)
	parent.add_child(mi)
	return mi

func equip(item):
	held = item
	reloading = 0.0
	for c in view.get_children():
		c.queue_free()
	var g = Node3D.new()
	g.position = Vector3(0.28, -0.28, -0.55)
	view.add_child(g)
	view.position.y = -0.4
	var metal = Color(0.18, 0.19, 0.2)
	var wood = Color(0.45, 0.26, 0.12)
	var steel = Color(0.6, 0.62, 0.65)
	var skin = Color(0.75, 0.56, 0.42)
	part(g, Vector3(0.02, -0.14, 0.2), Vector3(0.09, 0.09, 0.32), skin)
	part(g, Vector3(0, -0.1, 0.04), Vector3(0.11, 0.07, 0.09), skin)
	if GLB_HELD.has(item):
		glb(g, GLB_HELD[item], Vector3(-0.03, 0.02, 0.1), 1.0, 0.0, false)
		g.rotation.x = 0.0 if GUNS.has(item) else -0.35
		if item == "torch":
			var l = OmniLight3D.new()
			l.light_color = Color(1, 0.6, 0.3)
			l.omni_range = 9
			g.add_child(l)
		return
	if HELD.has(item):
		if GUNS.has(item):
			var long = item in ["ak", "semi", "double"]
			model(g, HELD[item], Vector3(0, -0.02, -0.25 if long else -0.15), 0.6 if long else 0.55, Vector3(0, PI / 2, 0))
		elif item == "med":
			model(g, HELD[item], Vector3(0, 0, -0.08), 0.5)
		else:
			model(g, HELD[item], Vector3(0, 0.1, -0.03), 0.75, Vector3(0, PI / 2, 0))
			g.rotation.x = -0.3
		return
	if GUNS.has(item):
		var d = GUNS[item]
		var n = d[8]
		if item in ["bow", "compound"]:
			for y in [-1, 1]:
				part(g, Vector3(0, y * 0.18, -0.1), Vector3(0.03, 0.36, 0.04), wood).rotation.x = y * 0.35
			part(g, Vector3(0, 0, 0.0), Vector3(0.006, 0.66, 0.006), steel)
			part(g, Vector3(0, 0, -0.15), Vector3(0.01, 0.01, 0.55), wood)
			return
		var thick = 0.13 if item == "rocket" else 0.07
		part(g, Vector3(0, 0, -n * 0.2), Vector3(thick, thick + 0.03, n * 0.6), metal)
		part(g, Vector3(0, 0.02, -n * 0.75), Vector3(0.02, 0.02, n * 0.55), metal, true).rotation.x = PI / 2
		if item == "double":
			part(g, Vector3(0.04, 0.02, -n * 0.75), Vector3(0.02, 0.02, n * 0.55), metal, true).rotation.x = PI / 2
		part(g, Vector3(0, -0.1, 0.06), Vector3(0.045, 0.14, 0.06), wood).rotation.x = 0.3
		if d[9] == 1:
			part(g, Vector3(0, -0.04, n * 0.1 + 0.18), Vector3(0.055, 0.11, 0.24), wood)
			part(g, Vector3(0, -0.01, -n * 0.55), Vector3(0.076, 0.07, 0.16), wood)
		if d[10] == 1:
			part(g, Vector3(0, -0.14, -0.1), Vector3(0.045, 0.2, 0.08), metal).rotation.x = -0.35
		elif d[10] == 2:
			part(g, Vector3(0, -0.07, -0.08), Vector3(0.07, 0.07, 0.11), steel, true).rotation.x = PI / 2
		elif d[10] == 3:
			part(g, Vector3(0, 0.03, -n * 0.7), Vector3(0.5, 0.025, 0.03), wood)
		if d[11] == 1:
			part(g, Vector3(0, 0.12, -0.15), Vector3(0.035, 0.035, 0.28), metal, true).rotation.x = PI / 2
		else:
			part(g, Vector3(0, 0.08, -n), Vector3(0.012, 0.05, 0.012), steel)
			part(g, Vector3(0, 0.075, 0.02), Vector3(0.05, 0.035, 0.025), metal)
	elif item == "rock":
		part(g, Vector3(0, 0, -0.04), Vector3(0.07, 0.11, 0.17), Color(0.5, 0.5, 0.52), true)
	elif item == "plan":
		part(g, Vector3(0, 0, -0.05), Vector3(0.3, 0.02, 0.22), Color(0.25, 0.45, 0.75))
	elif item == "med":
		part(g, Vector3(0, 0, -0.05), Vector3(0.07, 0.07, 0.12), Color.WHITE, true)
	elif item.begins_with("wb"):
		part(g, Vector3(0, 0, -0.1), Vector3(0.24, 0.12, 0.18), wood)
	else:
		part(g, Vector3(0, 0.08, 0), Vector3(0.045, 0.5, 0.045), wood)
		var head = steel if item.begins_with("m") else Color(0.45, 0.45, 0.46)
		if item == "torch":
			part(g, Vector3(0, 0.38, 0), Vector3(0.0, 0.07, 0.18), Color(1, 0.55, 0.1), true)
			var l = OmniLight3D.new()
			l.light_color = Color(1, 0.6, 0.3)
			l.omni_range = 9
			g.add_child(l)
		elif item == "machete":
			part(g, Vector3(0, 0.45, 0), Vector3(0.015, 0.4, 0.09), steel)
		else:
			part(g, Vector3(0, 0.3, -0.05), Vector3(0.05, 0.14, 0.2) if "hatchet" in item else Vector3(0.05, 0.06, 0.42), head)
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
	button(hud, "menu", "МЕНЮ", Vector2(1, 0), Vector2(-390, 20), Vector2(170, 80))
	button(hud, "bag", "ИНВЕНТАРЬ", Vector2(0.5, 1), Vector2(-230, -100), Vector2(220, 80))
	button(hud, "use", "ЕСТЬ / ЛЕЧИТЬ", Vector2(0.5, 1), Vector2(10, -100), Vector2(220, 80))
	button(hud, "craft", "КРАФТ", Vector2(1, 0), Vector2(-580, 20), Vector2(170, 80))
	button(hud, "piece", "ДЕТАЛЬ", Vector2(1, 0.5), Vector2(-370, -200), Vector2(170, 80))
	flash = screen(0.0)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu = screen(0.75)
	var title = label(menu, "РЖАВЧИНА", Vector2.ZERO, Vector2.ZERO, 80)
	title.anchor_right = 1
	title.offset_top = 60
	title.offset_bottom = 180
	var y = 210
	for b in [["play", "ИГРАТЬ"], ["settings", "НАСТРОЙКИ"], ["new", "НОВАЯ ИГРА"], ["exit", "ВЫХОД"]]:
		button(menu, b[0], b[1], Vector2(0.5, 0), Vector2(-180, y), Vector2(360, 90))
		y += 110
	bag = screen(0.9)
	craft_screen = screen(0.9)
	settings = screen(0.95)

func fill(s):
	for id in buttons.keys():
		if buttons[id].get_parent() == s:
			buttons.erase(id)
	for c in s.get_children():
		s.remove_child(c)
		c.queue_free()
	button(s, "close_" + str(s.get_instance_id()), "НАЗАД", Vector2(1, 0), Vector2(-190, 15), Vector2(170, 70))
	if s == bag:
		label(s, "ИНВЕНТАРЬ", Vector2(30, 15), Vector2(300, 70), 40)
		var list = []
		for k in res:
			if res[k] > 0:
				list.append(["res_" + k, RES[k] + "\n" + short(res[k])])
		for k in own:
			list.append(["take_" + k, title_of(k) + ("\n[в руках]" if k == held else "")])
		for i in list.size():
			button(s, list[i][0], list[i][1], Vector2.ZERO, Vector2(25 + (i % 7) * 177, 110 + (i / 7) * 112), Vector2(168, 102))
	elif s == craft_screen:
		var names = ["Оружие", "Инструменты", "Прочее"]
		for i in 3:
			button(s, "tab_%d" % i, names[i], Vector2.ZERO, Vector2(30 + i * 230, 15), Vector2(215, 70), Color(0.65, 0.25, 0.1) if tab == i else Color(0.2, 0.2, 0.2))
		var ids = GUNS.keys() if tab == 0 else (["torch", "hatchet", "pick", "mhatchet", "mpick", "machete", "plan"] if tab == 1 else ["ammo", "med", "vest", "plate", "hazmat", "wb1", "wb2", "wb3"])
		for i in ids.size():
			var r = recipe(ids[i])
			var text = title_of(ids[i]) + (" (в%d)" % r[2] if r[2] > 0 else "") + "\n"
			for k in r[0]:
				text += "%s %d " % [RES[k].left(4), r[0][k]]
			button(s, "make_" + ids[i], text, Vector2.ZERO, Vector2(25 + (i % 4) * 310, 100 + (i / 4) * 105), Vector2(300, 98))
			buttons["make_" + ids[i]].get_child(0).add_theme_font_size_override("font_size", 21)
		var note = label(s, "", Vector2(30, 640), Vector2(1220, 60), 24)
		note.name = "note"
	else:
		label(s, "НАСТРОЙКИ", Vector2(30, 15), Vector2(300, 70), 40)
		var i = 0
		for k in OPTIONS:
			button(s, "opt_" + k, "%s: %s" % [OPTIONS[k][0], OPTIONS[k][1][cfg[k]]], Vector2(0.5, 0), Vector2(-260, 100 + i * 100), Vector2(520, 88))
			i += 1

func show_screen(s):
	if s in [bag, craft_screen, settings]:
		fill(s)
	for c in [hud, menu, bag, craft_screen, settings]:
		c.visible = c == s
	move_id = -1
	look_id = -1
	fire_id = -1
	move_vec = Vector2.ZERO
	knob.position = Vector2(65, 65)

func title_of(id):
	return GUNS[id][0] if GUNS.has(id) else ITEMS.get(id, "Патроны x30")

func recipe(id):
	if GUNS.has(id):
		var d = GUNS[id]
		var cost = {"wood": d[13]}
		if d[14] > 0:
			cost["metal"] = d[14]
		return [cost, 3 + d[12] * 3, d[12]]
	return RECIPES[id]

func short(n):
	if n >= 1000000000:
		return "%.1f млрд" % (n / 1000000000.0)
	if n >= 1000000:
		return "%.1f млн" % (n / 1000000.0)
	return str(n)

func bench_level():
	var level = 0
	for w in walls:
		if w[0].begins_with("wb") and player.position.distance_to(w[1]) < 6:
			level = max(level, int(w[0].substr(2)))
	return level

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
	play("click")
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
	elif id == "settings":
		show_screen(settings)
	elif id == "bag":
		show_screen(bag)
	elif id == "craft":
		show_screen(craft_screen)
	elif id.begins_with("close_"):
		show_screen(menu if settings.visible else hud)
	elif id.begins_with("tab_"):
		tab = int(id.substr(4))
		show_screen(craft_screen)
	elif id.begins_with("opt_"):
		var k = id.substr(4)
		cfg[k] = (cfg[k] + 1) % 3
		apply_settings()
		var c = ConfigFile.new()
		for key in cfg:
			c.set_value("s", key, cfg[key])
		c.save(CFG)
		show_screen(settings)
	elif id.begins_with("take_"):
		equip(id.substr(5))
		show_screen(hud)
	elif id.begins_with("make_"):
		craft(id.substr(5))
	elif id == "piece":
		piece = (piece + 1) % PIECES.size()
		say("Деталь: " + PIECES[piece])
	elif id == "fire":
		attack()
	elif id == "jump" and player.is_on_floor():
		player.velocity.y = 7
	elif id == "reload" and GUNS.has(held) and res.ammo > 0 and reloading <= 0 and mag.get(held, 0) < GUNS[held][3]:
		reloading = 1.5
		play("reload")
	elif id == "swap":
		var list = own.keys()
		equip(list[(list.find(held) + 1) % list.size()])
	elif id == "use":
		if res.meat > 0 and food < 90:
			res.meat -= 1
			food = min(100.0, food + 30)
		elif own.has("med") and hp < 100:
			use_up("med")
			hp = min(100.0, hp + 50)
		else:
			say("Нечего использовать")

func use_up(id):
	own[id] -= 1
	if own[id] <= 0:
		own.erase(id)
		if held == id:
			equip("rock")

func craft(id):
	var r = recipe(id)
	var note = craft_screen.get_node("note")
	if bench_level() < r[2]:
		note.text = "Нужно стоять у верстака %d уровня" % r[2]
		return
	for k in r[0]:
		if res[k] < r[0][k]:
			note.text = "Не хватает: " + RES[k]
			return
	for k in r[0]:
		res[k] -= r[0][k]
	queue.append([id, float(r[1])])

func build():
	var f = -player.global_transform.basis.z
	var yaw = snapped(player.rotation.y, PI / 2)
	var dir = Vector3(-sin(yaw), 0, -cos(yaw))
	var p = player.position + f * 3
	var cell = Vector3(snapped(p.x, 3.0), 0, snapped(p.z, 3.0))
	var kind = held if held.begins_with("wb") else PIECES[piece]
	var pos = cell
	if held == "plan":
		var cost = 50
		if res.wood < cost:
			say("Нужно 50 дерева")
			return
		res.wood -= cost
		if kind in ["Стена", "Проём", "Дверь"]:
			pos = cell - dir * 1.5
	else:
		pos = Vector3(p.x, 0, p.z)
		use_up(held)
	walls.append([kind, pos, yaw])
	add_wall(walls[-1])
	play("chop", 0.7)

func add_wall(w):
	var wood = Color(0.55, 0.38, 0.2)
	var kind = w[0]
	var boxes = [[Vector3(0, 1.6, 0), Vector3(3, 2.8, 0.25)]]
	var color = wood
	if kind == "Фундамент":
		boxes = [[Vector3(0, 0.1, 0), Vector3(3, 0.2, 3)]]
		color = Color(0.5, 0.45, 0.38)
	elif kind == "Потолок":
		boxes = [[Vector3(0, 3.1, 0), Vector3(3, 0.2, 3)]]
	elif kind == "Проём":
		boxes = [[Vector3(-1.1, 1.6, 0), Vector3(0.8, 2.8, 0.25)], [Vector3(1.1, 1.6, 0), Vector3(0.8, 2.8, 0.25)], [Vector3(0, 2.7, 0), Vector3(1.4, 0.6, 0.25)]]
	elif kind == "Дверь":
		boxes = [[Vector3(0, 1.3, 0), Vector3(1.4, 2.2, 0.15)]]
		color = Color(0.35, 0.22, 0.1)
	elif kind.begins_with("wb"):
		boxes = [[Vector3(0, 0.5, 0), Vector3(1.8, 1.0, 0.8)]]
		color = [wood, Color(0.35, 0.45, 0.55), Color(0.55, 0.25, 0.2)][int(kind.substr(2)) - 1]
	for bx in boxes:
		var at = w[1] + bx[0].rotated(Vector3.UP, w[2])
		var b = solid(at, bx[1], "door" if kind == "Дверь" else "wall", color, 10)
		b.rotation.y = w[2]
		b.set_meta("data", w)
		var flat = Vector3(PI / 2, 0, 0)
		var skin = null
		if kind == "Стена":
			skin = ["wood_wall", 1.5, flat]
		elif kind == "Фундамент":
			skin = ["wood_foundation", 1.5, Vector3.ZERO]
		elif kind == "Потолок":
			skin = ["wood_floor", 1.5, Vector3.ZERO]
		elif kind == "Дверь":
			b.get_child(1).queue_free()
			glb(b, "door_wood", Vector3(0, -1.3, 0))
		elif kind.begins_with("wb"):
			b.get_child(1).queue_free()
			glb(b, "workbench" + kind.substr(2), Vector3(0, -0.5, 0))
		if skin:
			b.get_child(1).queue_free()
			model(b, skin[0], Vector3.ZERO, skin[1], skin[2])

func attack():
	if cooldown > 0 or reloading > 0:
		return
	if held == "plan" or held.begins_with("wb"):
		cooldown = 0.5
		build()
		return
	if held == "med":
		press("use")
		return
	var gun = GUNS.get(held)
	var reach = 3.5
	var spread = 0.0
	cooldown = 0.45
	if gun:
		if mag.get(held, 0) <= 0:
			press("reload")
			if reloading <= 0:
				say("Нет патронов — скрафти их")
			return
		mag[held] -= 1
		cooldown = gun[2]
		reach = gun[6]
		spread = gun[4]
		play("shot", gun[15])
		cam.rotation.x = min(1.4, cam.rotation.x + 0.012)
		view.position.z = 0.09
		flash.color = Color(1, 0.75, 0.3, 0.12)
	else:
		swing = 0.3
	for i in (gun[5] if gun else 1):
		ray(gun, reach, spread)

func ray(gun, reach, spread):
	var from = cam.global_position
	var b = cam.global_transform.basis
	var dir = (-b.z + b.x * randf_range(-spread, spread) + b.y * randf_range(-spread, spread)).normalized()
	var q = PhysicsRayQueryParameters3D.create(from, from + dir * reach, 0xFFFFFFFF, [player.get_rid()])
	var hit = get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty() or hit.collider.is_queued_for_deletion():
		return
	var t = hit.collider
	var kind = t.get_meta("kind")
	var damage = gun[1] if gun else (45 if held == "machete" else 15)
	if held == "rocket":
		for w in wolves.duplicate():
			if w.position.distance_to(hit.position) < 6:
				hurt(w, damage)
	if kind == "wolf":
		if held != "rocket":
			hurt(t, damage)
		return
	if kind == "water":
		water = 100.0
		say("Ты напился")
		return
	if kind == "door" and not gun:
		var open = not t.get_meta("open", false)
		var side = Vector3(0.7, 0, 0.7).rotated(Vector3.UP, t.get_meta("data")[2])
		t.position += side if open else -side
		t.rotation.y += PI / 2 if open else -PI / 2
		t.set_meta("open", open)
		play("chop", 0.5)
		return
	if kind == "crate" and not gun:
		var rate = opt("rate")
		var loot = [["scrap", 40], ["metal", 60], ["ammo", 20], ["cloth", 15], ["sulfur", 30]]
		var text = ""
		for i in 3:
			var g = loot[randi() % loot.size()]
			res[g[0]] += g[1] * rate
			text += "+%s %s  " % [short(g[1] * rate), RES[g[0]]]
		say(text)
		play("craft")
		var at = t.position
		t.queue_free()
		get_tree().create_timer(60.0).timeout.connect(func(): crate(at))
		return
	if gun and kind != "barrel":
		return
	if kind == "":
		return
	play("chop", randf_range(0.8, 1.2))
	var rate = opt("rate")
	var tree_tool = 3 if held == "mhatchet" else (2 if held == "hatchet" else 1)
	var ore_tool = 3 if held == "mpick" else (2 if held == "pick" else 1)
	var got = []
	if kind == "tree":
		got = [["wood", 30 * tree_tool]]
	elif kind in ["stone", "metal", "sulfur"]:
		got = [[kind, 25 * ore_tool]]
	elif kind == "berry":
		got = [["cloth", 10], ["meat", 1]]
	elif kind == "barrel":
		got = [["scrap", 20], ["metal", 10], ["ammo", 5]]
	var text = ""
	for g in got:
		res[g[0]] += g[1] * rate
		text += "+%s %s  " % [short(g[1] * rate), RES[g[0]]]
	say(text)
	var left = t.get_meta("life") - 1
	t.set_meta("life", left)
	if left <= 0:
		if t.has_meta("data"):
			walls.erase(t.get_meta("data"))
		else:
			spawn(kind)
		t.queue_free()

func hurt(w, damage):
	if w.is_queued_for_deletion():
		return
	var life = w.get_meta("life") - damage
	w.set_meta("life", life)
	var type = w.get_meta("type")
	say("%s: %d" % [MOBS[type][0], max(life, 0)])
	play("wolf", 1.4)
	if life <= 0:
		wolves.erase(w)
		w.queue_free()
		var rate = opt("rate")
		if type == "guard":
			res.scrap += 50 * rate
			res.ammo += 30 * rate
			say("Добыто: скрап и патроны")
		else:
			res.meat += (8 if type == "bear" else 3) * rate
			res.cloth += 20 * rate
			say("Добыто: мясо и ткань")
		spawn_mob(type)

func _physics_process(delta):
	if not queue.is_empty() and not menu.visible and not settings.visible:
		queue[0][1] -= delta
		if queue[0][1] <= 0:
			var id = queue.pop_front()[0]
			if id == "ammo":
				res.ammo += 30
			else:
				own[id] = own.get(id, 0) + 1
			play("craft")
			say("Готово: " + title_of(id))
			save_game()
	if craft_screen.visible:
		var q = "Очередь: "
		for item in queue:
			q += "%s %dс  " % [title_of(item[0]), ceil(item[1])]
		if not queue.is_empty():
			craft_screen.get_node("note").text = q
	if not hud.visible:
		return
	flash.visible = true
	flash.color.a = move_toward(flash.color.a, 0.0, delta)
	if move_vec.length() > 0.2 and player.is_on_floor():
		var before = sin(clock * 9)
		clock += delta
		if before > 0 and sin(clock * 9) <= 0:
			play("step")
	swing = max(0.0, swing - delta)
	cooldown -= delta
	view.position.z = lerp(view.position.z, 0.0, delta * 12)
	view.position.y = lerp(view.position.y, sin(clock * 9) * 0.015, delta * 10)
	view.rotation.x = lerp(view.rotation.x, 0.7 if reloading > 0 else -sin(swing / 0.3 * PI) * 1.0, delta * 18)
	view.rotation.z = lerp(view.rotation.z, 0.4 if reloading > 0 else 0.0, delta * 8)
	if reloading > 0:
		reloading -= delta
		if reloading <= 0:
			var n = min(GUNS[held][3] - mag.get(held, 0), res.ammo)
			mag[held] = mag.get(held, 0) + n
			res.ammo -= n
	if fire_id >= 0 and (not GUNS.has(held) or GUNS[held][7]):
		attack()
	var dir = player.global_transform.basis * Vector3(move_vec.x, 0, move_vec.y)
	player.velocity.x = dir.x * 6
	player.velocity.z = dir.z * 6
	player.velocity.y -= 20 * delta
	player.move_and_slide()
	for w in wolves:
		var d = MOBS[w.get_meta("type")]
		var type = w.get_meta("type")
		var to = player.position - w.position
		to.y = 0
		var dist = to.length()
		if dist > d[4]:
			continue
		var dir2 = to / max(dist, 0.1)
		var flee = type == "deer"
		var stop = 12.0 if type == "guard" else 1.4 * d[6]
		if flee or dist > stop:
			var next = w.position + dir2 * d[2] * delta * (-1 if flee else 1)
			if abs(next.x) < 58 and abs(next.z) < 58:
				w.position = next
		w.rotation.y = atan2(-dir2.x, -dir2.z) + (PI if flee else 0.0)
		if type == "guard":
			var q = PhysicsRayQueryParameters3D.create(w.position + Vector3(0, 0.6, 0), player.position, 0xFFFFFFFF, [w.get_rid()])
			var seen = get_world_3d().direct_space_state.intersect_ray(q)
			if seen and seen.collider == player:
				hp -= d[3] * delta * (1.0 - armor())
				if randf() < delta * 2.0:
					play("shot", 0.8)
					flash.color = Color(1, 0, 0, 0.2)
		else:
			if dist <= stop + 0.2:
				hp -= d[3] * delta * (1.0 - armor())
			for i in range(3, w.get_child_count()):
				w.get_child(i).rotation.x = sin(Time.get_ticks_msec() * 0.012 + i * 2) * 0.5
	if player.position.distance_to(PLACES["Реактор"]) < 11 and not own.has("hazmat"):
		hp -= 5 * delta
		say("РАДИАЦИЯ! Нужен защитный костюм")
	food = max(0.0, food - delta * 0.3)
	water = max(0.0, water - delta * 0.4)
	if food <= 0 or water <= 0:
		hp -= delta * 2
	if hp <= 0:
		hp = 100.0
		food = 100.0
		water = 100.0
		player.position = Vector3(0, 1, 52)
		say("Ты погиб и возродился")
	save_timer += delta
	if save_timer > 15:
		save_timer = 0.0
		save_game()
	var extra = "  %d/%s" % [mag.get(held, 0), short(res.ammo)] if GUNS.has(held) else ""
	if not queue.is_empty():
		extra += "\nКрафт: %s %dс" % [title_of(queue[0][0]), ceil(queue[0][1])]
	info.text = "HP %d  Еда %d  Вода %d\n%s%s" % [hp, food, water, title_of(held), extra + ("\nБроня %d%%" % int(armor() * 100) if armor() > 0 else "")]
	buttons.fire.get_child(0).text = "ОГОНЬ" if GUNS.has(held) else ("СТАВИТЬ" if held == "plan" or held.begins_with("wb") else "БИТЬ")
	buttons.piece.visible = held == "plan"

func save_game():
	var c = ConfigFile.new()
	for k in ["res", "own", "mag", "walls", "queue", "hp", "food", "water", "held"]:
		c.set_value("s", k, get(k))
	c.save(SAVE)

func load_game():
	var c = ConfigFile.new()
	if c.load(SAVE) != OK:
		return
	for k in ["res", "own", "mag", "walls", "queue", "hp", "food", "water", "held"]:
		var v = c.get_value("s", k, get(k))
		if k == "res":
			for r in res:
				res[r] = v.get(r, res[r])
		else:
			set(k, v)
	for w in walls:
		add_wall(w)

func _notification(what):
	if what == NOTIFICATION_APPLICATION_PAUSED and ui:
		save_game()
