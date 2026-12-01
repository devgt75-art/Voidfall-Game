extends Control

var pulse := 0.0
var stars: Array[Vector2] = []
var sound_button: Button

func _ready() -> void:
    randomize()
    for i in range(100):
        stars.append(Vector2(randf(),randf()))
    _build_ui()
    set_process(true)

func _process(delta: float) -> void:
    pulse += delta
    queue_redraw()

func _draw() -> void:
    var screen := size
    draw_rect(Rect2(Vector2.ZERO,screen),Color("#08051b"))
    for i in range(22):
        var y := fposmod(float(i) * 93.0 + pulse * 12.0,screen.y)
        draw_line(Vector2(0,y),Vector2(screen.x,y),Color(0.18,0.12,0.42,0.12),1.0)
    for i in range(stars.size()):
        var point := stars[i] * screen
        var alpha := 0.25 + 0.5 * absf(sin(pulse * 1.7 + float(i)))
        draw_circle(point,1.0 + float(i % 3) * 0.45,Color(0.40,0.82,1.0,alpha))
    var center := Vector2(screen.x * 0.5,screen.y * 0.30)
    var radius := 92.0 + sin(pulse * 2.0) * 5.0
    draw_circle(center,radius + 22.0,Color(0.22,0.05,0.55,0.10))
    draw_arc(center,radius,0.0,TAU,96,Color("#8b5cff"),3.0)
    draw_arc(center,radius - 9.0,0.0,TAU,96,Color(0.12,0.85,1.0,0.55),1.5)
    draw_colored_polygon(PackedVector2Array([center + Vector2(0,-49),center + Vector2(34,28),center + Vector2(0,12),center + Vector2(-34,28)]),Color("#d9faff"))

func _build_ui() -> void:
    var root := VBoxContainer.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.add_theme_constant_override("separation",16)
    root.offset_left = 42.0
    root.offset_right = -42.0
    root.offset_top = 300.0
    root.offset_bottom = -40.0
    add_child(root)
    var title := Label.new()
    title.text = "VOIDFALL"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size",58)
    title.add_theme_color_override("font_color",Color("#e8f7ff"))
    title.add_theme_color_override("font_shadow_color",Color("#7d39ff"))
    title.add_theme_constant_override("shadow_offset_y",4)
    root.add_child(title)
    var subtitle := Label.new()
    subtitle.text = "SURVIVE THE COLLAPSE"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size",17)
    subtitle.add_theme_color_override("font_color",Color("#65eaff"))
    root.add_child(subtitle)
    var record := Label.new()
    record.text = "BEST SCORE  %06d     TOTAL RUNS  %d" % [Profile.best_score,Profile.total_runs]
    record.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    record.add_theme_font_size_override("font_size",13)
    record.add_theme_color_override("font_color",Color("#aaa3ce"))
    root.add_child(record)
    root.add_spacer(false)
    var play := _make_button("ENTER THE VOID",true)
    play.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/game.tscn"))
    root.add_child(play)
    var hangar := _make_button("HANGAR  //  PERMANENT UPGRADES",false)
    hangar.pressed.connect(_show_hangar)
    root.add_child(hangar)
    var records := _make_button("CAREER RECORDS",false)
    records.pressed.connect(_show_records)
    root.add_child(records)
    var how := _make_button("HOW TO PLAY",false)
    how.pressed.connect(_show_help)
    root.add_child(how)
    sound_button = _make_button("SOUND: ON" if Profile.sound_enabled else "SOUND: OFF",false)
    sound_button.pressed.connect(_toggle_sound)
    root.add_child(sound_button)
    var footer := Label.new()
    footer.text = "DRAG TO MOVE   •   WEAPONS AUTO-FIRE"
    footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    footer.add_theme_font_size_override("font_size",12)
    footer.add_theme_color_override("font_color",Color("#817da8"))
    root.add_child(footer)

func _make_button(caption: String, primary: bool) -> Button:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(0,66)
    button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    button.add_theme_font_size_override("font_size",19 if primary else 15)
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color("#24104b") if primary else Color("#11132c")
    normal.border_color = Color("#a16bff") if primary else Color("#315b82")
    normal.set_border_width_all(2)
    normal.set_corner_radius_all(16)
    normal.content_margin_left = 20
    normal.content_margin_right = 20
    button.add_theme_stylebox_override("normal",normal)
    var hover := normal.duplicate()
    hover.bg_color = Color("#452078")
    button.add_theme_stylebox_override("hover",hover)
    button.add_theme_color_override("font_color",Color("#f2f6ff"))
    return button

func _toggle_sound() -> void:
    Profile.sound_enabled = not Profile.sound_enabled
    Profile.save_profile()
    AudioManager.set_enabled(Profile.sound_enabled)
    sound_button.text = "SOUND: ON" if Profile.sound_enabled else "SOUND: OFF"

func _show_help() -> void:
    var dialog := AcceptDialog.new()
    dialog.title = "SURVIVAL PROTOCOL"
    dialog.dialog_text = "DRAG anywhere to move. Your weapon automatically targets the nearest enemy. Defeat enemies to collect energy, level up and choose upgrades. Each wave gets more dangerous. Your best score and career stats are saved on this device."
    add_child(dialog)
    dialog.popup_centered()

func _show_hangar() -> void:
    var window := Window.new()
    window.title = "VOIDFALL  //  HANGAR"
    window.size = Vector2i(620,560)
    window.min_size = Vector2i(500,500)
    window.transient = true
    window.exclusive = true
    window.close_requested.connect(window.queue_free)
    add_child(window)
    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left",22)
    margin.add_theme_constant_override("margin_right",22)
    margin.add_theme_constant_override("margin_top",20)
    margin.add_theme_constant_override("margin_bottom",20)
    window.add_child(margin)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation",14)
    margin.add_child(column)
    var credits := Label.new()
    credits.text = "AVAILABLE CREDITS: %d" % Profile.credits
    credits.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    credits.add_theme_font_size_override("font_size",22)
    credits.add_theme_color_override("font_color",Color("#70eaff"))
    column.add_child(credits)
    _add_hangar_upgrade(column,window,credits,"damage","WEAPON CALIBRATION","Increase permanent weapon damage by 0.25")
    _add_hangar_upgrade(column,window,credits,"vitality","REINFORCED CORE","Increase starting maximum health by 10")
    _add_hangar_upgrade(column,window,credits,"rate","RAPID FIRE CIRCUIT","Permanently reduce weapon delay")
    var note := Label.new()
    note.text = "Earn credits by eliminating enemies. Each upgrade can reach level 10."
    note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    note.add_theme_font_size_override("font_size",13)
    note.add_theme_color_override("font_color",Color("#aaa3ce"))
    column.add_child(note)
    window.popup_centered()

func _add_hangar_upgrade(parent: VBoxContainer, window: Window, credits_label: Label, upgrade_id: String, title: String, description: String) -> void:
    var current_level := Profile.upgrade_level(upgrade_id)
    var cost := Profile.upgrade_cost(upgrade_id)
    var button := Button.new()
    button.text = "%s  //  LV %d/10\n%s\nCOST: %d CREDITS" % [title,current_level,description,cost]
    button.custom_minimum_size = Vector2(0,104)
    button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    button.disabled = current_level >= 10 or Profile.credits < cost
    button.add_theme_font_size_override("font_size",15)
    button.pressed.connect(func():
        if Profile.purchase_upgrade(upgrade_id):
            window.queue_free()
            call_deferred("_show_hangar")
        else:
            credits_label.text = "NOT ENOUGH CREDITS — PLAY MORE RUNS"
    )
    parent.add_child(button)

func _show_records() -> void:
    var dialog := AcceptDialog.new()
    dialog.title = "VOIDFALL  //  CAREER RECORDS"
    var best_minutes := int(Profile.best_time / 60.0)
    var best_seconds := int(Profile.best_time) % 60
    dialog.dialog_text = "BEST SCORE: %d\nBEST ELIMINATIONS: %d\nLONGEST SURVIVAL: %02d:%02d\nTOTAL RUNS: %d\nTOTAL ELIMINATIONS: %d\nCREDITS: %d\n\nPERMANENT SYSTEMS\nWEAPON: %d/10   CORE: %d/10   RAPID FIRE: %d/10" % [Profile.best_score,Profile.best_kills,best_minutes,best_seconds,Profile.total_runs,Profile.total_kills,Profile.credits,Profile.damage_level,Profile.vitality_level,Profile.rate_level]
    add_child(dialog)
    dialog.popup_centered()
