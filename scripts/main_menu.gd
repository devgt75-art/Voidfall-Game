extends Control

var pulse := 0.0
var stars: Array[Vector2] = []

func _ready() -> void:
    for i in range(90):
        stars.append(Vector2(randf(), randf()))
    _build_ui()
    set_process(true)

func _process(delta: float) -> void:
    pulse += delta
    queue_redraw()

func _draw() -> void:
    var s := size
    draw_rect(Rect2(Vector2.ZERO, s), Color("#08051b"))
    for i in range(18):
        var y := fposmod(float(i) * 93.0 + pulse * 12.0, s.y)
        draw_line(Vector2(0, y), Vector2(s.x, y), Color(0.18, 0.12, 0.42, 0.12), 1.0)
    for i in range(stars.size()):
        var p := stars[i] * s
        var a := 0.25 + 0.5 * abs(sin(pulse * 1.7 + float(i)))
        draw_circle(p, 1.0 + float(i % 3) * 0.45, Color(0.40, 0.82, 1.0, a))
    var center := Vector2(s.x * 0.5, s.y * 0.34)
    var r := 92.0 + sin(pulse * 2.0) * 5.0
    draw_circle(center, r + 22.0, Color(0.22, 0.05, 0.55, 0.10))
    draw_arc(center, r, 0, TAU, 96, Color("#8b5cff"), 3.0)
    draw_arc(center, r - 9, 0, TAU, 96, Color(0.12, 0.85, 1.0, 0.55), 1.5)
    draw_colored_polygon(PackedVector2Array([center + Vector2(0,-49), center + Vector2(34,28), center + Vector2(0,12), center + Vector2(-34,28)]), Color("#d9faff"))

func _build_ui() -> void:
    var root := VBoxContainer.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.add_theme_constant_override("separation", 18)
    add_child(root)
    root.add_spacer(false)
    var title := Label.new()
    title.text = "VOIDFALL"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size",  sixty())
    title.add_theme_color_override("font_color", Color("#e8f7ff"))
    title.add_theme_color_override("font_shadow_color", Color("#7d39ff"))
    title.add_theme_constant_override("shadow_offset_x", 0)
    title.add_theme_constant_override("shadow_offset_y", 4)
    root.add_child(title)
    var sub := Label.new()
    sub.text = "SURVIVE THE COLLAPSE"
    sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    sub.add_theme_font_size_override("font_size", 17)
    sub.add_theme_color_override("font_color", Color("#65eaff"))
    root.add_child(sub)
    root.add_spacer(false)
    var play := _make_button("ENTER THE VOID", true)
    play.pressed.connect(_start_game)
    root.add_child(play)
    var how := _make_button("HOW TO PLAY", false)
    how.pressed.connect(_show_help)
    root.add_child(how)
    var footer := Label.new()
    footer.text = "WASD / TOUCH TO MOVE   •   AUTO FIRE"
    footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    footer.add_theme_font_size_override("font_size", 12)
    footer.add_theme_color_override("font_color", Color("#817da8"))
    root.add_child(footer)
    root.add_spacer(false)

func sixty() -> int:
    return  sixty_value()

func sixty_value() -> int:
    return 58

func _make_button(caption: String, primary: bool) -> Button:
    var b := Button.new()
    b.text = caption
    b.custom_minimum_size = Vector2(0, 66)
    b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    b.add_theme_font_size_override("font_size", 19 if primary else 15)
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color("#24104b") if primary else Color("#11132c")
    normal.border_color = Color("#a16bff") if primary else Color("#315b82")
    normal.set_border_width_all(2)
    normal.set_corner_radius_all(16)
    normal.content_margin_left = 20
    normal.content_margin_right = 20
    b.add_theme_stylebox_override("normal", normal)
    var hover := normal.duplicate()
    hover.bg_color = Color("#452078")
    b.add_theme_stylebox_override("hover", hover)
    b.add_theme_color_override("font_color", Color("#f2f6ff"))
    return b

func _start_game() -> void:
    get_tree().change_scene_to_file("res://scenes/game.tscn")

func _show_help() -> void:
    var dialog := AcceptDialog.new()
    dialog.title = "SURVIVAL PROTOCOL"
    dialog.dialog_text = "Move with WASD, arrow keys or drag anywhere on the screen. Your weapon fires automatically at the nearest enemy. Collect energy shards to level up. Survive as long as you can."
    add_child(dialog)
    dialog.popup_centered()
