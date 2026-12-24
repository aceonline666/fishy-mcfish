extends Node
## Facade for platform-specific services, so game code never checks the OS directly.
## Cloud saves (Play Games / iCloud) will be added here later.
##
## Also keeps the screen layout right when the device turns: the base size is 1080 x 1920 in
## portrait and 1920 x 1080 in landscape, so the short side is always 1080 pixels and the UI
## keeps its size. Scenes read is_landscape() on their own `resized`.

## The screen turned between portrait and landscape.
signal layout_changed(landscape: bool)

## True while the window is wider than high.
var landscape := false
## A slow device (is_low_end()): the game draws less detail and starts without weather.
var low_end := false

var _portrait_size := Vector2i(1080, 1920)
## The LOW_DETAIL variants of shaders made by low_detail(), by the original.
var _low_detail := {}

## GPUs too slow to fill the screen with the water shader at a playable frame rate: Adreno 2xx to
## 4xx, Mali-400/450 and Mali-T6xx/T7xx, PowerVR SGX. (A Galaxy Tab A 9.7 with an Adreno 306 drew
## 5 frames a second.)
const SLOW_GPUS := "(?i)adreno[^0-9]*[234][0-9][0-9]\\b|mali-4[0-9][0-9]|mali-t[67][0-9][0-9]|powervr sgx"
## Devices with less memory than this count as slow too.
const LOW_END_MEMORY := 3 * 1024 * 1024 * 1024


func _init() -> void:
	low_end = device_is_low_end()


func _ready() -> void:
	_portrait_size = Vector2i(
		int(ProjectSettings.get_setting("display/window/size/viewport_width", 1080)),
		int(ProjectSettings.get_setting("display/window/size/viewport_height", 1920)),
	)
	get_tree().root.size_changed.connect(_update_layout)
	_update_layout()
	# Settings is loaded by now (it comes first among the autoloads).
	set_orientation(Settings.orientation)
	if OS.has_feature("perf_log"):
		_start_perf_log()


## Whether this device is a slow phone or tablet (is_low_end()). Static, as Settings needs it
## before this autoload exists.
static func device_is_low_end() -> bool:
	return OS.has_feature("mobile") and is_low_end(RenderingServer.get_video_adapter_name(), int(OS.get_memory_info().get("physical", -1)))


## Whether a device with this GPU (as RenderingServer names it) and memory (bytes, below 0 if
## unknown) is too slow for the full detail.
static func is_low_end(gpu: String, memory: int) -> bool:
	if memory > 0 and memory < LOW_END_MEMORY:
		return true
	var slow := RegEx.create_from_string(SLOW_GPUS)
	return slow.search(gpu) != null


## `shader`, or on a slow device its variant with LOW_DETAIL defined, where the shader leaves out
## what costs much and shows little.
func low_detail(shader: Shader) -> Shader:
	if not low_end:
		return shader
	if not _low_detail.has(shader):
		var variant := Shader.new()
		variant.code = shader.code.replace("shader_type canvas_item;", "shader_type canvas_item;\n#define LOW_DETAIL")
		_low_detail[shader] = variant
	return _low_detail[shader]


## Whether a view of `view_size` is laid out in landscape.
static func is_landscape(view_size: Vector2) -> bool:
	return view_size.x > view_size.y


## The base size (content scale size) for a window of `window_size`: portrait_size, turned in
## landscape.
static func base_size(window_size: Vector2, portrait_size: Vector2i) -> Vector2i:
	return Vector2i(portrait_size.y, portrait_size.x) if is_landscape(window_size) else portrait_size


## Turns the screen the way the player chose (Settings.ORIENTATIONS): with the device, or held
## in portrait or landscape. Only on phones and tablets.
func set_orientation(orientation: String) -> void:
	if not OS.has_feature("mobile"):
		return
	match orientation:
		"portrait":
			DisplayServer.screen_set_orientation(DisplayServer.SCREEN_SENSOR_PORTRAIT)
		"landscape":
			DisplayServer.screen_set_orientation(DisplayServer.SCREEN_SENSOR_LANDSCAPE)
		_:
			DisplayServer.screen_set_orientation(DisplayServer.SCREEN_SENSOR)


## Insets for notches and gesture bars in viewport pixels:
## x = left, y = top, z = right, w = bottom. Zero on desktop.
func safe_area_margins(viewport: Viewport) -> Vector4:
	if not OS.has_feature("mobile"):
		return Vector4.ZERO
	var window_size := Vector2(DisplayServer.window_get_size())
	if window_size.x <= 0.0 or window_size.y <= 0.0:
		return Vector4.ZERO
	var safe := Rect2(DisplayServer.get_display_safe_area())
	var scale := viewport.get_visible_rect().size / window_size
	return Vector4(
		safe.position.x * scale.x,
		safe.position.y * scale.y,
		(window_size.x - safe.end.x) * scale.x,
		(window_size.y - safe.end.y) * scale.y,
	)


func _update_layout() -> void:
	var root := get_tree().root
	var window_size := Vector2(root.size)
	if window_size.x <= 0.0 or window_size.y <= 0.0:
		return
	var base := base_size(window_size, _portrait_size)
	if root.content_scale_size != base:
		root.content_scale_size = base
	var wide := is_landscape(window_size)
	if wide != landscape:
		landscape = wide
		layout_changed.emit(wide)


## Test exports with the custom feature "perf_log" print the frame rate and memory every five
## seconds (adb logcat -s godot).
func _start_perf_log() -> void:
	print("perf: %s, %s, %d MB RAM, screen %s, low end %s" % [
		RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_vendor(),
		int(OS.get_memory_info().get("physical", 0)) >> 20, DisplayServer.window_get_size(), low_end])
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	var timer := Timer.new()
	timer.wait_time = 5.0
	timer.autostart = true
	timer.timeout.connect(func() -> void:
		var vp := get_viewport().get_viewport_rid()
		print("perf: render %.1f ms CPU, %.1f ms GPU, %.1f ms physics" % [
			RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu(),
			RenderingServer.viewport_get_measured_render_time_gpu(vp),
			Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0])
		print("perf: %d fps, %.1f ms process, %d draw calls, %d MB static, %d MB video, %d nodes" % [
			Engine.get_frames_per_second(),
			Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			int(Performance.get_monitor(Performance.MEMORY_STATIC)) >> 20,
			int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)) >> 20,
			Performance.get_monitor(Performance.OBJECT_NODE_COUNT)]))
	add_child(timer)
