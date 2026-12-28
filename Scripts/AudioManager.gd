extends Node
## Müzik (yumuşak geçişli) ve efekt sesleri. Autoload.

const TRACKS := {
	"menu": "res://Assets/Sound/Music/menu.wav",
	"dream": "res://Assets/Sound/Music/dream.wav",
	"surreal": "res://Assets/Sound/Music/surreal.wav",
	"nightmare": "res://Assets/Sound/Music/nightmare.wav",
	"dawn": "res://Assets/Sound/Music/dawn.wav",
	"wake": "res://Assets/Sound/Music/wake.wav",
}
const FX_PATH := "res://Assets/Sound/FX/dream_%s.wav"
const MUSIC_DB := -7.0
const SILENT_DB := -60.0

@onready var jump_sfx: AudioStreamPlayer = $JumpSfx
@onready var coin_pickup_sfx: AudioStreamPlayer = $CoinPickup
@onready var death_sfx: AudioStreamPlayer = $DeathSfx
@onready var respawn_sfx: AudioStreamPlayer = $RespawnSfx
@onready var level_complete_sfx: AudioStreamPlayer = $LevelCompleteSfx
@onready var enemy_hit_sfx: AudioStreamPlayer = $EnemyHitSfx

var current_track := ""
var _music: AudioStreamPlayer
var _fades := {}
var _ui: Array[AudioStreamPlayer] = []
var _world: Array[AudioStreamPlayer2D] = []
var _ui_next := 0
var _world_next := 0
var _cache := {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 6:
		var player := AudioStreamPlayer.new()
		player.bus = &"SFX"
		add_child(player)
		_ui.append(player)
	for i in 10:
		var player := AudioStreamPlayer2D.new()
		player.bus = &"SFX"
		player.max_distance = 900.0
		player.attenuation = 1.6
		add_child(player)
		_world.append(player)

## İsmi verilen parçaya yumuşak geçiş yapar; aynı parça çalıyorsa kesintisiz sürer.
func play_music(track: String, fade := 1.4) -> void:
	if track == current_track:
		return
	current_track = track
	if _music:
		_fade_out(_music, fade)
		_music = null
	if not TRACKS.has(track):
		return
	_music = AudioStreamPlayer.new()
	_music.bus = &"Music"
	_music.stream = load(TRACKS[track])
	_music.volume_db = SILENT_DB
	add_child(_music)
	_music.play()
	var tween := create_tween()
	tween.tween_property(_music, "volume_db", MUSIC_DB, fade).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_fades[_music] = tween

func stop_music(fade := 1.0) -> void:
	play_music("", fade)

func _fade_out(player: AudioStreamPlayer, fade: float) -> void:
	if _fades.has(player):
		_fades[player].kill()
		_fades.erase(player)
	var tween := create_tween()
	tween.tween_property(player, "volume_db", SILENT_DB, fade).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	tween.tween_callback(player.queue_free)

## Arayüz ve genel efektler (konumsuz).
func play(sound: String, volume_db := 0.0, pitch := 1.0) -> void:
	var player := _ui[_ui_next]
	_ui_next = (_ui_next + 1) % _ui.size()
	player.stream = _stream(sound)
	player.volume_db = volume_db
	player.pitch_scale = pitch
	player.play()

## Dünyadaki bir noktadan gelen efektler; ekran dışındakiler hiç çalınmaz.
func play_at(sound: String, at: Vector2, volume_db := 0.0) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera and camera.get_screen_center_position().distance_to(at) > 850.0:
		return
	var player := _world[_world_next]
	_world_next = (_world_next + 1) % _world.size()
	player.stream = _stream(sound)
	player.global_position = at
	player.volume_db = volume_db
	player.play()

func _stream(sound: String) -> AudioStream:
	if not _cache.has(sound):
		_cache[sound] = load(FX_PATH % sound)
	return _cache[sound]

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		var bus := AudioServer.get_bus_index("Music")
		AudioServer.set_bus_mute(bus, not AudioServer.is_bus_mute(bus))
