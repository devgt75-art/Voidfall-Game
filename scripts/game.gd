extends Node2D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const ENEMY_SCRIPT = preload("res://scripts/enemy.gd")

var player: VoidfallPlayer
var enemies: Array[Node2D] = []
var elapsed := 0.0
var spawn_timer := 0.8
var score := 0
var kills := 0
var level := 1
var xp := 0
var next_xp := 5
var paused := false
var game_finished := false
var hud: CanvasLayer
var hp_bar: ProgressBar
var xp_bar: ProgressBar
var info: Label
var pause_button: Button
var upgrade_layer: CanvasLayer
var pause_layer: CanvasLayer

func _ready() -> void:
    randomize()
    _make_arena()
    player = PLAYER_SCRIPT.new()
    player.position = Vector2(360, 760)
    player.damage += float(Profile.damage_level) * 0.25
    player.max_health += float(Profile.vitality_level) * 10.0
    player.health = player.max_health
    player.fire_interval = maxf(0.20, player.fire_interval - float(Profile.rate_level) * 0.025)
    add_child(player)
    player.died.connect(_game_over)
    _make_hud()

func _process(delta: float) -> void:
    if paused or game_finished or not is_instance_valid(player):
        return
    elapsed += delta
    spawn_timer -= delta
    if spawn_timer <= 0.0:
        _spawn_enemy()
        spawn_timer = maxf(0.42, 1.25 - elapsed * 0.006)
    enemies = enemies.filter(func(enemy): return is_instance_valid(enemy))
    hp_bar.value = player.health
    xp_bar.value = xp
    info.text = "WAVE %02d     KILLS %03d     LV %02d" % [1 + int(elapsed / 35.0), kills, level]
    queue_redraw()

func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO, Vector2(720,1280)), Color("#08051a"))
    for x in range(0, 721, 60):
        draw_line(Vector2(x,0), Vector2(x,1280), Color(0.20,0.15,0.42,0.13), 1.0)
    for y in range(0, 1281, 60):
        draw_line(Vector2(0,y), Vector2(720,y), Color(0.20,0.15,0.42,0.13), 1.0)
    for x in range(0, 721, 180):
        for y in range(0, 1281, 180):
            draw_circle(Vector2(x,y), 2.0, Color(0.18,0.72,0.95,0.28))
    draw_rect(Rect2(10,142,700,1), Color(0.38,0.22,0.72,0.3))

func _make_arena() -> void:
    pass

func _make_hud() -> void:
    hud = CanvasLayer.new()
    hud.process_mode = Node.PROCESS_MODE_ALWAYS
    add_child(hud)
    var panel := PanelContainer.new()
    panel.position = Vector2(18,18)
    panel.size = Vector2(684,112)
    var panel_style := StyleBoxFlat.new()
    panel_style.bg_color = Color(0.035,0.025,0.10,0.94)
    panel_style.border_color = Color("#6844a8")
    panel_style.set_border_width_all(2)
    panel_style.set_corner_radius_all(16)
    panel.add_theme_stylebox_override("panel", panel_style)
    hud.add_child(panel)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation",5)
    panel.add_child(column)
    info = Label.new()
    info.text = "WAVE 01     KILLS 000     LV 01"
    info.add_theme_color_override("font_color",Color("#dceaff"))
    info.add_theme_font_size_override("font_size",16)
    column.add_child(info)
    hp_bar = _bar(Color("#ff477e"))
    hp_bar.max_value = player.max_health
    hp_bar.value = player.health
    column.add_child(hp_bar)
    xp_bar = _bar(Color("#45dfff"))
    xp_bar.max_value = next_xp
    column.add_child(xp_bar)
    pause_button = Button.new()
    pause_button.text = "Ⅱ"
    pause_button.position = Vector2(620,150)
    pause_button.size = Vector2(70,58)
    pause_button.add_theme_font_size_override("font_size",24)
    pause_button.pressed.connect(_toggle_pause)
    hud.add_child(pause_button)
    var hint := Label.new()
    hint.text = "DRAG TO MOVE  •  AUTO FIRE"
    hint.position = Vector2(0,1218)
    hint.size = Vector2(720,30)
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint.add_theme_font_size_override("font_size",13)
    hint.add_theme_color_override("font_color",Color(0.55,0.65,0.82,0.75))
    hud.add_child(hint)

func _bar(tint: Color) -> ProgressBar:
    var bar := ProgressBar.new()
    bar.custom_minimum_size = Vector2(0,13)
    bar.show_percentage = false
    bar.max_value = 100
    bar.value = 100
    var background := StyleBoxFlat.new()
    background.bg_color = Color("#201b3c")
    background.set_corner_radius_all(6)
    bar.add_theme_stylebox_override("background",background)
    var fill := StyleBoxFlat.new()
    fill.bg_color = tint
    fill.set_corner_radius_all(6)
    bar.add_theme_stylebox_override("fill",fill)
    return bar

func _spawn_enemy() -> void:
    if not is_instance_valid(player) or game_finished:
        return
    var enemy: VoidfallEnemy = ENEMY_SCRIPT.new()
    var side := randi_range(0,3)
    var spawn_position := Vector2.ZERO
    match side:
        0: spawn_position = Vector2(randf_range(24,696),-35)
        1: spawn_position = Vector2(755,randf_range(170,1210))
        2: spawn_position = Vector2(randf_range(24,696),1315)
        3: spawn_position = Vector2(-35,randf_range(170,1210))
    enemy.position = spawn_position
    enemy.target = player
    enemy.speed = randf_range(68.0,96.0) + minf(elapsed * 0.42,92.0)
    enemy.health = 2.0 + floor(elapsed / 48.0)
    enemy.contact_damage = 10.0 + minf(elapsed * 0.08,12.0)
    enemy.died.connect(_enemy_killed)
    add_child(enemy)
    enemies.append(enemy)

func _enemy_killed() -> void:
    if game_finished:
        return
    kills += 1
    score += 10 + int(elapsed / 30.0)
    AudioManager.play_kill()
    xp += 1
    xp_bar.value = xp
    if xp >= next_xp:
        xp = 0
        level += 1
        next_xp += 3
        xp_bar.max_value = next_xp
        _show_level_up()

func _show_level_up() -> void:
    paused = true
    get_tree().paused = true
    AudioManager.play_level_up()
    upgrade_layer = CanvasLayer.new()
    upgrade_layer.process_mode = Node.PROCESS_MODE_ALWAYS
    upgrade_layer.layer = 20
    add_child(upgrade_layer)
    var shade := ColorRect.new()
    shade.color = Color(0.015,0.008,0.04,0.82)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    upgrade_layer.add_child(shade)
    var panel := PanelContainer.new()
    panel.set_anchors_preset(Control.PRESET_CENTER)
    panel.position = Vector2(-285,-260)
    panel.custom_minimum_size = Vector2(570,520)
    panel.size = Vector2(570,520)
    var panel_style := StyleBoxFlat.new()
    panel_style.bg_color = Color("#100d2b")
    panel_style.border_color = Color("#8b5cff")
    panel_style.set_border_width_all(2)
    panel_style.set_corner_radius_all(22)
    panel.add_theme_stylebox_override("panel",panel_style)
    shade.add_child(panel)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation",18)
    panel.add_child(column)
    var heading := Label.new()
    heading.text = "EVOLUTION  //  LEVEL %02d" % level
    heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    heading.add_theme_font_size_override("font_size",26)
    heading.add_theme_color_override("font_color",Color("#70eaff"))
    column.add_child(heading)
    var subtitle := Label.new()
    subtitle.text = "SELECT ONE SYSTEM UPGRADE"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size",14)
    subtitle.add_theme_color_override("font_color",Color("#a9a2c9"))
    column.add_child(subtitle)
    _add_upgrade_button(column,"REPAIR MATRIX","Restore 35 health instantly",0)
    _add_upgrade_button(column,"OVERCHARGE","Increase weapon damage by 1",1)
    _add_upgrade_button(column,"RAPID CORE","Fire 18% faster",2)
    _add_upgrade_button(column,"PHASE ARMOR","Increase maximum health by 25",3)

func _add_upgrade_button(parent: VBoxContainer, title: String, description: String, upgrade_id: int) -> void:
    var button := Button.new()
    button.text = title + "\n" + description
    button.custom_minimum_size = Vector2(0,76)
    button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    button.add_theme_font_size_override("font_size",17)
    var style := StyleBoxFlat.new()
    style.bg_color = Color("#211844")
    style.border_color = Color("#4b8db5")
    style.set_border_width_all(1)
    style.set_corner_radius_all(12)
    button.add_theme_stylebox_override("normal",style)
    button.pressed.connect(_apply_upgrade.bind(upgrade_id))
    parent.add_child(button)

func _apply_upgrade(upgrade_id: int) -> void:
    match upgrade_id:
        0:
            player.heal(35.0)
        1:
            player.damage += 1.0
        2:
            player.fire_interval = maxf(0.18,player.fire_interval * 0.82)
        3:
            player.max_health += 25.0
            player.heal(25.0)
    get_tree().paused = false
    paused = false
    if is_instance_valid(upgrade_layer):
        upgrade_layer.queue_free()

func _toggle_pause() -> void:
    if game_finished:
        return
    paused = not paused
    get_tree().paused = paused
    pause_button.text = "▶" if paused else "Ⅱ"
    if paused:
        _show_pause_overlay()
    else:
        _remove_pause_overlay()

func _show_pause_overlay() -> void:
    pause_layer = CanvasLayer.new()
    pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS
    pause_layer.layer = 15
    add_child(pause_layer)
    var shade := ColorRect.new()
    shade.color = Color(0.01,0.005,0.03,0.78)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    pause_layer.add_child(shade)
    var column := VBoxContainer.new()
    column.set_anchors_preset(Control.PRESET_CENTER)
    column.position = Vector2(-190,-120)
    column.custom_minimum_size = Vector2(380,240)
    column.size = Vector2(380,240)
    shade.add_child(column)
    var title := Label.new()
    title.text = "PAUSED"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size",38)
    title.add_theme_color_override("font_color",Color("#70eaff"))
    column.add_child(title)
    var resume := Button.new()
    resume.text = "RESUME"
    resume.custom_minimum_size.y = 58
    resume.pressed.connect(_toggle_pause)
    column.add_child(resume)
    var menu := Button.new()
    menu.text = "QUIT TO MENU"
    menu.custom_minimum_size.y = 58
    menu.pressed.connect(func():
        get_tree().paused = false
        get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
    )
    column.add_child(menu)

func _remove_pause_overlay() -> void:
    if is_instance_valid(pause_layer):
        pause_layer.queue_free()
    pause_layer = null

func _game_over() -> void:
    if game_finished:
        return
    game_finished = true
    paused = true
    get_tree().paused = true
    Profile.record_run(score,kills,elapsed)
    var layer := CanvasLayer.new()
    layer.process_mode = Node.PROCESS_MODE_ALWAYS
    layer.layer = 30
    add_child(layer)
    var shade := ColorRect.new()
    shade.color = Color(0.015,0.008,0.04,0.90)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layer.add_child(shade)
    var column := VBoxContainer.new()
    column.set_anchors_preset(Control.PRESET_CENTER)
    column.position = Vector2(-245,-210)
    column.custom_minimum_size = Vector2(490,420)
    column.size = Vector2(490,420)
    column.add_theme_constant_override("separation",18)
    shade.add_child(column)
    var title := Label.new()
    title.text = "SIGNAL LOST"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size",42)
    title.add_theme_color_override("font_color",Color("#ff548b"))
    column.add_child(title)
    var stats := Label.new()
    stats.text = "SURVIVAL  %02d:%02d     KILLS  %d\nSCORE  %d\nBEST SCORE  %d" % [int(elapsed / 60.0),int(elapsed) % 60,kills,score,Profile.best_score]
    stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    stats.add_theme_font_size_override("font_size",18)
    stats.add_theme_color_override("font_color",Color("#dceaff"))
    column.add_child(stats)
    var retry := Button.new()
    retry.text = "TRY AGAIN"
    retry.custom_minimum_size.y = 58
    retry.pressed.connect(func():
        get_tree().paused = false
        get_tree().reload_current_scene()
    )
    column.add_child(retry)
    var menu := Button.new()
    menu.text = "MAIN MENU"
    menu.custom_minimum_size.y = 54
    menu.pressed.connect(func():
        get_tree().paused = false
        get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
    )
    column.add_child(menu)
