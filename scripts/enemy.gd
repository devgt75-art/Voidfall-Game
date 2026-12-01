extends Area2D

signal died
var target: Node2D
var speed := 90.0
var health := 2.0
var hit_flash := 0.0
var attack_timer := 0.0

func _ready() -> void:
    add_to_group("enemies")
    var c := CollisionShape2D.new()
    var shape := CircleShape2D.new()
    shape.radius = 17
    c.shape = shape
    add_child(c)

func _physics_process(delta: float) -> void:
    if not is_instance_valid(target):
        return
    global_position += global_position.direction_to(target.global_position) * speed * delta
    hit_flash = maxf(0.0, hit_flash - delta)
    attack_timer -= delta
    if global_position.distance_to(target.global_position) < 34 and attack_timer <= 0:
        target.take_damage(12.0)
        attack_timer = 0.8
    queue_redraw()

func take_hit(damage: float) -> void:
    health -= damage
    hit_flash = 0.12
    if health <= 0:
        died.emit()
        queue_free()

func _draw() -> void:
    var c := Color("#ffffff") if hit_flash > 0 else Color("#ff477e")
    draw_circle(Vector2.ZERO, 29, Color(1.0,0.05,0.32,0.10))
    draw_circle(Vector2.ZERO, 18, Color("#741b55"))
    draw_colored_polygon(PackedVector2Array([Vector2(0,-20),Vector2(17,-5),Vector2(13,15),Vector2(-13,15),Vector2(-17,-5)]), c)
    draw_circle(Vector2(-6,-2), 3.5, Color("#fff1f7"))
    draw_circle(Vector2(6,-2), 3.5, Color("#fff1f7"))
