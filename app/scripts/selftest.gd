extends Node
## Scripted self-tests: drive PiaPia with a pretend cursor (and pretend windows), save screenshots, quit.
##   godot --path app -- --test=NAME --shots=/some/dir
## NAME: basic · windows · dance · lead · mood · terminal · all

var m: Node                        # main.gd
var p: Node                        # the panda
var dir := ""


func run(main: Node, name: String, shots: String) -> void:
	m = main
	p = main.panda
	dir = shots
	DirAccess.make_dir_recursive_absolute(dir)
	await _wait(.2)
	var names := ["basic", "hello", "menu", "modes", "casualwork", "windows", "climb", "taskbar", "dance", "ballet", "walk", "work", "switch", "breaks", "standby", "kisses", "battery", "lead", "terminal", "mood"] if name == "all" else [name]
	for n in names:
		print("== ", n)
		await call("_t_" + n)
	print("== done")
	get_tree().quit()


func _wait(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir.path_join(n + ".png"))
	note(n)


func note(n: String) -> void:
	print("  %-22s state=%-10s face=%-10s on=%-5s x=%4d y=%4d  %s" % [n, p.state, p.rig.face_name(), p.on, int(p.position.x), int(p.position.y), p.mood.describe()])


func expect(ok: bool, what: String) -> void:
	print("  ", "PASS " if ok else "FAIL ", what)


## Put it down standing on the floor at x, calm.
## Wait until the panda is in one of these states (or give up after `secs`).
func _until_state(states: Array, secs: float) -> void:
	var t0: float = m.clock
	while m.clock - t0 < secs and not p.state in states:
		await _frames(1)


func reset(x: float) -> void:
	m.fake_windows = null
	m.fake_bars = null
	m.bar_raise = 0
	m.terminal.claude_busy_since = -1
	m.terminal.busy_sessions.clear()
	m.fake_work = null
	p.mode = "casual"; p.kiss_next = false; p.term_away = 0; p.was_idle = false
	p.brk = ""; p.snacked = false; p.by_step = ""; p.by_left = 0; p.commuting = false; p.dance_left = 0
	p.menu_nap = false; p.work_react_until = 0; p.work_nap = false
	m.fake_battery = null
	p.mood.feeling = "happy"
	p.position = Vector2(x, m.floor_y())
	p.on = "floor"
	p.win_id = -1
	p.vel = Vector2.ZERO
	p.rot = 0
	p.leading = false
	p.mood.lonely = 0
	p.mood.stage = 0
	p.mood.phase = ""
	p.go("idle")
	p.st_dur = 99


## A spot on the panda, given as it was at its original 210 px size (scaled to its size now).
func at(dx: float, dy: float) -> Vector2:
	return p.position + Vector2(dx, dy) * (p.W() / 210.0)


func cursor(at: Vector2) -> void:
	m.cur = at


# ---------------------------------------------------------------- tests

func _t_basic() -> void:
	await _wait(1.8)
	await shot("basic_01_landed")
	reset(450)
	cursor(at(0, -120))
	p.pointer_down(m.cur)
	p.pointer_up(m.cur, Vector2.ZERO)
	await _wait(.4)
	await shot("basic_02_boop")
	reset(450)
	for i in 90:
		cursor(at(cos(i * .5) * 40, -170 + sin(i * .5) * 20))
		await _frames(1)
	expect(p.state == "pet", "rubbing its head pats it")
	await shot("basic_03_pet")
	reset(450)
	cursor(at(0, -10))
	p.pointer_down(m.cur)
	p.pointer_up(m.cur, Vector2.ZERO)
	await _wait(.5)
	expect(p.state == "jump" or p.state == "fall", "clicking its feet makes it jump")
	await _wait(1.5)
	reset(450)
	cursor(at(0, -100))
	m.pressed = true
	p.pointer_down(m.cur)
	for i in 10:
		cursor(m.cur + Vector2(0, -15))
		await _frames(1)
	m.pressed = false
	p.pointer_up(m.cur, Vector2(1800, -900))
	await _wait(.3)
	await shot("basic_04_thrown")
	await _wait(2.4)
	await shot("basic_05_after_throw")


func _t_windows() -> void:
	reset(200)
	var w := {"id": 7, "x": m.area.position.x + 300, "y": m.area.position.y + 330, "w": 460, "h": 260, "focus": true, "term": true}
	m.fake_windows = [w]
	p.position = Vector2(520, 60)
	p._leave_ground()
	p.go("fall")
	await _wait(1.2)
	expect(p.on == "win", "falls onto the window and stands on it")
	await shot("win_01_on_window")
	p.go("idle")
	p.st_dur = 99
	var x0: float = p.position.x
	for i in 30:                                          # drag the window right and up: it rides along
		w.x += 6
		w.y -= 2
		await _frames(1)
	expect(absf(p.position.x - (x0 + 180)) < 3 and p.on == "win", "rides the window when it's dragged")
	await shot("win_02_riding")
	await _wait(1.0)
	p.position.x = w.x - m.area.position.x + w.w - 60     # stand near the right edge, then shrink fast
	p.go("idle")
	p.st_dur = 99
	for i in 8:
		w.w -= 30
		await _frames(1)
	expect(p.state == "flee", "a fast shrink makes it flee")
	await shot("win_03_flee")
	await _wait(1.5)
	p.position.x = w.x - m.area.position.x + w.w - 50     # slow shrink -> grumpy stomp
	p.go("idle")
	p.st_dur = 99
	for i in 30:
		w.w -= 2
		await _frames(1)
	expect(p.state == "grump", "a slow shrink makes it grumpy")
	await shot("win_04_grump")
	await _wait(1.5)
	p.go("idle")
	p.st_dur = 99
	for i in 20:                                          # window grows taller: carried up, then hops
		w.y -= 5
		w.h += 5
		await _frames(1)
	var hopped := false
	for i in 40:
		hopped = hopped or (p.on == "" and p.jumping)
		await _frames(1)
	expect(hopped, "hops when the window top rises under it")
	await shot("win_05_hop")
	await _wait(1.2)
	p.go("walk")                                          # walk off the edge -> edge wobble -> slip (or go back)
	p.must_slip = true
	p.walk_target = w.x - m.area.position.x - 60
	await _wait(5)
	note("win_06_after_edge")
	reset(200)
	m.fake_windows = [w]
	p.position = Vector2(w.x - m.area.position.x + 150, w.y - m.area.position.y)
	p.on = "win"
	p.win_id = 7
	p.last_win = Rect2()
	await _frames(3)
	m.fake_windows = []                                   # window closed: it falls
	await _frames(2)
	expect(p.on == "" or p.state == "fall", "falls when its window closes")
	await _wait(1.2)
	await shot("win_07_window_closed")
	# gentle release a bit into a window's top -> sits on it
	m.fake_windows = [w]
	reset(100)
	m.fake_windows = [w]
	cursor(at(0, -100))
	m.pressed = true
	p.pointer_down(m.cur)
	var target := Vector2(w.x - m.area.position.x + 150, w.y - m.area.position.y + 20) + Vector2(0, -100)
	cursor(m.cur + Vector2(8, 0))                         # a real drag starts with a small move
	await _frames(2)
	target += m.cur - p.position - Vector2(0, -100)
	for i in 30:
		cursor(m.cur.lerp(target, .2))
		await _frames(1)
	await _wait(.3)
	m.pressed = false
	p.pointer_up(m.cur, Vector2.ZERO)
	await _frames(3)
	expect(p.on == "win", "a gentle drop onto a window sits on it")
	await shot("win_08_placed")


func _t_dance() -> void:
	reset(500)
	var c: Vector2 = p.position + Vector2(0, -p.H() * .2)
	for i in 60:                                          # circle round its belly
		cursor(c + Vector2.from_angle(i * .2) * p.W() * .45)
		await _frames(1)
		if p.state in ["twirl", "ballet"]:
			break
	expect(p.state in ["twirl", "ballet"], "circling its belly makes it dance")
	await _wait(.9)
	await shot("dance_01")
	await _wait(.6)
	await shot("dance_02")
	await _wait(2.4)
	await shot("dance_03_end")


func _t_ballet() -> void:
	reset(500)
	var x0: float = p.position.x
	p.dance("twirl")
	var far := 0.0
	for i in 200:
		await _frames(1)
		far = maxf(far, absf(p.position.x - x0))
	expect(far < p.W() * .5, "the circle dance stays close to where it stood (%d px)" % far)
	reset(500)
	p.dance("ballet")
	var seen_back := false
	for i in 40:
		await _frames(2)
		seen_back = seen_back or p.rig.back
		if i == 6: await shot("ballet_01")
		if i == 14: await shot("ballet_02")
	expect(p.state == "ballet" and seen_back, "the pirouette spins on the spot, turning its back")
	expect(absf(p.position.x - 500) < 2, "the pirouette doesn't move")
	await _wait(2.5)
	expect(p.state != "ballet", "the pirouette ends")


func _t_hello() -> void:
	reset(400)
	p.go("hello")
	await _wait(.5)
	expect(p.state == "hello" and p.rig.face_name() == "wink", "on opening: waves hi with a wink")
	await shot("hello_01_wink")
	await _wait(1.6)
	await shot("hello_02_wave")
	await _wait(1.6)
	expect(p.state != "hello", "then gets on with its day")


func _t_menu() -> void:
	reset(400)
	var ok := true
	for id in m.KEYS:
		ok = ok and m.menu.get_item_accelerator(m.menu.get_item_index(id)) == m.KEYS[id]
	expect(ok, "menu shows the shortcuts: Ctrl+Alt+F feed, N nap, B dance, W work, C casual, P preview, Q quit")
	_ev('{"k":"key","a":"work","t":%d}' % int(Time.get_unix_time_from_system()))
	await _wait(.6)
	expect(p.mode == "work", "Ctrl+Alt+W from the keyboard: work mode")
	_ev('{"k":"key","a":"casual","t":%d}' % int(Time.get_unix_time_from_system()))
	_ev('{"k":"key","a":"work","t":%d}' % int(Time.get_unix_time_from_system() - 3600))
	await _wait(.6)
	expect(p.mode == "casual", "Ctrl+Alt+C: casual mode (and an old key press from before PiaPia started is ignored)")
	m._on_menu(1)
	await _wait(.4)
	expect(p.state == "sleep" and m.menu.get_item_text(m.menu.get_item_index(1)) == "Wake up", "Nap time: asleep, option now says Wake up")
	await _wait(12)
	p.go("idle")                                        # anything trying to get it up
	m._on_menu(0)
	await _wait(.4)
	expect(p.state == "sleep", "still asleep after 12 s and a snack offer: only you wake it")
	await shot("menu_01_nap")
	m._on_menu(1)
	await _wait(.4)
	expect(p.state == "yawn" and m.menu.get_item_text(m.menu.get_item_index(1)) == "Nap time", "Wake up: yawns, option back to Nap time")
	await _wait(3)
	m._on_menu(0)
	await _wait(.4)
	expect(p.state == "eat", "Feed bamboo: eats")
	var ended := false
	var last_st: float = p.st
	var t0e: float = m.clock
	while m.clock - t0e < 12 and not ended:
		await _frames(1)
		ended = p.state != "eat" or p.st < last_st             # it finished (it may pick bamboo again later)
		last_st = p.st
	expect(ended, "and stops on its own")
	reset(400)
	m._on_menu(2)
	var seen := []
	for i in 160:
		await _wait(.1)
		if p.state in ["twirl", "ballet"] and (seen.is_empty() or seen[-1] != p.state):
			seen.append(p.state)
	expect(seen.size() >= 4 and seen.has("twirl") and seen.has("ballet"), "Dance!: a routine, both twirls taking turns (%s)" % " > ".join(seen))


func _ev(line: String) -> void:
	var f := FileAccess.open(m.terminal.dir.path_join("events.jsonl"), FileAccess.READ_WRITE if FileAccess.file_exists(m.terminal.dir.path_join("events.jsonl")) else FileAccess.WRITE)
	f.seek_end()
	f.store_line(line)
	f.close()


func _t_switch() -> void:
	reset(250)
	p.go("eat")
	await _wait(.3)
	m.fake_work = {"term": true, "idle": 0.0}
	var t0: float = m.clock
	await _until_state(["walk", "work"], 2)
	var took: float = m.clock - t0
	expect(p.state in ["walk", "work"] and took < .7, "you start working: it drops its bamboo at once (%.2f s)" % took)
	await _until_state(["work"], 6)
	took = m.clock - t0
	expect(p.state == "work" and took < 4.5, "scurries to its laptop (%.1f s across the screen)" % took)
	m.fake_work.term = false
	t0 = m.clock
	while m.clock - t0 < 3 and p.state == "work":
		await _frames(1)
	expect(p.state != "work" and m.clock - t0 < 1.7, "you leave the terminal: it stops working right away (%.2f s)" % [m.clock - t0])
	m.fake_work = null
	_ev('{"k":"claude","e":"prompt","d":{"session_id":"a"}}')
	_ev('{"k":"claude","e":"prompt","d":{"session_id":"b"}}')
	await _wait(.6)
	_ev('{"k":"claude","e":"done","d":{"session_id":"a"}}')
	await _wait(.6)
	expect(m.terminal.claude_busy(), "two Claude sessions, one finishes: Claude still counts as working")
	_ev('{"k":"claude","e":"done","d":{"session_id":"b"}}')
	await _wait(.6)
	expect(not m.terminal.claude_busy(), "both finish: Claude's done")


func _t_breaks() -> void:
	reset(400)
	m.fake_work = {"term": true, "idle": 0.0}
	await _until_state(["work"], 15)
	m.terminal.claude_busy_since = m.clock
	p.work_t = p.WORK_TYPE + 5                                    # would be thinking time...
	p.tea_t = p.TEA_EVERY + 1                                     # ...and tea time
	m.fake_work.idle = 200.0
	await _wait(1)
	expect(p.state == "work" and p.work_phase == 0 and p.rig.arm_p[0].visible, "Claude's working: hands typing the whole time (no thinking, no tea)")
	await shot("breaks_01_claude_typing")
	m.terminal.claude_busy_since = -1
	p.tea_t = 0
	m.fake_work.idle = 0.0
	p.brk = ""
	p.work_t = 0
	await _wait(.5)
	m.fake_work.idle = 90.0
	await _wait(1)
	expect(p.brk == "" and p.work_phase == 0, "a minute and a half without typing: still at it")
	p.brk = "ponder"; p.brk_t = 0
	m.fake_work.idle = 200.0
	await _wait(.6)
	expect(p.state == "work" and p.work_phase == 1, "your break, pondering kind: thinks")
	p.brk_t = p.WORK_THINK + 1
	await _wait(.6)
	expect(p.work_phase == 2, "then nods")
	p.work_t = 0
	m.fake_work.idle = 0.0
	await _wait(.6)
	expect(p.brk == "" and p.work_phase == 0, "you type again: back to typing")
	p.brk = "snack"
	m.fake_work.idle = 200.0
	await _until_state(["tea"], 3)
	expect(p.state == "tea" and absf(p.st_dur - p.BY_DRINK) < 1, "your break, snack kind: drinks first")
	p.st = p.st_dur - .1
	await _until_state(["eat"], 3)
	expect(p.state == "eat" and absf(p.st_dur - p.BY_EAT) < 1, "then eats")
	m.fake_work.idle = 0.0
	await _until_state(["work", "walk"], 3)
	expect(p.state in ["work", "walk"] and p.brk == "", "you start typing: snack down, back to the laptop")
	m.fake_work = null


func _t_kisses() -> void:
	reset(400)
	p.pat_kiss = 1.0
	p.go("pet")
	await _until_state(["kiss"], 6)
	expect(p.state == "kiss", "after you pat its head: blows a kiss")
	await _wait(.9)
	await shot("kisses_01_after_pat")
	p.pat_kiss = .45
	reset(400)
	m.fake_work = {"term": false, "open": true, "idle": 0.0}
	p.go("idle")
	await _wait(.3)
	p.term_away = 130
	m.fake_work = {"term": true, "idle": 0.0}
	await _until_state(["kiss"], 3)
	expect(p.state == "kiss", "back at the terminal after a while: a kiss first")
	await _until_state(["walk", "work"], 5)
	expect(p.state in ["walk", "work"], "then off to work")
	reset(400)
	m.fake_work = {"term": true, "idle": 0.0}
	await _until_state(["work"], 15)
	m.fake_work.idle = 430.0
	await _wait(1.5)
	m.fake_work.idle = 0.0
	await _until_state(["kiss"], 5)
	expect(p.state == "kiss", "you've been away 7 minutes, you come back: a kiss")
	await _until_state(["work"], 5)
	expect(p.state == "work", "then back to work")
	m.fake_work = null


func _t_standby() -> void:
	reset(400)
	m.fake_work = {"term": false, "open": true, "idle": 0.0}
	p.by_again = -1e9
	p.go("idle")
	await _wait(2)
	expect(p.state != "tea", "you just stepped away: no drinking yet")
	p.term_away = p.STANDBY_AFTER + 1
	await _until_state(["tea"], 7)
	expect(p.state == "tea" and p.by_step == "drink" and absf(p.st_dur - p.BY_DRINK) < 1, "terminal open, you're elsewhere: sips from its cup for 5 min")
	await shot("standby_01_drink")
	p.st = p.st_dur - .1
	await _until_state(["eat"], 3)
	expect(p.state == "eat" and absf(p.st_dur - p.BY_EAT) < 1, "then eats bamboo for 5 min")
	if p.state != "eat" or absf(p.st_dur - p.BY_EAT) >= 1: print("    by_step=%s by_left=%s st=%s st_dur=%s stage=%s phase=%s" % [p.by_step, p.by_left, p.st, p.st_dur, p.mood.stage, p.mood.phase]); note("eatfail")
	var lonely0: float = p.mood.lonely
	await _wait(2)
	expect(p.mood.lonely <= lonely0 + .01, "doesn't get lonely while it snacks")
	p.st = p.st_dur - .1
	await _until_state(["walk"], 3)
	var x0: float = p.position.x
	var lo := x0
	var hi := x0
	var laps_seen := 0
	Engine.time_scale = 4.0
	var t0: float = m.clock
	while m.clock - t0 < 160 and p.by_step == "patrol":
		lo = minf(lo, p.position.x); hi = maxf(hi, p.position.x)
		await _frames(1)
	Engine.time_scale = 1.0
	expect(hi - lo > m.width() - p.W() * 1.6 and p.state == "attention", "two laps all across the screen, then: notice me! (covered %d of %d px)" % [hi - lo, m.width()])
	await shot("standby_02_attention")
	cursor(Vector2(200, 300))
	t0 = m.clock
	while m.clock - t0 < 5 and absf(p.position.x - 200) > p.W() * .4:
		await _frames(1)
	expect(absf(p.position.x - 200) <= p.W() * .4 and p.state == "attention", "it comes over to sit right under your pointer")
	await _until_state(["kiss"], 8)
	expect(p.state == "kiss" and p.rig.face_name() == "kiss", "and blows you a kiss")
	await _wait(.8)
	await shot("standby_03_kiss")
	m.fake_work = {"term": true, "open": true, "idle": 0.0}
	await _until_state(["walk", "work"], 6)
	expect(p.state in ["walk", "work"] and p.by_step == "", "you come back to the terminal: off to work")
	m.fake_work = null


func _t_modes() -> void:
	reset(300)
	p.spot_x = -1
	m._on_menu(4)
	expect(p.mode == "work" and m.menu.is_item_checked(m.menu.get_item_index(4)), "Work mode picked in the menu")
	var t0: float = m.clock
	while m.clock - t0 < 12 and absf(p.position.x - p.work_spot()) > 14:
		await _frames(1)
	expect(absf(p.position.x - p.work_spot()) <= 14, "no spot picked yet: goes to the bottom-right corner")
	Engine.time_scale = 4.0
	var lo: float = p.position.x
	var hi: float = p.position.x
	t0 = m.clock
	while m.clock - t0 < 60:
		if p.on == "floor": lo = minf(lo, p.position.x); hi = maxf(hi, p.position.x)
		await _frames(1)
	Engine.time_scale = 1.0
	expect(hi - lo < 30, "then a minute of panda life, all right there (moved %d px)" % [hi - lo])
	p.dance_routine()
	var kinds := {}
	for i in 60:
		await _wait(.1)
		if p.state in ["twirl", "ballet"]: kinds[p.state] = true
	expect(not kinds.has("twirl") and kinds.has("ballet"), "dances spin on the spot")
	p.grab = Vector2(0, 0); p.go("held"); p._leave_ground()   # you pick it up...
	p.position = Vector2(350, 200)
	p._release(Vector2.ZERO)                                    # ...and drop it over here
	await _until_state(["land", "idle"], 3)
	await _wait(1)
	var x1: float = p.position.x
	expect(absf(p.spot_x - x1) < 2, "you put it down somewhere: that's its spot now")
	m.fake_work = {"term": true, "idle": 0.0}
	await _until_state(["work", "walk"], 3)
	expect(p.state == "work" and absf(p.position.x - x1) < 14, "you start working: laptop out right at its spot")
	m.fake_work = null
	Engine.time_scale = 4.0
	t0 = m.clock
	lo = p.position.x; hi = p.position.x
	while m.clock - t0 < 40:
		lo = minf(lo, p.position.x); hi = maxf(hi, p.position.x)
		await _frames(1)
	Engine.time_scale = 1.0
	expect(hi - lo < 30, "and it stays there")
	await shot("modes_01_work_spot")
	m._on_menu(5)
	expect(p.mode == "casual" and m.menu.is_item_checked(m.menu.get_item_index(5)), "Casual mode: roams again")
	p.go("idle")
	p.start_walk(x1 - 200)
	await _wait(3)
	expect(absf(p.position.x - x1) > 60, "and it walks about")
	p.spot_x = -1


func _t_casualwork() -> void:
	reset(300)
	p.mode = "casual"
	p.mood.lonely = 400                                          # it's been lonely for a while...
	await _wait(1.5)
	m.fake_work = {"term": true, "idle": 0.0}
	await _until_state(["work"], 10)
	expect(p.state == "work" and p.mood.stage == 0, "casual mode, lonely, you start working: it still sits down to work with you")
	m.fake_work = null


func _t_climb() -> void:
	reset(200)
	var w := {"id": 9, "x": m.area.position.x + 420, "y": m.area.position.y + m.floor_y() - 110, "w": 360, "h": 116, "focus": false, "term": false}
	m.fake_windows = [w]
	p.start_walk(800)
	var landed := false
	for i in 80:
		await _wait(.1)
		if p.on == "win" and p.win_id == 9:
			landed = true
			break
	expect(landed, "a window within jump height: hops up and climbs on")
	await _wait(.3)
	await shot("climb_01_on_top")
	reset(200)
	w.y = m.area.position.y + m.floor_y() - 300                       # too high to reach
	p.start_walk(800)
	var jumped := false
	for i in 40:
		await _wait(.1)
		jumped = jumped or p.on == ""
	expect(not jumped, "a window too high: doesn't try")
	m.fake_windows = null
	for case in [["higher", -60.0, 90.0], ["same height", 0.0, 90.0], ["lower", 160.0, 90.0],
			["200 px higher, overlapping", -200.0, -120.0], ["lower, overlapping", 140.0, -100.0]]:
		reset(200)
		var ax: float = m.area.position.x + 120
		var ay: float = m.area.position.y + 460
		var a := {"id": 21, "x": ax, "y": ay, "w": 330, "h": 300, "focus": false, "term": true}
		var b := {"id": 22, "x": ax + 330 + float(case[2]), "y": ay + float(case[1]), "w": 330, "h": 260, "focus": true, "term": true}
		m.fake_windows = [a, b]
		p.position = Vector2(ax - m.area.position.x + 150, ay - m.area.position.y)
		p.on = "win"; p.win_id = 21; p.vel = Vector2.ZERO; p.jumping = false
		p.last_climb = -1e9
		p.go("idle")
		await _wait(.6)
		p.start_walk(b.x - m.area.position.x + 140)
		var got := false
		for i in 60:
			await _wait(.1)
			if p.on == "win" and p.win_id == 22:
				got = true
				break
		expect(got, "terminal to terminal (%s, gap %d px): hops onto it" % [case[0], case[2]])
		if not got: note("hopfail_" + case[0])
		if case[0] == "higher": await shot("climb_02_hop_across")
	m.fake_windows = null


func _t_taskbar() -> void:
	reset(400)
	await _frames(2)
	var y0: float = p.position.y
	m.fake_bars = [[m.area.position.x, m.area.position.y + m.area.size.y - 48, m.area.size.x, 48]]
	await _wait(.4)
	expect(absf(p.position.y - (y0 - 48)) < 2, "an auto-hiding taskbar slides up: it stands on it")
	await shot("taskbar_01_up")
	m.fake_bars = [[m.area.position.x, m.area.position.y + m.area.size.y - 2, m.area.size.x, 48]]
	await _wait(.4)
	expect(absf(p.position.y - y0) < 2, "the taskbar hides again: back down")
	m.fake_bars = null


func _t_walk() -> void:
	reset(300)
	p.start_walk(700)
	await _frames(3)
	expect(p.rig.side_on and p.walk_kind() == "normal", "walking turns it sideways")
	await _wait(.4)
	await shot("walk_01_normal")
	var x0: float = p.position.x
	p.mood.feeling = "sad"
	await _wait(1)
	var sad_speed: float = p.position.x - x0
	await shot("walk_02_sad")
	expect(p.walk_kind() == "sad" and sad_speed < 55, "sad: a slow droopy waddle (%d px/s)" % sad_speed)
	reset(300)
	p.walk_target = 700
	p.go("joy")
	p.walk_target = 700
	await _wait(.5)
	await shot("walk_03_happy")
	expect(p.rig.side_on and p.walk_kind() == "happy", "after a pat: the happy sway-walk")
	reset(300)
	await _frames(3)
	expect(not p.rig.side_on, "standing still faces you again")


func _t_work() -> void:
	reset(400)
	m.fake_work = {"term": true, "idle": 0.0}
	await _wait(1.3)
	expect(p.state == "walk" and p.commuting, "you start working: it heads for its corner")
	for i in 30:
		if p.state == "work": break
		await _wait(.5)
	expect(p.state == "work" and p.rig.props.laptop.visible and absf(p.position.x - p.work_spot()) < 16,
		"bottom-right corner: gets out its laptop (x=%d of %d)" % [p.position.x, m.width()])
	await _wait(.3)
	expect(p.work_phase == 0 and p.rig.arm_p[0].visible and p.rig.face_name() == "debugging", "loop 1: typing")
	cursor(at(-120, -150))
	await _wait(.4)
	var r0: float = p.rig.arm_p[0].rotation
	await _wait(.2)
	expect(p.watching and not p.rig.props.type_lines.visible and absf(p.rig.arm_p[0].rotation - r0) < .01 and p.rig.look.x < -1 and p.rig.face_name() == "debugging",
		"your pointer comes close: stops typing, same work face, eyes on your pointer")
	await shot("work_01c_watching")
	cursor(Vector2(40, 40))
	await _wait(.4)
	expect(not p.watching, "pointer goes away: back to typing")
	await shot("work_01_typing")
	p.work_t = p.WORK_TYPE - .2
	await _wait(.5)
	expect(p.work_phase == 1 and p.rig.props.think_bubble.visible and p.rig.props.arm_chin.visible, "after 3 min typing: thinking, paw on chin")
	await shot("work_02_thinking")
	p.work_t = p.WORK_TYPE + p.WORK_THINK - .2
	await _wait(.5)
	expect(p.work_phase == 2 and p.rig.props.arms_folded.visible and p.rig.face.eyeL == "closed", "1 min later: nodding, eyes closed, arms folded")
	var lo := 0.0
	var hi := 0.0
	var dips := 0
	var was_down := false
	var t0: float = m.clock
	while m.clock - t0 < 3.0:
		var y: float = p.rig.head_p.position.y - 290
		lo = minf(lo, y); hi = maxf(hi, y)
		if y > 7 and not was_down:
			dips += 1
			if dips == 1: await shot("work_03b_nod_down")
		was_down = y > 7 if y > 7 or y < 2 else was_down
		await _frames(1)
	expect(hi - lo > 8 and dips == 2, "nods twice (mm. mm.), clearly: head dips %d px, %d nods in 3 s" % [hi - lo, dips])
	await _wait(.6)
	await shot("work_03_nodding")
	p.work_t = p.WORK_TYPE + p.WORK_THINK + p.WORK_NOD - .2
	await _wait(.5)
	expect(p.work_phase == 0, "1 min later: back to typing")
	var lonely0: float = p.mood.lonely
	await _wait(1)
	expect(p.mood.lonely <= lonely0, "working together doesn't make it lonely")
	var f := FileAccess.open(m.terminal.dir.path_join("events.jsonl"), FileAccess.WRITE)
	f.store_line('{"k":"cmd","c":"git push --force","x":0}')
	f.close()
	await _wait(.7)
	expect(p.state == "work" and p.rig.face_name() == "shocked" and p.rig.props.laptop.visible, "you force push while it works: gasps, laptop still out")
	await shot("work_01b_react")
	await _until_state(["work"], 1)
	var t0r: float = m.clock
	while m.clock - t0r < 5 and p.work_react_until > 0:
		await _frames(1)
	await _wait(.2)
	expect(p.rig.face_name() == "debugging", "then back to its work face")
	p.tea_t = p.TEA_EVERY - .2
	await _wait(.6)
	expect(p.state == "tea", "every 25 min: bamboo-tea break")
	await shot("work_04_tea")
	await _until_state(["work"], 10)
	expect(p.state == "work", "then back to work")
	p.streak = p.STRETCH_AFTER - .2
	await _until_state(["stretch"], 3)
	expect(p.state == "stretch", "an hour nonstop: stretch")
	await shot("work_05_stretch")
	await _until_state(["work"], 10)
	p.brk = "ponder"; p.brk_t = 0
	m.fake_work.idle = 430.0
	await _until_state(["tea", "sleep"], 3)
	expect(p.state == "tea" and absf(p.st_dur - p.BY_DRINK) < 1, "7 quiet minutes, Claude idle: no nap, it has its drink")
	await shot("work_06_drink")
	p.st = p.st_dur - .1
	await _until_state(["eat"], 3)
	p.st = p.st_dur - .1
	await _until_state(["work", "walk"], 4)
	await _wait(.6)
	expect(p.state == "work" and p.brk == "ponder", "snack done and you're still away: thinks and nods at the laptop")
	m.fake_work.idle = 0.0
	await _until_state(["kiss"], 3)
	var kissed_back: bool = p.state == "kiss"
	await _until_state(["work"], 6)
	await _wait(.4)
	expect(kissed_back and p.state == "work" and p.brk == "", "you're back: a kiss, then typing again")
	m.fake_work.idle = 430.0
	m.terminal.claude_busy_since = m.clock
	await _wait(1.5)
	expect(p.state == "work" and p.work_phase == 0, "7 quiet minutes but Claude's working: keeps typing")
	m.terminal.claude_busy_since = -1
	m.fake_work.idle = 0.0
	m.fake_work.term = false
	await _wait(9.5)
	expect(p.state != "work", "you leave the terminal: back to panda things")


func _t_battery() -> void:
	reset(400)
	m.fake_battery = {"pct": 80, "plugged": false}
	await _wait(.5)
	m.fake_battery = {"pct": 18, "plugged": false}
	await _wait(.3)
	expect(p.state == "lowbat", "battery at 18%: worried")
	var seen := false
	for i in 30:
		await _frames(2)
		seen = seen or p.rig.props.battery_low.visible
	expect(seen, "the red battery blinks")
	await shot("battery_01_low")
	m.fake_battery = {"pct": 18, "plugged": true}
	await _wait(.3)
	expect(p.state == "charged" and p.rig.props.battery_charge.visible, "plugged in: happy dance")
	await shot("battery_02_charged")


func _t_lead() -> void:
	reset(300)
	cursor(at(0, -120))
	p.double_click()
	expect(p.state == "lead", "double-click starts follow mode")
	var x0: float = p.position.x
	for i in 120:                                         # move slowly to the right
		cursor(m.cur + Vector2(3, 0))
		await _frames(1)
	await shot("lead_01_following")
	expect(p.position.x - x0 > 150, "it follows the pointer (moved %d px)" % int(p.position.x - x0))
	p.end_lead()
	await _wait(.3)
	expect(not p.leading, "a click ends follow mode")


func _t_terminal() -> void:
	reset(500)
	var f := FileAccess.open(m.terminal.dir.path_join("events.jsonl"), FileAccess.WRITE)
	f.store_line('{"k":"cmd","c":"sl","x":127}')
	f.close()
	await _wait(.6)
	expect(p.state == "laugh", "a typo makes it laugh")
	await shot("term_01_typo")
	await _wait(3)
	for i in 3:
		f = FileAccess.open(m.terminal.dir.path_join("events.jsonl"), FileAccess.WRITE)
		f.store_line('{"k":"cmd","c":"cargo build","x":101}')
		f.close()
		await _wait(.6)
		note("term_fail_%d" % i)
	expect(p.state == "tantrum", "the same build failing 3 times: tantrum")
	await shot("term_02_tantrum")
	await _wait(4)
	f = FileAccess.open(m.terminal.dir.path_join("events.jsonl"), FileAccess.WRITE)
	f.store_line('{"k":"cmd","c":"git push --force","x":0}')
	f.close()
	await _wait(.6)
	expect(p.state == "gasp", "force push: gasp")
	await shot("term_03_forcepush")
	await _wait(2.5)
	f = FileAccess.open(m.terminal.dir.path_join("events.jsonl"), FileAccess.WRITE)
	f.store_line('{"k":"claude","e":"prompt","d":{"prompt":"why is this STILL not working"}}')
	f.close()
	await _wait(.6)
	note("term_04_prompt")
	await shot("term_04_prompt")


func _t_mood() -> void:
	reset(500)
	p.mood.speed = "demo"
	p.st_dur = 1
	Engine.time_scale = 4.0
	var seen := {}
	var t0: float = m.clock
	while m.clock - t0 < 140:
		m.touch()                                         # you're "around", but not playing with it
		var key: String = p.mood.phase if p.mood.phase != "" else str(p.mood.stage)
		if not seen.has(key):
			seen[key] = true
			await _wait(1.2)
			await shot("mood_%02d_%s" % [seen.size(), key])
		if p.mood.phase == "missing" and p.state == "missing":
			await _wait(1)
			break
		await _frames(1)
	expect(p.mood.phase == "missing", "ignored long enough: cries itself to sleep, wakes up missing you")
	for i in 200:                                         # pat it (it's sitting, so its head is lower)
		cursor(at(cos(i * .5) * 40, -140 + sin(i * .5) * 14))
		await _frames(1)
		if p.state == "reunion":
			break
	expect(p.state == "reunion", "a pat after missing you = reunion")
	await _wait(.8)
	await shot("mood_reunion")
	t0 = m.clock
	while m.clock - t0 < 60 and p.mood.phase != "":
		var key: String = "phase_" + p.mood.phase
		if not seen.has(key):
			seen[key] = true
			await _wait(1.2)
			await shot("mood_" + key)
		await _frames(1)
	expect(p.mood.phase == "", "joy -> snack -> cozy -> back to normal")
	Engine.time_scale = 1.0
	p.mood.speed = "real"
