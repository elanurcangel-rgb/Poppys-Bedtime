extends Control
## Müzik, efekt ve tam ekran ayarları. Menüde ve duraklatma ekranında ortak kullanılır.

signal closed

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	%Music.value = GameManager.music_volume
	%Sfx.value = GameManager.sfx_volume
	_refresh()
	%Music.value_changed.connect(func(value: float) -> void:
		GameManager.music_volume = value
		GameManager.apply_settings()
		_refresh())
	%Sfx.value_changed.connect(func(value: float) -> void:
		GameManager.sfx_volume = value
		GameManager.apply_settings()
		AudioManager.play("ui_move", -6.0)
		_refresh())
	%Fullscreen.pressed.connect(func() -> void:
		GameManager.fullscreen = not GameManager.fullscreen
		GameManager.apply_settings()
		_refresh())
	%Back.pressed.connect(close)
	hide()

func _refresh() -> void:
	%MusicValue.text = "%%%d" % roundi(GameManager.music_volume * 100)
	%SfxValue.text = "%%%d" % roundi(GameManager.sfx_volume * 100)
	%Fullscreen.text = "Tam ekran: %s" % ("Açık" if GameManager.fullscreen else "Kapalı")

func open() -> void:
	modulate.a = 0.0
	show()
	create_tween().tween_property(self, "modulate:a", 1.0, 0.2)
	%Music.grab_focus()

func close() -> void:
	GameManager.save_game()
	AudioManager.play("ui_back", -8.0)
	hide()
	closed.emit()
