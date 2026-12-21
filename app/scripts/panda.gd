extends Node2D
## PiaPia: physics + behaviour brain.
## Position is its feet, in overlay-window coordinates. It stands on the floor (bottom of the screen)
## or on the top edge of a real window, rides windows you drag, slips off edges, falls when a window closes.

const Rig := preload("res://scripts/rig.gd")
const Mood := preload("res://scripts/mood.gd")

var world: Node                    # main.gd
var rig: Node2D
var body: Node2D                   # carries tumble / swing / dance-depth transforms
var mood: RefCounted
var size_px := 170.0               # how big PiaPia is on screen (px wide)
var auto := true

# ---- physics
var on := ""                       # "" in the air, "floor", or "win"
var win_id := -1                   # the window it stands on
var last_win := Rect2()
var vel := Vector2.ZERO
var flip := 1
var sq := 0.0
var sqv := 0.0
var swing := 0.0
var swingv := 0.0
var rot := 0.0
var spin := 0.0
var rot_total := 0.0
var bounced := false
var thrown := ""                   # "", "soft", "hard"
var jumping := false
var fell_edge := false
var must_slip := false
var dizzy_held := false
var heading_acc := 0.0
var last_heading := INF
var after_chakkar := ""
var hop_pending := false
var top_move_t := 0.0
var ride_t := -1e9
var ride_shake := 0.0
var resize_t := -1e9
var resizing := false
var edge_speed := 0.0
var arms_up := 0.0
var depth := 1.0

# ---- behaviour
var state := "fall"
var st := 0.0
var st_dur := 0.0
var t := 0.0
var walk_target := 0.0
var clicks := []
var rub := 0.0
var rub_last := Vector2.INF
var grab := Vector2.INF            # grab offset from feet while held; INF = not held
var down_at := Vector2.INF
var jump_timer := -1.0
var pending_next: Callable
var tantrum_pool := ""
var leading := false
var pet_continuing := false
var last_pet_end := -1e9
var hurt_t := -1e9
var hover_t := 0.0
var twirl_dir := 1.0
var tw_c := 0.0
var tw_a := 0.0
var pirouette := 0.0       # ballet spin angle

# working mode (you're in the terminal): typing 3 min -> thinking 1 min -> nodding 1 min -> typing...
# 3 quiet minutes: a break (think/nod, or drink then eat); 7 quiet minutes with Claude idle too: drink then eat
const WORK_TYPE := 180.0
const WORK_THINK := 60.0
const WORK_NOD := 60.0
const WORK_NAP_AFTER := 420.0      # 7 quiet minutes (and Claude idle): it has its drink
const TEA_EVERY := 1500.0          # a bamboo-tea break every 25 minutes of work
const STRETCH_AFTER := 3600.0      # an hour without a break -> stretch
var work_t := 0.0                  # where it is in the typing/thinking/nodding loop
var work_phase := -1
var tea_t := 0.0
var streak := 0.0                  # nonstop work time
var work_nap := false              # asleep at the laptop (wakes up when you're back)
var work_check := 0.0
var away_t := 0.0                  # how long you've been out of the terminal while it works
var last_nag := -1e9
var bat_low_said := 101            # the battery level it last worried about
var bat_plugged := true
var commuting := false             # walking to its work corner
var greeted := false               # waved hello since starting
var greet_in_tests := false        # self-tests normally skip the hello
var last_climb := -1e9
# terminal open but you're off doing something else: drink 5 min -> eat 5 min -> two laps of the screen -> attention
const BY_DRINK := 300.0
const BY_EAT := 300.0
const BY_REST := 300.0
const STANDBY_AFTER := 180.0       # away from the terminal this long before its own routine starts             # normal panda life before the routine starts again
var by_step := ""                  # "", "drink", "eat", "patrol", "attention"
var by_left := 0.0                 # time left in the drink / eat step (survives being picked up)
var by_laps := 0
var by_again := -1e9
const BREAK_AFTER := 180.0         # 3 minutes without typing at the terminal = you're on a break
var brk := ""                      # what it does on your break: "ponder" (think/nod) or "snack" (drink, then eat)
var brk_t := 0.0
var snacked := false
var mode := "casual"               # "work": stays exactly where you put it, never walks off · "casual": roams
var spot_x := -1.0                 # work mode: the spot on the floor you picked for it (-1 = none yet: bottom-right corner)
var placed := false                # you've just put it down somewhere in work mode: wherever it lands is its spot
var spot_saved := true
var watching := false              # working, and your pointer came close: it stops to look at you               # already had its snack this pause
var work_react_until := 0.0       # reacting to your terminal while working (face + line, laptop stays)
var work_react_kind := ""
var work_quiet := false
var pat_kiss := .45                # chance of a blown kiss after you pat its head
var kiss_next := false             # blow a kiss as soon as it's free (you just came back)
var term_away := 0.0               # seconds you've been away from the terminal
var was_idle := false              # you'd left the computer alone for 5+ minutes
var menu_nap := false              # you sent it to bed from the menu: it sleeps until you wake it
var dance_left := 0                # moves left in a dance routine from the menu
const GRAVITY := 2400.0
const REACH := -46.0               # arm angle that puts its paws on the laptop keys (left arm; right is mirrored)
const THROW_CARRY := .72           # share of your hand's speed a throw gives it (it has some weight)
const AIR_DRAG := .7               # sideways slow-down per second while thrown / dropped
const CLIMB_MAX := 260.0           # the highest window top it can jump up onto (px above where it stands)
const HOP_DROP := 420.0            # how far down another window can be for a hop across
var circ_a := INF
var circ_t := 0.0
var circ_acc := 0.0
var jitter := 0.0
var last_sign := 0.0
var shake_cool := 0.0
var snore_cycle := -1
var kissed := false
var peeked := false


func setup(w: Node) -> void:
	world = w
	mood = Mood.new(self)
	if not world.testing and FileAccess.file_exists("user://spot"):
		spot_x = float(FileAccess.get_file_as_string("user://spot"))
	if world.args.has("fast"):
		mood.speed = "demo"
	body = Node2D.new()
	add_child(body)
	rig = Rig.new()
	body.add_child(rig)
	position = Vector2(world.width() * .3, -200)
	rig.set_face("shocked")
	go("fall")


func W() -> float:
	return size_px


func H() -> float:
	return size_px * 420.0 / 400.0


func scale_k() -> float:
	return size_px / 400.0


## Top of the head in window coordinates (where the speech bubble goes).
func head_top() -> Vector2:
	return position + Vector2(0, -H() * .86 * depth)


func say(key: String, secs: float = 2.6, vars: Dictionary = {}, force: Variant = null) -> bool:
	var ok: bool = world.speech.say(key, secs, vars, force)
	if ok and world.args.has("saylog"):
		print("SAY|%s|%s|%s|%s" % [key, state, rig.face_name(), mood.feeling])
	return ok


func puff(kind: String, at: Vector2, life: float = 1.5, text: String = "", size: float = 18, color: Color = Color("#8E7CC3")) -> void:
	world.particles.spawn(kind, at, life, text, size, color)


func notes() -> void:
	for i in 2:
		puff("text", position + Vector2(randf_range(-40, 50), -H() * .85 - i * 14), 1.4, ["♪", "♫"].pick_random(), 20)


# ================================================================ platforms

## Left/right of what it's standing on.
func platform() -> Vector2:
	if on == "win":
		var w: Variant = world.window_by_id(win_id)
		if w != null:
			return Vector2(w.rect.position.x, w.rect.end.x)
	return Vector2(0, world.width())


func rnd_target() -> float:
	var p := platform()
	return randf_range(p.x + 70, maxf(p.x + 71, p.y - 70))


## Can it stand on this window's top edge here? (room above it, and no other window covering the spot)
func _standable(w: Dictionary, x: float) -> bool:
	var r: Rect2 = w.rect
	if r.position.y < H() * .7 or r.size.x < W() * .7:
		return false
	for o in world.windows():
		if o.z > w.z and o.rect.has_point(Vector2(x, r.position.y - 3)):
			return false
	return true


## Walking along and another window is within a hop: up onto it, across a gap, or down to a lower one.
func _hop_target(dir: float, reach: float, up_only: bool = false) -> Dictionary:
	var best := {}
	for w in world.windows_top_first():
		if w.id == win_id:
			continue
		var r: Rect2 = w.rect
		var rise: float = position.y - r.position.y
		if rise > CLIMB_MAX or rise < -HOP_DROP or (up_only and rise < 20) or (absf(rise) < 20 and on == "win" and _touching(r)):
			continue
		# the first bit of its top surface ahead of the panda (windows often overlap, so it may start right here)
		var start: float = maxf(r.position.x, position.x + W() * .25) if dir > 0 else minf(r.end.x, position.x - W() * .25)
		var room: float = (r.end.x - start) if dir > 0 else (start - r.position.x)
		if (start - position.x) * dir > reach or room < W() * .5:
			continue
		var land_x: float = start + dir * minf(W() * .35, room * .5)
		if not _standable(w, land_x):
			continue
		if best.is_empty() or absf(land_x - position.x) < absf(float(best.x) - position.x):
			best = {"w": w, "x": land_x, "rise": rise}
	return best


## Same-height windows right next to each other: it just walks across.
func _touching(r: Rect2) -> bool:
	var p := platform()
	return absf(r.position.x - p.y) < 12 or absf(r.end.x - p.x) < 12


func _try_climb(dir: float, reach: float = 0.0, up_only: bool = false) -> bool:
	if pinned():
		return false
	var h := _hop_target(dir, reach if reach > 0 else W() * 1.6, up_only)
	if h.is_empty():
		return false
	var rise: float = h.rise
	var up := maxf(rise, 0.0) + 40 + absf(float(h.x) - position.x) * .2   # a rounder arc for longer leaps
	up = minf(up, position.y - H() - 6)                     # but its head stays under the top of the screen
	if up < maxf(rise, 0.0) + 12:
		return false
	var vy := sqrt(2 * GRAVITY * up)
	var air := vy / GRAVITY + sqrt(2 * (up - rise) / GRAVITY)
	last_climb = t
	_leave_ground()
	jumping = true
	vel = Vector2((float(h.x) - position.x) / air, -vy)
	say("climb", 1.4)
	go("fall")
	return true


func _leave_ground() -> void:
	on = ""
	win_id = -1


# ================================================================ states

func go(s: String, dur: float = 0.0) -> void:
	if menu_nap and not s in ["sleep", "held", "fall", "land"]:
		s = "sleep"                                        # nothing wakes it but you (picked up, it dozes off again)
	if world.args.has("log"):
		print("%7.2f  %-10s on=%-5s x=%4d y=%4d  %s" % [world.clock, s, on, int(position.x), int(position.y), mood.describe()])
	state = s
	st = 0.0
	st_dur = dur
	_on_enter(s)


func _on_enter(s: String) -> void:
	rig.set_bamboo(-1 if s != "eat" else 200)
	rig.show_props([])
	rig.show_arms(true)
	if s != "sleep": work_nap = false
	commuting = false
	match s:
		"idle":
			mood.set_base()
			st_dur = randf_range(3, 5.5)
		"walk":
			mood.set_base()
		"eat":
			rig.set_face("content")
			st_dur = 7
			if mood.phase == "snack":
				st_dur = mood.d().snack
				say("eatChat", 3.4)
			elif randf() < .6:
				say("eat")
		"missing":
			rig.set_face(["pleading", "puppy", "sniffle"].pick_random())
			st_dur = 4.5
			if randf() < .6: say("missing", 3.2)
		"joy":
			rig.set_face(["giggle", "wink", "love"].pick_random(), {"fx": []})
			st_dur = 4
			walk_target = rnd_target()
			if randf() < .6: say("joy")
		"cozy":
			rig.set_face("content" if randf() < .7 else "love", {"blush": 1, "lidL": .3, "lidR": .3})
			st_dur = 4
			if randf() < .55: say("cozy", 3)
		"sleep":
			rig.set_face("asleep")
			st_dur = 9e9 if menu_nap else 9
		"work":
			st_dur = 9e9
			mood.lonely = 0                                     # working together: not lonely anymore
			mood.stage = 0
			if mood.phase == "missing": mood.phase = ""
			work_phase = -1                                   # set up the phase's pose on the first frame
			away_t = 0
			rig.show_props(["laptop"])
		"tea":
			rig.set_face("content", {"lidL": .5, "lidR": .5})
			st_dur = 6
			rig.show_props(["arm_tea", "tea_steam"])
			arm_hide_r()
			say("tea", 3)
		"stretch":
			rig.set_face("sleepy")
			st_dur = 4.5
			rig.show_props(["arms_stretch", "stretch_lines"])
			rig.show_arms(false)
			say("stretch", 3)
			mood.feel({"joy": .04})
		"hello":
			rig.set_face("wink", {"mouth": "open", "blush": 1, "fx": ["sparkle"]})
			st_dur = 3.4
			var first := not FileAccess.file_exists("user://met-you")
			if first:
				FileAccess.open("user://met-you", FileAccess.WRITE).store_string("hi")
			say("firstHello" if first else "greet", 3.4, {}, true)
		"lowbat":
			rig.set_face("puppy")
			st_dur = 4
		"charged":
			rig.set_face("giggle", {"fx": ["sparkle"]})
			st_dur = 3
			rig.show_props(["battery_charge"])
			notes()
		"yawn":
			rig.set_face("sleepy")
			st_dur = 1.8
			say("yawn")
		"mischief":
			var f: String = ["smug", "wink", "bleh", "sideeye", "smug"].pick_random()
			rig.set_face(f)
			st_dur = 3.2
			say("sideeye" if f == "sideeye" else "mischief")
		"royal":
			rig.set_face("royal")
			st_dur = 4
			say("royal", 3)
		"pet":
			rig.set_face("love")
			st_dur = 2.4
			mood.feel({"love": .12, "joy": .08, "sad": -.15, "anger": -.12, "fear": -.1}, "you patted me")
			if not pet_continuing: say("petAfterHurt" if t - hurt_t < 90 else "pet", 2.6, {}, true)
			else: say("pet", 2.6, {}, false)
		"boop":
			var r := randf()
			rig.set_face("giggle" if r < .55 else ("wink" if r < .8 else "eyeroll"))
			st_dur = 1.8 if rig.face_name() == "eyeroll" else 1.2
			sq = .22
			mood.feel({"joy": .04})
			if rig.face_name() == "eyeroll": say("eyeroll")
			elif randf() < .6: say("boop")
			if rig.face_name() == "giggle": notes()
		"annoyed":
			rig.set_face("annoyed")
			st_dur = 2.6
			say("annoyed", 2.6)
			mood.feel({"anger": .15}, "you kept clicking me")
		"hmph":
			rig.set_face("hmph")
			st_dur = 2.4
			say("hmph")
		"held":
			rig.set_face("shocked")
			say("held")
		"fall":
			if jumping: rig.set_face("giggle", {"fx": ["sparkle"]})
			elif thrown == "" and not rig.face_name() in ["shocked", "innocent", "smug"]: rig.set_face("shocked")
		"edge":
			rig.set_face("shocked")
			st_dur = 1.1
		"land":
			st_dur = .5
		"dizzy":
			rig.set_face("dizzy")
			st_dur = 2.4
			say("dizzy")
		"chakkar":
			rig.set_face("dizzy", {"fx": []})
			st_dur = 3.6
			say("chakkar", 3)
		"hurt":
			rig.set_face("sniffle")
			st_dur = 4.5
			hurt_t = t
		"jump":
			rig.set_face("giggle")
			st_dur = .14
		"lead":
			rig.set_face("giggle")
		"twirl":
			rig.set_face("giggle", {"fx": ["sparkle"]})
			st_dur = 3.4
			say("wheee~!", 1.5, {}, true)
		"ballet":
			rig.set_face("giggle", {"fx": ["sparkle"], "blush": 1})
			st_dur = 2.8
			pirouette = 0
			say("*pirouette* ✦", 1.5, {}, true)
		"flee":
			rig.set_face("shocked", {"fx": ["sweat"]})
			say("flee", 1.6)
			mood.feel({"fear": .18}, "the window shrank under me")
		"grump":
			rig.set_face("annoyed", {"fx": []})
			say("grump")
			mood.feel({"anger": .1}, "you squished my window")
		"eyeroll":
			rig.set_face("eyeroll")
			st_dur = 1.8
		"laugh":
			rig.set_face("laugh")
			st_dur = 2.8
		"kiss":
			rig.set_face("kiss")
			st_dur = 1.6
			kissed = false
			say("kiss")
		"face":
			st_dur = 3
		"attention":
			rig.set_face("pleading" if randf() < .5 else "innocent", {"fx": []})
			st_dur = 4
			say("attention")
			walk_target = clampf(world.cursor().x, 80, world.width() - 80)
		"tantrum":
			rig.set_face("hmph", {"eyeL": "squint", "eyeR": "squint", "mouth": "wail"})
			st_dur = 3.6
			say(tantrum_pool if tantrum_pool != "" else "tantrum", 3)
			tantrum_pool = ""
		"sulk":
			rig.set_face("hmph")
			st_dur = 4
			say("sulk")
		"sad":
			rig.set_face("puppy" if randf() < .5 else "gloomy")
			st_dur = 5
			say("sad", 3)
		"cry":
			rig.set_face("cry")
			st_dur = 4.5
			say("cry", 2.6)
		"reunion":
			st_dur = 3.2
			sq = .25
		"hug":
			rig.set_face("missyou", {"eye": "open", "mouth": "open"})
			st_dur = 3
			say("hug")
		"hide":
			rig.set_face("shocked", {"fx": ["sweat"]})
			st_dur = 3
			peeked = false
		"gasp":
			rig.set_face("shocked")
			st_dur = 2.2
			sq = -.2
		"debugPass":
			rig.set_face("starstruck")
			st_dur = 2.6
			say("pass", 3)


func _end() -> void:
	var prev := state
	if pending_next.is_valid():
		var f := pending_next
		pending_next = Callable()
		f.call()
		return
	if mood.on_end():
		return
	if not auto:
		go("idle")
		st_dur = 9e9
		return
	_next_behaviour(prev)


## Real panda nature: lots of eating, food-coma naps, slow walks.
func _next_behaviour(prev: String) -> void:
	if not greeted and on != "" and (not world.testing or greet_in_tests):
		greeted = true
		go("hello")                                             # every start: hello first, then a kiss, then work
		return
	if kiss_next and on != "" and not menu_nap:
		kiss_next = false
		go("kiss")                                              # you're back!
		return
	if pinned() and on != "" and not menu_nap and _home_far():
		_go_home()                                              # work mode: back to its corner first
		return
	if brk == "snack" and prev == "tea" and world.at_terminal():
		go("eat")                                               # your break: drink first, then a snack
		st_dur = BY_EAT
		return
	if brk == "snack" and prev == "eat":
		brk = "ponder"                                          # snack done; if you're still away, it thinks and nods
		brk_t = 0
		snacked = true
		if world.at_terminal():
			go("work")
			return
	if _wants_work():
		by_step = ""
		go_work()
		return
	if _wants_standby():
		_standby_next()
		return
	by_step = ""
	if prev == "eat" and randf() < .6:
		go("sleep")
		return
	if prev == "sleep":
		go("yawn")
		return
	var w: Array
	match mood.feeling:
		"sad", "scared": w = [["idle", 40], ["eat", 25], ["sleep", 20], ["walk", 15]]
		"grumpy": w = [["idle", 35], ["walk", 25], ["eat", 25], ["sleep", 15]]
		"happy", "lovey": w = [["walk", 28], ["eat", 24], ["idle", 20], ["dance", 14], ["sleep", 8], ["mischief", 5], ["royal", 1]]
		_: w = [["walk", 30], ["eat", 28], ["idle", 26], ["sleep", 10], ["dance", 4], ["mischief", 5], ["royal", 1]]
	var total := 0.0
	for x in w: total += x[1]
	var r := randf() * total
	for x in w:
		r -= x[1]
		if r < 0:
			if x[0] == "walk": start_walk()
			elif x[0] == "dance": dance()
			else: go(x[0])
			return


## You're working in a terminal (or Claude is working for you), and not gone quiet for 7 minutes.
func _wants_work() -> bool:
	return on != "" and not menu_nap and not mood.phase in ["joy", "snack", "cozy"] and world.at_terminal()   # you at the terminal always wins


func _work(dt: float) -> void:
	var idle: float = world.idle_for()
	if not world.at_terminal():
		away_t += dt
		if away_t > 1.0:                                        # you left the terminal: back to panda things, right away
			_end()
			return
	else:
		away_t = 0
	var busy: bool = world.terminal.claude_busy()
	if idle >= WORK_NAP_AFTER and not busy and not snacked:      # 7 quiet minutes and Claude's idle too: drink time
		brk = "snack"
	if idle >= BREAK_AFTER and not busy:                        # you're on a break: so is it
		if brk == "":
			brk = "ponder" if randf() < .5 or snacked else "snack"
			brk_t = 0
		if brk == "snack":
			go("tea")
			st_dur = BY_DRINK
			return
		brk_t += dt
	else:
		brk = ""
	if idle < 3:
		snacked = false                                         # you're back: the next long pause earns a snack again
	work_t += dt
	if not busy:                                                # Claude's working: hands stay on the keys, no breaks
		tea_t += dt
		streak += dt
		if tea_t >= TEA_EVERY:
			go("tea")
			return
		if streak >= STRETCH_AFTER:
			go("stretch")
			return
	var hour: int = Time.get_datetime_dict_from_system().hour
	if hour >= 1 and hour < 5 and world.clock - last_nag > 1200:
		last_nag = world.clock
		say("sleepNag", 3.4, {"time": "%d:%02d am" % [hour, Time.get_datetime_dict_from_system().minute]})   # your clock, right now
	var c := fmod(work_t, WORK_TYPE + WORK_THINK + WORK_NOD)
	var ph := 0 if c < WORK_TYPE else (1 if c < WORK_TYPE + WORK_THINK else 2)
	if busy:
		ph = 0                                                  # Claude's working: typing the whole time
	elif brk == "ponder":
		ph = 1 if fmod(brk_t, WORK_THINK + WORK_NOD) < WORK_THINK else 2
	if work_react_until > 0:
		if t < work_react_until:
			return                                          # still making the face about what you just did
		work_react_until = 0
		work_react_kind = ""
		work_phase = -1
		work_quiet = true
	if ph == work_phase:
		if ph == 2 and randf() < dt / 45.0: say("workNod", 1.8)
		return
	work_phase = ph
	var late := hour >= 23 or hour < 5
	match ph:
		0:
			rig.set_face("debugging", {"lidL": .6, "lidR": .6} if late else {})
			rig.show_props(["laptop", "type_lines"])
			rig.show_arms(true)
		1:
			rig.set_face("debugging", {"look": [11, -11], "lidL": 0.0, "lidR": 0.0, "brows": "confused", "mouth": "flat"})
			rig.show_props(["laptop", "arm_chin", "think_bubble"])
			rig.arm_p[0].visible = false                    # that paw is on its chin
			rig.arm_p[1].visible = true
			if randf() < .5 and not work_quiet: say("workThink", 2.2)
		2:
			rig.set_face("debugging", {"eye": "closed", "mouth": "w"})
			rig.show_props(["laptop", "arms_folded"])
			rig.show_arms(false)
			if not work_quiet: say("workNod", 1.8)
	work_quiet = false


## Which walk: droopy when sad, swaying with eyes closed after a pat (or when it's in love), normal otherwise.
func walk_kind() -> String:
	if state == "joy" or mood.feeling == "lovey": return "happy"
	if mood.feeling in ["sad", "scared"] or mood.stage >= 3: return "sad"
	return "normal"


## Its work spot: the bottom-right corner of the screen, out of your way.
func work_spot() -> float:
	return world.width() - W() * .62


## Work mode: it stays exactly where you put it (you can still pick it up and move it).
func pinned() -> bool:
	return mode == "work"


func set_mode(m: String) -> void:
	mode = m                                                   # not saved: every start is casual mode
	placed = false
	if pinned() and state in ["idle", "walk", "mischief", "royal"]:
		commuting = false
		_go_home()                                              # off to its spot (the corner, unless you picked one)


## Where it lives in work mode: the spot you picked, or the bottom-right corner.
func home_x() -> float:
	return clampf(spot_x, W() * .5, world.width() - W() * .5) if spot_x >= 0 else work_spot()


## Off to its spot (off a window first if it's on one).
func _go_home() -> void:
	if on == "win":
		var p := platform()
		walk_target = p.y + 60 if home_x() > position.x else p.x - 60
		commuting = true
		go("walk")
	elif absf(position.x - home_x()) > 14:
		walk_target = home_x()
		commuting = true
		go("walk")
	else:
		go("idle")


func _home_far() -> bool:
	if placed and spot_x < 0:
		return false                                            # you put it on a window: there it stays
	return on == "win" or absf(position.x - home_x()) > 14


## Head to the work corner (hop off a window first), then open the laptop.
## You came back (to the terminal after 2+ minutes elsewhere, or to the computer after 5+ idle minutes): a kiss.
func _check_back(dt: float) -> void:
	var idle: float = world.idle_for()
	var at_term: bool = world.at_terminal()
	if idle >= 300: was_idle = true
	if not at_term: term_away += dt
	var back := (was_idle and idle < 3) or (at_term and term_away >= 120)
	if idle < 3: was_idle = false
	if at_term: term_away = 0
	if not back or menu_nap or on == "":
		return
	if state == "sleep" or state in ["held", "fall", "land", "pet", "kiss", "reunion", "hug"]:
		kiss_next = true                                        # as soon as it's free
	else:
		go("kiss")


## Your terminal's open, but you're busy somewhere else.
func _wants_standby() -> bool:
	if on == "" or menu_nap or not world.terminal_open() or world.at_terminal():
		return false
	if by_step == "" and term_away < STANDBY_AFTER:
		return false                                            # you only just stepped away
	return by_step != "" or (mood.phase == "" and mood.stage == 0 and world.clock > by_again)   # once started, it sees it through


func _standby_next() -> void:
	if by_step in ["drink", "eat"] and state == ("tea" if by_step == "drink" else "eat"):
		by_left = maxf(0, st_dur - st)                       # finished (or nearly) on its own
	if by_step in ["drink", "eat"] and by_left > 5:            # interrupted (picked up, patted): carry on
		_standby_step(by_step)
		return
	match by_step:
		"": by_left = BY_DRINK; _standby_step("drink")
		"drink": by_left = BY_EAT; _standby_step("eat")
		"eat":
			if pinned():                                        # work mode: no laps, straight to "notice me"
				by_step = "attention"
				go("attention")
				return
			by_step = "patrol"
			by_laps = 2
			_patrol()
		"patrol":
			if by_laps > 0: _patrol()
			else:
				by_step = "attention"
				go("attention")
		_:
			by_step = ""
			by_again = world.clock + BY_REST
			go("idle")


func _standby_step(step: String) -> void:
	by_step = step
	go("tea" if step == "drink" else "eat")
	st_dur = by_left


## One lap: all the way to the far side of the screen.
func _patrol() -> void:
	var lo: float = W() * .6
	var hi: float = world.width() - W() * .6
	start_walk(lo if absf(position.x - hi) < absf(position.x - lo) else hi)


func go_work() -> void:
	if pinned():
		if _home_far(): _go_home()                              # first to its spot, then the laptop
		else: go("work")                                        # work mode: gets its laptop out right here
		return
	if on == "win":
		var p := platform()
		start_walk(p.y + 60 if work_spot() > position.x else p.x - 60)    # walk off the edge, towards the corner
		commuting = true
		return
	if absf(position.x - work_spot()) > 14:
		start_walk(work_spot())
		commuting = true
		return
	go("work")


func arm_hide_r() -> void:
	rig.arm_p[1].visible = false


## Battery news from the system (called every frame with the latest reading; {} = no battery).
var bat_label: Label                # your real battery level, next to the red battery while it's low


func battery(b: Dictionary) -> void:
	if b.is_empty():
		rig.props.battery_low.visible = false
		if bat_label: bat_label.visible = false
		return
	var pct: int = b.pct
	var low: bool = pct <= 20 and not b.plugged
	# the red battery blinks over its head the whole time it's low
	rig.props.battery_low.visible = low and state != "charged" and fmod(t, 1.0) < .6
	if bat_label == null:
		bat_label = Label.new()
		bat_label.add_theme_font_size_override("font_size", 15)
		bat_label.add_theme_color_override("font_color", Color("#E0465A"))
		bat_label.add_theme_color_override("font_outline_color", Color.WHITE)
		bat_label.add_theme_constant_override("outline_size", 5)
		add_child(bat_label)
	bat_label.visible = low and state != "charged"
	if bat_label.visible:
		bat_label.text = "%d%%" % pct                           # live: updates as your battery drains
		var icon: Node2D = rig.props.battery_low
		bat_label.position = to_local(icon.global_position) + Vector2(W() * .1, -bat_label.size.y * .5)
	if b.plugged and not bat_plugged and on != "" and not state in ["held", "fall", "sleep"]:
		bat_low_said = 101
		go("charged")
		say("charged", 2.6, {}, true)
	bat_plugged = b.plugged
	if low and pct <= bat_low_said - 10 or (low and bat_low_said > 20):
		bat_low_said = pct
		if on != "" and not state in ["held", "fall"]:
			go("lowbat")
			say("lowBattery", 3, {"pct": pct}, true)


## Dance one of its two dances: round a little circle, or a pirouette on the spot.
func dance(kind: String = "") -> void:
	if kind == "": kind = "twirl" if randf() < .5 and not pinned() else "ballet"
	if pinned() and kind == "twirl": kind = "ballet"           # work mode: spins on the spot
	go(kind)


## From the menu: a whole routine, twirl and ballet taking turns.
func dance_routine(moves: int = 4) -> void:
	dance_left = moves - 1
	dance()


## From the menu: off to bed until you say so.
func nap() -> void:
	menu_nap = true
	if on != "": go("sleep")


func wake() -> void:
	menu_nap = false
	if state == "sleep": go("yawn")


## The end of one dance move: the next one in the routine, or done.
func _dance_next(was: String) -> bool:
	if dance_left <= 0:
		return false
	dance_left -= 1
	go("ballet" if was == "twirl" or pinned() else "twirl")
	return true


func start_walk(x: float = NAN) -> void:
	if pinned() and not leading:
		if _home_far(): _go_home()
		else: go("idle")                                        # work mode: no wandering off
		return
	var p := platform()
	var hop := {}
	if is_nan(x) and randf() < .4:                          # sometimes: off to explore a neighbouring window
		var d := 1.0 if randf() < .5 else -1.0
		for k in 2:
			hop = _hop_target(d, W() * 1.6 + absf((p.y if d > 0 else p.x) - position.x))
			if not hop.is_empty(): break
			d = -d
	if not is_nan(x):
		walk_target = x
	elif not hop.is_empty():
		walk_target = float(hop.x)
	elif on == "win" and randf() < .45:
		walk_target = p.x - 40 if randf() < .5 else p.y + 40      # wander towards an edge (and maybe slip off)
	else:
		walk_target = randf_range(maxf(p.x + 60, position.x - 320), maxf(p.x + 61, minf(p.y - 60, position.x + 320)))
	go("walk")


## A reaction from terminal mode (only if it's standing somewhere).
func react(kind: String, key: String, vars: Dictionary = {}, secs: float = 2.8) -> void:
	if on == "" or state == "held" or menu_nap:
		return
	if state == "work":                                     # it's watching you work: react without leaving the laptop
		var face: String = {"face": vars.get("face", "smug"), "laugh": "laugh", "gasp": "shocked", "hide": "shocked", "tantrum": "hmph"}.get(kind, "smug")
		rig.set_face(face)
		work_react_kind = kind
		work_react_until = t + maxf(secs, 2.4)
		say(key, secs, vars)
		if kind in ["gasp", "hide"]: sq = -.18
		return
	if kind == "tantrum":
		tantrum_pool = key
		go("tantrum")
		return
	if kind == "face":
		rig.set_face(vars.get("face", "smug"))
		go("face")
		say(key, secs, vars)
		return
	go(kind)
	say(key, secs, vars)


# ================================================================ input (from main.gd)

func contains(p: Vector2) -> bool:
	return Geometry2D.is_point_in_polygon(p, rig.hit_polygon())


func pointer_down(p: Vector2) -> void:
	down_at = p


func pointer_move(p: Vector2, pressed: bool, v: Vector2) -> void:
	# shaking the pointer around it -> eye roll
	var sgn := signf(v.x)
	if sgn != 0 and sgn != last_sign and absf(v.x) > 900 and p.distance_to(position) < 320:
		jitter += 1
	if sgn != 0: last_sign = sgn
	# pressed on it and dragged (any speed) = pick it up
	if down_at != Vector2.INF and grab == Vector2.INF and p.distance_to(down_at) > 6:
		leading = false
		_start_hold(p)
	# follow mode: zooming away too fast breaks it off
	if leading and state == "lead" and st > .4 and v.length() > 2200:
		end_lead("tooFast")
	if grab != Vector2.INF:
		position = p - grab
		if v.length() > 250:                              # swinging it round and round -> chakkar
			var h := v.angle()
			if last_heading != INF:
				var d := wrapf(h - last_heading, -PI, PI)
				if absf(d) < 1.2: heading_acc += d
			last_heading = h
		if absf(heading_acc) > 3 * PI and not dizzy_held:
			dizzy_held = true
			rig.set_face("dizzy", {"fx": []})
			say("chakkar", 2.6)
			mood.feel({"joy": .03}, "you spun me around")
		return
	if pressed:
		return
	_track_circle(p)
	# rubbing / circling on its head = patting
	if contains(p) and p.y < position.y - H() * .45:
		if rub_last != Vector2.INF:
			var d := p - rub_last
			if absf(d.x) + absf(d.y) < 80:
				rub += absf(d.x) + absf(d.y) * .8
		rub_last = p
	else:
		rub_last = Vector2.INF
	if rub > 420 * W() / 210 and not state in ["pet", "held", "fall", "lead"]:   # a pat: rub its head (scaled to its size)
		rub = 0
		pet_continuing = t - last_pet_end < 3
		if not mood.attend():
			go("pet")


func pointer_up(p: Vector2, v: Vector2) -> void:
	if grab != Vector2.INF:
		_release(v)
	elif down_at != Vector2.INF:
		_click(down_at)
	down_at = Vector2.INF


func double_click() -> void:
	jump_timer = -1
	if on != "" and grab == Vector2.INF and not leading and not state in ["fall", "held"]:
		leading = true
		mood.attend(true)
		go("lead")
		say("leadStart")
		mood.feel({"joy": .1, "love": .05})


func end_lead(why: String = "") -> void:
	leading = false
	if on != "" and state == "lead":
		go("idle")
		rig.set_face("pleading" if why == "tooFast" else "giggle")
		say("wait for meee~ too fast!" if why == "tooFast" else "leadEnd", 2.4, {}, true)


## Circling the pointer round its belly/legs: one full circle = a happy dance round and round.
func _track_circle(p: Vector2) -> void:
	var now: float = world.clock
	if on == "" or state in ["held", "fall", "lead", "twirl", "ballet", "chakkar"]:
		circ_a = INF
		circ_acc = 0
		return
	var c := position + Vector2(0, -H() * .2)
	var d := p - c
	var r := d.length()
	if r < W() * .08 or r > W() * .8 or p.y < position.y - H() * .52:
		if now - circ_t > .8:
			circ_a = INF
			circ_acc = 0
		return
	var a := d.angle()
	if circ_a != INF and now - circ_t < .8:
		var da := wrapf(a - circ_a, -PI, PI)
		if signf(da) != 0 and signf(da) != signf(circ_acc) and absf(circ_acc) > 1:
			circ_acc *= .5
		circ_acc += da
	else:
		circ_acc = 0
	circ_a = a
	circ_t = now
	if absf(circ_acc) >= 1.75 * PI:
		twirl_dir = signf(circ_acc)
		circ_acc = 0
		if state == "sleep": say("mmh?! ...was i dancing?", 2, {}, true)
		dance()


func _start_hold(p: Vector2) -> void:
	jump_timer = -1
	grab = p - position
	heading_acc = 0
	last_heading = INF
	dizzy_held = false
	_leave_ground()
	vel = Vector2.ZERO
	mood.attend(true)
	go("held")


func _release(v: Vector2) -> void:
	grab = Vector2.INF
	if pinned():
		placed = true                                           # you picked its spot
		spot_saved = false
	var spd := minf(v.length(), 3700)                      # how hard you threw it (decides how it reacts)
	vel = (v * THROW_CARRY).limit_length(1900)              # it's a chubby panda: it doesn't fly as fast as your hand
	swing = 0
	thrown = "hard" if spd > 900 else ("soft" if spd > 450 else "")
	jumping = false
	# set down gently with its feet a bit "inside" a window's top edge -> it sits on the window
	if thrown == "":
		for w in world.windows_top_first():
			var r: Rect2 = w.rect
			if position.x > r.position.x + 6 and position.x < r.end.x - 6 and position.y >= r.position.y \
					and position.y < r.position.y + H() * .45 and _standable(w, position.x):
				position.y = r.position.y
				on = "win"
				win_id = w.id
				last_win = r
				vel = Vector2.ZERO
				spin = 0
				rot_total = 0
				sq = .18
				go("land")
				rig.set_face("content", {"mouth": "w"})
				return
			if r.has_point(position):
				break
	spin = clampf(v.x * .4 + (randf() - .5) * spd * .35, -1400, 1400) if thrown != "" else 0.0
	rot_total = 0
	if thrown == "hard":
		say("thrown", 1.2)
		rig.set_face("shocked")
		mood.feel({"fear": .25, "sad": .2, "anger": .1}, "you threw me")
	go("fall")


func _click(p: Vector2) -> void:
	var now := t
	clicks = clicks.filter(func(c): return now - c < 2.0)
	clicks.append(now)
	if state == "sleep" and mood.phase == "" and mood.stage < 4:
		say("wake")
		go("hmph")
		return
	if clicks.size() >= 7:
		clicks.clear()
		go("tantrum")
		return
	if clicks.size() >= 5 or state == "annoyed":
		sq = .18
		if state != "annoyed": go("annoyed")
		return
	if mood.attend():
		return
	if leading:
		end_lead()
		return
	if p.y > position.y - H() * .17 and on != "" and not state in ["jump", "fall", "chakkar"]:
		jump_timer = .3              # tapped its feet -> hop! (waits a moment: a double-click means "follow me")
		return
	if state == "hug":
		say("hug")
		go("pet")
		return
	go("boop")


# ================================================================ update

func tick(dt: float) -> void:
	t += dt
	st += dt
	rub = maxf(0, rub - dt * 180 * W() / 210)          # rubbing fades if you stop (scaled to its size)
	jitter = maxf(0, jitter - dt * 2.5)
	shake_cool -= dt
	if jump_timer > 0:
		jump_timer -= dt
		if jump_timer <= 0 and on != "" and grab == Vector2.INF and not leading:
			go("jump")
	if jitter > 6 and shake_cool < 0 and on != "" and state in ["idle", "walk", "face"]:
		jitter = 0
		shake_cool = 8
		say("shake")
		go("eyeroll")
	var present: bool = world.clock - world.last_activity < (600.0 if mood.speed == "demo" else 300.0)
	mood.tick(dt, present)
	# cursor resting near a happy PiaPia -> it asks for a hug
	var cur: Vector2 = world.cursor()
	if cur.distance_to(position + Vector2(0, -H() * .5)) < W() * .9 and down_at == Vector2.INF: hover_t += dt
	else: hover_t = 0
	if hover_t > 60 and mood.stage == 0 and mood.phase == "" and on != "" and state == "idle":
		hover_t = 0
		go("hug")
	if leading and state != "lead":
		leading = false
	work_check -= dt
	if work_check < 0:
		work_check = .25                                        # it notices fast: you can see it's following you
		var calm := ["idle", "walk", "mischief", "royal", "eat", "yawn", "face", "attention", "missing", "sad", "sulk", "cry", "tantrum", "hmph"]
		var napping := state == "sleep" and not menu_nap
		var on_break := brk == "snack" and state in ["tea", "eat"]   # its own break: it finishes unless you start typing
		var said_hi: bool = greeted or (world.testing and not greet_in_tests)   # self-tests skip the hello
		if said_hi and not commuting and not on_break and _wants_work() and (state in calm or napping or (by_step != "" and state in ["tea", "eat", "attention"])):
			by_step = ""
			go_work()
		elif brk == "snack" and state in ["tea", "eat"] and world.idle_for() < 3 and world.at_terminal():
			brk = ""
			go_work()
		elif by_step in ["drink", "eat"] and state == ("tea" if by_step == "drink" else "eat"):
			by_left = maxf(0, st_dur - st)
		elif by_step == "" and state in ["idle", "walk", "mischief", "royal"] and not commuting and _wants_standby():
			_standby_next()
	_check_back(dt)
	if placed and not spot_saved and on != "" and not state in ["held", "fall"]:
		spot_saved = true
		spot_x = position.x if on == "floor" else -1.0          # on a window: stays there now, but no saved floor spot
		if not world.testing:
			var f := FileAccess.open("user://spot", FileAccess.WRITE)
			if f: f.store_string(str(spot_x))
	if not greeted and on != "" and state == "idle" and (not world.testing or greet_in_tests):
		greeted = true
		go("hello")
	_physics(dt)
	_pose(dt)


func _physics(dt: float) -> void:
	var fy: float = world.floor_y()
	if state == "held":
		var target := clampf(-world.pointer_velocity().x * .022, -38, 38)
		swingv += ((target - swing) * 60 - swingv * 7) * dt
		swing += swingv * dt
		if not dizzy_held:
			if st > 1 and rig.face_name() == "shocked": rig.set_face("innocent")
			if st > 4 and rig.face_name() == "innocent":
				rig.set_face("content", {"mouth": "smirk"})
				say("heldLong")
		return
	swing = lerpf(swing, 0, dt * 10)

	if on == "" or state == "fall":
		if state != "fall" and state != "jump": go("fall")
		if state == "fall":
			_fly(dt, fy)
		return

	if on == "win":
		if not _ride(dt):
			return
	else:
		position.y = fy
	if rot != 0:
		rot = lerpf(rot, 0, minf(1, dt * 14))
		if absf(rot) < .5: rot = 0
	_update_state(dt)


func _fly(dt: float, fy: float) -> void:
	var py := position.y
	if jumping:
		vel.y += GRAVITY * dt                              # its own jumps and climbs: exact arcs
	else:
		vel.y += GRAVITY * (1.3 if vel.y > 0 else 1.0) * dt   # thrown or dropped: comes down with some weight
		vel.x *= 1 - AIR_DRAG * dt
	position += vel * dt
	if spin != 0:
		rot += spin * dt
		rot_total += absf(spin * dt)
		spin *= 1 - dt * .25
	sq = lerpf(sq, -clampf(absf(vel.y) / 7000, 0, .14), dt * 12)
	var half := W() * .26
	if position.x < half:
		position.x = half
		_wall_hit()
	if position.x > world.width() - half:
		position.x = world.width() - half
		_wall_hit()
	if position.y - H() < 0 and vel.y < 0: vel.y *= -.3
	var land := ""
	var land_y := 0.0
	var land_id := -1
	if vel.y > 0:
		for w in world.windows_top_first():
			var r: Rect2 = w.rect
			if position.x > r.position.x + 6 and position.x < r.end.x - 6 and py <= r.position.y + 1 \
					and position.y >= r.position.y and _standable(w, position.x):
				land = "win"
				land_y = r.position.y
				land_id = w.id
				last_win = r
				break
	if land == "" and position.y >= fy:
		land = "floor"
		land_y = fy
	if land == "":
		return
	position.y = land_y
	if vel.y > 1100 and not bounced:
		vel.y = -vel.y * .28
		vel.x *= .5
		bounced = true
		sq = .3
		spin *= -.6
		return
	var impact := vel.y
	bounced = false
	on = land
	win_id = land_id
	vel = Vector2.ZERO
	sq = clampf(impact / 3200, .06, .34)
	var was_thrown := thrown
	var jumped := jumping
	var fell := fell_edge
	thrown = ""
	jumping = false
	fell_edge = false
	var spun := rot_total > 420 or dizzy_held                # tumbled / swung around -> chakkar
	rot_total = 0
	spin = 0
	dizzy_held = false
	rot = wrapf(rot, -180, 180)
	if spun:
		after_chakkar = "hurt" if was_thrown == "hard" else ""
		if was_thrown == "hard": mood.feel({"sad": .15}, "you threw me")
		go("chakkar")
	elif jumped:
		go("land")
		rig.set_face("giggle")
		notes()
	elif was_thrown == "hard":
		if impact > 1500:
			go("dizzy")
			pending_next = func(): go("hurt"); say("hurt", 3.2)
		else:
			go("hurt")
			say("hurt", 3.2)
		mood.feel({"sad": .2}, "you threw me")
	elif was_thrown == "soft":
		go("land")
		rig.set_face("hmph")
		say("hurtGentle")
		mood.feel({"anger": .05})
	elif impact > 1500:
		go("dizzy")
	else:
		go("land")
		if fell:
			rig.set_face("shocked", {"fx": ["sweat"]})
			say("fellEdge")
			mood.feel({"fear": .15}, "i fell off a window")


## Standing on a real window: ride it when it moves, react when it's resized, fall when it's gone.
## Returns false if it left the window this frame.
func _ride(dt: float) -> bool:
	var w: Variant = world.window_by_id(win_id)
	if w == null:                                              # closed / minimised / another workspace
		_leave_ground()
		rig.set_face("shocked")
		go("fall")
		return false
	var r: Rect2 = w.rect
	var prev := last_win if last_win.size != Vector2.ZERO else r
	var now: float = world.clock
	var moved := r.size == prev.size and r.position != prev.position
	if moved:
		var d := r.position - prev.position
		position += d
		ride_shake += absf(d.x) + absf(d.y)
		if now - ride_t > .6 and state != "held":
			mood.attend(true)
			say("ride", 1.4)
			rig.set_face("giggle")
		ride_t = now
	elif ride_t > 0 and now - ride_t > .5:
		if ride_shake > 5000: go("dizzy")
		ride_shake = 0
		ride_t = -1e9
	var resized := r.size != prev.size
	if resized:
		resize_t = now
		edge_speed = maxf(absf(r.position.x - prev.position.x), absf(r.end.x - prev.end.x)) / maxf(dt, 1.0 / 120)
	resizing = now - resize_t < .35
	if resized and absf(r.position.y - prev.position.y) > .5:  # window height changed under it
		if r.position.y < position.y:                          # top rising: carried up, hops when it stops
			position.y = r.position.y
			top_move_t = t
			if not hop_pending:
				hop_pending = true
				rig.set_face("shocked", {"fx": ["excl"]})
		else:                                                  # top dropping: hop down after it
			_leave_ground()
			jumping = true
			vel.y = -220
			say("hopDown")
			go("fall")
			last_win = r
			return false
	elif absf(position.y - r.position.y) > 2:
		position.y = r.position.y
	last_win = r
	if hop_pending and t - top_move_t > .2:
		hop_pending = false
		_leave_ground()
		jumping = true
		vel.y = -420
		sq = .25
		say("boing")
		go("fall")
		return false
	var half := W() * .26
	if resizing and (position.x < r.position.x + half or position.x > r.end.x - half) and not state in ["flee", "grump", "held"]:
		go("flee" if edge_speed > 500 else "grump")
	var off := position.x < r.position.x - 4 or position.x > r.end.x + 4
	if off and not (state == "flee" and st < .35) and state != "edge":
		_leave_ground()
		fell_edge = true
		go("fall")
		return false
	return true


func _update_state(dt: float) -> void:
	var cur: Vector2 = world.cursor()
	match state:
		"walk":
			var dir := signf(walk_target - position.x)
			if dir == 0: dir = 1
			flip = int(dir)
			position.x += (260.0 if commuting else {"sad": 42.0, "happy": 95.0}.get(walk_kind(), 72.0)) * dir * dt   # off to work: it scurries
			if randf() < dt * .9: puff("text", position + Vector2(-dir * W() * .5, -4), 1.1, "pia", 13, Color("#B79FC9"))
			var p := platform()
			if on == "win" and (position.x < p.x + 8 or position.x > p.y - 8):
				if walk_kind() == "sad" or t - last_climb < 1.5 or not _try_climb(dir):
					go("edge")                                  # nowhere to hop to: teeter, then drop
			elif not commuting and walk_kind() != "sad" and t - last_climb > 3 and _try_climb(dir, W() * .8, true):
				return
			elif absf(walk_target - position.x) < 4:
				if commuting:
					commuting = false
					if _wants_work(): go_work()
					else: _end()                                # home (work mode), but you're not at the terminal
				elif by_step == "patrol":
					by_laps -= 1
					_standby_next()
				else: go("idle")
		"flee", "grump":
			var w: Variant = world.window_by_id(win_id)
			if w == null: return
			var r: Rect2 = w.rect
			var half := W() * .26
			var safe_x := clampf(position.x, r.position.x + half + 6, maxf(r.position.x + half + 6, r.end.x - half - 6))
			var dir := signf(safe_x - position.x)
			var gap := absf(safe_x - position.x)
			var spd := clampf(gap * 9, 380, 1400) if state == "flee" else clampf(gap * 4, 80, 320)
			if dir != 0:
				flip = int(dir)
				position.x += dir * minf(spd * dt, gap)
			if not resizing and dir == 0 and st > .4:
				if state == "flee":
					rig.set_face("shocked", {"fx": ["sweat"]})
					say("fleeSafe")
				go("idle")
			if resizing and dir == 0: st = minf(st, .3)
		"lead":
			if world.clock - world.last_pointer_move > 8:
				end_lead()
				return
			var p := platform()
			var tx := clampf(cur.x, W() * .3, world.width() - W() * .3)
			var dx := tx - position.x
			if on == "win" and (position.x < p.x + 8 or position.x > p.y - 8) and absf(dx) > 30:
				leading = false
				must_slip = true
				go("edge")
				st_dur = .7
				return
			if absf(dx) > 10:
				flip = int(signf(dx))
				position.x += signf(dx) * minf(absf(dx) * 3, 170) * dt
			if randf() < dt * .6: puff("text", position + Vector2(randf_range(-30, 30), -H() * .9), 1.3, ["♪", "♫"].pick_random(), 20)
		"twirl":
			var R := W() * .3                                       # a small circle, close to where it stood
			var p := platform()
			if st < dt * 1.5:
				tw_c = clampf(position.x, p.x + R + W() * .3, maxf(p.x + R + W() * .3, p.y - R - W() * .3))
			var pr := clampf(st / st_dur, 0, 1)
			var e := 2 * pr * pr if pr < .5 else 1 - pow(-2 * pr + 2, 2) / 2
			tw_a = e * TAU * 2 * twirl_dir                            # two laps round a little circle
			var nx := tw_c + R * sin(tw_a)
			if absf(nx - position.x) > .2: flip = int(signf(nx - position.x))
			position.x = nx
			if st > st_dur:
				tw_a = 0
				if _dance_next("twirl"): return
				rig.set_face("giggle")
				notes()
				say("twirlHappy")
				mood.feel({"joy": .12})
				go("land")
				st_dur = 1.2
				return
			if randf() < dt * 7:
				var at := position + Vector2(randf_range(-W() * .45, W() * .45), -H() * randf_range(.3, .95))
				if randf() < .5: puff("heart", at, 1.3, "", randf_range(12, 20))
				else: puff("text", at, 1.3, ["♪", "♫", "✦"].pick_random(), 20)
		"ballet":
			var pr := clampf(st / st_dur, 0, 1)
			var e := 2 * pr * pr if pr < .5 else 1 - pow(-2 * pr + 2, 2) / 2
			pirouette = e * TAU * 3
			if st > st_dur:
				pirouette = 0
				if _dance_next("ballet"): return
				rig.set_face("proud")
				notes()
				say("twirlHappy")
				mood.feel({"joy": .12})
				go("land")
				st_dur = 1.2
				return
			if randf() < dt * 6:
				puff("text", position + Vector2(randf_range(-W() * .5, W() * .5), -H() * randf_range(.2, .9)), 1.2, ["✦", "♪", "♫"].pick_random(), 20)
		"chakkar":
			position.x += sin(st * 3.2) * 38 * dt
			if st > st_dur:
				sq = .3
				if after_chakkar == "hurt":
					after_chakkar = ""
					go("hurt")
					say("hurt", 3.2)
				else:
					go("laugh")
					rig.set_face("laugh", {"brows": "confused", "fx": ["q"]})
					say("chakkarSit", 2.6)
					st_dur = 2.4
		"hurt":
			if randf() < dt * .5: puff("text", position + Vector2(randf_range(-40, 40), -H() * .95), 1.3, ["*sniff*", "..."].pick_random(), 14)
			if st > st_dur: _end()
		"edge":
			if st > st_dur:
				if not must_slip and randf() < .35:
					say("edgeBack", 1.6)
					rig.set_face("smug")
					var p := platform()
					start_walk(position.x + 140 if position.x < (p.x + p.y) / 2 else position.x - 140)
				else:
					must_slip = false
					say("edgeFall", 1.4)
					_leave_ground()
					fell_edge = true
					vel = Vector2(flip * 120, -120)
					position.x += flip * 10
					go("fall")
		"jump":
			sq = .25
			if st > st_dur:
				_leave_ground()
				jumping = true
				vel = Vector2(randf_range(-60, 60), -880)
				sq = -.15
				say("jumpHappy", 1.2)
				go("fall")
		"eat":
			if mood.phase == "snack" and st > 3 and randf() < dt * .28: say("eatChat", 3.4)
			if randf() < dt * 1.6: puff("leaf", position + Vector2(randf_range(-20, 30), -H() * .6), 1.3)
			rig.set_bamboo(200 + minf(70, st * 10))
			if st > st_dur:
				if by_step == "eat": by_left = 0
				_end()
		"work":
			_work(dt)
		"tea":
			if st > st_dur:
				tea_t = 0
				if by_step == "drink": by_left = 0                # finished its cup: on to the next step
				_end()
		"stretch":
			if st > st_dur:
				streak = 0
				_end()
		"lowbat", "charged", "hello":
			if st > st_dur:
				if state == "hello": kiss_next = true            # hello, then a kiss
				_end()
		"sleep":
			if work_nap and world.idle_for() < 3:                 # you're back: wake up and get back to work
				work_nap = false
				say("workWake", 2.6, {}, true)
				kiss_next = true
				go("yawn")
				return
			var cyc := int(t / 3.0)
			if cyc != snore_cycle:
				snore_cycle = cyc
				var big := cyc % 3 == 2
				puff("text", position + Vector2(W() * .12, -H() * .95), 2.2, "*snore~*" if big else "Zzz", 16 if big else 26, Color("#9A8CC0"))
			if st > st_dur and not work_nap: _end()
		"pet":
			if randf() < dt * 5: puff("heart", position + Vector2(randf_range(-W() * .3, W() * .3), -H() * randf_range(.8, 1)), 1.5, "", randf_range(14, 26))
			if st > st_dur:
				last_pet_end = t
				if mood.phase == "" and randf() < pat_kiss:
					go("kiss")                                  # thank you for the pats
					return
				_end()
		"attention":
			walk_target = clampf(cur.x, W() * .5, world.width() - W() * .5)   # it follows your pointer around
			var dir := signf(walk_target - position.x)
			if absf(walk_target - position.x) > W() * .35:      # comes over to sit right under your pointer
				flip = int(dir) if dir != 0 else flip
				position.x += dir * 230 * dt
				st = minf(st, 1.0)                              # the begging starts once it's there
			elif st > st_dur: go("kiss")                        # puppy eyes didn't work? a kiss, then

		"tantrum":
			if randf() < dt * 3: puff("text", position + Vector2(randf_range(-60, 60), -H() * randf_range(.6, .9)), 1.2, ["hmph!", "stomp!", "😤"].pick_random(), 16, Color("#E0506A"))
			if st > st_dur: _end()
		"cry":
			if randf() < dt * 9: puff("tear", position + Vector2((-1 if randf() < .5 else 1) * W() * .22, -H() * .55), .9)
			if randf() < dt * .5: puff("text", position + Vector2(randf_range(-50, 50), -H() * .95), 1.2, ["*sniff*", "*hic*", "waah"].pick_random(), 14)
			if st > st_dur: _end()
		"reunion":
			var from: int = mood.reunion_from
			if from >= 3 and st > 1.1 and rig.face_name() == "sniffle":
				rig.set_face("missyou")
				say("reunion4", 2.4)
			if from == 2 and st > 1.4 and rig.face_name() == "hmph": rig.set_face("giggle")
			if st > .9 and randf() < dt * 9: puff("heart", position + Vector2(randf_range(-W() * .4, W() * .4), -H() * randf_range(.7, 1.05)), 1.5, "", randf_range(16, 30))
			if st > 1.1 and st < 1.15 + dt and from >= 3 and on != "":
				_leave_ground()
				jumping = true
				vel.y = -560
				sq = -.15
			if st > st_dur: _end()
		"kiss":
			if st > .7 and not kissed:
				kissed = true
				world.particles.spawn_to(position + Vector2(10, -H() * .6), cur, .9)
			if st > st_dur: _end()
		"laugh":
			if randf() < dt * 4: puff("text", position + Vector2(randf_range(-W() * .4, W() * .4), -H() * randf_range(.7, 1)), 1.2, ["HAHA", "PFFT", "lol", "hehe", "😂"].pick_random(), 16)
			if st > st_dur: _end()
		"hide":
			if st > 1.8 and not peeked:
				peeked = true
				say("dangerAfter", 2.2)
			if st > st_dur: _end()
		"joy":
			var dir := signf(walk_target - position.x)
			if dir == 0: dir = 1
			flip = int(dir)
			if not pinned(): position.x += dir * 105 * dt
			if absf(walk_target - position.x) < 6: walk_target = rnd_target()
			if randf() < dt * 1.2:
				var at := position + Vector2(randf_range(-40, 40), -H() * randf_range(.8, 1))
				if randf() < .5: puff("text", at, 1.4, ["♪", "♫"].pick_random(), 20)
				else: puff("heart", at, 1.4, "", randf_range(12, 20))
			if st > st_dur: _end()
		"missing":
			if randf() < dt * .4: puff("text", position + Vector2(randf_range(-40, 40), -H() * .95), 1.3, ["...", "*sigh*", "💭"].pick_random(), 14)
			if st > st_dur: _end()
		"cozy", "hug":
			if randf() < dt * (.9 if state == "cozy" else 2): puff("heart", position + Vector2(randf_range(-40, 40), -H() * randf_range(.85, 1)), 1.5, "", randf_range(10, 18))
			if st > st_dur: _end()
		"debugPass":
			if st > .3 and st < .3 + dt * 1.5 and on != "":
				_leave_ground()
				jumping = true
				vel.y = -700
				sq = -.15
			if st > st_dur: _end()
		"idle":
			if randf() < dt * .05:
				say("idle_" + mood.feeling if world.speech.has("idle_" + mood.feeling) else "idle", 2.6)   # chatter that fits its mood
			if st > st_dur: _end()
		_:
			if st_dur > 0 and st > st_dur: _end()

	# eyes follow your pointer, always; only thinking keeps its up-right gaze (unless you come close)
	watching = state == "work" and cur.distance_to(position + Vector2(0, -H() * .5)) < W() * 1.4
	rig.gaze_hold = state == "work" and work_phase == 1 and not watching
	var eye := position + Vector2(0, -H() * .52)
	var dv := cur - eye
	var k := minf(1, dv.length() / 160) * 5.5
	rig.look = dv.normalized() * k * Vector2(flip, 1) if dv.length() > 1 else Vector2.ZERO


func _wall_hit() -> void:
	if absf(vel.x) > 650:
		say("wall", 1.8)
		rig.set_face("shocked")
		sq = -.3
		spin = spin * -.7 + vel.y * .3
	vel.x *= -.35


# ================================================================ pose

func _pose(dt: float) -> void:
	if state != "fall":
		sqv += (-sq * 260 - sqv * 14) * dt
		sq += sqv * dt
	var cur: Vector2 = world.cursor()
	var p := {"rock": 0.0, "bob": 0.0, "legL": [0.0, 0.0, 0.0], "legR": [0.0, 0.0, 0.0], "armL": 0.0, "armR": 0.0,
		"headR": 0.0, "headY": 0.0, "earL": sin(t * 1.3) * 2, "earR": -sin(t * 1.1) * 2, "breathe": sin(t * 2.2) * .012}
	var sitting := ["eat", "hurt", "sad", "missing"].has(state)
	if sitting:
		p.bob = 10; p.legL = [-14, -10, -24]; p.legR = [14, -10, 24]
	match state:
		"walk":
			var s := sin(t * 9.5)
			p.rock = s * 6; p.bob = -absf(s) * 5; p.headR = -s * 2.5
			p.legL = [0, -maxf(0, s) * 9, -s * 4]; p.legR = [0, -maxf(0, -s) * 9, -s * 4]
			p.armL = s * 14; p.armR = s * 14; p.earL = s * 6; p.earR = s * 6
		"edge":
			var f := sin(t * 22)
			p.rock = flip * (8 + f * 5); p.armL = 80 + f * 22; p.armR = -80 + f * 22; p.headR = flip * 6
		"fall":
			if jumping:
				p.armL = 140 + sin(t * 10) * 8; p.armR = -140 - sin(t * 10) * 8
				p.legL = [6, -10, -18]; p.legR = [-6, -10, 18]; p.earL = 8; p.earR = -8
			else:
				p.armL = 100 + sin(t * 18) * 14; p.armR = -100 - sin(t * 18) * 14
				p.legL = [0, -6, sin(t * 16) * 18]; p.legR = [0, -6, -sin(t * 16) * 18]; p.earL = -14; p.earR = 14
		"held":
			var k := sin(t * 13)
			p.legL = [0, k * 5, k * 22]; p.legR = [0, -k * 5, -k * 22]; p.armL = 30 + k * 10; p.armR = -30 + k * 10
			p.earL = -8; p.earR = 8
			if dizzy_held:
				p.headR = sin(t * 4) * 10
				rig.place_stars(t)
		"eat":
			var chomp := fmod(t * 2.6, 1.0) < .5
			p.armL = -118 + (4 if chomp else -2); p.armR = 118 + (-4 if chomp else 2)
			p.headR = 3 if chomp else -1; p.headY = 3 if chomp else 0
			rig.face.mouth = "chomp" if chomp else "w"
		"sleep":
			var ph := fmod(t, 3.0) / 3.0
			var b := sin(ph * TAU)
			p.bob = 12; p.legL = [-14, -12, -24]; p.legR = [14, -12, 24]; p.headR = 7 + b * 2.5; p.headY = 10 + b * 3
			p.armL = -18; p.armR = 18; p.breathe = b * .035; p.earL = 0; p.earR = 0
			if work_nap: p.headY = 16 + b * 3; p.armL = REACH; p.armR = -REACH
			rig.face.mouth = "o" if ph < .45 else "w"
		"hurt":
			var s := sin(t * 7)
			p.armR = -150 + s * 12; p.armL = -12; p.headR = 6; p.headY = 6; p.earL = 20; p.earR = -20
		"lead":
			var moving := absf(cur.x - position.x) > 12
			var s := sin(t * 10)
			p.armR = -155 + s * 6; p.armL = s * 14 if moving else 10.0; p.rock = s * 5 if moving else 0.0
			p.bob = -absf(s) * 5 if moving else 0.0; p.headR = -4
			if moving:
				p.legL = [0, -maxf(0, s) * 9, 0]; p.legR = [0, -maxf(0, -s) * 9, 0]
		"twirl":
			var hop := absf(sin(st * 9))
			p.armL = 165 + sin(t * 8) * 14; p.armR = -165 + sin(t * 8) * 14; p.earL = 14; p.earR = -14; p.bob = -hop * 10
			p.legL = [0, -hop * 10, -8]; p.legR = [0, -hop * 10, 8]
		"ballet":
			# up on one tiptoe, the other foot tucked, paws up over the head like a little ballerina
			p.bob = -10; p.earL = 10; p.earR = -10
			p.armL = 165 + sin(t * 6) * 6; p.armR = -165 - sin(t * 6) * 6
			p.legL = [10, -26, -30]; p.legR = [-4, -6, 0]
		"chakkar":
			var a := t * 4.2
			p.rock = sin(a) * 10; p.headR = sin(a + 1.4) * 12; p.headY = cos(a) * 5
			p.armL = 35 + sin(a * 1.3) * 25; p.armR = -35 + cos(a * 1.1) * 25; p.earL = sin(a) * 12; p.earR = cos(a) * 12
			p.legL = [sin(a) * 6, -maxf(0, sin(st * 3.2)) * 8, 0]; p.legR = [sin(a) * 6, -maxf(0, -sin(st * 3.2)) * 8, 0]
			rig.place_stars(t)
		"flee":
			var s := sin(t * 24)
			p.rock = flip * 9; p.bob = -absf(s) * 7; p.legL = [0, -maxf(0, s) * 14, -s * 10]; p.legR = [0, -maxf(0, -s) * 14, -s * 10]
			p.armL = 120 + s * 30; p.armR = -120 + s * 30; p.earL = -18; p.earR = 18
		"work":
			p.bob = 6; p.legL = [-8, -4, -12]; p.legR = [8, -4, 12]
			if work_react_until > 0:
				match work_react_kind:
					"laugh": p.bob = 6 + absf(sin(t * 18)) * 3; p.headR = sin(t * 9) * 4
					"gasp", "hide": p.headY = -5; p.earL = -14; p.earR = 14
					"tantrum": p.headR = sin(t * 16) * 6
					_: p.headR = sin(t * 2.5) * 3
			match work_phase:
				0:                                                  # typing behind the screen: paws hidden, arms bobbing in turn
					if watching:                                    # your pointer's here: paws still, eyes on you
						p.armL = REACH; p.armR = -REACH
						rig.props.type_lines.visible = false
						p.headR = clampf((cur.x - position.x) / 40, -5, 5)
					else:
						var k := sin(t * 22)
						p.armL = REACH + k * 7; p.armR = -REACH + k * 7
						rig.props.type_lines.visible = fmod(t, .5) < .3
					p.headY = sin(t * 2.2) * 1.5
				1:                                                  # thinking: eyes drift up-right, little tilt
					p.armR = -REACH
					p.headR = -4 + sin(t * .7) * 2
					rig.face.look = [10 + sin(t * .9) * 2, -10 + cos(t * .6) * 1.5]
				2:                                                  # nodding: two slow "mm. mm." nods, a pause, again
					var c := fmod(st, 3.0)
					var n := pow(sin(c / 1.6 * PI * 2), 2) if c < 1.6 else 0.0
					p.headY = 10 * n; p.bob = 6 + 2 * n; p.headR = 2 - 3 * n
		"tea":
			p.bob = 6; p.legL = [-8, -4, -12]; p.legR = [8, -4, 12]; p.headR = -4; p.armL = -10
			rig.props.tea_steam.position = rig.prop_base.tea_steam + Vector2(0, -fmod(t * 10, 8))
		"stretch":
			var y := sin(minf(st / 1.2, 1) * PI * .5)
			p.bob = 4 - 6 * y; p.breathe = .04 * y; p.headR = sin(t * 2) * 2
		"hello":
			var w := sin(t * 11)
			p.armR = -160 + w * 28; p.armL = 160 + w * 28; p.headR = 6 + sin(t * 3) * 2     # paws up high, waving side to side
			p.bob = -absf(sin(st * 5)) * 5
			if st > 1.6: rig.face.eyeL = "happy"; rig.face.eyeR = "happy"     # the wink melts into a big happy squint
		"lowbat":
			p.bob = 8; p.armL = -30; p.armR = 30; p.headR = 5; p.legL = [-10, -6, -16]; p.legR = [10, -6, 16]
		"charged":
			var hop := absf(sin(st * 8))
			p.bob = -hop * 12; p.armL = 140 + sin(t * 12) * 10; p.armR = -140 - sin(t * 12) * 10
		"grump":
			var s := sin(t * 8)
			p.rock = s * 3; p.bob = -absf(s) * 3; p.legL = [0, -maxf(0, s) * 15, 0]; p.legR = [0, -maxf(0, -s) * 15, 0]
			p.armL = -55; p.armR = 55; p.headR = -5; p.earL = -8; p.earR = 8
		"yawn":
			var y := sin(minf(st / 1.6, 1) * PI)
			p.bob = 6; p.armL = 90 * y; p.armR = -90 * y; p.headR = -6 * y; p.breathe = .04 * y
		"mischief":
			if rig.face_name() in ["smug", "sideeye"]:
				p.rock = sin(t * 30) * 1.4; p.armL = -40 + sin(t * 16) * 10; p.armR = 40 - sin(t * 16) * 10
			else:
				p.armR = -30; p.rock = sin(t * 3) * 3
		"royal":
			var bow := clampf(sin(minf(st, 2.4) / 2.4 * PI), 0, 1)
			p.headY = bow * 10; p.armR = -62; p.armL = 6
			if st > 2.6 and rig.face_name() == "royal": rig.set_face("proud")
		"pet":
			var w := sin(t * 9)
			p.rock = w * 4; p.headR = w * 4; p.earL = -10 + w * 6; p.earR = 10 + w * 6; p.armL = 20; p.armR = -20
		"annoyed", "hmph":
			p.headR = 0.0 if state == "hmph" else -4.0; p.armL = -55; p.armR = 55; p.earL = -6; p.earR = 6
			if state == "annoyed": p.rock = sin(t * 40) * 1.2
		"dizzy":
			p.rock = sin(t * 5) * 7; p.headR = sin(t * 5 + 1) * 8
			rig.place_stars(t, 200, 50, 100, 18, 4.5)
		"debugPass", "jump":
			p.armL = 110 + sin(t * 20) * 15; p.armR = -110 - sin(t * 20) * 15
		"eyeroll", "face", "boop":
			match rig.face_name():
				"giggle": p.rock = sin(t * 24) * 2.5
				"love": p.rock = sin(t * 9) * 3
				"shocked": p.armL = 70; p.armR = -70
				"hmph", "annoyed": p.armL = -55; p.armR = 55
				"debugging": p.armL = -30; p.armR = 30
		"idle":
			if st > 1.2 and st < 1.9:
				p.headR = 5; p.earR = 10
		"attention":
			var w := sin(t * 14)
			if absf(walk_target - position.x) > 60:
				var s := sin(t * 11)
				p.rock = s * 6; p.bob = -absf(s) * 6; p.legL = [0, -maxf(0, s) * 10, 0]; p.legR = [0, -maxf(0, -s) * 10, 0]; p.armR = -95 + w * 20
			else:
				p.armR = -100 + w * 28; p.bob = -absf(sin(t * 7)) * 8; p.earL = w * 6
		"tantrum":
			var s := sin(t * 16)
			p.legL = [0, -maxf(0, s) * 18, 0]; p.legR = [0, -maxf(0, -s) * 18, 0]; p.bob = -absf(s) * 3
			p.armL = 60 + sin(t * 20) * 50; p.armR = -60 - sin(t * 20 + 1) * 50; p.headR = sin(t * 13) * 7; p.rock = s * 3
			p.earL = -12; p.earR = 12
		"sulk":
			p.armL = -55; p.armR = 55; p.headR = -12; p.earL = 14; p.earR = -14
		"sad":
			var b := sin(t * 1.2)
			p.headR = 4; p.headY = 9 + b * 1.5; p.earL = 26; p.earR = -26; p.armL = -14; p.armR = 14; p.breathe = b * .02
		"cry":
			var h := sin(t * 9)
			p.bob = 10; p.legL = [-14, -10, -24 + sin(t * 7) * 10]; p.legR = [14, -10, 24 - sin(t * 7) * 10]
			p.headR = h * 4; p.headY = absf(h) * 3; p.earL = 22; p.earR = -22; p.armL = -95 + h * 8; p.armR = 95 - h * 8; p.rock = h * 1.5
		"reunion":
			var w := sin(t * 10)
			p.armL = 115 + w * 12; p.armR = -115 - w * 12; p.rock = w * 4; p.earL = -10; p.earR = 10
		"kiss":
			var k := clampf(st / .6, 0, 1)
			p.armR = -150 * k if st < .7 else -150 + (st - .7) * 200; p.headR = -4
		"joy":
			var s := sin(t * 11)
			p.rock = s * 7; p.bob = -absf(s) * 11; p.headR = -s * 4; p.legL = [0, -maxf(0, s) * 12, -s * 5]; p.legR = [0, -maxf(0, -s) * 12, -s * 5]
			p.armL = 70 + s * 25; p.armR = -70 + s * 25; p.earL = s * 9; p.earR = s * 9
		"missing":
			var b := sin(t * .9)
			p.headR = b * 9; p.headY = 6; p.earL = 18; p.earR = -18; p.armL = -14; p.armR = 14
			rig.face.look = [b * 9, -2]; p.breathe = sin(t * 1.1) * .02
		"cozy":
			var b := sin(t * 1.6)
			p.bob = 10; p.legL = [-14, -10, -24 + b * 6]; p.legR = [14, -10, 24 - b * 6]; p.rock = b * 3; p.headR = 5 + b * 3
			p.armL = -38; p.armR = 38; p.earL = -4; p.earR = 4
		"laugh":
			var s := sin(t * 26)
			p.rock = -6 + s * 3; p.headR = -6 + s * 3; p.armL = -40 + s * 8; p.armR = 40 - s * 8; p.bob = -absf(sin(t * 13)) * 4
			p.legL = [0, 0, s * 6]; p.legR = [0, 0, -s * 6]; p.earL = s * 8; p.earR = -s * 8
		"hide":
			p.rock = sin(t * 40) * 1.5; p.armL = -150; p.armR = -20.0 if st > 1.8 else 150.0; p.earL = -14; p.earR = 14
		"gasp":
			p.armL = 75 + sin(t * 30) * 4; p.armR = -75 - sin(t * 30) * 4; p.earL = -16; p.earR = 16; p.headR = -4
		"hug":
			var w := sin(t * 6)
			p.armL = 105 + w * 10; p.armR = -105 - w * 10; p.rock = w * 2
	rig.show_stars(state in ["dizzy", "chakkar"] or (state == "held" and dizzy_held))
	# the nose bubble is a sleeping thing only
	var ph2 := fmod(t, 3.0) / 3.0
	rig.snot_r = (4.0 if ph2 < .45 else 4 + 13 * sin((ph2 - .45) / .55 * PI)) if state == "sleep" else 0.0
	# paws up high while dancing (the arms are too short to clear the big head by rotation alone)
	arms_up = lerpf(arms_up, 1.0 if state in ["twirl", "ballet", "hello"] else 0.0, minf(1, dt * 12))
	p.armsUp = arms_up
	# dancing round: far side = smaller, and it faces away for a moment
	depth = 1.0
	var back := false
	if state == "twirl":
		depth = 1 + .12 * cos(tw_a)
		back = sin(tw_a) * twirl_dir > .55
	var turn := 1.0                                                 # pirouette: squash sideways as it turns
	if state == "ballet":
		turn = maxf(.16, absf(cos(pirouette)))
		back = cos(pirouette) < 0
	rig.set_back(back)
	var sideways := state in ["walk", "joy"] and grab == Vector2.INF
	if sideways != rig.side_on: rig.set_side(sideways)
	if sideways: rig.apply_side(walk_kind(), t, dt)

	rig.scale = Vector2(scale_k() * flip, scale_k())
	if grab != Vector2.INF:
		body.transform = Transform2D(deg_to_rad(swing), grab) * Transform2D(0, -grab)
	elif rot != 0:
		var c := Vector2(0, -H() * .45)
		body.transform = Transform2D(deg_to_rad(rot), c) * Transform2D(0, -c)
	else:
		body.transform = Transform2D.IDENTITY.scaled(Vector2(depth * turn, depth))
	rig.apply_pose(p, sq, on != "", dt)
