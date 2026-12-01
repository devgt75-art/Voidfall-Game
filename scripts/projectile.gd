extends Area2D
class_name VoidfallProjectile

var direction := Vector2.RIGHT
var speed := 620.0
var lifetime := 1.4
var damage := 1.0

func _ready() -> void:
    collision_layer = 4
    collision_mask = 2
    var collision := CollisionShape2D.new()
    var shape := CircleShape2D.new()
    shape.radius = 7.0
    collision.shape = shape
    add_child(collision)
    area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
    global_position += direction * speed * delta
    lifetime -= delta
    if lifetime <= 0.0:
        queue_free()
    queue_redraw()

func _on_area_entered(area: Area2D) -> void:
    if area.is_in_group("enemies") and area.has_method("take_hit"):
        area.take_hit(damage)
        queue_free()

func _draw() -> void:
    draw_circle(Vector2.ZERO, 12.0, Color(0.12,0.85,1.0,0.15))
    draw_circle(Vector2.ZERO, 5.0, Color("#a8f7ff"))
    draw_line(Vector2.ZERO, -direction * 20.0, Color(0.2,0.9,1,0.65), 3.0)
