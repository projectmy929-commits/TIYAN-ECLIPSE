extends CharacterBody3D
class_name TiyanPlayer

signal laser_fired(laser: Area3D)

@export var move_speed: float = 10.0
@export var lane_limit: float = 8.0
@export var fire_interval: float = 0.28
var fire_timer := 0.0
var boost_timer := 0.0

func _ready() -> void:
	var collider := CollisionShape3D.new()
	var capsule_shape := CapsuleShape3D.new()
	capsule_shape.radius = 0.48
	capsule_shape.height = 1.8
	collider.shape = capsule_shape
	add_child(collider)
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.48
	capsule.height = 1.8
	body.mesh = capsule
	var suit := StandardMaterial3D.new()
	suit.albedo_color = Color(0.12, 0.28, 0.55)
	suit.emission_enabled = true
	suit.emission = Color(0.02, 0.35, 0.55)
	body.material_override = suit
	add_child(body)
	var visor := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.36
	sphere.height = 0.72
	visor.mesh = sphere
	visor.position = Vector3(0, 0.78, -0.12)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.08, 0.85, 1.0)
	glass.metallic = 0.7
	glass.emission_enabled = true
	glass.emission = Color(0.02, 0.3, 0.55)
	visor.material_override = glass
	add_child(visor)

func _physics_process(delta: float) -> void:
	fire_timer = maxf(0.0, fire_timer - delta)
	boost_timer = maxf(0.0, boost_timer - delta)
	var direction := Vector2(Input.get_action_strength("move_right") - Input.get_action_strength("move_left"), Input.get_action_strength("move_down") - Input.get_action_strength("move_up"))
	var speed := move_speed * (1.65 if Input.is_action_pressed("boost") or boost_timer > 0.0 else 1.0)
	position.x = clampf(position.x + direction.x * speed * delta, -lane_limit, lane_limit)
	position.y = clampf(position.y - direction.y * speed * delta, -3.0, 5.0)
	velocity = Vector3.ZERO
	move_and_slide()
	if Input.is_action_pressed("fire") and fire_timer <= 0.0:
		fire_timer = fire_interval
		fire_laser()

func fire_laser() -> void:
	var laser := Area3D.new()
	laser.collision_layer = 2
	laser.collision_mask = 4
	var laser_mesh := CylinderMesh.new()
	laser_mesh.top_radius = 0.08
	laser_mesh.bottom_radius = 0.08
	laser_mesh.height = 1.8
	var visual := MeshInstance3D.new()
	visual.mesh = laser_mesh
	visual.rotation_degrees.x = 90
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.2, 0.95, 1.0)
	material.emission_enabled = true
	material.emission = Color(0.1, 0.8, 1.0)
	visual.material_override = material
	laser.add_child(visual)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.35
	collision.shape = shape
	laser.add_child(collision)
	laser.position = global_position + Vector3(0, 0, -1.8)
	get_tree().current_scene.add_child(laser)
	laser_fired.emit(laser)
	var tween := create_tween()
	tween.tween_property(laser, "position:z", laser.position.z - 70.0, 0.65)
	tween.tween_callback(laser.queue_free)

func activate_boost() -> void:
	boost_timer = 2.5
