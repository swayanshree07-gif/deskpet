extends Node2D
## PiaPia's body: a sprite rig that mirrors the prototype's SVG (prototype/index.html) part for part.
## Sprites come from tools/rig/export_rig.mjs. Everything here works in the prototype's SVG units
## (viewBox 0 0 400 420, feet at y = 400), so poses and numbers port over 1:1.

const RIG_DIR := "res://art/rig/"
const EXTRA_DIR := "res://art/extras/"   # diaper, side view, work props (tools/rig/export_extras.mjs)
const INK := Color("#2E2B33")
const LASH := Color("#17121A")

var face_data: Dictionary          # expressions, brows, mouths (app/data/face.json)
var rig: Dictionary                # sprite name -> top-left in SVG units
var extra: Dictionary              # same, for the extra sprites
var tex := {}
var px_scale := 2.0                # sprites are rendered at 2x

# pivots (rotate/translate these) and the sprites that get swapped
var svg: Node2D
var root_p: Node2D
var leg_p := []
var arm_p := []
var head_p: Node2D
var head_c: Node2D
var ear_p := []
var head_spr: Sprite2D
var brows_spr: Sprite2D
var mouth_spr: Sprite2D
var blush_spr: Sprite2D
var glasses_spr: Sprite2D
var monocle_spr: Sprite2D
var bamboo_spr: Sprite2D
var shadow_p: Node2D
var fx := {}
var fx_p := {}
var stars := []
var eyes := []                     # [EyeL, EyeR]
var snot: Node2D
var front := []                   # face bits hidden when it turns its back (dancing round)
var back := false

# extras: props (laptop, tea, battery...) and the side view used for walking
var props := {}                    # name -> Sprite2D
var prop_base := {}                # name -> resting position
var side_p: Node2D                 # side-view root pivot
var side := {}                     # pivots and swappable sprites of the side view
var side_on := false
var side_blink := 0.0
var side_blink_in := 2.0

# the current expression (same fields as the prototype's setFace)
var face := {}
var blink_in := 2.0
var blink := 0.0
var t := 0.0
var snot_r := 0.0
var look := Vector2.ZERO           # where the pupils point (SVG units, max ~5.5)
var gaze_hold := false             # true = the face's own gaze wins (thinking's up-right look); otherwise eyes follow your pointer


func _ready() -> void:
	face_data = _json("res://data/face.json")
	var r: Dictionary = _json(RIG_DIR + "rig.json")
	rig = r.parts
	px_scale = r.scale
	extra = _json(EXTRA_DIR + "rig.json").parts
	_build()
	set_face("neutral")


func _json(path: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(path))


func _tex(n: String) -> Texture2D:
	if not tex.has(n):
		tex[n] = load((RIG_DIR if rig.has(n) else EXTRA_DIR) + n + ".png")
	return tex[n]


## A sprite placed exactly where the prototype draws that part.
func _sprite(parent: Node, n: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.name = n
	s.centered = false
	s.texture = _tex(n)
	s.scale = Vector2.ONE / px_scale
	s.position = _pos(n)
	parent.add_child(s)
	return s


func _pos(n: String) -> Vector2:
	var a: Array = rig[n] if rig.has(n) else extra[n]
	return Vector2(a[0], a[1])


func _swap(s: Sprite2D, n: String) -> void:
	if n == "" or not (rig.has(n) or extra.has(n)):
		s.visible = false
		return
	s.visible = true
	s.texture = _tex(n)
	s.position = _pos(n)


## Pivot node at (x, y) with a content node offset back, so rotating the pivot rotates about (x, y),
## exactly like SVG's rotate(a x y).
func _pivot(parent: Node, x: float, y: float) -> Array:
	var p := Node2D.new()
	p.position = Vector2(x, y)
	parent.add_child(p)
	var c := Node2D.new()
	c.position = Vector2(-x, -y)
	p.add_child(c)
	return [p, c]


func _build() -> void:
	svg = Node2D.new()
	svg.position = Vector2(-200, -400)      # feet (SVG y = 400) sit on this node's origin
	add_child(svg)
	var sh := _pivot(svg, 200, 400)
	shadow_p = sh[0]
	_sprite(sh[1], "shadow")
	var rp := _pivot(svg, 200, 400)
	root_p = rp[0]
	var root_c: Node2D = rp[1]
	_sprite(root_c, "body")
	_sprite(root_c, "diaper")
	for side in ["L", "R"]:
		var lp := _pivot(root_c, 160.0 if side == "L" else 240.0, 380)
		_sprite(lp[1], "leg" + side)
		leg_p.append(lp[0])
	var behind_head := Node2D.new()                 # stretched-up arms go behind the big head
	root_c.add_child(behind_head)
	_prop(behind_head, "arms_stretch")
	var hp := _pivot(root_c, 200, 290)
	head_p = hp[0]
	head_c = hp[1]
	for side in ["L", "R"]:
		var ep := _pivot(head_c, 118.0 if side == "L" else 282.0, 120)
		_sprite(ep[1], "ear" + side)
		ear_p.append(ep[0])
	head_spr = _sprite(head_c, "head")
	front.append(_sprite(head_c, "patches"))
	for side in ["L", "R"]:
		var e := Eye.new(self, side)
		head_c.add_child(e)
		eyes.append(e)
	brows_spr = _sprite(head_c, "brows_neutral")
	front.append(_sprite(head_c, "muzzle"))
	mouth_spr = _sprite(head_c, "mouth_w")
	blush_spr = _sprite(head_c, "blush")
	glasses_spr = _sprite(head_c, "glasses")
	monocle_spr = _sprite(head_c, "monocle")
	snot = Snot.new(self)
	head_c.add_child(snot)
	for k in face_data.fx:
		var anchor: Vector2 = {"vein": Vector2(296, 124), "sweat": Vector2(318, 146)}.get(k, Vector2(rig["fx_" + k][0], rig["fx_" + k][1]))
		var fp := _pivot(head_c, anchor.x, anchor.y)
		fx[k] = _sprite(fp[1], "fx_" + k)
		fx_p[k] = fp[0]
	front.append(_sprite(root_c, "tie"))
	bamboo_spr = _sprite(root_c, "bamboo")
	bamboo_spr.region_enabled = true
	for side in ["L", "R"]:
		var ap := _pivot(root_c, 144.0 if side == "L" else 256.0, 296)
		_sprite(ap[1], "arm" + side)
		arm_p.append(ap[0])
	_prop(root_c, "laptop")                          # in front of the arms: the keyboard is behind the screen
	for n in ["type_lines", "arm_chin", "arms_folded", "arm_tea", "tea_steam", "think_bubble", "stretch_lines"]:
		_prop(root_c, n)
	for i in 3:
		var s := _sprite(root_c, "star")
		stars.append(s)
	_prop(svg, "battery_low")
	_prop(svg, "battery_charge")
	_build_side()
	set_bamboo(-1)
	show_stars(false)


func _prop(parent: Node, n: String) -> void:
	props[n] = _sprite(parent, n)
	prop_base[n] = props[n].position
	props[n].visible = false


## The side view (it turns sideways to walk). Drawn facing right; the panda's flip mirrors it.
func _build_side() -> void:
	var sp := _pivot(svg, 198, 400)
	side_p = sp[0]
	var c: Node2D = sp[1]
	for k in [["legFar", 166, 358], ["armFar", 230, 292]]:
		var pv := _pivot(c, k[1], k[2])
		_sprite(pv[1], "side_" + k[0])
		side[k[0]] = pv[0]
	_sprite(c, "side_body")
	for k in [["legNear", 220, 360], ["armNear", 248, 290]]:
		var pv := _pivot(c, k[1], k[2])
		_sprite(pv[1], "side_" + k[0])
		side[k[0]] = pv[0]
	var hp := _pivot(c, 236, 262)
	side.head = hp[0]
	var h: Node2D = hp[1]
	_sprite(h, "side_head")
	side.eye = _sprite(h, "side_eye_open")
	side.brow = _sprite(h, "side_brow_neutral")
	_sprite(h, "side_muzzle")
	side.mouth = _sprite(h, "side_mouth_smile")
	side.blush = _sprite(h, "side_blush")
	side.blush_lines = _sprite(h, "side_blush_lines")
	side.tear = _sprite(h, "side_tear")
	side.gloom = _sprite(h, "side_gloom")
	_sprite(c, "side_tie")
	side_p.visible = false


func show_props(names: Array) -> void:
	for k in props:
		props[k].visible = names.has(k)
		props[k].position = prop_base[k]


func show_arms(on: bool) -> void:
	for a in arm_p:
		a.visible = on


func set_side(on: bool) -> void:
	side_on = on
	side_p.visible = on
	root_p.visible = not on


## One frame of the sideways walk. kind: "sad" (slow droopy waddle), "normal", "happy" (eyes closed, swaying).
func apply_side(kind: String, time: float, dt: float) -> void:
	var half: float = {"sad": .95, "happy": .42}.get(kind, .52)
	var amp: float = {"sad": 11.0, "happy": 28.0}.get(kind, 22.0)
	var s := sin(time * PI / half)
	side.legNear.rotation_degrees = amp * s
	side.legFar.rotation_degrees = -amp * s
	side.armNear.rotation_degrees = -amp * s
	side.armFar.rotation_degrees = amp * s
	side_p.position = Vector2(198, 400 - absf(s) * (4.0 if kind == "sad" else 7.0))
	side_p.rotation_degrees = {"sad": 0.0, "happy": 7.0 * s}.get(kind, 3.0 * s)
	side.head.rotation_degrees = {"sad": 7.0, "happy": 6.0 * s}.get(kind, 2.0 * s)
	side_blink_in -= dt
	if side_blink_in < 0:
		side_blink = .14
		side_blink_in = randf_range(2.2, 5)
	side_blink -= dt
	match kind:
		"sad":
			_swap(side.eye, "side_eye_sad"); _swap(side.brow, "side_brow_sad"); _swap(side.mouth, "side_mouth_frown")
			side.blush.modulate.a = .45
			side.tear.visible = true
			side.tear.position = _pos("side_tear") + Vector2(0, fmod(time * 14, 12))
			side.tear.modulate.a = 1 - fmod(time * 14, 12) / 12
		"happy":
			_swap(side.eye, "side_eye_happy"); _swap(side.brow, "side_brow_happy"); _swap(side.mouth, "side_mouth_open")
			side.blush.modulate.a = 1
			side.tear.visible = false
		_:
			_swap(side.eye, "side_eye_closed" if side_blink > 0 else "side_eye_open"); _swap(side.brow, "side_brow_neutral")
			_swap(side.mouth, "side_mouth_smile")
			side.blush.modulate.a = .8
			side.tear.visible = false
	side.blush_lines.visible = kind == "happy"
	side.gloom.visible = kind == "sad"


# ---------------------------------------------------------------- face

## Same semantics as the prototype's setFace(name, extra).
func set_face(n: String, extra: Dictionary = {}) -> void:
	var e: Dictionary = face_data.expressions.get(n, {})
	face = {"name": n, "eyeL": "open", "eyeR": "open", "lidL": .04, "lidR": .04, "brows": "neutral", "mouth": "w",
		"blush": .8, "fx": [], "monocle": false, "glasses": false, "look": null, "tilt": 0.0, "puff": false,
		"pool": false, "sparkly": false, "born": t}
	face.merge(e, true)
	face.merge(extra, true)
	if e.has("eye"):
		face.eyeL = e.eye
		face.eyeR = e.eye
	if extra.has("eye"):
		face.eyeL = extra.eye
		face.eyeR = extra.eye


func face_name() -> String:
	return face.get("name", "")


## Turned away (while dancing round): no face, no tie, just a fluffy back of the head.
func set_back(b: bool) -> void:
	back = b


func set_bamboo(clip_y: float) -> void:
	## clip_y < 0 hides the bamboo; otherwise everything above clip_y (SVG units) is eaten.
	if clip_y < 0:
		bamboo_spr.visible = false
		return
	bamboo_spr.visible = true
	var top: float = rig.bamboo[1]
	var full: Vector2 = _tex("bamboo").get_size()
	var cut: float = clampf((clip_y - top) * px_scale, 0, full.y)
	bamboo_spr.region_rect = Rect2(0, cut, full.x, full.y - cut)
	bamboo_spr.position = Vector2(rig.bamboo[0], top + cut / px_scale)


func show_stars(on: bool) -> void:
	for s in stars:
		s.visible = on


func place_stars(time: float, cx: float = 200, cy: float = 60, rx: float = 110, ry: float = 20, speed: float = 5) -> void:
	var off := Vector2(rig.star[0], rig.star[1]) - Vector2(200, 210)
	for i in 3:
		var a := time * speed + i * 2.094
		stars[i].position = Vector2(cx + cos(a) * rx, cy + sin(a) * ry) + off


# ---------------------------------------------------------------- pose

## Apply one frame of pose (same parameters as the prototype's pose()).
func apply_pose(p: Dictionary, sq: float, on_ground: bool, dt: float) -> void:
	t += dt
	var bob: float = p.bob
	var sy: float = 1 - sq + p.breathe
	var sx: float = 1 + sq * .8 - p.breathe * .5
	root_p.position = Vector2(200, 400 + bob)
	root_p.rotation_degrees = p.rock
	root_p.scale = Vector2(sx, sy)
	shadow_p.scale = Vector2(1.0 if on_ground else .7, 1)
	for i in 2:
		var l: Array = p.legL if i == 0 else p.legR
		leg_p[i].position = Vector2((160.0 if i == 0 else 240.0) + l[0], 380 + l[1] - bob)
		leg_p[i].rotation_degrees = l[2]
	var up: float = p.get("armsUp", 0.0)
	arm_p[0].position = Vector2(144 - 107 * up, 296 - 90 * up)
	arm_p[1].position = Vector2(256 + 107 * up, 296 - 90 * up)
	arm_p[0].rotation_degrees = p.armL
	arm_p[1].rotation_degrees = p.armR
	var head_r: float = p.headR + float(face.tilt) * (1 - exp(-(t - float(face.born)) * 8))
	head_p.position = Vector2(200, 290 + p.headY)
	head_p.rotation_degrees = head_r
	ear_p[0].rotation_degrees = p.earL
	ear_p[1].rotation_degrees = p.earR
	_draw_face(dt)


func _draw_face(dt: float) -> void:
	blink_in -= dt
	if blink_in < 0:
		blink = .14
		blink_in = randf_range(2.2, 5)
	var bl := 1.0 if blink > 0 else 0.0
	blink -= dt
	var lk := look
	if face.look != null and gaze_hold:
		lk = Vector2(face.look[0], face.look[1])
	var age: float = t - float(face.born)
	eyes[0].show_kind(face.eyeL, maxf(face.lidL, bl), lk, face.pool, face.sparkly, age, t)
	eyes[1].show_kind(face.eyeR, maxf(face.lidR, bl), lk, face.pool, face.sparkly, age, t)
	_swap(brows_spr, "" if face.brows == "none" else "brows_" + str(face.brows))
	_swap(mouth_spr, "mouth_" + str(face.mouth))
	monocle_spr.visible = face.monocle
	glasses_spr.visible = face.glasses
	blush_spr.modulate.a = float(face.blush)
	_swap(head_spr, "head_puff" if face.puff else "head")
	for k in fx:
		fx[k].visible = face.fx.has(k)
	if face.fx.has("vein"):
		fx_p.vein.scale = Vector2.ONE * (1 + sin(t * 14) * .12)
	if face.fx.has("steam"):
		fx_p.steam.position = Vector2(rig.fx_steam[0] - sin(t * 6) * 4, rig.fx_steam[1] - fmod(t * 30, 14))
	if face.fx.has("sweat"):
		fx_p.sweat.position = Vector2(318, 146 + fmod(age * 8, 10))
	if face.fx.has("streams"):
		fx.streams.modulate.a = .8 + sin(t * 12) * .15
	snot.r = snot_r
	snot.queue_redraw()
	if back:
		for n in front + eyes + [brows_spr, mouth_spr, blush_spr, glasses_spr, monocle_spr, snot, fx.sweat, fx.q, fx.sparkle]:
			n.visible = false
	else:
		for n in front + eyes + [snot, blush_spr]:
			n.visible = true
		brows_spr.visible = face.brows != "none"


# ---------------------------------------------------------------- hit area

## Outline of the panda in window coordinates (for click-through: only this area catches the mouse).
func hit_polygon() -> PackedVector2Array:
	var pts := PackedVector2Array()
	var xf := svg.get_global_transform()
	for v in [Vector2(55, 95), Vector2(105, 45), Vector2(200, 50), Vector2(295, 45), Vector2(345, 95), Vector2(350, 250),
			Vector2(315, 405), Vector2(85, 405), Vector2(50, 250)]:
		pts.append(xf * v)
	return pts


## Where a window point falls on the panda, in SVG units (for "clicked its feet", "rubbing its head").
func to_svg(window_point: Vector2) -> Vector2:
	return svg.get_global_transform().affine_inverse() * window_point


# ================================================================ eye

class Eye extends Node2D:
	var rig: Node
	var side: String
	var cx: float
	var spr := {}
	var kind := "open"

	func _init(owner_rig: Node, s: String) -> void:
		rig = owner_rig
		side = s
		cx = 150.0 if s == "L" else 250.0
		for k in ["sclera", "pupil", "pool", "happy", "closed", "squint", "heart", "star", "spiral", "rollsc", "shocksc"]:
			var n := "eye_%s_%s" % [k, s]
			if k in ["heart", "star", "spiral"]:      # these spin / pulse around the eye centre
				var p := Node2D.new()
				p.position = Vector2(cx, 200)
				add_child(p)
				var c := Node2D.new()
				c.position = Vector2(-cx, -200)
				p.add_child(c)
				spr[k] = rig._sprite(c, n)
				spr[k + "_p"] = p
			else:
				spr[k] = rig._sprite(self, n)
			if k == "pool":                            # the lid sits above pupil + tear pool
				spr.lid = Lid.new()
				spr.lid.cx = cx
				add_child(spr.lid)
		# iris that rolls inside its eye-white, and the jittery shock pupil
		spr.rolliris = _child_of(spr.rollsc, "eye_rolliris_" + s)
		spr.rollsc.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
		spr.shockpupil = _child_of(spr.shocksc, "eye_shockpupil_" + s)

	func _child_of(parent: Sprite2D, n: String) -> Sprite2D:
		var s := Sprite2D.new()
		s.centered = false
		s.texture = rig._tex(n)
		s.position = (Vector2(rig.rig[n][0], rig.rig[n][1]) - parent.position) * rig.px_scale
		s.set_meta("home", s.position)
		parent.add_child(s)
		return s

	func show_kind(k: String, lid: float, lk: Vector2, pool: bool, sparkly: bool, age: float, time: float) -> void:
		var shut := k == "open" and lid >= .95
		kind = "closed" if shut else k
		for key in ["sclera", "pupil", "pool", "happy", "closed", "squint", "heart", "star", "spiral", "rollsc", "shocksc"]:
			spr[key].visible = false
		match kind:
			"open":
				spr.sclera.visible = true
				spr.pupil.visible = true
				var pn := "eye_%s_%s" % ["pupilsp" if sparkly else "pupil", side]
				spr.pupil.texture = rig._tex(pn)
				spr.pupil.position = Vector2(rig.rig[pn][0], rig.rig[pn][1]) + lk
				spr.pool.visible = pool
			"roll":
				spr.rollsc.visible = true
				var p := minf(1, age / .7)
				var a := PI * (1.0 + .5 * p) + sin(p * PI) * .2
				spr.rolliris.position = spr.rolliris.get_meta("home") + Vector2(cos(a), sin(a)) * 15 * rig.px_scale
			"shock":
				spr.shocksc.visible = true
				spr.shockpupil.position = spr.shockpupil.get_meta("home") + Vector2(sin(time * 60) * 1.2 * rig.px_scale, 0)
			_:
				spr[kind].visible = true
		if kind == "spiral":
			spr.spiral_p.rotation_degrees = time * 400
		if kind == "heart":
			spr.heart_p.scale = Vector2.ONE * (1 + sin(time * 10) * .09)
		if kind == "star":
			spr.star_p.rotation_degrees = sin(time * 6) * 12
		spr.lid.amount = lid if kind == "open" else 0.0
		spr.lid.queue_redraw()


class Lid extends Node2D:
	const INK := Color("#2E2B33")
	const LASH := Color("#17121A")
	var cx := 150.0
	var amount := 0.0

	## Eyelid: fills the top of the eye-white down to a curve, with a dark lash line (prototype lidPath()).
	func _draw() -> void:
		if amount <= .02:
			return
		var r := 25.0
		var cy := 200.0
		var top := cy - r - 8
		var e := cy - r + 2 * r * amount
		var curve := PackedVector2Array()
		for i in 17:
			var u := i / 16.0
			var a := Vector2(cx - r - 8, e)
			var b := Vector2(cx, e + r * .32)
			var c := Vector2(cx + r + 8, e)
			curve.append(a.lerp(b, u).lerp(b.lerp(c, u), u))
		var lid := PackedVector2Array([Vector2(cx - r - 8, top), Vector2(cx + r + 8, top)])
		for i in range(curve.size() - 1, -1, -1):
			lid.append(curve[i])
		var circle := PackedVector2Array()
		for i in 48:
			circle.append(Vector2(cx, cy) + Vector2.from_angle(i / 48.0 * TAU) * 26.4)
		for poly in Geometry2D.intersect_polygons(lid, circle):
			draw_colored_polygon(poly, INK)
		var lash := PackedVector2Array()
		for p in curve:
			if p.distance_to(Vector2(cx, cy)) <= 26.0:
				lash.append(p)
		if lash.size() > 1:
			draw_polyline(lash, LASH, 4.0, true)
			draw_circle(lash[0], 2.0, LASH)
			draw_circle(lash[lash.size() - 1], 2.0, LASH)


# ================================================================ sleeping nose bubble

class Snot extends Node2D:
	var r := 0.0
	var rig: Node

	func _init(owner_rig: Node) -> void:
		rig = owner_rig

	func _draw() -> void:
		if r <= .5:
			return
		draw_circle(Vector2(217, 244), r, Color(0.796, 0.922, 1.0, .85))
		draw_arc(Vector2(217, 244), r, 0, TAU, 40, Color("#8CCBEF"), 1.5, true)
