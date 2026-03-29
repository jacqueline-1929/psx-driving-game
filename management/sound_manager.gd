extends Node

const DEFAULT_PITCH = 1.0
const MIN_VOLUME_DB = -80.0
const FADE_IN_SECONDS = 0.5
const FADE_OUT_SECONDS = 5.0

var current_music_id: Global.MUSIC = Global.MUSIC.NONE
var current_ambience_id: Global.AMBIENCES = Global.AMBIENCES.NONE

var _music_paths: Dictionary
var _ambience_paths: Dictionary
var _sfx: Dictionary

@onready var _sound_player_groups: Dictionary = {
	Global.SOUND_TYPES.MUSIC: $MusicPlayers.get_children(),
	Global.SOUND_TYPES.SFX: $SFXPlayers.get_children(),
	Global.SOUND_TYPES.AMBIENCE: $AmbiencePlayers.get_children()
}


func _ready() -> void:
	_connect_signals()
	_initialize_sounds()


func play_music(music_id: Global.MUSIC, volume: float = 0.0, fade: bool = true) -> void:
	if current_music_id == music_id:
		return
	current_music_id = music_id
	stop_music(fade)
	if music_id == Global.MUSIC.NONE:
		return
	var music_resource: Resource = load(_music_paths[music_id])
	_play_sound(Global.SOUND_TYPES.MUSIC, music_resource, volume, DEFAULT_PITCH, fade)


func play_ambience(ambience_id: Global.AMBIENCES, volume: float = 0.0, fade: bool = true) -> void:
	if current_ambience_id == ambience_id:
		return
	current_ambience_id = ambience_id
	stop_ambience(fade)
	if ambience_id == Global.AMBIENCES.NONE:
		return
	var ambience_resource: Resource = load(_ambience_paths[ambience_id])
	_play_sound(Global.SOUND_TYPES.AMBIENCE, ambience_resource, volume, DEFAULT_PITCH, fade)


func play_sfx(sfx_id: int, volume: float = 0.0, pitch: float = 1.0) -> void:
	if _sfx[sfx_id] is Array:
		_play_random_sfx(_sfx[sfx_id], volume, pitch)
		return
	_play_sound(Global.SOUND_TYPES.SFX, _sfx[sfx_id], volume, pitch)


func stop_music(fade: bool = true) -> void:
	current_music_id = Global.MUSIC.NONE
	_stop_sounds_type(Global.SOUND_TYPES.MUSIC, fade)


func stop_ambience(fade: bool = true) -> void:
	current_ambience_id = Global.AMBIENCES.NONE
	_stop_sounds_type(Global.SOUND_TYPES.AMBIENCE, fade)


func stop_sfx() -> void:
	_stop_sounds_type(Global.SOUND_TYPES.SFX)


func _initialize_sounds() -> void:
	_add_music(Global.MUSIC.ITS_SAX,       "res://sounds/its_sax.ogg")
	_add_music(Global.MUSIC.ITS_SAX_8_BIT, "res://sounds/its_sax8bit.ogg")
	_add_music(Global.MUSIC.CARNELIA,       "res://sounds/carnelia.ogg")
	_add_music(Global.MUSIC.SHIFTING_LOSS,  "res://sounds/shifting_loss.ogg")
	_add_ambience(Global.AMBIENCES.FOGHORN, "res://sounds/foghorn_four_times.ogg")
	_add_ambience(Global.AMBIENCES.LOST,    "res://sounds/lost_ambienceLOOPING.ogg")
	_add_sfx(Global.SFX.BLIP, "res://sounds/blip2shortest.wav")
	_add_sfx(Global.SFX.NJB,  "res://sounds/njb_intro.ogg")


func _play_sound(sound_type_id: int, sound_resource: Resource, volume: float,
		pitch: float, fade: bool = false) -> void:
	var sound_player: AudioStreamPlayer = _get_available_audio_player(sound_type_id)
	if sound_player:
		_load_and_play(sound_player, sound_resource, volume, pitch, fade)


func _play_random_sfx(sfx_array: Array, volume: float = 0.0, pitch: float = 1.0) -> void:
	_play_sound(Global.SOUND_TYPES.SFX, sfx_array.pick_random(), volume, pitch)


func _stop_player(audio_stream_player: AudioStreamPlayer) -> void:
	audio_stream_player.stop()


func _load_and_play(sound_player: AudioStreamPlayer, sound_resource: Resource,
		volume: float, pitch: float, fade: bool = false) -> void:
	sound_player.stop()
	sound_player.pitch_scale = max(pitch, 0.1)
	sound_player.stream = sound_resource
	if fade:
		sound_player.volume_db = MIN_VOLUME_DB
		create_tween().tween_property(sound_player, "volume_db", volume, FADE_IN_SECONDS)
		sound_player.play()
		return
	sound_player.volume_db = volume
	sound_player.play()


func _stop_sounds_type(sound_players_group_id: int, fade: bool = false) -> void:
	for audio_player in _get_audio_players_in_use(sound_players_group_id):
		if not fade:
			audio_player.stop()
			continue
		var tween = create_tween()
		tween.tween_property(audio_player, "volume_db", MIN_VOLUME_DB, FADE_OUT_SECONDS)
		tween.tween_callback(_stop_player.bind(audio_player))


func _get_available_audio_player(sound_player_group_id: Global.SOUND_TYPES) -> AudioStreamPlayer:
	for sound_player in _sound_player_groups[sound_player_group_id]:
		if not sound_player.playing:
			return sound_player
	return null


func _get_audio_players_in_use(sound_player_group_id: int) -> Array:
	var active: Array = []
	for sound_player in _sound_player_groups[sound_player_group_id]:
		if sound_player.playing:
			active.append(sound_player)
	return active


func _change_pitch_on_all_players(time_scale: float) -> void:
	for group in _sound_player_groups.values():
		for player in group:
			player.pitch_scale = time_scale


func _add_sfx(sfx_id: Global.SFX, path: String) -> void:
	_sfx[sfx_id] = load(path)


func _add_music(music_id: Global.MUSIC, path: String) -> void:
	_music_paths[music_id] = path


func _add_ambience(ambience_id: Global.AMBIENCES, path: String) -> void:
	_ambience_paths[ambience_id] = path


func _connect_signals() -> void:
	SignalManager.music_load_requested.connect(_add_music)
	SignalManager.ambience_load_requested.connect(_add_ambience)
	SignalManager.sfx_load_requested.connect(_add_sfx)
	SignalManager.time_scale_change_requested.connect(_on_time_scale_changed)


func _on_time_scale_changed(time_scale: float, duration: float) -> void:
	var clamped := clampf(time_scale, 0.25, 2.0)
	_change_pitch_on_all_players(clamped)
	if duration <= 0:
		return
	await get_tree().create_timer(duration * time_scale).timeout
	_change_pitch_on_all_players(1.0)
