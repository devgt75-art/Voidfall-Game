extends CharacterBody2D

signal died
const PROJECTILE = preload("res://scripts/projectile.gd")
var speed := 300.0
var max_health := 100.0
var health := 100.0
var fire_timer := 0.0
var touch_target := Vector2.ZERO
var dragging := false
var invulnerable := 0.0
var facing := 1.0

func _ready() -> void:
    collision_layer = 1
    collision_mask = 0
    var shape := CollisionShape2D.new()
    var circle := CircleShape2D.new()
    circle.radius = 19
    shape.shape = circle
    add_child(shape)

func _physics_process(delta: float) -> void:
    var direction := Input.get_vector("ui_left","ui_right","ui_up","ui_down")
    if dragging:
        direction = global_position.direction_to(touch_target)
        if global_position.distance_to(touch_target) < 12:
            direction = Vector2.ZERO
    velocity = direction * speed
    if direction.x != 0:
        facing = signf(direction.x)
    move_and_slide()
    position.x = clampf(position.x, 25, 695)
    position.y = clampf(position.y, 150, 1240)
    fire_timer -= delta
    invulnerable = maxf(0.0, invulnerable - delta)
    if fire_timer <= 0:
        _shoot_nearest()
        fire_timer = 0.48
    queue_redraw()

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        dragging = event.pressed
        if event.pressed:
            touch_target = get_global_mouse_position()
    elif event is InputEventScreenDrag:
        touch_target = get_global_mouse_position()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        dragging = event.pressed
        if event.pressed:
            touch_target = get_global_mouse_position()
    elif event is InputEventMouseMotion and dragging:
        touch_target = get_global_mouse_position()

func _shoot_nearest() -> void:
    var nearest: Node2D
    var best := 520.0
    for node in get_tree().get_nodes_in_group("enemies"):
        if not is_instance_valid(node):
            continue
        var d := global_position.distance_to(node.global_position)
        if d < best:
            best = d
            nearest = node
    if nearest:
        var shot: Area2D = PROJECTILE.new()
        shot.global_position = global_position
        shot.direction = global_position.direction_to(nearest.global_position)
        get_parent().add_child(shot)

func take_damage(amount: float) -> void:
    if invulnerable > 0:
        return
    health -= amount
    invulnerable = 0.65
    if health <= 0:
        died.emit()
    queue_redraw()

func _draw() -> void:
    var glow := Color(0.10,0.78,1.0,0.12)
    draw_circle(Vector2.ZERO, 34, glow)
    draw_circle(Vector2.ZERO, 25, Color("#174c91"))
    draw_colored_polygon(PackedVector2Array([Vector2(0,-25),Vector2(20,0),Vector2(0,25),Vector2(-20,0)]), Color("#65eaff"))
    draw_colored_polygon(PackedVector2Array([Vector2(0,-15),Vector2(11,0),Vector2(0,15),Vector2(-11,0)]), Color("#f0fdff"))
    draw_circle(Vector2(0,-2), 5, Color.WHITE)
    if invulnerable > 0:
        draw_arc(Vector2.ZERO, 39, 0, TAU, 48, Color(0.3,0.9,1,0.8), 2.0)
