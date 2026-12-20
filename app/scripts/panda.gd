extends Node2D
## PiaPia: physics + behaviour brain (ported from prototype/index.html).
## Position is its feet, in window coordinates. Milestone 1: desktop floor, walls, lift/throw/tumble,
## the everyday panda behaviours, clicks, patting, jumping, chakkar, and the speech pacing rules.

const Rig := preload("res://scripts/rig.gd")

signal said(text: String)

var world: Node                    # main.gd: floor_y(), width(), cursor(), speech, particles
var rig: Node2D
var body: Node2D                   # carries tumble / swing rotation
var size_px := 210.0               # on-screen width of the panda

# physics state (same names as the prototype's P)
var on_ground := false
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
var dizzy_held := false
var heading_acc := 0.0
var last_heading := INF

# behaviour state
var state := "fall"
var st := 0.0
var st_dur := 0.0
var t := 0.0
var walk_target := 0.0
var clicks := []
var rub := 0.0
var grab := Vector2.INF            # grab offset from feet while held; INF = not held
var down_at := Vector2.INF
var jump_timer := -1.0
var after_chakkar := ""
var last_pet_end := -1e9
var hurt_t := -1e9
var snore_cycle := -1
var pending_next: Callable


func setup(w: Node) -> void:
	world = w
	body = Node2D.new()
	add_child(body)
	rig = Rig.new()
	body.add_child(rig)
	set_size(size_px)
	position = Vector2(world.width() * .3, -200)
	rig.set_face("shocked")
	go("fall")


func set_size(px: float) -> void:
	size_px = px


func scale_k() -> float:
	return size_px / 400.0


func height_px() -> float:
	return size_px * 420.0 / 400.0


## Top of the head in window coordinates (where the speech bubble goes).
func head_top() -> Vector2:
	return position + Vector2(0, -height_px() * .86)


func say(key: String, secs: float = 2.6, vars: Dictionary = {}, force: Variant = null) -> bool:
	return world.speech.say(key, secs, vars, force)


func puff(kind: String, offset: Vector2, life: float = 1.5, text: String = "", size: float = 18, color: Color = Color("#8E7CC3")) -> void:
	world.particles.spawn(kind, position + offset * scale_k() * 2, life, text, size, color)


# ================================================================ states

func go(s: String, dur: float = 0.0) -> void:
	state = s
	st = 0.0
	st_dur = dur
	_on_enter(s)


func _on_enter(s: String) -> void:
	rig.set_bamboo(-1 if s != "eat" else 200)
	rig.show_stars(s == "dizzy" or s == "chakkar")
	match s:
		"idle":
			rig.set_face("neutral")
			st_dur = randf_range(3, 5.5)
		"walk":
			rig.set_face("neutral")
		"eat":
			rig.set_face("content")
			st_dur = 7
			if randf() < .5: say("eat")
		"sleep":
			rig.set_face("asleep")
			st_dur = 9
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
		"boop":
			var r := randf()
			rig.set_face("giggle" if r < .55 else ("wink" if r < .8 else "eyeroll"))
			st_dur = 1.8 if rig.face_name() == "eyeroll" else 1.2
			sq = .22
			if rig.face_name() == "eyeroll": say("eyeroll")
			elif randf() < .6: say("boop")
			if rig.face_name() == "giggle": notes()
		"annoyed":
			rig.set_face("annoyed")
			st_dur = 2.6
			say("annoyed", 2.6)
		"hmph":
			rig.set_face("hmph")
			st_dur = 2.4
			say("hmph")
		"tantrum":
			rig.set_face("hmph", {"eyeL": "squint", "eyeR": "squint", "mouth": "wail"})
			st_dur = 3.6
			say("tantrum", 3)
		"held":
			rig.set_face("shocked")
			say("held")
		"fall":
			if jumping: rig.set_face("giggle", {"fx": ["sparkle"]})
			elif thrown == "" and not ["shocked", "innocent", "smug"].has(rig.face_name()): rig.set_face("shocked")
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
		"laugh":
			rig.set_face("laugh")
			st_dur = 2.4
		"kiss":
			rig.set_face("kiss")
			st_dur = 1.6
			say("kiss")
		"face":
			st_dur = 3


func _end() -> void:
	var prev := state
	if pending_next.is_valid():
		var f := pending_next
		pending_next = Callable()
		f.call()
		return
	if randf() < .05:
		say("love", 2.6)
		go("kiss")
		return
	_next_behaviour(prev)


## Real panda nature: lots of eating, food-coma naps, slow walks. Fewer actions, each clearly visible.
func _next_behaviour(prev: String) -> void:
	if prev == "eat" and randf() < .6:
		go("sleep")
		return
	if prev == "sleep":
		go("yawn")
		return
	var w := [["walk", 30], ["eat", 28], ["idle", 26], ["sleep", 10], ["mischief", 5], ["royal", 1]]
	var total := 0.0
	for x in w: total += x[1]
	var r := randf() * total
	for x in w:
		r -= x[1]
		if r < 0:
			if x[0] == "walk": start_walk()
			else: go(x[0])
			return


func start_walk(x: float = NAN) -> void:
	walk_target = x if not is_nan(x) else clampf(position.x + randf_range(-320, 320), 80, world.width() - 80)
	go("walk")


func notes() -> void:
	for i in 2:
		puff("text", Vector2(randf_range(-40, 50), -360), 1.4, ["♪", "♫"].pick_random(), 20, Color("#8E7CC3"))


# ================================================================ input (from main.gd)

func pointer_down(p: Vector2) -> void:
	down_at = p


func pointer_move(p: Vector2, buttons: int, ptr_vel: Vector2) -> void:
	if down_at != Vector2.INF and grab == Vector2.INF and p.distance_to(down_at) > 6:
		_start_hold(p)
	if grab != Vector2.INF:
		position = p - grab
		# swinging it round and round (smooth turning of the drag path) -> chakkar
		if ptr_vel.length() > 250:
			var h := ptr_vel.angle()
			if last_heading != INF:
				var d := wrapf(h - last_heading, -PI, PI)
				if absf(d) < 1.2: heading_acc += d
			last_heading = h
		if absf(heading_acc) > 3 * PI and not dizzy_held:
			dizzy_held = true
			rig.set_face("dizzy", {"fx": []})
			say("chakkar", 2.6)
		return
	if buttons == 0:
		# rubbing / circling on its head = patting
		var sp: Vector2 = rig.to_svg(p)
		if sp.y < 230 and ptr_vel.length() < 3000:
			rub += ptr_vel.length() * get_process_delta_time()
		if rub > 420 and not ["pet", "held", "fall"].has(state):
			rub = 0
			var cont := t - last_pet_end < 3
			go("pet")
			say("petAfterHurt" if t - hurt_t < 90 else "pet", 2.6, {}, null if cont else true)


func pointer_up(p: Vector2, ptr_vel: Vector2) -> void:
	if grab != Vector2.INF:
		_release(ptr_vel)
	elif down_at != Vector2.INF:
		_click(p)
	down_at = Vector2.INF


func _start_hold(p: Vector2) -> void:
	jump_timer = -1
	grab = p - position
	heading_acc = 0
	last_heading = INF
	dizzy_held = false
	on_ground = false
	vel = Vector2.ZERO
	go("held")


func _release(ptr_vel: Vector2) -> void:
	grab = Vector2.INF
	vel = ptr_vel.clamp(Vector2(-2600, -2600), Vector2(2600, 2600))
	swing = 0
	var spd := vel.length()
	thrown = "hard" if spd > 900 else ("soft" if spd > 450 else "")
	jumping = false
	spin = clampf(vel.x * .5 + (randf() - .5) * spd * .35, -1400, 1400) if thrown != "" else 0.0
	rot_total = 0
	if thrown == "hard":
		say("thrown", 1.2)
		rig.set_face("shocked")
	go("fall")


func _click(p: Vector2) -> void:
	var now := t
	clicks = clicks.filter(func(c): return now - c < 2.0)
	clicks.append(now)
	if state == "sleep":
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
	var sp: Vector2 = rig.to_svg(p)
	if sp.y > 365 and on_ground and not ["jump", "fall", "chakkar"].has(state):
		jump_timer = .3              # tapped its feet -> hop! (waits a moment: a double-click means something else)
		return
	go("boop")


# ================================================================ update

func tick(dt: float) -> void:
	t += dt
	st += dt
	rub = maxf(0, rub - dt * 180)
	if jump_timer > 0:
		jump_timer -= dt
		if jump_timer <= 0 and on_ground and grab == Vector2.INF:
			go("jump")
	_physics(dt)
	_pose(dt)


func _physics(dt: float) -> void:
	var fy: float = world.floor_y()
	var cur: Vector2 = world.cursor()
	var ptr_vel: Vector2 = world.pointer_velocity()

	if state == "held":
		var target := clampf(-ptr_vel.x * .022, -38, 38)
		swingv += ((target - swing) * 60 - swingv * 7) * dt
		swing += swingv * dt
		if not dizzy_held:
			if st > 1 and rig.face_name() == "shocked": rig.set_face("innocent")
			if st > 4 and rig.face_name() == "innocent":
				rig.set_face("content", {"mouth": "smirk"})
				say("heldLong")
		return
	swing = lerpf(swing, 0, dt * 10)

	if not on_ground:
		if state != "fall" and state != "jump": go("fall")
		if state == "fall":
			var py := position.y
			vel.y += 2400 * dt
			position += vel * dt
			if spin != 0:
				rot += spin * dt
				rot_total += absf(spin * dt)
				spin *= 1 - dt * .25
			sq = lerpf(sq, -clampf(absf(vel.y) / 7000, 0, .14), dt * 12)
			var half := size_px * .26
			if position.x < half:
				position.x = half
				_wall_hit()
			if position.x > world.width() - half:
				position.x = world.width() - half
				_wall_hit()
			if position.y - height_px() < 0 and vel.y < 0: vel.y *= -.3
			if position.y >= fy:
				position.y = fy
				if vel.y > 1100 and not bounced:
					vel.y = -vel.y * .28
					vel.x *= .5
					bounced = true
					sq = .3
					spin *= -.6
					return
				_land(vel.y)
		return

	position.y = fy
	if on_ground and rot != 0:
		rot = lerpf(rot, 0, minf(1, dt * 14))
		if absf(rot) < .5: rot = 0

	match state:
		"walk":
			var dir := signf(walk_target - position.x)
			if dir == 0: dir = 1
			flip = int(dir)
			position.x += dir * 72 * dt
			if randf() < dt * .9: puff("text", Vector2(-dir * 60, -20), 1.1, "pia", 13, Color("#B79FC9"))
			if absf(walk_target - position.x) < 4: go("idle")
		"jump":
			sq = .25
			if st > st_dur:
				on_ground = false
				jumping = true
				vel = Vector2(randf_range(-60, 60), -880)
				sq = -.15
				say("jumpHappy", 1.2)
				go("fall")
		"eat":
			if randf() < dt * 1.6: puff("leaf", Vector2(randf_range(-20, 30), -230), 1.3)
			rig.set_bamboo(200 + minf(70, st * 10))
			if st > st_dur: _end()
		"sleep":
			var cyc := int(t / 3.0)
			if cyc != snore_cycle:
				snore_cycle = cyc
				var big := cyc % 3 == 2
				puff("text", Vector2(60, -380), 2.2, "*snore~*" if big else "Zzz", 16 if big else 26, Color("#9A8CC0"))
			if st > st_dur: _end()
		"pet":
			if randf() < dt * 5: puff("heart", Vector2(randf_range(-110, 110), -randf_range(320, 400)), 1.5, "", randf_range(14, 26))
			if st > st_dur:
				last_pet_end = t
				_end()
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
		"hurt":
			if randf() < dt * .5: puff("text", Vector2(randf_range(-80, 80), -400), 1.3, ["*sniff*", "..."].pick_random(), 14)
			if st > st_dur: _end()
		_:
			if st_dur > 0 and st > st_dur: _end()

	# eyes follow your cursor (gently), unless the face says otherwise
	var eye := position + Vector2(0, -height_px() * .52)
	var d := cur - eye
	var k := minf(1, d.length() / 160) * 5.5
	rig.look = d.normalized() * k * Vector2(flip, 1) if d.length() > 1 else Vector2.ZERO


func _wall_hit() -> void:
	if absf(vel.x) > 650:
		say("wall", 1.8)
		rig.set_face("shocked")
		sq = -.3
		spin = spin * -.7 + vel.y * .3
	vel.x *= -.35


func _land(impact: float) -> void:
	bounced = false
	on_ground = true
	vel = Vector2.ZERO
	sq = clampf(impact / 3200, .06, .34)
	var was_thrown := thrown
	var jumped := jumping
	thrown = ""
	jumping = false
	var spun := rot_total > 420 or dizzy_held
	rot_total = 0
	spin = 0
	dizzy_held = false
	rot = wrapf(rot, -180, 180)
	if spun:
		after_chakkar = "hurt" if was_thrown == "hard" else ""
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
	elif was_thrown == "soft":
		go("land")
		rig.set_face("hmph")
		say("hurtGentle")
	elif impact > 1500:
		go("dizzy")
	else:
		go("land")


# ================================================================ pose

func _pose(dt: float) -> void:
	if state != "fall":
		sqv += (-sq * 260 - sqv * 14) * dt
		sq += sqv * dt
	var p := {"rock": 0.0, "bob": 0.0, "legL": [0.0, 0.0, 0.0], "legR": [0.0, 0.0, 0.0], "armL": 0.0, "armR": 0.0,
		"headR": 0.0, "headY": 0.0, "earL": sin(t * 1.3) * 2, "earR": -sin(t * 1.1) * 2, "breathe": sin(t * 2.2) * .012}
	match state:
		"walk":
			var s := sin(t * 9.5)
			p.rock = s * 6; p.bob = -absf(s) * 5; p.headR = -s * 2.5
			p.legL = [0, -maxf(0, s) * 9, -s * 4]; p.legR = [0, -maxf(0, -s) * 9, -s * 4]
			p.armL = s * 14; p.armR = s * 14; p.earL = s * 6; p.earR = s * 6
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
				rig.show_stars(true)
				rig.place_stars(t)
		"eat":
			var chomp := fmod(t * 2.6, 1.0) < .5
			p.bob = 10; p.legL = [-14, -10, -24]; p.legR = [14, -10, 24]
			p.armL = -118 + (4 if chomp else -2); p.armR = 118 + (-4 if chomp else 2)
			p.headR = 3 if chomp else -1; p.headY = 3 if chomp else 0
			rig.face.mouth = "chomp" if chomp else "w"
		"sleep":
			var ph := fmod(t, 3.0) / 3.0
			var b := sin(ph * TAU)
			p.bob = 12; p.legL = [-14, -12, -24]; p.legR = [14, -12, 24]; p.headR = 7 + b * 2.5; p.headY = 10 + b * 3
			p.armL = -18; p.armR = 18; p.breathe = b * .035; p.earL = 0; p.earR = 0
			rig.face.mouth = "o" if ph < .45 else "w"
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
		"tantrum":
			var s := sin(t * 16)
			p.legL = [0, -maxf(0, s) * 18, 0]; p.legR = [0, -maxf(0, -s) * 18, 0]; p.bob = -absf(s) * 3
			p.armL = 60 + sin(t * 20) * 50; p.armR = -60 - sin(t * 20 + 1) * 50; p.headR = sin(t * 13) * 7; p.rock = s * 3
			p.earL = -12; p.earR = 12
		"dizzy":
			p.rock = sin(t * 5) * 7; p.headR = sin(t * 5 + 1) * 8
			rig.place_stars(t, 200, 50, 100, 18, 4.5)
		"chakkar":
			var a := t * 4.2
			p.rock = sin(a) * 10; p.headR = sin(a + 1.4) * 12; p.headY = cos(a) * 5
			p.armL = 35 + sin(a * 1.3) * 25; p.armR = -35 + cos(a * 1.1) * 25; p.earL = sin(a) * 12; p.earR = cos(a) * 12
			p.legL = [sin(a) * 6, -maxf(0, sin(st * 3.2)) * 8, 0]; p.legR = [sin(a) * 6, -maxf(0, -sin(st * 3.2)) * 8, 0]
			rig.place_stars(t)
		"hurt":
			var s := sin(t * 7)
			p.bob = 10; p.legL = [-14, -10, -24]; p.legR = [14, -10, 24]; p.armR = -150 + s * 12; p.armL = -12
			p.headR = 6; p.headY = 6; p.earL = 20; p.earR = -20
		"jump":
			p.armL = 110 + sin(t * 20) * 15; p.armR = -110 - sin(t * 20) * 15
		"kiss":
			var k := clampf(st / .6, 0, 1)
			p.armR = -150 * k if st < .7 else -150 + (st - .7) * 200; p.headR = -4
		"laugh":
			var s := sin(t * 18)
			p.rock = s * 3; p.armL = -40 + s * 10; p.armR = 40 - s * 10; p.headR = -6 + s * 3
		"face", "boop":
			match rig.face_name():
				"giggle": p.rock = sin(t * 24) * 2.5
				"love": p.rock = sin(t * 9) * 3
				"shocked": p.armL = 70; p.armR = -70
				"hmph", "annoyed": p.armL = -55; p.armR = 55
		"idle":
			if st > 1.2 and st < 1.9:
				p.headR = 5; p.earR = 10
	if state != "held" and not ["dizzy", "chakkar"].has(state):
		rig.show_stars(false)
	if state == "dizzy" or state == "chakkar":
		rig.show_stars(true)
	# the nose bubble is a sleeping thing only
	var ph2 := fmod(t, 3.0) / 3.0
	rig.snot_r = (4.0 if ph2 < .45 else 4 + 13 * sin((ph2 - .45) / .55 * PI)) if state == "sleep" else 0.0

	# place the whole rig: scale, flip, swing while held, tumble while flying
	rig.scale = Vector2(scale_k() * flip, scale_k())
	var h := height_px()
	var foot := size_px * 400.0 / 400.0 * 1.0    # SVG y=400 is the feet: rig origin
	if grab != Vector2.INF:
		body.transform = Transform2D(deg_to_rad(swing), grab) * Transform2D(0, -grab)
	elif rot != 0:
		var c := Vector2(0, -h * .45)
		body.transform = Transform2D(deg_to_rad(rot), c) * Transform2D(0, -c)
	else:
		body.transform = Transform2D.IDENTITY
	rig.apply_pose(p, sq, on_ground, get_process_delta_time())
