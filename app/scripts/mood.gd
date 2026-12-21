extends RefCounted
## The mood roller coaster and the feelings layer (ported from the prototype).
##
## Roller coaster: loneliness grows while you're around but not playing with it.
##   0 happy -> 1 wants attention -> 2 tantrum -> 3 sad -> 4 crying (3 minutes per step)
##   crying too long -> cries itself to sleep -> wakes up missing you, waits for a pat
##   a pat (or any real attention) -> reunion -> happy-happy walk -> snack + chatter -> cozy -> normal
## Feelings: events nudge five emotions; the overall feeling is only re-decided every 10 minutes.

const SPEEDS := {"demo": [12.0, 24.0, 38.0, 52.0], "real": [180.0, 360.0, 540.0, 720.0]}
const DUR := {"demo": {"cryCap": 18.0, "nap": 15.0, "joy": 14.0, "snack": 14.0, "cozy": 12.0},
	"real": {"cryCap": 180.0, "nap": 180.0, "joy": 180.0, "snack": 180.0, "cozy": 180.0}}
const EMO0 := {"joy": .55, "love": .45, "anger": 0.0, "sad": 0.0, "fear": 0.0}
const THOUGHTS := {
	"happy": ["life is good. bamboo is good. you're... okay.", "i feel bouncy today."],
	"lovey": ["i think i really, really like this human.", "warm fuzzy feeling... is this love? or lunch?"],
	"grumpy": ["still a bit mad about earlier, honestly. ({c})", "i'm not over it. ({c})"],
	"sad": ["why did that happen... ({c})", "i'm a little sad. a pat would fix it. hint hint."],
	"scared": ["that was scary... ({c})", "everything keeps moving. i trust nothing."],
	"calm": ["hmm. peaceful.", "just vibing. like a dumpling."],
}
const STAGE_NAMES := ["happy", "wants attention", "tantrum", "sad", "crying"]

var p: Node                        # the panda
var speed := "real"
var lonely := 0.0
var stage := 0
var clingy := 0.0
var cry_t := 0.0
var phase := ""                    # "", cryNap, missing, joy, snack, cozy
var phase_t := 0.0
var reunion_from := 0
var emo := EMO0.duplicate()
var feeling := "happy"
var cause := ""
var last_eval := 0.0


func _init(panda: Node) -> void:
	p = panda


func d() -> Dictionary:
	return DUR[speed]


func feel_every() -> float:
	return 30.0 if speed == "demo" else 600.0


func feel(delta: Dictionary, why: String = "") -> void:
	for k in delta:
		emo[k] = clampf(emo[k] + delta[k], 0, 1)
	if why != "":
		cause = why


func decide() -> String:
	if emo.fear > .45: return "scared"
	if emo.sad > .42: return "sad"
	if emo.anger > .42: return "grumpy"
	if emo.love > .62: return "lovey"
	if emo.joy > .5: return "happy"
	return "calm"


## Resting face for the current feeling.
func set_base() -> void:
	match feeling:
		"lovey": p.rig.set_face("content", {"blush": 1})
		"grumpy": p.rig.set_face("neutral", {"lidL": .38, "lidR": .38, "brows": "angry", "mouth": "pout"})
		"sad": p.rig.set_face("neutral", {"lidL": .25, "lidR": .25, "brows": "worried", "mouth": "wobble", "pool": true})
		"scared": p.rig.set_face("innocent")
		"calm": p.rig.set_face("content")
		_: p.rig.set_face("neutral")


func stage_of(l: float) -> int:
	var s := 0
	for i in 4:
		if l >= SPEEDS[speed][i]: s = i + 1
	return s


func set_phase(ph: String) -> void:
	phase = ph
	phase_t = p.t


## Any real interaction. Returns true if it turned into a reunion (the caller then does nothing else).
func attend(quiet: bool = false) -> bool:
	if phase in ["joy", "snack", "cozy"]:
		return false
	var was := 5 if phase != "" else stage              # 5 = woke up missing you
	lonely = 0
	stage = 0
	cry_t = 0
	phase = ""
	if was == 0:
		return false
	clingy = 40
	set_phase("joy")
	feel({"love": .3, "joy": .25, "sad": -.35, "anger": -.3}, "you came back for me")
	if quiet:
		p.say("reunionMissing" if was == 5 else "reunion1")
		return false
	p.go("reunion")
	reunion_from = was
	phase_t = p.t + 3.2
	match was:
		5: p.rig.set_face("sniffle"); p.say("reunionMissing", 2.8)
		4: p.rig.set_face("sniffle"); p.say("reunion4", 2.6)
		3: p.rig.set_face("missyou"); p.say("reunion3")
		2: p.rig.set_face("hmph"); p.say("reunion2", 2.6)
		_: p.rig.set_face("giggle"); p.say("reunion1")
	return true


func behaviour() -> void:
	match stage:
		1:
			feel({"sad": .05}, "you were ignoring me")
			p.go("attention")
		2:
			feel({"anger": .25}, "you ignored me")
			p.go("tantrum" if randf() < .6 else "sulk")
		3:
			feel({"sad": .25}, "you forgot about me")
			p.go("sad")
		4:
			if cry_t > d().cryCap:
				set_phase("cryNap")
				p.go("sleep")
				p.st_dur = d().nap
				p.rig.set_face("asleep", {"fx": ["tear"]})
				p.say("cryAsleep", 3.2)
			else:
				p.go("cry")


## Called when a behaviour ends. Returns true if the mood picked what happens next.
func on_end() -> bool:
	var age: float = p.t - phase_t
	match phase:
		"cryNap":
			set_phase("missing")
			p.go("yawn")
			p.rig.set_face("sniffle")
			p.say("missingWake", 2.6)
			return true
		"missing":
			p.go("missing")
			return true
		"joy":
			if age > d().joy:
				set_phase("snack")
				p.go("eat")
			else:
				p.go("joy")
			return true
		"snack":
			set_phase("cozy")
			p.go("cozy")
			return true
		"cozy":
			if age > d().cozy:
				phase = ""
				lonely = 0
				p.say("love", 2.6)
				p.go("kiss")
			else:
				p.go("cozy")
			return true
	if stage > 0:
		behaviour()
		return true
	if clingy > 0 and randf() < .5:
		if randf() < .4: p.go("kiss")
		else: p.start_walk(clampf(p.world.cursor().x, 80, p.world.width() - 80))
		return true
	if (feeling == "lovey" or feeling == "happy") and randf() < .05:
		p.say("love", 2.6)
		p.go("kiss")
		return true
	return false


func tick(dt: float, present: bool) -> void:
	if p.by_step in ["drink", "eat", "patrol"] or p.brk != "":
		pass                                                # busy with its own things while you're elsewhere
	elif p.state in ["work", "tea", "stretch"] or p.work_nap:
		lonely = maxf(0, lonely - dt)                       # working together counts as being together
	elif present and phase == "" and not p.state in ["held", "pet", "reunion", "hug"]:
		lonely += dt
	if stage == 4 and p.state == "cry":
		cry_t += dt
	clingy -= dt
	var ns := stage_of(lonely)
	if phase == "" and ns != stage:
		stage = ns
		if p.on != "" and not p.state in ["held", "fall", "sleep"]:
			behaviour()
	# feelings drift back to calm slowly, and are re-decided only every 10 minutes
	for k in emo:
		emo[k] += (EMO0[k] - emo[k]) * dt / (feel_every() * 3)
	if p.t - last_eval > feel_every():
		last_eval = p.t
		var nf := decide()
		if nf != feeling:
			feeling = nf
			p.world.speech.think(THOUGHTS[nf].pick_random().replace("{c}", cause if cause != "" else "for no reason"))
			if p.state in ["idle", "walk"]:
				set_base()


func describe() -> String:
	var m: String = phase if phase != "" else STAGE_NAMES[stage]
	return "%s · feeling %s · lonely %ds" % [m, feeling, int(lonely)]
