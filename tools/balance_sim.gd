extends SceneTree
## Plays the game headless with a simple greedy strategy and prints when milestones are reached,
## to check the pacing, and at the end how full the tanks were. See tools/balance_sim_runner.gd
## for the player model.
##
## Usage: godot --headless --path . -s res://tools/balance_sim.gd -- [--hours=3] [--seed=1]
##     [--stay] [--away=0.1] [--seller=10]
##   --stay      never travel on: build the first beach up to the biggest tank and all drones
##   --away=x    sellers where the player is not sell x times as fast (the drones there: 0.1)
##   --seller=n  every seller sells n fish per minute (instead of data/staff.csv)
##
## The runner is loaded at runtime: scripts compiled before the autoloads exist cannot use them.

var _hours := 3.0
var _seed := 1
var _options := {}


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--hours="):
			_hours = arg.trim_prefix("--hours=").to_float()
		elif arg.begins_with("--seed="):
			_seed = arg.trim_prefix("--seed=").to_int()
		elif arg == "--stay":
			_options["stay"] = true
		elif arg.begins_with("--away="):
			_options["away"] = arg.trim_prefix("--away=").to_float()
		elif arg.begins_with("--seller="):
			_options["seller"] = arg.trim_prefix("--seller=").to_float()
	_run.call_deferred()


func _run() -> void:
	root.get_node("SaveSystem").call("use_sandbox", "user://balance_sim/save.json")
	var script: GDScript = load("res://tools/balance_sim_runner.gd")
	if script == null or not script.can_instantiate():
		quit(1)
		return
	var runner: RefCounted = script.new()
	runner.call("run", _hours, _seed, false, _options)
	quit()
