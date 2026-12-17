extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/Player.gd")
const SAVE_PATH = "user://tiyan_save.cfg"
const SECTOR_LENGTH := 650.0

var player: TiyanPlayer
var camera: Camera3D
var world_distance := 0.0
var sector := 1
var credits := 0
var minerals := 0
var health := 100
var game_over := false
var ui_layer: CanvasLayer
var hud_label: Label
var message_label: Label
var objects: Array[Area3D] = []
var spawn_clock := 0.0
var boss_active := false

func _ready() -> void:
	_load_save()
	_build_world()
	_build_player()
	_build_camera()
	_build_ui()
	_spawn_initial_objects()

func _build_world() -> void:
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.005, 0.012, 0.06)
	sky_mat.sky_horizon_color = Color(0.08, 0.12, 0.3)
	sky_mat.ground_bottom_color = Color(0.005, 0.008, 0.025)
	sky.sky_material = sky_mat
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.3, 0.42, 0.8)
	env.environment = environment
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, -25, 0)
	sun.light_energy = 1.4
	add_child(sun)
	for i in range(150):
		var star := MeshInstance3D.new()
		var star_mesh := SphereMesh.new()
		star_mesh.radius = randf_range(0.025, 0.07)
		star_mesh.height = star_mesh.radius * 2.0
		star.mesh = star_mesh
		star.position = Vector3(randf_range(-55,55), randf_range(-28,28), randf_range(-150,25))
		var sm := StandardMaterial3D.new()
		sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sm.albedo_color = Color(0.55, 0.8, 1.0)
		star.material_override = sm
		add_child(star)

func _build_player() -> void:
	player = PLAYER_SCRIPT.new()
	player.position = Vector3(0, 0, 8)
	add_child(player)

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.position = Vector3(0, 5.0, 17.5)
	camera.rotation_degrees = Vector3(-12, 0, 0)
	camera.current = true
	add_child(camera)

func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(root)
	hud_label = Label.new()
	hud_label.position = Vector2(24, 18)
	hud_label.add_theme_font_size_override("font_size", 24)
	hud_label.add_theme_color_override("font_color", Color(0.55, 0.92, 1))
	root.add_child(hud_label)
	message_label = Label.new()
	message_label.text = "TIYAN SECTOR // PILOT ONLINE"
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	message_label.position.y = 75
	message_label.add_theme_font_size_override("font_size", 18)
	root.add_child(message_label)
	_add_touch_button(root, "◀", Vector2(24, -105), "move_left")
	_add_touch_button(root, "▶", Vector2(112, -105), "move_right")
	_add_touch_button(root, "▲", Vector2(68, -190), "move_up")
	_add_touch_button(root, "▼", Vector2(68, -20), "move_down")
	_add_touch_button(root, "FIRE", Vector2(-130, -105), "fire", true)
	_add_touch_button(root, "BOOST", Vector2(-130, -190), "boost", true)

func _add_touch_button(parent: Control, caption: String, offset: Vector2, action: String, right_side := false) -> void:
	var button := TouchScreenButton.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(82, 70)
	button.shape = shape
	button.action = action
	button.position = Vector2(get_viewport().get_visible_rect().size.x - 110, get_viewport().get_visible_rect().size.y) + offset if right_side else Vector2(75, get_viewport().get_visible_rect().size.y) + offset
	parent.add_child(button)
	var label := Label.new()
	label.text = caption
	label.position = button.position - Vector2(25, 12)
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", Color(0.4, 0.95, 1))
	parent.add_child(label)

func _spawn_initial_objects() -> void:
	for i in range(18):
		_spawn_object(randf_range(-8, 8), randf_range(-90, -12), i % 4 == 0)

func _spawn_object(x: float, z: float, collectible: bool) -> void:
	var item := Area3D.new()
	item.position = Vector3(x, randf_range(-2, 4), z)
	var visual := MeshInstance3D.new()
	if collectible:
		var crystal := SphereMesh.new()
		crystal.radius = 0.48
		crystal.height = 0.9
		visual.mesh = crystal
	else:
		var rock := SphereMesh.new()
		rock.radius = randf_range(0.8, 1.8)
		rock.height = rock.radius * 1.5
		visual.mesh = rock
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.1, 0.9, 0.85) if collectible else Color(0.25, 0.32, 0.48)
	material.emission_enabled = true
	material.emission = material.albedo_color * 0.35
	visual.material_override = material
	item.add_child(visual)
	var collision := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 1.15
	collision.shape = sphere
	item.add_child(collision)
	item.set_meta("collectible", collectible)
	item.body_entered.connect(_on_object_body_entered.bind(item))
	add_child(item)
	objects.append(item)

func _on_object_body_entered(body: Node3D, item: Area3D) -> void:
	if body != player or not is_instance_valid(item):
		return
	if bool(item.get_meta("collectible", false)):
		credits += 5
		minerals += 1
		message_label.text = "+5 CREDITS // MINERAL SECURED"
	else:
		health -= 15
		message_label.text = "HULL IMPACT // DAMAGE -15"
	item.queue_free()
	objects.erase(item)
	if health <= 0:
		_end_run()

func _process(delta: float) -> void:
	if game_over:
		return
	var travel_speed := 28.0 if Input.is_action_pressed("boost") else 18.0
	world_distance += delta * travel_speed
	spawn_clock += delta
	if spawn_clock > 1.0:
		spawn_clock = 0.0
		_spawn_object(randf_range(-8, 8), -115.0, randf() < 0.25)
	for item in objects.duplicate():
		if is_instance_valid(item):
			item.position.z += delta * travel_speed
			if item.position.z > 20:
				objects.erase(item)
				item.queue_free()
	var new_sector := int(world_distance / SECTOR_LENGTH) + 1
	if new_sector > sector:
		sector = new_sector
		message_label.text = "SECTOR %02d // NEW SIGNAL DETECTED" % sector
		if sector % 5 == 0 and not boss_active:
			_spawn_boss()
			boss_active = true
	_update_hud()

func _spawn_boss() -> void:
	var boss := MeshInstance3D.new()
	var boss_mesh := SphereMesh.new()
	boss_mesh.radius = 3.2
	boss_mesh.height = 5.2
	boss.mesh = boss_mesh
	boss.position = Vector3(0, 1, -48)
	var boss_mat := StandardMaterial3D.new()
	boss_mat.albedo_color = Color(0.48, 0.08, 0.7)
	boss_mat.emission_enabled = true
	boss_mat.emission = Color(0.22, 0.02, 0.5)
	boss.material_override = boss_mat
	add_child(boss)
	message_label.text = "GUARDIAN DETECTED // VEX-01"
	var tween := create_tween()
	tween.tween_property(boss, "position:z", 4.0, 8.0)
	tween.tween_property(boss, "scale", Vector3(1.2, 1.2, 1.2), 0.5)
	tween.tween_callback(func(): message_label.text = "GUARDIAN ENGAGED // KEEP MOVING")
	tween.tween_callback(func(): boss_active = false)

func _update_hud() -> void:
	hud_label.text = "SECTOR %02d     HULL %d%%     CREDITS %d     MINERALS %d" % [sector, health, credits, minerals]

func _end_run() -> void:
	game_over = true
	_save_game()
	message_label.text = "SHIP DISABLED // TAP RESTART"
	var restart := Button.new()
	restart.text = "RESTART RUN"
	restart.position = Vector2(520, 420)
	restart.pressed.connect(func(): get_tree().reload_current_scene())
	ui_layer.add_child(restart)

func _save_game() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("pilot", "credits", credits)
	cfg.set_value("pilot", "minerals", minerals)
	cfg.set_value("pilot", "best_sector", sector)
	cfg.save(SAVE_PATH)

func _load_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		credits = int(cfg.get_value("pilot", "credits", 0))
		minerals = int(cfg.get_value("pilot", "minerals", 0))

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_save_game()
