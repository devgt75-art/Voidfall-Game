extends SceneTree

func _initialize() -> void:
    call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
    await process_frame
    var audio_manager: Node = root.get_node_or_null("AudioManager")
    if audio_manager != null:
        audio_manager.call("set_enabled", false)
    var packed_scene: PackedScene = load("res://scenes/game.tscn")
    if packed_scene == null:
        push_error("Could not load game scene.")
        quit(1)
        return
    var game: Node = packed_scene.instantiate()
    root.add_child(game)
    await process_frame
    if game.get("player") == null or game.get("hud") == null:
        push_error("Game did not initialize its player and HUD.")
        quit(1)
        return
    game.call("_spawn_enemy")
    await process_frame
    if get_nodes_in_group("enemies").is_empty():
        push_error("Enemy spawn smoke test failed.")
        quit(1)
        return
    var player: Node = game.get("player")
    player.call("take_damage", 10000.0)
    if not bool(game.get("game_finished")):
        push_error("Game-over flow did not trigger.")
        quit(1)
        return
    paused = false
    print("VOIDFALL_SMOKE_TEST_OK")
    quit(0)
