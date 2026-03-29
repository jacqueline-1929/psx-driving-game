class_name ScreenSpaceShaderManager
extends Control

## Controls all post-processing shaders via BackBufferCopy nodes.
## Grain and CRT are enabled by default for the PSX aesthetic.
## Toggle individual effects via SignalManager:
##   SignalManager.pp_enabled_changed.emit(Global.SHADERS.GRAIN, false)


var _default_shaders_enabled: bool = false
var _default_shaders: Array[Global.SHADERS] = [] : set = set_default_shaders

@onready var _blur_buffer: BackBufferCopy = $BlurBuffer
@onready var _color_precision_buffer: BackBufferCopy = $ColorPrecisionBuffer
@onready var _crt_buffer: BackBufferCopy = $CRTBuffer
@onready var _glitch_buffer: BackBufferCopy = $GlitchBuffer
@onready var _grain_buffer: BackBufferCopy = $GrainBuffer
@onready var _sharpness_buffer: BackBufferCopy = $SharpnessBuffer
@onready var _vhs_buffer: BackBufferCopy = $VHSBuffer

@onready var _all_buffers: Dictionary = {
	Global.SHADERS.BLUR: _blur_buffer,
	Global.SHADERS.COLOR_PRECISION: _color_precision_buffer,
	Global.SHADERS.CRT: _crt_buffer,
	Global.SHADERS.GRAIN: _grain_buffer,
	Global.SHADERS.GLITCH: _glitch_buffer,
	Global.SHADERS.SHARPNESS: _sharpness_buffer,
	Global.SHADERS.VHS: _vhs_buffer,
}


func _ready() -> void:
	SignalManager.pp_default_shaders_changed.connect(set_default_shaders)
	SignalManager.pp_default_shaders_enabled_changed.connect(set_default_shaders_enabled)
	SignalManager.pp_enabled_changed.connect(set_pp_enabled)
	SignalManager.pp_all_disabled.connect(disable_all)
	_set_buffer_sizes()
	disable_all()
	# Enable PSX defaults: grain + CRT scanlines
	set_pp_enabled(Global.SHADERS.GRAIN, true)
	set_pp_enabled(Global.SHADERS.CRT, true)


func set_default_shaders(new_default_shaders: Array) -> void:
	_default_shaders = new_default_shaders


func set_default_shaders_enabled(new_enabled: bool) -> void:
	disable_all()
	for shader in _default_shaders:
		set_pp_enabled(shader, new_enabled)


func set_pp_enabled(shader: Global.SHADERS, enabled: bool) -> void:
	if not _all_buffers.has(shader):
		return
	var back_buffer: BackBufferCopy = _all_buffers[shader]
	back_buffer.visible = enabled


func disable_all() -> void:
	for child in get_children():
		if child is BackBufferCopy:
			child.hide()


func _set_buffer_sizes() -> void:
	var viewport_size = get_tree().root.content_scale_size
	var correct_position: Vector2i = viewport_size / 2
	var correct_scale: Vector2 = correct_position / 100.0
	for child in get_children():
		if not child is BackBufferCopy:
			continue
		child.position = correct_position
		child.scale = correct_scale
