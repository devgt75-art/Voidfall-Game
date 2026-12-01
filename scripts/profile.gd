extends Node

const SAVE_PATH := "user://voidfall_profile.cfg"

var best_score: int = 0
var best_kills: int = 0
var best_time: float = 0.0
var total_runs: int = 0
var total_kills: int = 0
var credits: int = 0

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

func record_run(run_score: int, run_kills: int, run_time: float) -> void:
    total_runs += 1
    total_kills += run_kills
    credits += maxi(0, int(run_kills / 2.0))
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
    cfg.save(SAVE_PATH)
