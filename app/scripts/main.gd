extends Node2D
## The overlay: one borderless, transparent, always-on-top window over the whole usable screen.
## Only the pixels under PiaPia catch the mouse (mouse passthrough polygon); everywhere else your clicks
## go straight to whatever is underneath. PiaPia never touches your real windows, cursor or focus.
##
## Debug flags (after `--`):  --test-shots=DIR   run a short scripted scene, save screenshots, quit
##                            --windowed         small normal window instead of the full overlay

const Panda := preload("res://scripts/panda.gd")
const Speech := preload("res://scripts/speech.gd")
const Particles := preload("res://scripts/particles.gd")

var panda: Node2D
var speech: Control
var particles: Node2D
var area := Rect2i()               # the screen area the overlay covers (global desktop coordinates)
var cur := Vector2.ZERO            # cursor, window coordinates
var cur_prev := Vector2.ZERO
var ptr_vel := Vector2.ZERO
var pressed := false
var args := {}


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else true
	var win := get_window()
	win.transparent_bg = true
	if args.has("test-shots") or args.has("windowed"):
		area = Rect2i(DisplayServer.screen_get_usable_rect().position + Vector2i(60, 60), Vector2i(900, 560))
	else:
		area = DisplayServer.screen_get_usable_rect()
	win.position = area.position
	win.size = area.size

	particles = Particles.new()
	panda = Panda.new()
	speech = Speech.new()
	var ui := CanvasLayer.new()
	add_child(panda)
	add_child(particles)
	add_child(ui)
	ui.add_child(speech)
	panda.setup(self)
	if args.has("test-shots"):
		_run_test(str(args["test-shots"]))


# ---------------------------------------------------------------- what the panda asks of the world

func width() -> float:
	return area.size.x


func floor_y() -> float:
	return area.size.y - 6.0


func cursor() -> Vector2:
	return cur


func pointer_velocity() -> Vector2:
	return ptr_vel


# ---------------------------------------------------------------- frame

func _process(dt: float) -> void:
	if not args.has("test-shots"):
		cur = Vector2(DisplayServer.mouse_get_position() - get_window().position)
	if dt > 0:
		ptr_vel = ptr_vel.lerp((cur - cur_prev) / dt, minf(1, dt * 18))
	var moved := cur != cur_prev
	cur_prev = cur
	if moved:
		panda.pointer_move(cur, MOUSE_BUTTON_MASK_LEFT if pressed else 0, ptr_vel)
	panda.tick(minf(dt, 1.0 / 20))
	speech.tick(dt, panda.head_top(), width())
	_update_passthrough()


func _update_passthrough() -> void:
	# while it's held, the whole overlay catches the mouse so a fast drag can't slip off it
	if pressed:
		DisplayServer.window_set_mouse_passthrough(PackedVector2Array())
		return
	DisplayServer.window_set_mouse_passthrough(panda.rig.hit_polygon())


func _input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		cur = e.position
		if e.pressed:
			pressed = true
			if e.double_click:
				return
			panda.pointer_down(cur)
		else:
			pressed = false
			panda.pointer_up(cur, ptr_vel)
	elif e is InputEventMouseMotion:
		cur = e.position


# ---------------------------------------------------------------- self test

## Scripted scene with a fake cursor: boop, pat, lift, throw. Saves screenshots so changes can be checked
## without anyone at the keyboard.
func _run_test(dir: String) -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	var shot := func(n: String) -> void:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(dir.path_join(n + ".png"))
		print("shot ", n, "  state=", panda.state, " face=", panda.rig.face_name())
	var wait := func(s: float) -> void:
		await get_tree().create_timer(s).timeout
	var p: Vector2 = panda.position
	await wait.call(2.0)
	await shot.call("01_landed")
	panda.go("walk")
	panda.walk_target = p.x + 200
	await wait.call(1.2)
	await shot.call("02_walk")
	panda.position.x = 450
	panda.go("idle")
	cur = panda.position + Vector2(0, -120)
	panda.pointer_down(cur)
	panda.pointer_up(cur, Vector2.ZERO)
	await wait.call(.4)
	await shot.call("03_boop")
	for i in 90:                                  # rub its head
		cur = panda.position + Vector2(cos(i * .5) * 40, -170 + sin(i * .5) * 20)
		await get_tree().process_frame
	await wait.call(.3)
	await shot.call("04_pet")
	panda.go("eat")
	await wait.call(1.5)
	await shot.call("05_eat")
	panda.go("sleep")
	await wait.call(2.2)
	await shot.call("06_sleep")
	for k in ["smug", "giggle", "love", "shocked", "annoyed", "puppy", "royal", "starstruck", "cry", "eyeroll", "debugging", "dizzy"]:
		panda.go("face")
		panda.st_dur = 99
		panda.rig.set_face(k)
		await wait.call(.5)
		await shot.call("face_" + k)
	cur = panda.position + Vector2(0, -100)       # lift and throw
	pressed = true
	panda.pointer_down(cur)
	for i in 12:
		cur += Vector2(0, -15)
		await get_tree().process_frame
	await shot.call("07_held")
	for i in 6:
		cur += Vector2(40, -10)
		await get_tree().process_frame
	pressed = false
	panda.pointer_up(cur, Vector2(1800, -900))
	await wait.call(.35)
	await shot.call("08_thrown")
	await wait.call(2.5)
	await shot.call("09_after_throw")
	get_tree().quit()
