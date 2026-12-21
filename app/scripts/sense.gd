extends RefCounted
## Where your windows are, and where your cursor is: read-only, never touches them.
##   Linux (GNOME): the piapia-bridge Shell extension writes $XDG_RUNTIME_DIR/piapia/windows.json
##   Windows:       a small PowerShell helper (EnumWindows) streams the same JSON on stdout
## Snapshot format (windows bottom -> top):
##   {"pointer": [x, y], "windows": [{"id": 1, "x": 0, "y": 0, "w": 800, "h": 600, "focus": true, "term": false}]}

const WIN_HELPER := "res://platform/windows/piapia-sense.ps1"

var snapshot := {}                 # latest data, global desktop coordinates
var source := "none"               # "gnome", "windows" or "none"
var _path := ""
var _last_text := ""
var _poll := 0.0
var _pipe: FileAccess
var _thread: Thread
var _mutex := Mutex.new()
var _incoming := ""
var _pid := -1


func start() -> void:
	if OS.get_name() == "Windows":
		_start_windows()
	else:
		var run := OS.get_environment("XDG_RUNTIME_DIR")
		if run != "":
			_path = run.path_join("piapia/windows.json")


func stop() -> void:
	if _pid > 0:
		OS.kill(_pid)
	if _thread and _thread.is_started():
		_thread.wait_to_finish()


func tick(dt: float) -> void:
	if _path != "":
		_poll -= dt
		if _poll > 0:
			return
		_poll = 1.0 / 30
		if not FileAccess.file_exists(_path):
			source = "none"
			snapshot = {}
			return
		var txt := FileAccess.get_file_as_string(_path)
		if txt != "" and txt != _last_text:
			_last_text = txt
			var d: Variant = JSON.parse_string(txt)
			if d is Dictionary:
				snapshot = d
				source = "gnome"
	elif _pid > 0:
		_mutex.lock()
		var line := _incoming
		_incoming = ""
		_mutex.unlock()
		if line != "":
			var d: Variant = JSON.parse_string(line)
			if d is Dictionary:
				snapshot = d
				source = "windows"


func has_pointer() -> bool:
	return snapshot.has("pointer")


func pointer() -> Vector2:
	var p: Array = snapshot.get("pointer", [0, 0])
	return Vector2(p[0], p[1])


func windows() -> Array:
	return snapshot.get("windows", [])


## Taskbars / docks currently on screen, [[x, y, w, h], ...] in desktop coordinates.
func bars() -> Array:
	return snapshot.get("bars", [])


## Whole seconds since your last key press or mouse move, or -1 if the bridge can't tell.
func idle_seconds() -> float:
	return float(snapshot.get("idle", -1))


var _bat := {}
var _bat_poll := 0.0

## {"pct": 0..100, "plugged": bool}, or {} on a desktop with no battery. Checked every 20 s.
func battery(dt: float) -> Dictionary:
	_bat_poll -= dt
	if _bat_poll > 0:
		return _bat
	_bat_poll = 20
	if OS.get_name() == "Windows":
		var b: Variant = snapshot.get("bat")
		_bat = {"pct": int(b[0]), "plugged": bool(b[1])} if b is Array else {}
		return _bat
	_bat = {}
	for n in ["BAT0", "BAT1", "BAT2", "battery"]:
		var d: String = "/sys/class/power_supply/" + n
		if FileAccess.file_exists(d + "/capacity"):
			_bat = {"pct": int(_first_line(d + "/capacity")), "plugged": _first_line(d + "/status") != "Discharging"}
			break
	return _bat


## sysfs files claim to be 4 KB long, so read just the first line (a whole-file read picks up junk).
func _first_line(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	return f.get_line().strip_edges() if f else ""


## Windows only: make PiaPia's own overlay window let clicks through to the apps underneath (or catch them).
func set_click_through(on: bool) -> void:
	if _pipe and _pipe.is_open():
		_pipe.store_line("pass 1" if on else "pass 0")
		_pipe.flush()


# ---------------------------------------------------------------- Windows helper

func _start_windows() -> void:
	# copy the helper out of the (possibly packed) project so PowerShell can run it
	var dst := OS.get_user_data_dir().path_join("piapia-sense.ps1")
	var f := FileAccess.open(dst, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(FileAccess.get_file_as_string(WIN_HELPER))
	f.close()
	var r := OS.execute_with_pipe("powershell.exe", ["-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass",
		"-WindowStyle", "Hidden", "-File", dst, "-Self", str(OS.get_process_id())], false)
	if r.is_empty():
		return
	_pipe = r.stdio
	_pid = r.pid
	_thread = Thread.new()
	_thread.start(_read_loop)


func _read_loop() -> void:
	while _pipe and _pipe.is_open() and OS.is_process_running(_pid):
		var line := _pipe.get_line()
		if line.begins_with("{"):
			_mutex.lock()
			_incoming = line
			_mutex.unlock()
