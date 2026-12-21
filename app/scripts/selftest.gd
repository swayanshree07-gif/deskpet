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
	var names := ["basic", "windows", "dance", "ballet", "lead", "terminal", "mood"] if name == "all" else [name]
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
func reset(x: float) -> void:
	m.fake_windows = null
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


func cursor(at: Vector2) -> void:
	m.cur = at


# ---------------------------------------------------------------- tests

func _t_basic() -> void:
	await _wait(1.8)
	await shot("basic_01_landed")
	reset(450)
	cursor(p.position + Vector2(0, -120))
	p.pointer_down(m.cur)
	p.pointer_up(m.cur, Vector2.ZERO)
	await _wait(.4)
	await shot("basic_02_boop")
	reset(450)
	for i in 90:
		cursor(p.position + Vector2(cos(i * .5) * 40, -170 + sin(i * .5) * 20))
		await _frames(1)
	expect(p.state == "pet", "rubbing its head pats it")
	await shot("basic_03_pet")
	reset(450)
	cursor(p.position + Vector2(0, -10))
	p.pointer_down(m.cur)
	p.pointer_up(m.cur, Vector2.ZERO)
	await _wait(.5)
	expect(p.state == "jump" or p.state == "fall", "clicking its feet makes it jump")
	await _wait(1.5)
	reset(450)
	cursor(p.position + Vector2(0, -100))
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
	cursor(p.position + Vector2(0, -100))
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


func _t_lead() -> void:
	reset(300)
	cursor(p.position + Vector2(0, -120))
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
		cursor(p.position + Vector2(cos(i * .5) * 40, -140 + sin(i * .5) * 14))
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
