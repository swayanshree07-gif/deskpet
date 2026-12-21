extends Node2D
## The overlay: one borderless, transparent, always-on-top window over the whole usable screen.
## Only the pixels under PiaPia catch the mouse (mouse passthrough polygon); everywhere else your clicks
## go straight to whatever is underneath. PiaPia never touches your real windows, cursor or focus.
##
## Flags (after `--`):  --fast        mood roller coaster in seconds instead of 3-minute steps
##                      --windowed    small normal window instead of the full overlay
##                      --debug       show state / mood / feeling under the panda
##                      --log         print every behaviour change
##                      --test=NAME --shots=DIR   run a scripted self-test (when present), then quit

const Panda := preload("res://scripts/panda.gd")
const Speech := preload("res://scripts/speech.gd")
const Particles := preload("res://scripts/particles.gd")
const Sense := preload("res://scripts/sense.gd")
const Terminal := preload("res://scripts/terminal.gd")

const CA := KEY_MASK_CTRL | KEY_MASK_ALT
const KEYS := {0: CA | KEY_B, 1: CA | KEY_N, 2: CA | KEY_R, 3: CA | KEY_F, 4: CA | KEY_W, 5: CA | KEY_C, 9: CA | KEY_Q}

var panda: Node2D
var speech: Control
var particles: Node2D
var sense: RefCounted
var terminal: RefCounted
var menu: PopupMenu
var debug_label: Label
var area := Rect2i()               # the screen area the overlay covers (global desktop coordinates)
var cur := Vector2.ZERO            # cursor, overlay coordinates
var cur_prev := Vector2.ZERO
var ptr_vel := Vector2.ZERO
var pressed := false
var args := {}
var clock := 0.0
var last_activity := 0.0           # last time you did anything (moved the mouse, typed a command)
var last_pointer_move := 0.0
var fake_work: Variant = null      # self-tests: {"term": bool, "idle": seconds}, instead of the real terminal / keyboard
var fake_battery: Variant = null   # self-tests: {"pct": int, "plugged": bool}
var fake_bars: Variant = null      # self-tests: [[x, y, w, h], ...] taskbars / docks, desktop coordinates
var bar_raise := 0.0               # how far a showing taskbar lifts the floor under PiaPia
var fake_windows = null            # self-tests put pretend windows here
var testing := false
var _wins := []
var _wins_top := []
var _wins_frame := -1
var _catching := true


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else true
	testing = args.has("test")
	var win := get_window()
	win.transparent_bg = true
	win.title = "PiaPia"
	if testing or args.has("windowed"):
		area = Rect2i(DisplayServer.screen_get_usable_rect().position + Vector2i(60, 60), Vector2i(1000, 640))
	else:
		area = DisplayServer.screen_get_usable_rect()
	win.position = area.position
	win.size = area.size

	sense = Sense.new()
	if not testing:
		sense.start()
	particles = Particles.new()
	panda = Panda.new()
	speech = Speech.new()
	var ui := CanvasLayer.new()
	add_child(panda)
	add_child(particles)
	add_child(ui)
	ui.add_child(speech)
	panda.setup(self)
	terminal = Terminal.new(panda)
	if not testing and _already_running():
		get_tree().quit()                                  # Ctrl+Alt+P while it's already here: one PiaPia is plenty
		return
	_build_menu()
	if args.has("debug") or testing:
		debug_label = Label.new()
		debug_label.add_theme_color_override("font_color", Color("#4A3A42"))
		debug_label.add_theme_color_override("font_outline_color", Color.WHITE)
		debug_label.add_theme_constant_override("outline_size", 5)
		ui.add_child(debug_label)
	if testing and ResourceLoader.exists("res://scripts/selftest.gd"):
		var t: Node = load("res://scripts/selftest.gd").new()
		add_child(t)
		t.run(self, str(args.test), str(args.get("shots", OS.get_user_data_dir().path_join("shots"))))


## Only one PiaPia at a time: its process id lives next to its events inbox.
func _already_running() -> bool:
	var f: String = terminal.dir.path_join("pid")
	if FileAccess.file_exists(f):
		var other := int(FileAccess.get_file_as_string(f).strip_edges())
		if other > 0 and other != OS.get_process_id() and _alive(other):
			return true
	var w := FileAccess.open(f, FileAccess.WRITE)
	if w: w.store_string(str(OS.get_process_id()))
	return false


func _alive(pid: int) -> bool:
	# Godot's OS.is_process_running() only knows about its own children, so ask the system instead
	if OS.get_name() == "Linux":
		return DirAccess.dir_exists_absolute("/proc/%d" % pid)
	if OS.get_name() == "Windows":
		# tasklist prints "image","pid",... for a live process; also check it's the same program (pids get reused)
		var out := []
		if OS.execute("tasklist", ["/FI", "PID eq %d" % pid, "/FO", "CSV", "/NH"], out) != 0 or out.is_empty():
			return false
		var row: String = str(out[0]).to_lower()
		return row.contains("\"%d\"" % pid) and row.contains("\"" + OS.get_executable_path().get_file().to_lower() + "\"")
	return OS.is_process_running(pid)


func _forget_pid() -> void:
	if testing or terminal == null:
		return
	var f: String = terminal.dir.path_join("pid")
	if FileAccess.file_exists(f) and int(FileAccess.get_file_as_string(f).strip_edges()) == OS.get_process_id():
		DirAccess.remove_absolute(f)


func _exit_tree() -> void:
	_forget_pid()
	if sense:
		sense.stop()


func _build_menu() -> void:
	menu = PopupMenu.new()
	# Ctrl+Alt+letter: works from anywhere once the shortcuts are installed (integrations/), and here in the menu
	menu.add_item("Feed bamboo", 0, KEYS[0])
	menu.add_item("Nap time", 1, KEYS[1])
	menu.add_item("Dance!", 2, KEYS[2])
	menu.add_separator()
	menu.add_radio_check_item("Work mode (stays put)", 4, KEYS[4])
	menu.add_radio_check_item("Casual mode (roams around)", 5, KEYS[5])
	_sync_mode_items()
	menu.add_separator()
	menu.add_check_item("Fast mood preview", 3, KEYS[3])
	menu.set_item_checked(menu.get_item_index(3), panda.mood.speed == "demo")
	menu.add_separator()
	menu.add_item("Quit PiaPia (Ctrl+Alt+P brings it back)", 9, KEYS[9])
	menu.id_pressed.connect(_on_menu)
	add_child(menu)


func _sync_mode_items() -> void:
	menu.set_item_checked(menu.get_item_index(4), panda.mode == "work")
	menu.set_item_checked(menu.get_item_index(5), panda.mode != "work")


## A keyboard shortcut came in (GNOME / the Windows helper): same as picking it in the menu.
func key_action(a: String) -> void:
	var id: int = {"feed": 0, "nap": 1, "dance": 2, "preview": 3, "work": 4, "casual": 5, "quit": 9}.get(a, -1)
	if id >= 0: _on_menu(id)


func _on_menu(id: int) -> void:
	match id:
		0:
			if panda.on != "": panda.go("eat")
		1:
			if panda.menu_nap: panda.wake()
			else: panda.nap()
			menu.set_item_text(menu.get_item_index(1), "Wake up" if panda.menu_nap else "Nap time")
		2:
			if panda.on != "" and not panda.menu_nap: panda.dance_routine()
		3:
			panda.mood.speed = "real" if panda.mood.speed == "demo" else "demo"
			menu.set_item_checked(menu.get_item_index(3), panda.mood.speed == "demo")
		4, 5:
			panda.set_mode("work" if id == 4 else "casual")
			_sync_mode_items()
		9:
			_forget_pid()                                    # gone right away: Ctrl+Alt+P can start a new one immediately
			get_tree().quit()


# ---------------------------------------------------------------- what the panda asks of the world

func width() -> float:
	return area.size.x


func floor_y() -> float:
	return area.size.y - 6.0 - bar_raise


## An auto-hiding taskbar / dock along the bottom: while it's showing under PiaPia, the floor is its top.
func _update_bars() -> void:
	var target := 0.0
	var bars: Array = fake_bars if fake_bars != null else sense.bars()
	var screen := Rect2(Vector2.ZERO, Vector2(area.size))
	for b in bars:
		var r := Rect2(b[0] - area.position.x, b[1] - area.position.y, b[2], b[3]).intersection(screen)
		if r.size.y < 8 or r.size.y > area.size.y * .25 or r.end.y < area.size.y - 4:
			continue                                     # not showing, or not a bar along the bottom
		if panda.position.x > r.position.x - 20 and panda.position.x < r.end.x + 20:
			target = maxf(target, area.size.y - r.position.y)
	bar_raise = target


func cursor() -> Vector2:
	return cur


func pointer_velocity() -> Vector2:
	return ptr_vel


func touch() -> void:
	last_activity = clock


## Visible windows on this workspace, bottom -> top: {id, rect (overlay coords), z, focus, term}.
func windows() -> Array:
	var f := Engine.get_process_frames()
	if f != _wins_frame:
		_wins_frame = f
		_wins = []
		var src: Array = fake_windows if fake_windows != null else sense.windows()
		var z := 0
		for w in src:
			var r := Rect2(float(w.x) - area.position.x, float(w.y) - area.position.y, float(w.w), float(w.h))
			_wins.append({"id": int(w.id), "rect": r, "z": z, "focus": w.get("focus", false), "term": w.get("term", false)})
			z += 1
		_wins_top = _wins.duplicate()
		_wins_top.reverse()
	return _wins


## You're in a terminal (it's the focused window), or Swan is working on something you asked.
## A terminal window is open somewhere (focused or not).
func terminal_open() -> bool:
	if fake_work != null:
		return fake_work.get("open", fake_work.term)
	if testing:
		return false                                       # self-tests only see their pretend terminal
	for w in sense.windows():
		if w.get("term", false):
			return true
	return false


func at_terminal() -> bool:
	if fake_work != null:
		return fake_work.term
	for w in sense.windows():
		if w.get("focus", false) and w.get("term", false):
			return true
	return false


## Seconds since you last did anything: key press or mouse move (from the bridge), or a command.
func idle_for() -> float:
	if fake_work != null:
		return fake_work.idle
	var last := maxf(last_pointer_move, terminal.last_event)
	var idle: float = sense.idle_seconds()
	if idle >= 0:
		last = maxf(last, clock - idle)
	return clock - last


func windows_top_first() -> Array:
	windows()
	return _wins_top


func window_by_id(id: int) -> Variant:
	for w in windows():
		if w.id == id:
			return w
	return null


# ---------------------------------------------------------------- frame

func _process(dt: float) -> void:
	clock += dt
	sense.tick(dt)
	terminal.tick(dt)
	if not testing and not pressed and not panda.leading:
		if sense.has_pointer():
			cur = sense.pointer() - Vector2(area.position)
		else:
			cur = Vector2(DisplayServer.mouse_get_position() - area.position)
	if dt > 0:
		ptr_vel = ptr_vel.lerp((cur - cur_prev) / dt, minf(1, dt * 18))
	if cur != cur_prev:
		last_activity = clock
		last_pointer_move = clock
		panda.pointer_move(cur, pressed, ptr_vel)
	cur_prev = cur
	if not testing and sense.idle_seconds() >= 0 and sense.idle_seconds() < 2:
		last_activity = clock                              # typing counts as being around
	panda.battery(fake_battery if fake_battery != null else ({} if testing else sense.battery(dt)))
	_update_bars()
	panda.tick(minf(dt, 1.0 / 20))
	speech.tick(dt, panda.head_top(), width())
	if debug_label:
		debug_label.text = "%s · %s · on %s · %s" % [panda.state, panda.rig.face_name(), panda.on if panda.on != "" else "air",
			panda.mood.describe()] + ("" if testing else " · windows: " + sense.source)
		debug_label.position = panda.position + Vector2(-debug_label.size.x / 2, 8)
	_update_passthrough()
	if fake_windows != null:
		queue_redraw()


func _update_passthrough() -> void:
	var catch_all: bool = pressed or panda.leading          # held, or following you: a click anywhere ends follow mode
	if OS.get_name() == "Windows":
		# on Windows a passthrough shape also clips drawing (bubbles, hearts), so instead the whole window
		# lets clicks through, except while the cursor is over PiaPia.
		# Godot's WINDOW_FLAG_MOUSE_PASSTHROUGH can't do this: on Windows it only hands clicks to windows of
		# the same app, so every other app stays blocked. The sense helper sets WS_EX_TRANSPARENT instead.
		var catch: bool = catch_all or panda.contains(cur)
		if catch != _catching:
			_catching = catch
			sense.set_click_through(not catch)
		return
	if catch_all:
		DisplayServer.window_set_mouse_passthrough(PackedVector2Array())
		return
	DisplayServer.window_set_mouse_passthrough(panda.rig.hit_polygon())


func _input(e: InputEvent) -> void:
	if testing:
		return                                                # self-tests drive a pretend cursor
	if e is InputEventMouseButton:
		cur = e.position
		if e.button_index == MOUSE_BUTTON_RIGHT and e.pressed and panda.contains(cur):
			menu.position = Vector2i(e.position) + area.position
			menu.popup()
			return
		if e.button_index != MOUSE_BUTTON_LEFT:
			return
		if e.pressed:
			last_activity = clock
			if panda.leading and not panda.contains(cur):
				panda.end_lead()                              # a click elsewhere: "okay, stop here"
				return
			pressed = true
			if e.double_click:
				panda.double_click()
				return
			panda.pointer_down(cur)
		elif pressed:
			pressed = false
			panda.pointer_up(cur, ptr_vel)
	elif e is InputEventMouseMotion:
		cur = e.position


## Pretend windows (self-tests only), drawn so the screenshots show them.
func _draw() -> void:
	if fake_windows == null:
		return
	for w in windows():
		var r: Rect2 = w.rect
		draw_rect(r, Color("#2B2735"))
		draw_rect(Rect2(r.position, Vector2(r.size.x, 26)), Color("#3A3548"))
		draw_rect(r, Color("#17121A"), false, 2)
