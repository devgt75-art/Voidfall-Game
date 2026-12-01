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
var animation_time := 0.0
var aim_direction := Vector2.UP
var shot_flash := 0.0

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
    animation_time += delta
    shot_flash = maxf(0.0, shot_flash - delta)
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
    position.y = clampf(position.y, 150.0, 1170.0)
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
        aim_direction = global_position.direction_to(nearest.global_position)
        shot_flash = 0.10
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
    var hover := sin(animation_time * 7.0) * 2.5
    var flame := 10.0 + absf(sin(animation_time * 18.0)) * 11.0
    draw_circle(Vector2(0,hover),43.0,Color(0.10,0.78,1.0,0.055))
    draw_arc(Vector2(0,hover),37.0,animation_time * 0.8,animation_time * 0.8 + TAU * 0.72,48,Color(0.22,0.88,1.0,0.48),2.0)
    draw_arc(Vector2(0,hover),31.0,-animation_time * 1.3,-animation_time * 1.3 + TAU * 0.34,32,Color(0.58,0.30,1.0,0.8),2.0)
    draw_colored_polygon(PackedVector2Array([Vector2(-10,16),Vector2(-23,29),Vector2(-16,4)]),Color("#3988d8"))
    draw_colored_polygon(PackedVector2Array([Vector2(10,16),Vector2(23,29),Vector2(16,4)]),Color("#3988d8"))
    draw_colored_polygon(PackedVector2Array([Vector2(-5,17),Vector2(0,17 + flame),Vector2(5,17)]),Color(0.15,0.85,1.0,0.78))
    draw_colored_polygon(PackedVector2Array([Vector2(-2,19),Vector2(0,19 + flame * 0.62),Vector2(2,19)]),Color("#f0fdff"))
    draw_colored_polygon(PackedVector2Array([Vector2(0,-27),Vector2(23,-5),Vector2(17,19),Vector2(0,27),Vector2(-17,19),Vector2(-23,-5)]),Color("#174c91"))
    draw_colored_polygon(PackedVector2Array([Vector2(0,-25),Vector2(18,-5),Vector2(13,15),Vector2(0,21),Vector2(-13,15),Vector2(-18,-5)]),body_color)
    draw_colored_polygon(PackedVector2Array([Vector2(0,-17),Vector2(10,-4),Vector2(0,11),Vector2(-10,-4)]),Color("#f0fdff"))
    draw_line(Vector2.ZERO,aim_direction * 32.0,Color(0.25,0.9,1.0,0.75),3.0)
    draw_circle(aim_direction * 31.0,5.0 + shot_flash * 35.0,Color(0.40,0.95,1.0,0.75))
    draw_circle(Vector2(0,-3),4.0,Color.WHITE)
    if invulnerable > 0.0:
        draw_arc(Vector2.ZERO,46.0,animation_time * 2.0,animation_time * 2.0 + TAU * 0.9,64,Color(0.3,0.9,1,0.8),2.0)
