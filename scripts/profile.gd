extends Node

const SAVE_PATH := "user://voidfall_profile.cfg"

var best_score: int = 0
var best_kills: int = 0
var best_time: float = 0.0
var total_runs: int = 0
var total_kills: int = 0
var credits: int = 0
var damage_level: int = 0
var vitality_level: int = 0
var rate_level: int = 0
var sound_enabled: bool = true

func _ready() -> void:
    load_profile()

func load_profile() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(SAVE_PATH) != OK:
        return
    best_score = int(cfg.get_value("career", "best_score", 0))
    best_kills = int(cfg.get_value("career", "best_kills", 0))
    best_time = float(cfg.get_value("career", "best_time", 0.0))
    total_runs = int(cfg.get_value("career", "total_runs", 0))
    total_kills = int(cfg.get_value("career", "total_kills", 0))
    credits = int(cfg.get_value("career", "credits", 0))
    damage_level = int(cfg.get_value("upgrades", "damage", 0))
    vitality_level = int(cfg.get_value("upgrades", "vitality", 0))
    rate_level = int(cfg.get_value("upgrades", "rate", 0))
    sound_enabled = bool(cfg.get_value("settings", "sound_enabled", true))

func record_run(run_score: int, run_kills: int, run_time: float) -> void:
    total_runs += 1
    total_kills += run_kills
    credits += maxi(0, run_kills)
    best_score = maxi(best_score, run_score)
    best_kills = maxi(best_kills, run_kills)
    best_time = maxf(best_time, run_time)
    save_profile()

func save_profile() -> void:
    var cfg := ConfigFile.new()
    cfg.set_value("career", "best_score", best_score)
    cfg.set_value("career", "best_kills", best_kills)
    cfg.set_value("career", "best_time", best_time)
    cfg.set_value("career", "total_runs", total_runs)
    cfg.set_value("career", "total_kills", total_kills)
    cfg.set_value("career", "credits", credits)
    cfg.set_value("upgrades", "damage", damage_level)
    cfg.set_value("upgrades", "vitality", vitality_level)
    cfg.set_value("upgrades", "rate", rate_level)
    cfg.set_value("settings", "sound_enabled", sound_enabled)
    cfg.save(SAVE_PATH)

func upgrade_level(upgrade_id: String) -> int:
    match upgrade_id:
        "damage":
            return damage_level
        "vitality":
            return vitality_level
        "rate":
            return rate_level
    return 0

func upgrade_cost(upgrade_id: String) -> int:
    return 40 + upgrade_level(upgrade_id) * 55

func purchase_upgrade(upgrade_id: String) -> bool:
    var current_level := upgrade_level(upgrade_id)
    if current_level >= 10:
        return false
    var cost := upgrade_cost(upgrade_id)
    if credits < cost:
        return false
    credits -= cost
    match upgrade_id:
        "damage":
            damage_level += 1
        "vitality":
            vitality_level += 1
        "rate":
            rate_level += 1
        _:
            credits += cost
            return false
    save_profile()
    return true
