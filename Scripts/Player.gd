extends CharacterBody2D
## Nhân vật người chơi phong cách chibi pixel art (đội mũ rơm giống ảnh mẫu!)

@export var speed: float = 250.0

var nearby_interactables: Array[Interactable] = []
var current_target: Interactable = null
var facing_dir: Vector2 = Vector2.DOWN
var walk_time: float = 0.0

func _ready() -> void:
	collision_layer = 1
	collision_mask = 1
	GameManager.ui_open_changed.connect(func(_open: bool):
		velocity = Vector2.ZERO
		walk_time = 0.0
		Input.action_release("move_left")
		Input.action_release("move_right")
		Input.action_release("move_up")
		Input.action_release("move_down")
		Input.action_release("interact")
	)
	var detector := Area2D.new()
	detector.collision_layer = 0
	detector.collision_mask = 2
	detector.monitoring = true
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 58.0
	shape.shape = circle
	detector.add_child(shape)
	detector.area_entered.connect(_on_area_entered)
	detector.area_exited.connect(_on_area_exited)
	add_child(detector)

func _physics_process(delta: float) -> void:
	if GameManager.is_ui_open or not get_window().has_focus():
		velocity = Vector2.ZERO
		walk_time = 0.0
		return

	var dx := 0.0
	var dy := 0.0
	if Input.is_action_pressed("move_left"):
		dx -= 1.0
	if Input.is_action_pressed("move_right"):
		dx += 1.0
	if Input.is_action_pressed("move_up"):
		dy -= 1.0
	if Input.is_action_pressed("move_down"):
		dy += 1.0
	var input_vec := Vector2(dx, dy).normalized()
	velocity = input_vec * speed
	if input_vec.length() > 0.01:
		facing_dir = input_vec
		walk_time += delta * 11.0
	else:
		velocity = Vector2.ZERO
		walk_time = 0.0
	move_and_slide()
	_update_nearest_target()
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if GameManager.is_ui_open:
		return
	if event.is_action_pressed("interact"):
		if current_target != null and is_instance_valid(current_target):
			SoundManager.play_click()
			current_target.interact(self)

func _on_area_entered(area: Area2D) -> void:
	if area is Interactable and not nearby_interactables.has(area):
		nearby_interactables.append(area)

func _on_area_exited(area: Area2D) -> void:
	if area is Interactable:
		area.set_highlighted(false)
		nearby_interactables.erase(area)

func _update_nearest_target() -> void:
	var best: Interactable = null
	var best_dist := INF
	for item in nearby_interactables:
		if not is_instance_valid(item):
			continue
		var d := global_position.distance_to(item.global_position)
		if d < best_dist:
			best_dist = d
			best = item
	if best != current_target:
		if current_target != null and is_instance_valid(current_target):
			current_target.set_highlighted(false)
		current_target = best
	if current_target != null:
		current_target.set_highlighted(true)

func _draw() -> void:
	var bob := sin(walk_time) * 2.5 if walk_time > 0.0 else 0.0
	PixelArt.draw_chibi_character(
		self,
		Vector2.ZERO,
		Color("#E5A982"), # da ấm
		Color("#3B2219"), # tóc nâu đậm
		Color("#B54434"), # áo đỏ gạch ấm
		Color("#3C4858"), # quần xanh đậm
		Color("#A36B4F"), # mũ rơm/nâu giống ảnh mẫu
		true,
		true,
		bob,
		facing_dir,
		walk_time,
		false
	)
