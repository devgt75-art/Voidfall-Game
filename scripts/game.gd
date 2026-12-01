extends Node2D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const ENEMY_SCRIPT = preload("res://scripts/enemy.gd")
const SHOT_SCRIPT = preload("res://scripts/projectile.gd")

var player: CharacterBody2D
var enemies: Array[Node2D] = []
var elapsed := 0.0
var spawn_timer := 0.0
var score := 0
var kills := 0
var level := 1
var xp := 0
var next_xp := 5
var paused := false
var hud: CanvasLayer
var hp_bar: ProgressBar
var xp_bar: ProgressBar
var info: Label
var pause_button: Button

func _ready() -> void:
    _make_arena()
    player = PLAYER_SCRIPT.new()
    player.position = Vector2(360, 760)
    add_child(player)
    player.died.connect(_game_over)
    _make_hud()

func _process(delta: float) -> void:
    if paused or not is_instance_valid(player):
        return
    elapsed += delta
    spawn_timer -= delta
    if spawn_timer <= 0.0:
        _spawn_enemy()
        spawn_timer = maxf(0.32, 1.35 - elapsed * 0.008)
    enemies = enemies.filter(func(e): return is_instance_valid(e))
    hp_bar.value = player.health
    info.text = "WAVE %02d     ELIMINATIONS %03d     LEVEL %02d" % [1 + int(elapsed / 35.0), kills, level]
    queue_redraw()

func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO, Vector2(720,1280)), Color("#08051a"))
    for x in range(0, 721, 60):
        draw_line(Vector2(x,0), Vector2(x,1280), Color(0.20,0.15,0.42,0.16), 1.0)
    for y in range(0, 1281, 60):
        draw_line(Vector2(0,y), Vector2(720,y), Color(0.20,0.15,0.42,0.16), 1.0)
    for x in range(0, 721, 180):
        for y in range(0, 1281, 180):
            draw_circle(Vector2(x,y), 2.0, Color(0.18,0.72,0.95,0.32))

func _make_arena() -> void:
    pass

func _make_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 18)
    panel.size = Vector2(684, 112)
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.035,0.025,0.10,0.94)
    style.border_color = Color("#6844a8")
    style.set_border_width_all(2)
    style.set_corner_radius_all(16)
    panel.add_theme_stylebox_override("panel", style)
    hud.add_child(panel)
    var box := VBoxContainer.new()
    box.add_theme_constant_override("separation", 5)
    panel.add_child(box)
    info = Label.new()
    info.text = "WAVE 01     ELIMINATIONS 000     LEVEL 01"
    info.add_theme_color_override("font_color", Color("#dceaff"))
    info.add_theme_font_size_override("font_size", 16)
    box.add_child(info)
    hp_bar = _bar(Color("#ff477e"))
    box.add_child(hp_bar)
    xp_bar = _bar(Color("#45dfff"))
    xp_bar.max_value = next_xp
    box.add_child(xp_bar)
    pause_button = Button.new()
    pause_button.text = "Ⅱ"
    pause_button.position = Vector2(620, 150)
    pause_button.size = Vector2(70, 58)
    pause_button.add_theme_font_size_override("font_size", 24)
    pause_button.pressed.connect(_toggle_pause)
    hud.add_child(pause_button)

func _bar(tint: Color) -> ProgressBar:
    var b := ProgressBar.new()
    b.custom_minimum_size = Vector2(0, 13)
    b.show_percentage = false
    b.max_value = 100
    b.value = 100
    var bg := StyleBoxFlat.new()
    bg.bg_color = Color("#201b3c")
    bg.set_corner_radius_all(6)
    b.add_theme_stylebox_override("background", bg)
    var fill := StyleBoxFlat.new()
    fill.bg_color = tint
    fill.set_corner_radius_all(6)
    b.add_theme_stylebox_override("fill", fill)
    return b

func _spawn_enemy() -> void:
    if not is_instance_valid(player):
        return
    var e: Node2D = ENEMY_SCRIPT.new()
    var side := randi_range(0,3)
    var p := Vector2.ZERO
    match side:
        0: p = Vector2(randf_range(20,700), -30)
        1: p = Vector2(750, randf_range(150,1200))
        2: p = Vector2(randf_range(20,700), 1310)
        3: p = Vector2(-30, randf_range(150,1200))
    e.position = p
    e.target = player
    e.speed = randf_range(65, 95) + minf(elapsed * 0.45, 80)
    e.health = 2.0 + floor(elapsed / 45.0)
    e.died.connect(_enemy_killed)
    add_child(e)
    enemies.append(e)

func _enemy_killed() -> void:
    kills += 1
    score += 10
    xp += 1
    xp_bar.value = xp
    if xp >= next_xp:
        xp = 0
        level += 1
        next_xp += 3
        xp_bar.max_value = next_xp
        xp_bar.value = 0
        _show_level_up()

func _show_level_up() -> void:
    paused = true
    get_tree().paused = true
    var dialog := ConfirmationDialog.new()
    dialog.process_mode = Node.PROCESS_MODE_ALWAYS
    dialog.title = "LEVEL %d — EVOLUTION" % level
    dialog.dialog_text = "Choose your evolution: restore 35% health and gain +15 maximum health."
    dialog.ok_button_text = "EVOLVE"
    dialog.confirmed.connect(func():
        player.health = minf(player.max_health, player.health + 35.0)
        get_tree().paused = false
        paused = false
        dialog.queue_free()
    )
    dialog.canceled.connect(func():
        get_tree().paused = false
        paused = false
        dialog.queue_free()
    )
    hud.add_child(dialog)
    dialog.popup_centered()

func _toggle_pause() -> void:
    paused = not paused
    get_tree().paused = paused
    pause_button.text = "▶" if paused else "Ⅱ"

func _game_over() -> void:
    paused = true
    var layer := CanvasLayer.new()
    layer.process_mode = Node.PROCESS_MODE_ALWAYS
    add_child(layer)
    var shade := ColorRect.new()
    shade.color = Color(0.015,0.008,0.04,0.88)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layer.add_child(shade)
    var box := VBoxContainer.new()
    box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    box.position -= Vector2(240,150)
    box.custom_minimum_size = Vector2(480,300)
    box.add_theme_constant_override("separation", 18)
    shade.add_child(box)
    var title := Label.new()
    title.text = "SIGNAL LOST"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 42)
    title.add_theme_color_override("font_color", Color("#ff548b"))
    box.add_child(title)
    var stats := Label.new()
    stats.text = "SURVIVAL  %02d:%02d     KILLS  %d\nSCORE  %d" % [int(elapsed)/60, int(elapsed)%60, kills, score]
    stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    stats.add_theme_font_size_override("font_size", 19)
    box.add_child(stats)
    var retry := Button.new()
    retry.text = "TRY AGAIN"
    retry.custom_minimum_size.y = 58
    retry.pressed.connect(func(): get_tree().paused = false; get_tree().reload_current_scene())
    box.add_child(retry)
    var menu := Button.new()
    menu.text = "MAIN MENU"
    menu.custom_minimum_size.y = 52
    menu.pressed.connect(func(): get_tree().paused = false; get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
    box.add_child(menu)
