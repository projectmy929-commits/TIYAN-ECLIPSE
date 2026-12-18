extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/Player.gd")
const SAVE_PATH = "user://tiyan_save.cfg"
const SECTOR_LENGTH := 650.0
const CAMPAIGN_SECTORS := 20
const BOSS_SECTORS := [5, 10, 15, 20]

var player: TiyanPlayer
var camera: Camera3D
var world_distance := 0.0
var sector := 1
var credits := 0
var minerals := 0
var health := 100
var max_health := 100
var laser_level := 1
var boost_level := 1
var game_over := false
var campaign_complete := false
var ui_layer: CanvasLayer
var hud_label: Label
var message_label: Label
var mission_label: Label
var objects: Array[Area3D] = []
var spawn_clock := 0.0
var boss_active := false
var boss_node: Area3D
var boss_health := 0
var boss_max_health := 0
var boss_count := 0
var upgrade_panel: PanelContainer
var upgrade_label: Label
var sfx_player: AudioStreamPlayer
var audio_enabled := true

func _ready() -> void:
	_load_save()
	_build_world()
	_build_player()
	_build_camera()
	_build_audio()
	_build_ui()
	_spawn_initial_objects()
	_update_hud()
	_update_upgrade_text()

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
	player.laser_fired.connect(_on_player_laser_fired)
	player.fire_interval = maxf(0.12, 0.28 - float(maxi(0, laser_level - 1)) * 0.035)
	player.move_speed = 10.0 + float(maxi(0, boost_level - 1)) * 1.2
	add_child(player)

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.position = Vector3(0, 5.0, 17.5)
	camera.rotation_degrees = Vector3(-12, 0, 0)
	camera.current = true
	add_child(camera)

func _build_audio() -> void:
	sfx_player = AudioStreamPlayer.new()
	sfx_player.volume_db = -9.0
	add_child(sfx_player)

func _make_tone(frequency: float, duration: float, volume := 0.22) -> AudioStreamWAV:
	var rate := 22050
	var count := int(rate * duration)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i in range(count):
		var fade := 1.0 - float(i) / maxf(1.0, float(count))
		var sample := int(sin(TAU * frequency * float(i) / float(rate)) * volume * fade * 32767.0)
		bytes.encode_s16(i * 2, sample)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = bytes
	return wav

func _play_sfx(frequency: float, duration := 0.12) -> void:
	if not audio_enabled or not is_instance_valid(sfx_player):
		return
	sfx_player.stream = _make_tone(frequency, duration)
	sfx_player.play()

func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(root)
	hud_label = Label.new()
	hud_label.position = Vector2(24, 18)
	hud_label.add_theme_font_size_override("font_size", 22)
	hud_label.add_theme_color_override("font_color", Color(0.55, 0.92, 1))
	root.add_child(hud_label)
	message_label = Label.new()
	message_label.text = "TIYAN SECTOR // PILOT ONLINE"
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	message_label.position.y = 72
	message_label.add_theme_font_size_override("font_size", 18)
	root.add_child(message_label)
	mission_label = Label.new()
	mission_label.position = Vector2(24, 52)
	mission_label.add_theme_font_size_override("font_size", 15)
	mission_label.add_theme_color_override("font_color", Color(0.95, 0.72, 0.35))
	root.add_child(mission_label)
	_add_touch_button(root, "◀", Vector2(24, -105), "move_left")
	_add_touch_button(root, "▶", Vector2(112, -105), "move_right")
	_add_touch_button(root, "▲", Vector2(68, -190), "move_up")
	_add_touch_button(root, "▼", Vector2(68, -20), "move_down")
	_add_touch_button(root, "FIRE", Vector2(-130, -105), "fire", true)
	_add_touch_button(root, "BOOST", Vector2(-130, -190), "boost", true)
	var upgrades_button := Button.new()
	upgrades_button.text = "UPGRADES"
	upgrades_button.position = Vector2(24, 112)
	upgrades_button.size = Vector2(140, 44)
	upgrades_button.pressed.connect(_toggle_upgrades)
	root.add_child(upgrades_button)
	var sound_button := Button.new()
	sound_button.text = "SOUND: ON"
	sound_button.position = Vector2(176, 112)
	sound_button.size = Vector2(130, 44)
	sound_button.pressed.connect(_toggle_sound.bind(sound_button))
	root.add_child(sound_button)
	_build_upgrade_panel(root)

func _build_upgrade_panel(root: Control) -> void:
	upgrade_panel = PanelContainer.new()
	upgrade_panel.set_anchors_preset(Control.PRESET_CENTER)
	upgrade_panel.position = Vector2(-180, -175)
	upgrade_panel.size = Vector2(360, 350)
	upgrade_panel.visible = false
	root.add_child(upgrade_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	upgrade_panel.add_child(box)
	var title := Label.new()
	title.text = "PILOT HANGAR // SHIP UPGRADES"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	box.add_child(title)
	upgrade_label = Label.new()
	box.add_child(upgrade_label)
	var hull_button := Button.new()
	hull_button.text = "REINFORCE HULL  //  40 CREDITS"
	hull_button.pressed.connect(_buy_hull)
	box.add_child(hull_button)
	var laser_button := Button.new()
	laser_button.text = "LASER POWER +  //  60 CREDITS"
	laser_button.pressed.connect(_buy_laser)
	box.add_child(laser_button)
	var boost_button := Button.new()
	boost_button.text = "BOOST ENGINE +  //  50 CREDITS"
	boost_button.pressed.connect(_buy_boost)
	box.add_child(boost_button)
	var close_button := Button.new()
	close_button.text = "CLOSE HANGAR"
	close_button.pressed.connect(_toggle_upgrades)
	box.add_child(close_button)

func _toggle_upgrades() -> void:
	upgrade_panel.visible = not upgrade_panel.visible
	if is_instance_valid(player):
		player.set_physics_process(not upgrade_panel.visible and not game_over)
	_update_upgrade_text()

func _update_upgrade_text() -> void:
	if is_instance_valid(upgrade_label):
		upgrade_label.text = "CREDITS: %d     MINERALS: %d\nHULL: %d/%d     LASER LEVEL: %d     BOOST LEVEL: %d" % [credits, minerals, health, max_health, laser_level, boost_level]

func _toggle_sound(button: Button) -> void:
	audio_enabled = not audio_enabled
	button.text = "SOUND: ON" if audio_enabled else "SOUND: OFF"
	if audio_enabled:
		_play_sfx(660.0)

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
		_play_sfx(880.0)
	else:
		health -= 15
		message_label.text = "HULL IMPACT // DAMAGE -15"
		_play_sfx(120.0, 0.2)
	item.queue_free()
	objects.erase(item)
	_update_hud()
	_update_upgrade_text()
	_save_game()
	if health <= 0:
		_end_run()

func _process(delta: float) -> void:
	if game_over or upgrade_panel.visible:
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
	var new_sector := mini(int(world_distance / SECTOR_LENGTH) + 1, CAMPAIGN_SECTORS)
	if new_sector > sector:
		sector = new_sector
		message_label.text = "SECTOR %02d // %s" % [sector, _mission_name(sector)]
		_play_sfx(520.0, 0.25)
		if BOSS_SECTORS.has(sector) and not boss_active:
			_spawn_boss()
	if world_distance >= SECTOR_LENGTH * CAMPAIGN_SECTORS and boss_count >= 4 and not campaign_complete:
		_complete_campaign()
	_update_hud()

func _mission_name(level: int) -> String:
	var missions := ["Debris Run", "Signal Hunt", "Crystal Route", "Dark Nebula", "Guardian Gate"]
	return missions[(level - 1) % missions.size()]

func _spawn_boss() -> void:
	boss_active = true
	boss_health = 3 + int(sector / 5)
	boss_max_health = boss_health
	boss_node = Area3D.new()
	boss_node.position = Vector3(0, 1, -48)
	var boss_mesh := SphereMesh.new()
	boss_mesh.radius = 3.2
	boss_mesh.height = 5.2
	var visual := MeshInstance3D.new()
	visual.mesh = boss_mesh
	var boss_mat := StandardMaterial3D.new()
	boss_mat.albedo_color = Color(0.48, 0.08, 0.7)
	boss_mat.emission_enabled = true
	boss_mat.emission = Color(0.22, 0.02, 0.5)
	visual.material_override = boss_mat
	boss_node.add_child(visual)
	var collision := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 3.4
	collision.shape = sphere
	boss_node.add_child(collision)
	boss_node.collision_layer = 4
	boss_node.collision_mask = 0
	add_child(boss_node)
	message_label.text = "GUARDIAN %d/4 // HIT IT WITH LASERS" % (boss_count + 1)
	_play_sfx(180.0, 0.4)
	var tween := create_tween()
	tween.tween_property(boss_node, "position:z", 2.0, 10.0)
	tween.tween_callback(_boss_escape)

func _on_player_laser_fired(laser: Area3D) -> void:
	if is_instance_valid(boss_node) and boss_active:
		laser.area_entered.connect(_on_laser_hit_boss)

func _on_laser_hit_boss(area: Area3D) -> void:
	if area != boss_node or not boss_active:
		return
	boss_health -= maxi(1, laser_level)
	_play_sfx(740.0, 0.08)
	message_label.text = "GUARDIAN SHIELD %d%%" % int(100.0 * float(boss_health) / float(boss_max_health))
	if boss_health <= 0:
		boss_count += 1
		credits += 30
		minerals += 3
		boss_active = false
		boss_node.queue_free()
		boss_node = null
		message_label.text = "GUARDIAN DEFEATED // +30 CREDITS"
		_play_sfx(980.0, 0.35)
		_save_game()
		_update_upgrade_text()

func _boss_escape() -> void:
	if boss_active and is_instance_valid(boss_node):
		boss_active = false
		boss_node.queue_free()
		boss_node = null
		health = maxi(0, health - 20)
		message_label.text = "GUARDIAN ESCAPED // HULL -20"
		_update_hud()
		_save_game()
		if health <= 0:
			_end_run()

func _buy_hull() -> void:
	if credits < 40 or max_health >= 160:
		message_label.text = "NEED 40 CREDITS // HULL LIMIT 160"
		return
	credits -= 40
	max_health += 20
	health = mini(max_health, health + 30)
	_upgrade_feedback("HULL REINFORCED")

func _buy_laser() -> void:
	if credits < 60 or laser_level >= 4:
		message_label.text = "NEED 60 CREDITS // LASER LIMIT 4"
		return
	credits -= 60
	laser_level += 1
	player.fire_interval = maxf(0.12, player.fire_interval - 0.035)
	_upgrade_feedback("LASER POWER INCREASED")

func _buy_boost() -> void:
	if credits < 50 or boost_level >= 4:
		message_label.text = "NEED 50 CREDITS // BOOST LIMIT 4"
		return
	credits -= 50
	boost_level += 1
	player.move_speed += 1.2
	_upgrade_feedback("BOOST ENGINE UPGRADED")

func _upgrade_feedback(text_value: String) -> void:
	message_label.text = text_value
	_play_sfx(600.0, 0.2)
	_update_hud()
	_update_upgrade_text()
	_save_game()

func _update_hud() -> void:
	if is_instance_valid(hud_label):
		hud_label.text = "SECTOR %02d/20   HULL %d/%d   CREDITS %d   MINERALS %d   GUARDIANS %d/4" % [sector, health, max_health, credits, minerals, boss_count]
	if is_instance_valid(mission_label):
		mission_label.text = "MISSION: " + _mission_name(sector)

func _complete_campaign() -> void:
	campaign_complete = true
	game_over = true
	if is_instance_valid(player):
		player.set_physics_process(false)
	_save_game()
	message_label.text = "ECLIPSE CAMPAIGN COMPLETE // ALL 4 GUARDIANS CLEARED"
	_play_sfx(1100.0, 0.6)
	_show_end_button("CAMPAIGN CLEARED")

func _end_run() -> void:
	game_over = true
	if is_instance_valid(player):
		player.set_physics_process(false)
	_save_game()
	message_label.text = "SHIP DISABLED // RUN OVER"
	_show_end_button("RESTART RUN")

func _show_end_button(caption: String) -> void:
	var restart := Button.new()
	restart.text = caption + "  //  PLAY AGAIN"
	restart.set_anchors_preset(Control.PRESET_CENTER)
	restart.position = Vector2(-180, 175)
	restart.size = Vector2(360, 58)
	restart.pressed.connect(func(): get_tree().reload_current_scene())
	ui_layer.add_child(restart)

func _save_game() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value("pilot", "credits", credits)
	cfg.set_value("pilot", "minerals", minerals)
	cfg.set_value("pilot", "best_sector", maxi(int(cfg.get_value("pilot", "best_sector", 1)), sector))
	cfg.set_value("pilot", "world_distance", world_distance)
	cfg.set_value("pilot", "health", health)
	cfg.set_value("pilot", "boss_count", boss_count)
	cfg.set_value("pilot", "max_health", max_health)
	cfg.set_value("pilot", "laser_level", laser_level)
	cfg.set_value("pilot", "boost_level", boost_level)
	cfg.save(SAVE_PATH)

func _load_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		credits = int(cfg.get_value("pilot", "credits", 0))
		minerals = int(cfg.get_value("pilot", "minerals", 0))
		max_health = int(cfg.get_value("pilot", "max_health", 100))
		health = max_health
		laser_level = int(cfg.get_value("pilot", "laser_level", 1))
		boost_level = int(cfg.get_value("pilot", "boost_level", 1))
		world_distance = maxf(0.0, float(cfg.get_value("pilot", "world_distance", 0.0)))
		sector = clampi(int(world_distance / SECTOR_LENGTH) + 1, 1, CAMPAIGN_SECTORS)
		health = clampi(int(cfg.get_value("pilot", "health", max_health)), 1, max_health)
		boss_count = clampi(int(cfg.get_value("pilot", "boss_count", 0)), 0, 4)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_save_game()
