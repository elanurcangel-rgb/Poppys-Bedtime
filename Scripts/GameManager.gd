extends Node
## Oyunun ilerlemesi: ayıcık sayacı, kontrol noktası, kayıt ve ayarlar.

signal progress_changed(collected: int, total: int)
signal exit_locked(remaining: int)
signal player_died
signal level_completed(level: int)
signal checkpoint_reached

const LEVELS: Array[Dictionary] = [
	{"path": "res://Scenes/Levels/Level_01.tscn", "name": "Rüyaya Giriş", "music": "dream"},
	{"path": "res://Scenes/Levels/Level_02.tscn", "name": "Rüyanın Derinlikleri", "music": "dream"},
	{"path": "res://Scenes/Levels/Level_03.tscn", "name": "Gerçeküstü Dünya", "music": "surreal"},
	{"path": "res://Scenes/Levels/Level_04.tscn", "name": "Kâbus", "music": "nightmare"},
	{"path": "res://Scenes/Levels/Level_05.tscn", "name": "Uyanışa Doğru", "music": "dawn"},
]
const MENU := "res://Scenes/UI/MainMenu.tscn"
const LEVEL_SELECT := "res://Scenes/UI/LevelSelect.tscn"
const CREDITS := "res://Scenes/UI/Credits.tscn"
const COMPLETE := "res://Scenes/UI/GameComplete.tscn"
const INTRO := "res://Scenes/Cinematics/Intro.tscn"
const ENDING := "res://Scenes/Cinematics/Ending.tscn"
const SAVE_PATH := "user://poppy_save.cfg"

var score := 0
var total_coins := 0
var current_level := 0
var unlocked := 1
var intro_seen := false
var finished := false
var deaths := 0
var level_time := 0.0
var best_times := {}
var music_volume := 0.8
var sfx_volume := 0.9
var fullscreen := false
## Son yakılan gece lambası: {level, position, collected}. Ölünce buradan devam edilir.
var checkpoint := {}
var _collected: Array[NodePath] = []

func _ready() -> void:
	get_window().title = "Poppy's Bedtime"
	load_game()
	apply_settings()

func start_level(collectible_count: int, already_collected := 0) -> void:
	score = already_collected
	total_coins = collectible_count
	progress_changed.emit(score, total_coins)

func add_score(source: Node = null) -> void:
	score += 1
	if source and source.is_inside_tree() and get_tree().current_scene:
		_collected.append(get_tree().current_scene.get_path_to(source))
	progress_changed.emit(score, total_coins)

func remaining_coins() -> int:
	return total_coins - score

func enter_level(level: int) -> void:
	if level != current_level or checkpoint.get("level", 0) != level:
		checkpoint = {}
	if checkpoint.is_empty():
		level_time = 0.0
		_collected.clear()
	else:
		_collected.assign(checkpoint.collected)
	current_level = level

func save_checkpoint(at: Vector2) -> void:
	checkpoint = {"level": current_level, "position": at, "collected": _collected.duplicate()}
	checkpoint_reached.emit()

func complete_level() -> void:
	checkpoint = {}
	if level_time < best_times.get(current_level, INF):
		best_times[current_level] = level_time
	unlocked = clampi(maxi(unlocked, current_level + 1), 1, LEVELS.size())
	if current_level == LEVELS.size():
		finished = true
	save_game()
	level_completed.emit(current_level)

## Ölümden sonra: varsa kontrol noktasından, yoksa bölüm başından.
func retry() -> void:
	SceneTransition.reload()

## R tuşu / "Baştan Başla": kontrol noktasını siler.
func restart_level() -> void:
	checkpoint = {}
	SceneTransition.reload()

func level_name(level: int) -> String:
	return LEVELS[clampi(level, 1, LEVELS.size()) - 1].name

func play_level(level: int) -> void:
	checkpoint = {}
	SceneTransition.go_to(LEVELS[level - 1].path, SceneTransition.Mode.LOADING)

func next_scene_after(level: int) -> String:
	return ENDING if level >= LEVELS.size() else LEVELS[level].path

static func time_text(seconds: float) -> String:
	return "%d:%02d" % [int(seconds) / 60, int(seconds) % 60]

func apply_settings() -> void:
	_set_bus("Music", music_volume)
	_set_bus("SFX", sfx_volume)
	if DisplayServer.get_name() == "headless":
		return
	var mode := DisplayServer.window_get_mode()
	var is_full := mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	if fullscreen != is_full:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)

func _set_bus(bus: String, amount: float) -> void:
	var index := AudioServer.get_bus_index(bus)
	if index >= 0:
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(amount * amount, 0.0001)))
		AudioServer.set_bus_mute(index, amount <= 0.001)

func save_game() -> void:
	var file := ConfigFile.new()
	file.set_value("progress", "unlocked", unlocked)
	file.set_value("progress", "intro_seen", intro_seen)
	file.set_value("progress", "finished", finished)
	file.set_value("progress", "best_times", best_times)
	file.set_value("settings", "music", music_volume)
	file.set_value("settings", "sfx", sfx_volume)
	file.set_value("settings", "fullscreen", fullscreen)
	file.save(SAVE_PATH)

func load_game() -> void:
	var file := ConfigFile.new()
	if file.load(SAVE_PATH) != OK:
		return
	unlocked = clampi(file.get_value("progress", "unlocked", 1), 1, LEVELS.size())
	intro_seen = file.get_value("progress", "intro_seen", false)
	finished = file.get_value("progress", "finished", false)
	best_times = file.get_value("progress", "best_times", {})
	music_volume = clampf(file.get_value("settings", "music", 0.8), 0.0, 1.0)
	sfx_volume = clampf(file.get_value("settings", "sfx", 0.9), 0.0, 1.0)
	fullscreen = file.get_value("settings", "fullscreen", false)
