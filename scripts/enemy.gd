extends Area2D
class_name VoidfallEnemy

signal died

var target: Node2D
var speed := 90.0
var health := 2.0
var contact_damage := 12.0
var hit_flash := 0.0
var attack_timer := 0.0
var wobble := randf() * TAU

func _ready() -> void:
    add_to_group("enemies")
    collision_layer = 2
    collision_mask = 0
    var collision := CollisionShape2D.new()
    var shape := CircleShape2D.new()
    shape.radius = 17.0
    collision.shape = shape
    add_child(collision)

func _physics_process(delta: float) -> void:
    if not is_instance_valid(target):
        return
    wobble += delta * 4.0
    var to_target := global_position.direction_to(target.global_position)
    global_position += (to_target * speed + Vector2(0, sin(wobble) * 10.0)) * delta
    hit_flash = maxf(0.0, hit_flash - delta)
    attack_timer -= delta
    if global_position.distance_to(target.global_position) < 35.0 and attack_timer <= 0.0:
        if target.has_method("take_damage"):
            target.take_damage(contact_damage)
        attack_timer = 0.82
    queue_redraw()

func take_hit(damage: float) -> void:
    health -= damage
    hit_flash = 0.14
    if health <= 0.0:
        died.emit()
        queue_free()

func _draw() -> void:
    var tint := Color("#ffffff") if hit_flash > 0.0 else Color("#ff477e")
    draw_circle(Vector2.ZERO, 30.0, Color(1.0,0.05,0.32,0.10))
    draw_circle(Vector2.ZERO, 19.0, Color("#741b55"))
    draw_colored_polygon(PackedVector2Array([Vector2(0,-20), Vector2(17,-5), Vector2(13,15), Vector2(-13,15), Vector2(-17,-5)]), tint)
    draw_circle(Vector2(-6,-2), 3.5, Color("#fff1f7"))
    draw_circle(Vector2(6,-2), 3.5, Color("#fff1f7"))
