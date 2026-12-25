extends Control
## Root of the game. Holds the fishing spot and swaps in a fresh one after travelling, loading
## or starting a new game. The upgrade store and the Coral Reef's grotto (GrottoScene) open over
## the spot, which waits behind them.

const FishingSceneFile := preload("res://src/scenes/fishing/fishing_scene.tscn")
## The boot splash (project settings) fades into the game instead of cutting to it.
## Loaded only for the fade (not preloaded), so its 8 MB leave memory with it.
const SPLASH_PATH := "res://assets/ui/splash.png"
const SPLASH_HOLD_S := 0.3
const SPLASH_FADE_S := 0.6
## Frames the loading cover is drawn alone before the spot is built. A device shows a frame one
## or two frames after it was drawn (the tablet), and a button press arrives before the frame's
## process step, so a single wait would resume in the same frame: without these the screen keeps
## the old picture through the build and the new spot's first frame (seconds on the tablet).
const COVER_FRAMES_BEFORE := 4
## Frames the new spot draws under the loading cover before it fades (its first one uploads the
## textures and compiles the shaders).
const COVER_FRAMES_AFTER := 4

var _spot: Control
var _store: UpgradeStore
var _grotto: GrottoScene
var _rebuilding := false


func _ready() -> void:
	_spot = $FishingScene
	_connect_spot()
	_fade_from_splash()


func _fade_from_splash() -> void:
	var cover := TextureRect.new()
	cover.texture = load(SPLASH_PATH)
	cover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cover.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cover)
	var tween := create_tween()
	tween.tween_interval(SPLASH_HOLD_S)
	tween.tween_property(cover, "modulate:a", 0.0, SPLASH_FADE_S)
	tween.tween_callback(cover.queue_free)


## The player moved to another location or the game state was replaced: rebuild the spot.
## Building it takes a while on slow devices, so a loading cover shows first and stays until the
## new beach has been drawn (its first frames upload textures and compile shaders).
func _on_rebuild_requested() -> void:
	if _rebuilding:
		return
	_rebuilding = true
	_spot.hide()
	_spot.process_mode = Node.PROCESS_MODE_DISABLED
	var cover := LoadingCover.new()
	cover.setup(tr(GameState.here().location().name))
	add_child(cover)
	for i in COVER_FRAMES_BEFORE:
		await get_tree().process_frame
	_spot.queue_free()
	_spot = FishingSceneFile.instantiate()
	_connect_spot()
	add_child(_spot)
	move_child(cover, -1)
	for i in COVER_FRAMES_AFTER + 1:
		await get_tree().process_frame
	cover.fade_out()
	_rebuilding = false


func _connect_spot() -> void:
	_spot.connect("rebuild_requested", _on_rebuild_requested)
	_spot.connect("store_requested", _on_store_requested)
	_spot.connect("grotto_requested", _on_grotto_requested)


## The wader went down the sinkhole in the drop-off: the spot stops and hides, and the
## grotto takes the wader over.
func _on_grotto_requested() -> void:
	if _grotto != null:
		return
	_grotto = GrottoScene.new()
	_grotto.setup(_spot.call("lend_wader"), _spot.get("live_well"), _spot.get("location"), _spot.get("zoom"))
	_spot.hide()
	_spot.process_mode = Node.PROCESS_MODE_DISABLED
	_grotto.left.connect(_on_grotto_left)
	add_child(_grotto)


func _on_grotto_left() -> void:
	var back := _grotto.wader
	_grotto.queue_free()
	_grotto = null
	_spot.process_mode = Node.PROCESS_MODE_INHERIT
	_spot.show()
	_spot.call("return_from_grotto", back)


## The wader went into the gear shop: the beach stops (its drones fish unwatched) and hides.
func _on_store_requested() -> void:
	_spot.hide()
	_spot.process_mode = Node.PROCESS_MODE_DISABLED
	GameState.in_store = true
	_store = UpgradeStore.new()
	_store.left.connect(_on_store_left)
	_store.travelled.connect(_on_store_travelled)
	_store.rebuild_requested.connect(_on_store_travelled)
	add_child(_store)


## The wader travelled from the gear shop (its travel pad or the World map), or another game was
## loaded in its menu: the beach is rebuilt.
func _on_store_travelled() -> void:
	_store.queue_free()
	_store = null
	GameState.in_store = false
	_on_rebuild_requested()


func _on_store_left() -> void:
	_store.queue_free()
	_store = null
	GameState.in_store = false
	_spot.process_mode = Node.PROCESS_MODE_INHERIT
	_spot.show()
	_spot.call("return_from_store")
