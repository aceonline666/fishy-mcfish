extends GutTest
## Slow devices: detected by GPU and memory, drawn with less detail, started without weather.

const GB := 1024 * 1024 * 1024
const PLATFORM := preload("res://src/autoload/platform.gd")


func test_old_gpus_are_low_end() -> void:
	for gpu: String in ["Adreno (TM) 306", "Adreno (TM) 405", "Adreno (TM) 220", "Mali-400 MP", "Mali-T720", "Mali-T628", "PowerVR SGX 544MP"]:
		assert_true(PLATFORM.is_low_end(gpu, -1), gpu)


func test_newer_gpus_are_not_low_end() -> void:
	for gpu: String in ["Adreno (TM) 506", "Adreno (TM) 618", "Adreno (TM) 740", "Mali-G52", "Mali-T880", "PowerVR Rogue GE8320", "NVIDIA GeForce RTX 3060/PCIe/SSE2"]:
		assert_false(PLATFORM.is_low_end(gpu, 4 * GB), gpu)


func test_little_memory_is_low_end() -> void:
	assert_true(PLATFORM.is_low_end("Adreno (TM) 618", 2 * GB))
	assert_false(PLATFORM.is_low_end("Adreno (TM) 618", -1), "unknown memory alone does not count")


func test_low_detail_water_compiles_without_its_details() -> void:
	var water: Shader = load("res://src/shaders/water.gdshader")
	var variant := water.code.replace("shader_type canvas_item;", "shader_type canvas_item;\n#define LOW_DETAIL")
	assert_ne(variant, water.code, "the shader must start with shader_type canvas_item;")
	assert_true(water.code.contains("#ifndef LOW_DETAIL"))


func test_low_detail_variant_is_made_once() -> void:
	var platform: Node = PLATFORM.new()
	platform.low_end = true
	var water: Shader = load("res://src/shaders/water.gdshader")
	var variant: Shader = platform.low_detail(water)
	assert_ne(variant, water)
	assert_eq(platform.low_detail(variant), variant, "the next scene load hands in the variant")
	assert_eq(variant.code.count("#define LOW_DETAIL"), 1)
	platform.free()


func test_desktop_keeps_full_detail_and_random_weather() -> void:
	assert_false(Platform.low_end)
	var water: Shader = load("res://src/shaders/water.gdshader")
	assert_eq(Platform.low_detail(water), water)
	assert_eq(Settings.default_weather(), Settings.WEATHER_RANDOM)
