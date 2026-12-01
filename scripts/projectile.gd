extends Area2D

var direction := Vector2.RIGHT
var speed := 620.0
var lifetime := 1.4

func _ready() -> void:
    var c := CollisionShape2D.new()
    var shape := CircleShape2D.new()
    shape.radius = 7
    c.shape = shape
    add_child(c)
    body_entered.connect(_on_body_entered)
    area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
    global_position += direction * speed * delta
    lifetime -= delta
    if lifetime <= 0:
        queue_free()
    queue_redraw()

func _on_area_entered(area: Area2D) -> void:
    if area.is_in_group("enemies") and area.has_method("take_hit"):
        area.take_hit(1.0)
        queue_free()

func _on_body_entered(body: Node2D) -> void:
    if body.has_method("take_hit"):
        body.take_hit(1.0)
        queue_free()

func _draw() -> void:
    draw_circle(Vector2.ZERO, 12, Color(0.12,0.85,1.0,0.15))
    draw_circle(Vector2.ZERO, 5, Color("#a8f7ff"))
    draw_line(Vector2.ZERO, -direction * 20, Color(0.2,0.9,1,0.65), 3.0)
