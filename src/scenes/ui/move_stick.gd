class_name MoveStick
extends Control
## A fixed joystick at the bottom of the screen (in landscape at the right edge, centred
## vertically, under the right thumb), half see-through so the fish behind it stay
## visible, and a constant hint that the wader can be steered from here. A touch that starts on
## it steers the wader in the knob's direction (screen directions: up on the stick is up on the
## screen), the further out the faster; lifting the finger stops it. Touches elsewhere still walk
## the wader to the finger. Its scene passes the input through handle() and calls steer() every
## frame before the wader moves.
## A lost release must never leave it held (the wader could then only turn on the spot): it lets
## go on any release of its finger, wherever that lands, on a new press with its finger's index,
## when the app loses focus or pauses, and when it is hidden; a new press on it always takes it over; and inside the dead zone it only
## stops a walk it started itself.

const RADIUS := 110.0
const KNOB_RADIUS := 46.0
## A touch this much outside the ring still grabs the stick.
const GRAB_MARGIN := 30.0
## The space between the ring and the bottom edge (above the gesture bar).
const BOTTOM_GAP := 80.0
## In landscape: the space between the ring and the right edge (beside a notch or gesture bar).
const SIDE_GAP := 70.0
## Pushes shorter than this share of the radius do not move the wader.
const DEAD_ZONE := 0.15
## The slowest pace (share of the full walking speed) just outside the dead zone.
const MIN_PACE := 0.3
## How see-through the stick is: at rest, and while a finger holds it.
const IDLE_ALPHA := 0.35
const HELD_ALPHA := 0.65
## How far ahead of the wader the steering target lies, in screen pixels, to read the ground
## direction off the view.
const PROBE := 100.0

## The finger holding the stick, or -1.
var _finger := -1
## The knob's offset from the centre, at most RADIUS.
var knob := Vector2.ZERO
## True while the wader walks where the stick sent it.
var _steering := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2.ONE * RADIUS * 2.0
	self_modulate.a = IDLE_ALPHA
	visibility_changed.connect(func() -> void:
		if not is_visible_in_tree():
			release())


## Sees its finger lift even when the release goes to another control (a panel that opened under
## the finger, a HUD button) or never reaches the scene. A new press with its finger's index means
## that finger lifted without a release arriving at all: it lets go too, so the new touch's drags
## (elsewhere on the screen) do not move its knob. A press on the stick takes it again (handle).
func _input(event: InputEvent) -> void:
	var touch := event as InputEventScreenTouch
	if touch != null and touch.index == _finger:
		release()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		release()


## Puts the stick at the bottom centre of a view this size, clear of a bottom inset (gesture bar);
## in landscape at the right edge, centred vertically, clear of a right inset (notch), so the
## right thumb steers while the phone is held sideways.
func place(view_size: Vector2, bottom_inset: float = 0.0, right_inset: float = 0.0) -> void:
	if Platform.is_landscape(view_size):
		position = Vector2(view_size.x - right_inset - SIDE_GAP - RADIUS * 2.0, view_size.y * 0.5 - RADIUS)
	else:
		position = Vector2(view_size.x * 0.5 - RADIUS, view_size.y - bottom_inset - BOTTOM_GAP - RADIUS * 2.0)


## The stick's centre in its parent's coordinates.
func center() -> Vector2:
	return position + Vector2.ONE * RADIUS


func is_held() -> bool:
	return _finger >= 0


## Takes the touches that start on the stick and the finger's moves until it lifts; true when the
## event was the stick's.
func handle(event: InputEvent) -> bool:
	if not visible:
		return false
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and touch.position.distance_to(center()) <= RADIUS + GRAB_MARGIN:
			_finger = touch.index
			_move_knob(touch.position)
			return true
		if not touch.pressed and touch.index == _finger:
			release()
			return true
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _finger:
			_move_knob(drag.position)
			return true
	return false


## Lets go of the stick: the knob springs back.
func release() -> void:
	_finger = -1
	_steering = false
	knob = Vector2.ZERO
	self_modulate.a = IDLE_ALPHA
	queue_redraw()


## How far the knob is pushed: a screen direction no longer than 1, zero inside the dead zone.
func push() -> Vector2:
	var amount := knob.length() / RADIUS
	if amount < DEAD_ZONE:
		return Vector2.ZERO
	return knob / RADIUS


## While held, sends the wader a short way ahead in the pushed direction (so it walks at a pace
## that grows with the push), or stops it inside the dead zone. `to_scene` and `to_ground`
## convert between the ground and the scene's screen pixels.
func steer(wader: Wader, to_scene: Callable, to_ground: Callable) -> void:
	if not is_held():
		return
	var pushed := push()
	if pushed == Vector2.ZERO:
		if _steering and wader.has_target():
			wader.stop()
		_steering = false
		return
	var here: Vector2 = to_scene.call(wader.ground_position)
	var ahead: Vector2 = to_ground.call(here + pushed.normalized() * PROBE)
	var direction := (ahead - wader.ground_position).normalized()
	var pace := lerpf(MIN_PACE, 1.0, inverse_lerp(DEAD_ZONE, 1.0, minf(pushed.length(), 1.0)))
	var reach := Wader.ARRIVE_DISTANCE + (Wader.SLOWDOWN_DISTANCE - Wader.ARRIVE_DISTANCE) * pace
	wader.walk_to(wader.ground_position + direction * reach)
	_steering = true


func _move_knob(at: Vector2) -> void:
	knob = (at - center()).limit_length(RADIUS)
	self_modulate.a = HELD_ALPHA
	queue_redraw()


func _draw() -> void:
	var middle := Vector2.ONE * RADIUS
	draw_circle(middle, RADIUS, Color(0.05, 0.12, 0.2, 0.55))
	draw_arc(middle, RADIUS - 3.0, 0.0, TAU, 64, Color(1.0, 1.0, 1.0, 0.8), 6.0, true)
	# Four chevrons point the ways the stick goes.
	for i in 4:
		var way := Vector2.RIGHT.rotated(i * TAU / 4.0)
		var tip := middle + way * (RADIUS - 22.0)
		var side := way.orthogonal() * 14.0
		draw_polyline(PackedVector2Array([tip - way * 14.0 + side, tip, tip - way * 14.0 - side]), Color(1.0, 1.0, 1.0, 0.8), 5.0, true)
	draw_circle(middle + knob, KNOB_RADIUS, Color(1.0, 1.0, 1.0, 0.85))
	draw_arc(middle + knob, KNOB_RADIUS - 2.0, 0.0, TAU, 48, Color(0.05, 0.12, 0.2, 0.6), 4.0, true)
