extends Area2D
class_name VoidfallEnemy

signal died

var target: Node2D
var kind := "stalker"
var is_boss := false
var speed := 90.0
var max_health := 2.0
var health := 2.0
var contact_damage := 12.0
var hit_flash := 0.0
var attack_timer := 0.0
var wobble := randf() * TAU
var age := 0.0
var spin := 0.0

func configure_type(enemy_kind: String, wave: int) -> void:
    kind = enemy_kind
    match kind:
        "runner":
            speed = 155.0 + float(wave) * 2.0
            max_health = 1.5 + float(wave) * 0.18
            contact_damage = 8.0 + float(wave) * 0.45
        "tank":
            speed = 48.0 + float(wave) * 0.7
            max_health = 7.0 + float(wave) * 0.9
            contact_damage = 18.0 + float(wave) * 0.65
        _:
            speed = 88.0 + float(wave) * 1.3
            max_health = 2.5 + float(wave) * 0.3
            contact_damage = 11.0 + float(wave) * 0.5
    health = max_health

func configure_boss(wave: int) -> void:
    is_boss = true
    kind = "boss"
    speed = 43.0 + float(wave) * 0.8
    max_health = 95.0 + float(wave) * 16.0
    health = max_health
    contact_damage = 26.0 + float(wave)
    scale = Vector2(1.75,1.75)

func _ready() -> void:
    add_to_group("enemies")
    collision_layer = 2
    collision_mask = 0
    var collision := CollisionShape2D.new()
    var shape := CircleShape2D.new()
    shape.radius = 25.0 if is_boss else (22.0 if kind == "tank" else 17.0)
    collision.shape = shape
    add_child(collision)

func _physics_process(delta: float) -> void:
    if not is_instance_valid(target):
        return
    age += delta
    wobble += delta * (2.0 if is_boss else 4.0)
    spin += delta * (0.65 if is_boss else 1.8)
    var to_target := global_position.direction_to(target.global_position)
    var drift := Vector2(0,sin(wobble) * (18.0 if is_boss else 10.0))
    if is_boss:
        drift += Vector2(cos(wobble * 0.7) * 24.0,0)
    global_position += (to_target * speed + drift) * delta
    hit_flash = maxf(0.0, hit_flash - delta)
    attack_timer -= delta
    if global_position.distance_to(target.global_position) < (52.0 if is_boss else 35.0) and attack_timer <= 0.0:
        if target.has_method("take_damage"):
            target.take_damage(contact_damage)
        attack_timer = 0.82 if not is_boss else 0.58
    queue_redraw()

func take_hit(damage: float) -> void:
    health -= damage
    hit_flash = 0.14
    if health <= 0.0:
        died.emit()
        queue_free()

func _draw() -> void:
    var flash := hit_flash > 0.0
    if is_boss:
        _draw_boss(flash)
    elif kind == "tank":
        _draw_tank(flash)
    elif kind == "runner":
        _draw_runner(flash)
    else:
        _draw_stalker(flash)

func _draw_boss(flash: bool) -> void:
    var core := Color.WHITE if flash else Color("#ffb347")
    draw_circle(Vector2.ZERO,47.0,Color(1.0,0.24,0.05,0.10))
    draw_arc(Vector2.ZERO,39.0,spin,spin + TAU * 0.78,64,Color("#ffb347"),3.0)
    draw_arc(Vector2.ZERO,51.0,-spin * 0.7,-spin * 0.7 + TAU * 0.68,64,Color("#ff477e"),2.0)
    for i in range(6):
        var angle := spin + TAU * float(i) / 6.0
        var p := Vector2(cos(angle),sin(angle)) * 34.0
        draw_circle(p,6.0,Color("#fff0ce"))
    draw_colored_polygon(PackedVector2Array([Vector2(0,-32),Vector2(29,-17),Vector2(34,17),Vector2(0,35),Vector2(-34,17),Vector2(-29,-17)]),Color("#8b2c4e"))
    draw_colored_polygon(PackedVector2Array([Vector2(0,-23),Vector2(19,-11),Vector2(22,12),Vector2(0,24),Vector2(-22,12),Vector2(-19,-11)]),core)
    draw_circle(Vector2.ZERO,9.0,Color("#fff8e8"))

func _draw_tank(flash: bool) -> void:
    var tint := Color.WHITE if flash else Color("#c47bff")
    draw_circle(Vector2.ZERO,35.0,Color(0.60,0.20,1.0,0.12))
    draw_colored_polygon(PackedVector2Array([Vector2(-21,-17),Vector2(0,-26),Vector2(21,-17),Vector2(26,9),Vector2(0,25),Vector2(-26,9)]),Color("#45245f"))
    draw_colored_polygon(PackedVector2Array([Vector2(-15,-12),Vector2(0,-19),Vector2(15,-12),Vector2(19,7),Vector2(0,17),Vector2(-19,7)]),tint)
    draw_circle(Vector2(0,-2),5.0,Color("#fff2ff"))

func _draw_runner(flash: bool) -> void:
    var tint := Color.WHITE if flash else Color("#ffcf5c")
    draw_circle(Vector2.ZERO,27.0,Color(1.0,0.72,0.18,0.10))
    draw_colored_polygon(PackedVector2Array([Vector2(0,-23),Vector2(15,0),Vector2(0,22),Vector2(-15,0)]),tint)
    draw_line(Vector2(-20,0),Vector2(-34,0),Color("#ffcf5c",0.5),3.0)
    draw_circle(Vector2(0,-3),4.0,Color("#fff9df"))

func _draw_stalker(flash: bool) -> void:
    var tint := Color.WHITE if flash else Color("#ff477e")
    draw_circle(Vector2.ZERO,30.0,Color(1.0,0.05,0.32,0.10))
    draw_circle(Vector2.ZERO,19.0,Color("#741b55"))
    draw_colored_polygon(PackedVector2Array([Vector2(0,-20),Vector2(17,-5),Vector2(13,15),Vector2(-13,15),Vector2(-17,-5)]),tint)
    draw_circle(Vector2(-6,-2),3.5,Color("#fff1f7"))
    draw_circle(Vector2(6,-2),3.5,Color("#fff1f7"))
