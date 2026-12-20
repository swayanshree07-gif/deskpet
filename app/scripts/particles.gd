extends Node2D
## Little floating things: hearts, music notes, "Zzz", leaves, "*sniff*". They drift up and fade.

var items := []
var font: SystemFont


func _ready() -> void:
	font = SystemFont.new()
	font.font_names = PackedStringArray(["Nunito", "Ubuntu", "Noto Sans", "DejaVu Sans", "sans-serif"])
	font.font_weight = 800


## kind: "heart", "leaf", or "text" (with text). pos in window coordinates.
func spawn(kind: String, pos: Vector2, life: float = 1.5, text: String = "", size: float = 18, color: Color = Color("#8E7CC3")) -> void:
	var v := Vector2(randf_range(-50, 50), randf_range(-160, -90)) if kind == "tear" else Vector2(randf_range(-14, 14), randf_range(-60, -42))
	items.append({"kind": kind, "pos": pos, "vel": v,
		"life": life, "age": 0.0, "text": text, "size": size, "color": color, "spin": randf_range(-1, 1)})


## A heart that flies from `from` to `to` (a blown kiss landing on your cursor).
func spawn_to(from: Vector2, to: Vector2, life: float = .9) -> void:
	items.append({"kind": "kiss", "pos": from, "from": from, "to": to, "vel": Vector2.ZERO, "life": life, "age": 0.0,
		"text": "", "size": 26.0, "color": Color.WHITE, "spin": 0.0})


func _process(dt: float) -> void:
	for it in items:
		it.age += dt
		if it.kind == "kiss":
			var k: float = clampf(it.age / it.life, 0, 1)
			it.pos = it.from.lerp(it.to, 1 - pow(1 - k, 2)) + Vector2(0, -sin(k * PI) * 40)
		elif it.kind == "tear":
			it.vel.y += 600 * dt
			it.pos += it.vel * dt
		else:
			it.pos += it.vel * dt
	items = items.filter(func(it): return it.age < it.life)
	queue_redraw()


func _draw() -> void:
	for it in items:
		var k: float = it.age / it.life
		var a := 1.0 - k * k
		var s: float = it.size * (0.7 + 0.5 * minf(1.0, k * 4))
		match it.kind:
			"heart", "kiss":
				_heart(it.pos, s if it.kind == "heart" else 26.0, Color(1, .435, .57, a if it.kind == "heart" else 1.0 - k * .6))
			"tear":
				var c := Color(.624, .847, 1, a)
				draw_colored_polygon(PackedVector2Array([it.pos + Vector2(0, -7), it.pos + Vector2(4, 1), it.pos + Vector2(0, 5), it.pos + Vector2(-4, 1)]), c)
				draw_circle(it.pos + Vector2(0, 1.5), 3.6, c)
			"leaf":
				draw_set_transform(it.pos, it.age * 3 * it.spin)
				draw_colored_polygon(_ellipse(Vector2.ZERO, Vector2(s * .5, s * .22)), Color(.557, .82, .478, a))
				draw_set_transform(Vector2.ZERO)
			"text":
				var c: Color = it.color
				c.a = a
				var w := font.get_string_size(it.text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(s)).x
				draw_string_outline(font, it.pos - Vector2(w / 2, 0), it.text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(s), 4, Color(1, 1, 1, a * .8))
				draw_string(font, it.pos - Vector2(w / 2, 0), it.text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(s), c)


func _heart(c: Vector2, s: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 32:
		var a := i / 32.0 * TAU
		pts.append(c + Vector2(16 * pow(sin(a), 3), -(13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a))) * s / 32.0)
	draw_colored_polygon(pts, col)


func _ellipse(c: Vector2, r: Vector2) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 20:
		pts.append(c + Vector2(cos(i / 20.0 * TAU) * r.x, sin(i / 20.0 * TAU) * r.y))
	return pts
