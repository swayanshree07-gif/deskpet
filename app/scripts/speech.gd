extends Control
## PiaPia's speech bubble, with the prototype's pacing rules:
## things YOU do (click, throw, lift, start patting) get an instant answer; its own thoughts and moods
## speak at most once a minute, after a little "thinking" cloud.

const GAP := 60.0
const MAX_W := 250.0
var INSTANT: PackedStringArray = ("boop eyeroll annoyed hmph held thrown wall dizzy hurt hurtGentle petAfterHurt edgeFall edgeBack wake ride shake " +
	"reunion1 reunion2 reunion3 reunion4 reunionMissing jumpHappy fellEdge leadStart leadEnd twirlHappy twirlShock chakkar chakkarSit flee fleeSafe grump " +
	"boing hopDown pass fail failSoft water typo needSudo forgotSudo fail1 failAgain termTantrum segfault killed danger dangerAfter forcepush " +
	"chmod777 lazyCommit vim clear exit npmInstall npmDone gitStatusRepeat lsRepeat ctrlc passProud defendRobot caps nameCalled complain " +
	"complainMany fixIt manners fridayDeploy lateNight novel why promptDefault robotDone robotFailed greet tantrum pet").split(" ")

var lines: Dictionary
var panel: PanelContainer
var label: Label
var tail: Polygon2D
var left := 0.0
var last_speech := -1e9
var clock := 0.0
var pending := ""                  # text waiting behind the "thinking" cloud
var pending_thought := ""          # an inner thought waiting for the speech gap
var pending_in := 0.0
var font: SystemFont
var style_say: StyleBoxFlat
var style_think: StyleBoxFlat


func _ready() -> void:
	lines = JSON.parse_string(FileAccess.get_file_as_string("res://data/lines.json"))
	lines.merge(JSON.parse_string(FileAccess.get_file_as_string("res://data/lines_extra.json")), true)   # app-only lines
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	font = SystemFont.new()
	font.font_names = PackedStringArray(["Nunito", "Ubuntu", "Noto Sans", "DejaVu Sans", "sans-serif"])
	font.font_weight = 700
	style_say = _style(Color.WHITE)
	style_think = _style(Color("#F3EEFA"))
	panel = PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", style_say)
	add_child(panel)
	label = Label.new()
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Color("#4A3A42"))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(label)
	tail = Polygon2D.new()
	tail.polygon = PackedVector2Array([Vector2(-8, 0), Vector2(8, 0), Vector2(0, 9)])
	add_child(tail)
	visible = false


func _style(bg: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(16)
	s.content_margin_left = 13
	s.content_margin_right = 13
	s.content_margin_top = 7
	s.content_margin_bottom = 7
	s.shadow_color = Color(0.35, 0.16, 0.31, .18)
	s.shadow_size = 6
	s.shadow_offset = Vector2(0, 3)
	return s


## Say a line (a key from lines.json, or literal text). Returns false if it had to stay quiet (speech gap).
func has(key: String) -> bool:
	return lines.has(key)


func say(key: String, secs: float = 2.6, vars: Dictionary = {}, force: Variant = null) -> bool:
	var instant: bool = force if force != null else INSTANT.has(key)
	if not instant and clock - last_speech < GAP:
		return false
	var txt: String = key
	if lines.has(key):
		txt = lines[key].pick_random()
	for k in vars:
		txt = txt.replace("{%s}" % k, str(vars[k]))
	last_speech = clock
	var dur := maxf(secs, 1.8 + txt.length() * .06)
	if instant:
		_show(txt, false, dur)
	else:
		_show("💭 . . .", true, 9)             # it thinks first
		pending = txt
		pending_in = randf_range(.9, 1.7)
		set_meta("pending_dur", dur)
	return true


## An inner thought (a feeling changed): waits for the speech gap, shown in a thought cloud.
func think(txt: String) -> void:
	if clock - last_speech < GAP:
		pending_thought = txt
		return
	last_speech = clock
	pending_thought = ""
	_show("💭 . . .", true, 9)
	pending = "💭 " + txt
	pending_in = randf_range(.9, 1.5)
	set_meta("pending_dur", 4.5)
	set_meta("pending_think", true)


func _show(txt: String, think: bool, dur: float) -> void:
	pending = "" if not think else pending
	label.text = txt
	var w := minf(MAX_W, font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 4)
	label.custom_minimum_size = Vector2(w, 0)
	panel.add_theme_stylebox_override("panel", style_think if think else style_say)
	label.add_theme_color_override("font_color", Color("#7E7290") if think else Color("#4A3A42"))
	tail.color = (style_think if think else style_say).bg_color
	panel.reset_size()
	left = dur
	visible = true


## Called every frame with where the top of PiaPia's head is (window coordinates).
func tick(dt: float, head_top: Vector2, screen_w: float) -> void:
	clock += dt
	if pending != "":
		pending_in -= dt
		if pending_in <= 0:
			var p := pending
			pending = ""
			_show(p, get_meta("pending_think", false), get_meta("pending_dur", 3.0))
			set_meta("pending_think", false)
	if pending_thought != "" and clock - last_speech >= GAP:
		think(pending_thought)
	if visible:
		left -= dt
		if left <= 0:
			visible = false
	var sz := panel.size
	var x := clampf(head_top.x - sz.x / 2, 6, screen_w - sz.x - 6)
	panel.position = Vector2(x, head_top.y - sz.y - 10)
	tail.position = Vector2(clampf(head_top.x, x + 16, x + sz.x - 16), head_top.y - 11)
