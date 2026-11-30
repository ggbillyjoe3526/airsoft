class_name PlayerInput
extends Node
## The player's controller (the browser game's input/playerInput.ts): the mouse turns the view as events arrive, every
## rendered frame, and once a tick `fill` writes the keys and buttons into the player's PlayerCommand, the one input the
## simulation takes (docs/ARCHITECTURE.md › Contracts 2). Presses between two ticks are latched, so a tap shorter than a
## tick (a semi click, a jump, a reload) is never dropped. It reads nothing while the mouse isn't captured, so a menu
## click never fires a shot.
## Squad orders (M22, M23): an order key fills the next tick's squad order once. Held, the order wheel's key opens the
## wheel: the mouse moves its own pointer (OrderWheelPointer) instead of the view, the mouse wheel switches nothing, feet
## still move, and fire and aim need a fresh press once it closes. The order pointed at is given on letting go of the key
## (Hover) or on a click (either way); the wheel closes giving nothing on pause or focus loss (`release`) and once
## orders can't be given (`allow_orders`). Ping (PN1) fills the next tick's ping once, dead where the order keys are (on
## the range); the simulation drops one while you are out. Need a Mag (MH3: its key, or the wheel's item) fills the next
## tick's mag_hand_off once, dead on the range and while you are out (where the wheel is); `mag_from_wheel` says
## whether the last one sent was picked on the wheel, for where its refusal shows. Throw smoke and Throw flash (SF1)
## fill the next tick's ready_grenade once (the last pressed, if both): the bomb comes into hand and a trigger pull
## throws it (BP8, the owner: never thrown on the key alone). Open / shut door (DO1) fills the next tick's
## use_door once. The mouse wheel (MC1, owner 2026-11-01) steps through the replicas and then the bombs left, smoke then
## flash, round again, never onto the holster: a step onto a bomb takes it in hand (PlayerCommand.ready_grenade), a step
## onto a replica draws it (`wheel_item`). With the replica holstered a notch steps past the bombs and draws the other
## replica (BP2), as the holster is nothing in hand.
## Aimed through a variable optic (SN2) Zoom in and Zoom out turn its zoom (PlayerCommand.zoom_steps; BP6: actions of
## their own, on the mouse wheel by default, up zooms in) and take their keys over from Next and Previous replica (or
## any other action holding them: KeyBindings.AIMED); otherwise they do nothing. Whether the sight will be up is the
## caller's (`fill`'s zoom_turns, from the state before the tick), so a notch on the tick a reload or draw starts switches.
## Go there (FM1: its key, the wheel's Go There) is a ping along the view that sends your bot teammates there
## (PlayerCommand.ping_move). Held, the full-screen map's key opens the map (`allow_map`): as with the wheel the mouse
## moves the map's own pointer (MapPointer) instead of the view, feet still move, the mouse wheel switches nothing, and
## fire and aim need a fresh press once it closes; a click (fire) there, Go there's key or Hold here's (BP6: the view is
## hidden behind the map) is a Go there to that point of the field and a ping's press a ping there (ping_on_map), while
## orders can be given. The map and the wheel never open together.
## Inspect (IN1) is the view's alone, never part of a command: its press is latched for the play scene's next frame
## (`take_inspect`), which turns the replica in hand over to look at (ReplicaView.inspect).

## The actions in project.godot's input map.
const FORWARD := &"move_forward"
const BACK := &"move_back"
const LEFT := &"move_left"
const RIGHT := &"move_right"
const WALK := &"walk"
const SPRINT := &"sprint"
const CROUCH := &"crouch"
const JUMP := &"jump"
const LEAN_LEFT := &"lean_left"
const LEAN_RIGHT := &"lean_right"
const FIRE := &"fire"
const AIM := &"aim"
const RELOAD := &"reload"
const FIRE_MODE := &"fire_mode"
const SLOTS: Array[StringName] = [&"slot_1", &"slot_2"]
const NEXT_SLOT := &"slot_next"
const PREVIOUS_SLOT := &"slot_previous"
## Turn a variable optic's zoom, aimed through it (BP6).
const ZOOM_IN := &"zoom_in"
const ZOOM_OUT := &"zoom_out"
const HOP_UP_LESS := &"hop_up_less"
const HOP_UP_MORE := &"hop_up_more"
const HOLSTER := &"holster"
const TORCH := &"torch"
const SCOREBOARD := &"scoreboard"
## Held, the order wheel is open (the order keys are data: ControlsConfig.wheel_keys).
const ORDER_WHEEL := &"order_wheel"
## Ping where you look, for your bot teammates (PN1).
const PING := &"ping"
## Held, the full-screen map is open (FM1).
const FIELD_MAP := &"field_map"
## Go there (FM1): its key; the order wheel's Go There and a click on the map too.
const PING_MOVE := &"ping_move"
## The magazine hand-off (MH3): toss one to a teammate asking you in reach, else ask for one (MagShare).
const MAG := &"mag_hand_off"
## Take a smoke bomb or a flash bomb in hand to throw (SF1; BP8).
const THROW_SMOKE := &"throw_smoke"
const THROW_FLASH := &"throw_flash"
const USE_DOOR := &"use_door"
## Turn the replica in hand over to look at (IN1).
const INSPECT := &"inspect"

## The view, absolute (rad): yaw 0 looks down -Z and turns left positive; pitch up positive.
var view_yaw: float = 0.0
var view_pitch: float = 0.0
## Mouse turns are read only while true (the play scene captures the mouse and sets it).
var active: bool = false
## The sight's zoom right now (1: none), which slows the mouse while aiming.
var zoom: float = 1.0
## How far from the middle (degrees) the crosshair on screen reaches, handed in by the play session before each fill
## (Hud.crosshair_reach_deg): a Spotted carries it (PlayerCommand.spot_frame_deg). -1: not known.
var spot_frame_deg: float = -1.0

var _controls: ControlsConfig = null
var _max_pitch: float = 1.55
var _fire_latch: bool = false
var _jump_latch: bool = false
var _reload_latch: bool = false
var _mode_latch: bool = false
var _holster_latch: bool = false
var _torch_latch: bool = false
var _door_latch: bool = false
## Inspect pressed since the play scene last took it (a frame's latch, not a tick's: `take_inspect`).
var _inspect_latch: bool = false
var _bomb_latch: Grenade.Kind = Grenade.Kind.NONE
var _slot_latch: int = -1
## Hop-up notches pressed since the last tick (more lift positive).
var _hop_steps: int = 0
var _slot_steps: int = 0
## Zoom notches since the last tick (in positive), and the share of `_slot_steps` made by keys that are both a zoom and a
## switch (the wheel, by default): aimed through a variable optic those zoom only.
var _zoom_steps: int = 0
var _shared_steps: int = 0
var _crouched: bool = false
## Aiming, while aim toggles (ControlsConfig.aim_toggle).
var _aimed: bool = false
## Fire is ignored until it is let go (hold_fire), and so is aim pressed while the wheel was open.
var _fire_held_back: bool = false
var _aim_held_back: bool = false
## The squad order keyed or picked on the wheel since the last tick, and whether it came from the wheel.
var _order_latch: SquadOrder.Kind = SquadOrder.Kind.NONE
var _order_from_wheel: bool = false
## Ping pressed since the last tick, whether a Go there (FM1), and whether on the map at _ping_target.
var _ping_latch: bool = false
var _ping_move_latch: bool = false
## The ping latched is a Watching here (BP8: the wheel's Watching Here), or a Spotted (CW1: the wheel's middle).
var _ping_watch_latch: bool = false
var _ping_spot_latch: bool = false
var _ping_on_map: bool = false
var _ping_hold_latch: bool = false
var _ping_target: Vector3 = Vector3.ZERO
## Need a Mag pressed (or picked on the wheel) since the last tick, and whether picked on the wheel.
var _mag_latch: bool = false
var _mag_latch_wheel: bool = false
## The last Need a Mag sent (fill_order) was picked on the wheel; it stays until the next one is sent.
var mag_from_wheel: bool = false
## The last fill_order sent a Need a Mag of yours (the key or the wheel), not only a bot's playing you.
var mag_sent: bool = false
## Orders can be given (allow_orders): the keys, and the wheel only while `_wheel_allowed` too.
var _orders_allowed: bool = true
var _wheel_allowed: bool = true
var _wheel: OrderWheelPointer = OrderWheelPointer.new()
## The open wheel is past a tap (_wheel_held): the trigger, aim and the mouse wheel are its own from then. Until then
## its key may still be a tap (a Spotted), which stops no burst (BP9).
var _wheel_taken: bool = false
## The sprint key is held while moving forward (fill): it wins over walk, crouch and lean (owner, 2026-11-22:
## "ALT should always let the player run"; before, a held Shift, a crouch, a sight up or a lean each quietly kept the
## run, and AltGr, which Windows sends as Ctrl with Alt, crouched). A crouch toggled on is let go. Aim pressed after
## it wins over it (ZS1, owner 2026-11-29: right click while running with ALT must aim down sights): the sight comes
## up and you walk while it is up, and run on once it is let go with the sprint key still held (`_aim_over_sprint`).
var _sprint_first: bool = false
## The aim key was pressed (or the sight toggled on) since the sprint key last went down, so the sight wins over the
## sprint while it is up; the sprint key pressed again puts the run first, letting go of a sight toggled on.
var _aim_over_sprint: bool = false
## The full-screen map's pointer, and whether there is a map to open (allow_map).
var _map: MapPointer = MapPointer.new()
var _map_allowed: bool = false


func setup(controls: ControlsConfig, max_pitch: float) -> void:
	_controls = controls
	_max_pitch = max_pitch
	_wheel = OrderWheelPointer.new(OrderWheelLayout.new(controls))


## The order wheel's pointer (read-only for the HUD): open, where, and the order pointed at.
func wheel() -> OrderWheelPointer:
	return _wheel


## The full-screen map's pointer (the HUD frames it each frame and draws it): open, and where.
func field_map() -> MapPointer:
	return _map


## Whether the full-screen map can open (`on`: a match on a field, not the range): it closes once it can't.
func allow_map(on: bool) -> void:
	_map_allowed = on
	if not on and _map.open:
		_close_map()


## Whether orders can be given: `keys` (false on the range: no teammates to order) lets the order keys and the wheel
## work, `wheel` (you are in play) the wheel too. The wheel closes giving nothing once it can't stay open.
func allow_orders(keys: bool, wheel_ok: bool) -> void:
	_orders_allowed = keys
	_wheel_allowed = keys and wheel_ok
	if not keys:
		_order_latch = SquadOrder.Kind.NONE
		_clear_ping()
	if not _wheel_allowed:
		_mag_latch = false
	if not _wheel_allowed and _wheel.open:
		_close_wheel()


## Whether a ping on the full-screen map would be taken now: orders can be given and you are in play (as the wheel).
func orders_allowed() -> bool:
	return _wheel_allowed


## Looks along (yaw, pitch), standing, as at a spawn.
func face(yaw: float, pitch: float = 0.0) -> void:
	_crouched = false
	_aimed = false
	view_yaw = yaw
	view_pitch = pitch


## Crouched or standing, as the crouch toggle keeps it (a held crouch key decides for itself): the range built again
## after the Loadout puts you back as you stood.
func set_crouched(on: bool) -> void:
	_crouched = on


## The crouch you chose: the toggle's, or the crouch key held. Not the body's (a vault tucks it).
func crouch_chosen() -> bool:
	return _crouched if _controls.crouch_toggle else Input.is_action_pressed(CROUCH)


## The crouch a trip to the Loadout keeps: the toggle's only. A held crouch key is up on the way back, so you come
## back standing at once rather than crouched for a tick and then standing up (BP6).
func crouch_kept() -> bool:
	return _crouched and _controls.crouch_toggle


func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if _wheel.open and _wheel_input(event):
		return
	if _map.open and _map_input(event):
		return
	var motion := event as InputEventMouseMotion
	if motion != null:
		_turn_view(motion.screen_relative)
		return
	if event.is_echo() or not event.is_pressed():
		return
	# Whichever of aim and sprint went down last wins while both are held (ZS1); an order key bound to either still
	# gives its order.
	if event.is_action(AIM):
		_aim_over_sprint = true
	elif event.is_action(SPRINT):
		_aim_over_sprint = false
	if _orders_allowed and _order_key(event):
		return
	var zoom_step := (1 if event.is_action(ZOOM_IN) else 0) - (1 if event.is_action(ZOOM_OUT) else 0)
	if zoom_step != 0:
		_zoom_steps += zoom_step
		# A zoom key is no other action's but a switch's (KeyBindings.may_share): the switch's share is kept apart.
		if not event.is_action(NEXT_SLOT) and not event.is_action(PREVIOUS_SLOT):
			return
		_shared_steps += (1 if event.is_action(NEXT_SLOT) else 0) - (1 if event.is_action(PREVIOUS_SLOT) else 0)
	if event.is_action(ORDER_WHEEL):
		if not _wheel.open and not _map.open: # a second key bound to the wheel doesn't recentre it
			_open_wheel()
	elif event.is_action(FIELD_MAP):
		if not _map.open and not _wheel.open:
			_open_map()
	elif event.is_action(FIRE):
		_fire_latch = true
	elif event.is_action(AIM) and _controls.aim_toggle:
		_aimed = not _aimed
	elif event.is_action(JUMP):
		if _controls.crouch_toggle and _crouched:
			_crouched = false
		else:
			_jump_latch = true
	elif event.is_action(CROUCH) and _controls.crouch_toggle:
		_crouched = not _crouched
	elif event.is_action(RELOAD):
		_reload_latch = true
	elif event.is_action(FIRE_MODE):
		_mode_latch = true
	elif event.is_action(HOLSTER):
		_holster_latch = true
		_slot_latch = -1
		_slot_steps = 0
		_shared_steps = 0
	elif event.is_action(TORCH):
		_torch_latch = true
	elif event.is_action(THROW_SMOKE):
		_bomb_latch = Grenade.Kind.SMOKE
	elif event.is_action(THROW_FLASH):
		_bomb_latch = Grenade.Kind.FLASH
	elif event.is_action(USE_DOOR):
		_door_latch = true
	elif event.is_action(INSPECT):
		# Not behind the wheel or the map: the replica would turn over unseen.
		_inspect_latch = not _wheel.open and not _map.open
	elif event.is_action(HOP_UP_LESS):
		_hop_steps -= 1
	elif event.is_action(HOP_UP_MORE):
		_hop_steps += 1
	elif event.is_action(PING):
		# Not once the wheel is up: it holds the view still, so a ping would land where the view was left. Within Z's
		# tap the view still turns (PC1), so a ping there lands where you look (BP13: it was dropped).
		if _orders_allowed and not (_wheel.open and _wheel_held()):
			_latch_ping(false)
	elif event.is_action(NEXT_SLOT):
		_slot_steps += 1
		_slot_latch = -1
		_holster_latch = false
	elif event.is_action(PREVIOUS_SLOT):
		_slot_steps -= 1
		_slot_latch = -1
		_holster_latch = false
	else:
		for i in SLOTS.size():
			if event.is_action(SLOTS[i]):
				_slot_latch = i
				_slot_steps = 0
				_shared_steps = 0
				_holster_latch = false


## Turns the view by `counts` of the mouse, at the sensitivity in use (aimed, zoomed).
func _turn_view(counts: Vector2) -> void:
	var turn := _controls.radians_per_count * _controls.sensitivity
	if _aiming():
		turn *= _controls.aim_sensitivity
	if _controls.scale_with_zoom:
		turn /= maxf(zoom, 1.0)
	view_yaw = wrapf(view_yaw - counts.x * turn, -PI, PI)
	var dy := counts.y * turn * (-1.0 if _controls.invert_y else 1.0)
	view_pitch = clampf(view_pitch - dy, -_max_pitch, _max_pitch)


## Whether Inspect was pressed since the last call, once (only while the mouse is captured).
func take_inspect() -> bool:
	var pressed := _inspect_latch and active
	_inspect_latch = false
	return pressed


## Whether the trigger (fire) is held: out of a round, a fresh press skips it (MC1; only while the mouse is captured).
func skip_held() -> bool:
	return active and Input.is_action_pressed(FIRE)


## Whether the scoreboard's key is held (only while the mouse is captured, so a menu's Tab never shows it).
func scoreboard_held() -> bool:
	return active and Input.is_action_pressed(SCOREBOARD)


## Whether the sight is up, held or toggled, as the aimed sensitivity reads it: not while the sprint comes first.
func _aiming() -> bool:
	return _aim_chosen() and not (_sprint_first and not _aim_over_sprint)


## The sight you chose: the toggle's, or the aim key held (and not held back after the wheel).
func _aim_chosen() -> bool:
	return _aimed if _controls.aim_toggle else Input.is_action_pressed(AIM) and not _aim_held_back


## An order key pressed: its order is latched for the next tick (true), else false.
func _order_key(event: InputEvent) -> bool:
	var kind := _order_of(event)
	if kind == SquadOrder.Kind.NONE:
		return false
	_latch_order(kind, false)
	return true


## The order whose key `event` is (ControlsConfig.wheel_keys), or NONE.
func _order_of(event: InputEvent) -> SquadOrder.Kind:
	for i in _controls.wheel_keys.size():
		var key := _controls.wheel_keys[i]
		if key != &"" and i < _controls.wheel_orders.size() and event.is_action(key):
			return _controls.wheel_orders[i]
	return SquadOrder.Kind.NONE


func _latch_order(kind: SquadOrder.Kind, from_wheel: bool) -> void:
	if kind == SquadOrder.Kind.MAG:
		# Need a Mag is the hand-off's press, not an order: dead where the wheel is (the range, and you out).
		if _wheel_allowed:
			_mag_latch = true
			# H with the wheel held open answers in the wheel's middle too: the line under it is hidden.
			_mag_latch_wheel = from_wheel or _wheel.open
		return
	if kind == SquadOrder.Kind.MOVE:
		# Go there is a ping along the view (held still while the wheel is open: where you looked opening it).
		if _orders_allowed:
			_latch_ping(true)
		return
	if kind == SquadOrder.Kind.WATCH:
		# Watching here (BP8) is a ping along the view too: the spot you looked at opening the wheel is yours to cover.
		if _orders_allowed:
			_latch_ping(false, true)
		return
	_order_latch = kind
	_order_from_wheel = from_wheel


## A ping along the view latched for the next tick (`move`: a Go there; `watch`: a Watching here; `spot`: a Spotted).
func _latch_ping(move: bool, watch: bool = false, spot: bool = false) -> void:
	_ping_latch = true
	_ping_move_latch = move
	_ping_watch_latch = watch
	_ping_spot_latch = spot
	_ping_on_map = false
	_ping_hold_latch = false


## A ping on the map at the pointer's point of the field latched for the next tick (`move`: a Go there; `hold`: a Hold
## here); only while orders can be given and you are in play, as the wheel.
func _latch_map_ping(move: bool, hold: bool = false) -> void:
	if not _wheel_allowed or not _map.framed():
		return
	_ping_latch = true
	_ping_move_latch = move
	_ping_watch_latch = false
	_ping_spot_latch = false
	_ping_hold_latch = hold
	_ping_on_map = true
	_ping_target = _map.world()


func _clear_ping() -> void:
	_ping_latch = false
	_ping_move_latch = false
	_ping_watch_latch = false
	_ping_spot_latch = false
	_ping_on_map = false
	_ping_hold_latch = false


## Opens the full-screen map, if there is one: the trigger is the map's until it closes and is let go.
func _open_map() -> void:
	if not _map_allowed:
		return
	_map.start()
	hold_fire()


## Closes the map; fire stays held back until it is let go (a click that pinged is not a shot).
func _close_map() -> void:
	_map.close()
	hold_fire()


## An event while the map is open: true if the map took it. The mouse moves its pointer; a click or Go there's key is a
## Go there there, Hold here's key a Hold here there, the ping's press a ping there; letting go of the key closes it; aim
## waits for a fresh press; the mouse wheel and the order wheel's key do nothing. Everything else (the keys that move
## you, the other order keys) goes on as usual.
func _map_input(event: InputEvent) -> bool:
	var motion := event as InputEventMouseMotion
	if motion != null:
		_map.move(motion.screen_relative * _controls.map_gain * _controls.sensitivity)
		return true
	if event.is_echo():
		return false
	if event.is_action_released(FIELD_MAP):
		_close_map()
		return true
	if not event.is_pressed():
		return false
	# Hold here's key too, with the view hidden behind the map (BP6): a Hold here at the pointer, held until it ends.
	if _orders_allowed and _order_of(event) == SquadOrder.Kind.HOLD:
		_latch_map_ping(false, true)
		return true
	if event.is_action(FIRE) or event.is_action(PING_MOVE):
		_latch_map_ping(true)
		return true
	if event.is_action(PING):
		_latch_map_ping(false)
		return true
	if event.is_action(AIM):
		_aim_held_back = true
		return true
	return event.is_action(NEXT_SLOT) or event.is_action(PREVIOUS_SLOT) or event.is_action(ZOOM_IN) \
			or event.is_action(ZOOM_OUT) or event.is_action(ORDER_WHEEL)


## Opens the wheel, if orders can be given. Its key may still be a tap: the trigger is the wheel's only once it is held
## past one (_wheel_held).
func _open_wheel() -> void:
	if not _wheel_allowed:
		return
	_wheel.start(Time.get_ticks_msec())
	_wheel_taken = false


## Whether the open wheel's key is held past a tap (ControlsConfig.wheel_tap), so the wheel is up: from that moment the
## trigger is the wheel's until it closes and is let go (hold_fire).
func _wheel_held() -> bool:
	if not _wheel_taken and _wheel.held(Time.get_ticks_msec(), _controls.wheel_tap):
		_wheel_taken = true
		hold_fire()
	return _wheel_taken


## An event while the wheel is open: true if the wheel took it. While its key may still be a tap the mouse turns the
## view as ever (owner, 2026-11-22: spotting with Z "hitched": the view stood still for the tap and then jumped), so
## spotting someone you are following keeps the sight on them; its key let go within a tap spots along the view (CW1;
## BP9: a tap with the mouse moving gave a side order); until then the trigger, aim and the mouse wheel go on as
## usual; the pointer moves too, unseen, so a flick made at once still lands. Past a tap the wheel is up and the view
## stays where the tap left it (never moved as the wheel comes up: critic, PC1), the mouse moving only the pointer; Go
## there and Watching here ping along that view. A click on a button gives its order, on Spotted spots; letting go of the key gives what the pointer is on (Hover); aim waits for a fresh press; the
## mouse wheel switches nothing. Everything else (the keys that move you) goes on as usual.
func _wheel_input(event: InputEvent) -> bool:
	var held := _wheel_held()
	var motion := event as InputEventMouseMotion
	if motion != null:
		if not held:
			_turn_view(motion.screen_relative)
		_wheel.move(motion.screen_relative * _controls.wheel_gain * _controls.sensitivity)
		return true
	if event.is_echo():
		return false
	if event.is_action_released(ORDER_WHEEL):
		if not held:
			_close_wheel()
			_give_from_wheel(OrderWheelPointer.SPOT)
		else:
			if _controls.wheel_pick == ControlsConfig.WheelPick.HOVER:
				_give_from_wheel(_wheel.pick())
			_close_wheel()
		return true
	if not held or not event.is_pressed():
		return false
	if event.is_action(FIRE):
		var pick := _wheel.pick()
		if pick != OrderWheelPointer.NONE:
			_give_from_wheel(pick)
			_close_wheel()
		return true
	if event.is_action(AIM):
		_aim_held_back = true
		return true
	return event.is_action(NEXT_SLOT) or event.is_action(PREVIOUS_SLOT) or event.is_action(ZOOM_IN) \
			or event.is_action(ZOOM_OUT)


## What the wheel's pointer is on (`pick`) given: Spotted, a ping along the view where you looked opening the wheel;
## a button, its order (a free button, nothing); NONE, nothing.
func _give_from_wheel(pick: int) -> void:
	if pick == OrderWheelPointer.SPOT:
		if _orders_allowed:
			_latch_ping(false, false, true)
	elif pick >= 0 and pick < _controls.wheel_orders.size() \
			and _controls.wheel_orders[pick] != SquadOrder.Kind.NONE:
		_latch_order(_controls.wheel_orders[pick], true)


## Closes the wheel; if it was up (past a tap), fire stays held back until it is let go (a click that picked an order
## is not a shot). Shut inside a tap (the key let go, a pause, the window losing it), the mouse was never the wheel's:
## it turned the view all along.
func _close_wheel() -> void:
	_wheel.close()
	if _wheel_taken:
		hold_fire()
	_wheel_taken = false


## The mouse wheel's items: the replicas' two slots (SLOTS), then a smoke and a flash bomb.
const WHEEL_SMOKE := 2
const WHEEL_FLASH := 3
const WHEEL_ITEMS := 4


## The wheel's item `steps` on from `current` (WHEEL_* or a slot), round and round, past a bomb with none left
## (`smoke`, `flash`: one left). The replicas' slots always count.
static func wheel_item(current: int, steps: int, smoke: bool, flash: bool) -> int:
	var at := clampi(current, 0, WHEEL_ITEMS - 1)
	var dir := signi(steps)
	for i in absi(steps):
		for tries in WHEEL_ITEMS:
			at = posmod(at + dir, WHEEL_ITEMS)
			if (at != WHEEL_SMOKE or smoke) and (at != WHEEL_FLASH or flash):
				break
	return at


## This tick's command: held keys as they are now, presses since the last tick, the view as the mouse left it.
## `held_slot` is the replica in hand and `hand` the bombs (null: none), which the mouse wheel steps from; `holstered`
## says the replica is put away, so the wheel draws a replica rather than taking a bomb.
func fill(cmd: PlayerCommand, held_slot: int = 0, hand: Grenades.Hand = null, holstered: bool = false,
		zoom_turns: bool = false) -> void:
	if not active:
		cmd.reset(view_yaw, view_pitch)
		cmd.manual_reload = not _controls.auto_reload
		_clear_latches()
		_sprint_first = false
		_aim_over_sprint = false
		return
	cmd.forward = Input.get_action_strength(FORWARD) - Input.get_action_strength(BACK)
	cmd.right = Input.get_action_strength(RIGHT) - Input.get_action_strength(LEFT)
	cmd.yaw = view_yaw
	cmd.pitch = view_pitch
	cmd.sprint = Input.is_action_pressed(SPRINT)
	_sprint_first = cmd.sprint and cmd.forward > 0.0
	cmd.walk = Input.is_action_pressed(WALK) and not _sprint_first
	if _sprint_first:
		_crouched = false
		# A sight toggled on before the sprint key went down is let go; one toggled on during the run stays up (ZS1).
		if not _aim_over_sprint:
			_aimed = false
	# Toggle switched to Hold in the settings forgets the toggled state, so switching back starts standing and the
	# sight down (BP2).
	if not _controls.crouch_toggle:
		_crouched = false
	if not _controls.aim_toggle:
		_aimed = false
	cmd.crouch = crouch_chosen() and not _sprint_first
	cmd.aim = _aiming()
	# Lean is held, whatever crouch and aim do (owner, 2026-10-03); a sprint lets it go.
	var lean := Input.get_action_strength(LEAN_RIGHT) - Input.get_action_strength(LEAN_LEFT)
	cmd.lean = 0.0 if _sprint_first else lean
	if _map.open and not Input.is_action_pressed(FIELD_MAP):
		# its key let go unseen: closed
		_close_map()
	elif not _map.open and _map_allowed and not _wheel.open and Input.is_action_pressed(FIELD_MAP):
		# its key still held once the scoreboard or the match summary that shut it is gone: open again (BP2)
		_open_map()
	if not _wheel.open and not _map.open:
		if _fire_held_back and not Input.is_action_pressed(FIRE):
			_fire_held_back = false
		if _aim_held_back and not Input.is_action_pressed(AIM):
			_aim_held_back = false
	elif _wheel.open and not Input.is_action_pressed(ORDER_WHEEL):
		# its key let go unseen (a rebind, the window losing it): closed, giving nothing
		_wheel_held()
		_close_wheel()
	elif _wheel.open:
		_wheel_held() # held past a tap with no event since: the trigger is the wheel's from this tick
	cmd.fire = not _fire_held_back and (Input.is_action_pressed(FIRE) or _fire_latch)
	cmd.jump = _jump_latch # a press, not a hold: holding Space doesn't hop on every landing
	cmd.reload = _reload_latch
	cmd.manual_reload = not _controls.auto_reload
	cmd.cycle_fire_mode = _mode_latch
	cmd.switch_to = _slot_latch
	cmd.hop_up_steps = _hop_steps
	cmd.holster = _holster_latch
	cmd.toggle_torch = _torch_latch
	cmd.throw_grenade = Grenade.Kind.NONE
	cmd.ready_grenade = _bomb_latch
	cmd.use_door = _door_latch
	# Use held: hands on Plant The Bomb's device (PB1); never behind the order wheel or the map.
	cmd.interact = _door_latch or (Input.is_action_pressed(USE_DOOR) and not _wheel.open and not _map.open)
	cmd.zoom_steps = 0
	if zoom_turns and cmd.aim:
		# Aimed through a variable optic (SN2): the zoom keys turn it, and a key that is a switch too only zooms.
		cmd.zoom_steps = _zoom_steps
		_slot_steps -= _shared_steps
	if _slot_steps != 0:
		_wheel_to(cmd, held_slot, hand, holstered)
	cmd.mag_hand_off = false
	fill_order(cmd)
	_clear_latches()


## The mouse wheel's steps since the last tick into `cmd`: the replica to draw, or the bomb to take in hand. Holstered
## with no bomb in hand (a bomb in hand puts the replica down too), the bombs are stepped past.
func _wheel_to(cmd: PlayerCommand, held_slot: int, hand: Grenades.Hand, holstered: bool) -> void:
	var current := held_slot
	var smoke := false
	var flash := false
	if hand != null and (not holstered or hand.readied != Grenade.Kind.NONE):
		smoke = hand.smoke > 0
		flash = hand.flash > 0
		if hand.readied == Grenade.Kind.SMOKE:
			current = WHEEL_SMOKE
		elif hand.readied == Grenade.Kind.FLASH:
			current = WHEEL_FLASH
	var item := wheel_item(current, _slot_steps, smoke, flash)
	if item == WHEEL_SMOKE:
		cmd.ready_grenade = Grenade.Kind.SMOKE
	elif item == WHEEL_FLASH:
		cmd.ready_grenade = Grenade.Kind.FLASH
	else:
		cmd.switch_to = item


## Out with a respawn coming (RS1): the spawn picked since the last tick, from `current` among `count` (the start area
## first, then the end's forward spawns): the first two replica slots' keys, Holster's and Smoke's pick the first four (1
## to 4 by default; Subway's Tunnel end has three forward spawns, BS1), Next and Previous replica (the mouse wheel) step
## through them, round and round. Takes those presses, so the command filled after it switches or readies nothing.
func spawn_pick(current: int, count: int) -> int:
	var picked := clampi(current, 0, maxi(0, count - 1))
	if count <= 0:
		return 0
	if _slot_latch >= 0 and _slot_latch < count:
		picked = _slot_latch
	elif _holster_latch and SLOTS.size() < count:
		picked = SLOTS.size()
	elif _bomb_latch == Grenade.Kind.SMOKE and SLOTS.size() + 1 < count:
		picked = SLOTS.size() + 1
	if _slot_steps != 0:
		picked = posmod(picked + _slot_steps, count)
	_slot_latch = -1
	_slot_steps = 0
	_shared_steps = 0
	_holster_latch = false
	_bomb_latch = Grenade.Kind.NONE
	return picked


## Writes the squad order keyed or picked since the last tick, and a ping pressed since, into `cmd`, once. `fill`
## does; while a bot plays for you (the smoke test) the play scene calls it alone.
func fill_order(cmd: PlayerCommand) -> void:
	cmd.squad_order = _order_latch
	cmd.order_from_wheel = _order_from_wheel
	cmd.ping = _ping_latch
	cmd.ping_move = _ping_latch and _ping_move_latch
	cmd.ping_watch = _ping_latch and _ping_watch_latch and not _ping_on_map
	cmd.ping_spot = _ping_latch and _ping_spot_latch and not _ping_on_map
	cmd.spot_frame_deg = spot_frame_deg if cmd.ping_spot else -1.0
	cmd.ping_on_map = _ping_latch and _ping_on_map
	cmd.ping_hold = _ping_latch and _ping_on_map and _ping_hold_latch
	cmd.ping_target = _ping_target
	# A bot playing you (the smoke test) may press it too: a press of yours adds to it, never takes it away.
	mag_sent = _mag_latch
	if _mag_latch:
		cmd.mag_hand_off = true
		mag_from_wheel = _mag_latch_wheel
	_order_latch = SquadOrder.Kind.NONE
	_order_from_wheel = false
	_clear_ping()
	_mag_latch = false
	_mag_latch_wheel = false


## Ignores the fire button until it is let go: a click that moved the round on is not the next round's first shot.
func hold_fire() -> void:
	_fire_held_back = true
	_fire_latch = false


## Lets go of everything (focus lost, the menu opened), so no key stays held, and closes the wheel giving nothing.
func release() -> void:
	active = false
	_clear_latches()
	_inspect_latch = false
	_sprint_first = false
	_aim_over_sprint = false
	if _wheel.open:
		_close_wheel()
	if _map.open:
		_close_map()


func _clear_latches() -> void:
	_fire_latch = false
	_jump_latch = false
	_reload_latch = false
	_mode_latch = false
	_holster_latch = false
	_torch_latch = false
	_door_latch = false
	_bomb_latch = Grenade.Kind.NONE
	_slot_latch = -1
	_slot_steps = 0
	_zoom_steps = 0
	_shared_steps = 0
	_hop_steps = 0
	_order_latch = SquadOrder.Kind.NONE
	_order_from_wheel = false
	_clear_ping()
	_mag_latch = false
	_mag_latch_wheel = false
