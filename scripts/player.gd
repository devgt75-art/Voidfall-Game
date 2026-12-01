extends CharacterBody2D
class_name VoidfallPlayer

signal died

const PROJECTILE = preload("res://scripts/projectile.gd")
var speed := 300.0
var max_health := 100.0
var health := 100.0
var damage := 1.0
var fire_interval := 0.48
var fire_timer := 0.0
var touch_target := Vector2.ZERO
var dragging := false
var invulnerable := 0.0
var facing := 1.0
var dead := false

func _ready() -> void:
    collision_layer = 1
    collision_mask = 0
    var shape := CollisionShape2D.new()
    var circle := CircleShape2D.new()
    circle.radius = 19
    shape.shape = circle
    add_child(shape)

func _physics_process(delta: float) -> void:
    if dead:
        return
    var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    if Input.is_key_pressed(KEY_A):
        direction.x -= 1.0
    if Input.is_key_pressed(KEY_D):
        direction.x += 1.0
    if Input.is_key_pressed(KEY_W):
        direction.y -= 1.0
    if Input.is_key_pressed(KEY_S):
        direction.y += 1.0
    if dragging:
        direction = global_position.direction_to(touch_target)
        if global_position.distance_to(touch_target) < 12.0:
            direction = Vector2.ZERO
    direction = direction.normalized()
    velocity = direction * speed
    if direction.x != 0.0:
        facing = signf(direction.x)
    move_and_slide()
    position.x = clampf(position.x, 25.0, 695.0)
    position.y = clampf(position.y, 150.0, 1240.0)
    fire_timer -= delta
    invulnerable = maxf(0.0, invulnerable - delta)
    if fire_timer <= 0.0:
        _shoot_nearest()
        fire_timer = fire_interval
    queue_redraw()

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        dragging = event.pressed
        if event.pressed:
            touch_target = _screen_to_world(event.position)
    elif event is InputEventScreenDrag:
        touch_target = _screen_to_world(event.position)
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        dragging = event.pressed
        if event.pressed:
            touch_target = get_global_mouse_position()
    elif event is InputEventMouseMotion and dragging:
        touch_target = get_global_mouse_position()

func _screen_to_world(screen_position: Vector2) -> Vector2:
    return get_viewport().get_canvas_transform().affine_inverse() * screen_position

func _shoot_nearest() -> void:
    var nearest: Node2D
    var best := 520.0
    for node in get_tree().get_nodes_in_group("enemies"):
        if not is_instance_valid(node):
            continue
        var distance := global_position.distance_to(node.global_position)
        if distance < best:
            best = distance
            nearest = node
    if is_instance_valid(nearest):
        var shot: VoidfallProjectile = PROJECTILE.new()
        shot.global_position = global_position
        shot.direction = global_position.direction_to(nearest.global_position)
        shot.damage = damage
        get_parent().add_child(shot)
        AudioManager.play_shoot()

func take_damage(amount: float) -> void:
    if invulnerable > 0.0 or dead:
        return
    health = maxf(0.0, health - amount)
    AudioManager.play_hit()
    invulnerable = 0.72
    if health <= 0.0:
        dead = true
        died.emit()
    queue_redraw()

func heal(amount: float) -> void:
    health = minf(max_health, health + amount)

func _draw() -> void:
    var blink := invulnerable > 0.0 and int(Time.get_ticks_msec() / 75) % 2 == 0
    var body_color := Color("#ffffff") if blink else Color("#65eaff")
    draw_circle(Vector2.ZERO, 36.0, Color(0.10, 0.78, 1.0, 0.10))
    draw_circle(Vector2.ZERO, 25.0, Color("#174c91"))
    draw_colored_polygon(PackedVector2Array([Vector2(0,-25), Vector2(20,0), Vector2(0,25), Vector2(-20,0)]), body_color)
    draw_colored_polygon(PackedVector2Array([Vector2(0,-15), Vector2(11,0), Vector2(0,15), Vector2(-11,0)]), Color("#f0fdff"))
    draw_circle(Vector2(0,-2), 5.0, Color.WHITE)
    if invulnerable > 0.0:
        draw_arc(Vector2.ZERO, 40.0, 0.0, TAU, 48, Color(0.3,0.9,1,0.8), 2.0)
