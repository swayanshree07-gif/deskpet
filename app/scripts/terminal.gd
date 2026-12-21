extends RefCounted
## Terminal mode: PiaPia reacts to what you run in your terminal and what you ask Claude Code.
## Events come from the shell hooks / Claude Code hooks in integrations/, through a local file only:
##   Linux:   $XDG_RUNTIME_DIR/piapia/events.jsonl      Windows: %LOCALAPPDATA%\PiaPia\events.jsonl
## Each line: {"k":"start","c":"cargo build"} · {"k":"cmd","c":"cargo build","x":101}
##            {"k":"claude","e":"prompt|done|toolfail","d":{...hook payload...}}
## Nothing leaves your computer. Events are deleted as soon as they're read; commands are only matched
## against the patterns below (the last 3 are kept in memory to notice repeats). Lines are fixed, no AI.

const BUILD := "^(cargo|make|cmake|colcon|gcc|g\\+\\+|clang|python3?|pytest|npm (run|test)|pnpm (run|test)|yarn (run|test)|node|go (build|run|test)|ros2 run|dotnet (build|run|test))\\b"
const DAYS := ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]

var p: Node                        # the panda
var dir := ""
var fails := []                    # times of recent failures
var last_cmd := ""
var same_fail := 0
var need_sudo := false
var last := []
var complaints := 0
var _poll := 0.0
var _re := {}
var last_event := -1e9             # world clock of the last terminal / Claude event
var busy_sessions := {}            # Claude Code sessions working right now (session id -> since)
var claude_busy_since := -1.0      # Claude Code is working (prompt sent, no answer yet); -1 = idle


func _init(panda: Node) -> void:
	p = panda
	if OS.get_name() == "Windows":
		dir = OS.get_environment("LOCALAPPDATA").path_join("PiaPia")
	else:
		var run := OS.get_environment("XDG_RUNTIME_DIR")
		dir = run.path_join("piapia") if run != "" else "/tmp/piapia-" + OS.get_environment("USER")
	if "--test" in " ".join(OS.get_cmdline_user_args()):
		dir = dir.path_join("selftest")                # self-tests get their own inbox, away from a running PiaPia
	DirAccess.make_dir_recursive_absolute(dir)       # the hooks only write while this folder exists


func _rx(pat: String) -> RegEx:
	if not _re.has(pat):
		_re[pat] = RegEx.create_from_string(pat)
	return _re[pat]


func _m(pat: String, s: String) -> RegExMatch:
	return _rx(pat).search(s)


func tick(dt: float) -> void:
	_poll -= dt
	if _poll > 0:
		return
	_poll = .25
	var path := dir.path_join("events.jsonl")
	if not FileAccess.file_exists(path):
		return
	var tmp := dir.path_join("events.reading")
	if DirAccess.rename_absolute(path, tmp) != OK:
		return
	var txt := FileAccess.get_file_as_string(tmp)
	DirAccess.remove_absolute(tmp)
	for line in txt.split("\n", false):
		var e: Variant = JSON.parse_string(line)
		if e is Dictionary and e.get("k", "") == "key":
			if Time.get_unix_time_from_system() - float(e.get("t", 0)) < 10:   # ignore keys pressed while PiaPia wasn't running
				p.world.key_action(str(e.get("a", "")))
		elif e is Dictionary:
			p.world.touch()                            # typing counts as "you're around"
			last_event = p.world.clock
			handle(e)


func handle(e: Dictionary) -> void:
	match e.get("k", ""):
		"start": command_started(str(e.get("c", "")))
		"cmd": command_done(str(e.get("c", "")), int(e.get("x", 0)))
		"claude": claude(str(e.get("e", "")), e.get("d", {}) if e.get("d") is Dictionary else {})


func _recent_fails() -> int:
	return fails.filter(func(x): return p.t - x < 600).size()


## A long command just started (zsh / fish / PowerShell tell us): watch it compile.
func command_started(c: String) -> void:
	c = c.strip_edges()
	if _m(BUILD, c) and p.on != "" and p.state in ["idle", "walk", "face", "eat"]:
		p.rig.set_face("debugging")
		p.go("face")
		p.st_dur = 3
	elif _m("^(npm|pnpm|yarn)\\s+(i|install)\\b", c) and p.on != "":
		p.go("sleep")
		p.st_dur = 6
		p.say("npmInstall", 2.6)


func command_done(c: String, exit: int) -> void:
	c = c.strip_edges()
	if c == "" or c.ends_with("[hidden]") and exit == 0:
		return
	var words := c.split(" ", false)
	last.append(" ".join(words.slice(0, 2)))
	last = last.slice(-3)
	var repeated := func(n: int) -> bool:
		if last.size() < n: return false
		for x in last.slice(-n):
			if x != last[-1]: return false
		return true

	if _m("^sudo\\s+!!", c) or (need_sudo and c.begins_with("sudo ") and exit == 0):
		if need_sudo:
			need_sudo = false
			p.react("laugh", "forgotSudo")
		return
	if _m("^(sudo\\s+)?rm\\s+-(rf|fr)\\b", c): p.react("hide", "danger"); return
	if _m("push\\b.*(--force|\\s-f\\b)", c): p.react("gasp", "forcepush", {"day": DAYS[Time.get_datetime_dict_from_system().weekday]}); return
	if _m("chmod\\s+(-R\\s+)?777", c):
		p.pending_next = func(): p.react("face", "chmod777", {"face": "smug"})
		p.react("gasp", "chmod777")
		return
	var lazy := _m("(?i)git\\s+commit\\s+.*-m\\s+[\"']?(fix|wip|asdf|update|stuff|changes|test|\\.|aaa+)[\"']?\\s*$", c)
	if lazy: p.react("face", "lazyCommit", {"face": "eyeroll", "msg": lazy.get_string(1)}); return
	if _m("^(vim|vi|nvim)\\b", c): p.react("face", "vim", {"face": "shocked"}); return
	if _m("^(clear|cls)\\b", c): p.react("face", "clear", {"face": "smug"}); return
	if _m("^(npm|pnpm|yarn)\\s+(i|install)\\b", c) and exit == 0:
		p.react("face", "npmDone", {"face": "shocked"})
		return
	if _m("^git\\s+status", c):
		if repeated.call(2): p.react("face", "gitStatusRepeat", {"face": "eyeroll"})
		return
	if _m("^(ls|dir)\\b", c):
		if repeated.call(3): p.react("face", "lsRepeat", {"face": "eyeroll"})
		return
	if exit != 0 and _m("^(apt|apt-get|systemctl|dnf|pacman|snap)\\b", c):
		need_sudo = true
		p.react("face", "needSudo", {"face": "smug"})
		return
	outcome(c, exit)


func outcome(c: String, exit: int) -> void:
	if exit == 127: p.react("laugh", "typo", {"w": c.split(" ", false)[0] if c != "" else "?"}); return
	if exit == 130: p.react("face", "ctrlc", {"face": "eyeroll"}); return
	if exit == 0:
		var recent := _recent_fails()
		fails.clear()
		same_fail = 0
		if recent >= 2:
			p.go("debugPass")
		elif _m("^(cargo|make|cmake|colcon|gcc|pytest|go (build|test)|dotnet)", c) and randf() < .5:
			p.react("face", "passProud", {"face": "proud"})
		return
	if not _m(BUILD, c) and exit == 1 and not c.begins_with("git"):
		return                                            # grep found nothing, test -f, ... not a "failure"
	fails.append(p.t)
	same_fail = same_fail + 1 if c == last_cmd else 1
	last_cmd = c
	var recent := _recent_fails()
	if exit == 139:
		p.pending_next = func(): p.react("laugh", "segfault")
		p.react("gasp", "segfault")
		return
	if exit == 137: p.react("gasp", "killed"); return
	if recent >= 6:                                       # wisdom: real struggle -> snark softens
		if p.on == "": return
		p.rig.set_face("gloomy")
		p.go("face")
		p.st_dur = 3.5
		p.say("failSoft", 3.5)
		return
	if same_fail >= 3: p.react("tantrum", "termTantrum"); return
	if same_fail == 2: p.react("laugh", "failAgain"); return
	p.react("face", "fail1", {"face": "sideeye" if randf() < .5 else "smug"})


## Claude Code is working on something you asked (an hour at most, in case a Stop hook got lost).
func claude_busy() -> bool:
	for sid in busy_sessions.keys():
		if p.world.clock - float(busy_sessions[sid]) >= 3600:
			busy_sessions.erase(sid)                            # a session that never said it was done
	return not busy_sessions.is_empty() or (claude_busy_since >= 0 and p.world.clock - claude_busy_since < 3600)


## Claude Code hooks: prompt sent, answer done, a tool failed.
func claude(ev: String, d: Dictionary) -> void:
	match ev:
		"prompt":
			busy_sessions[str(d.get("session_id", "?"))] = p.world.clock   # every Claude session, in any terminal
			prompt(str(d.get("prompt", "")))
		"done":
			busy_sessions.erase(str(d.get("session_id", "?")))
			claude_busy_since = -1
			if p.state != "sleep": p.react("face", "robotDone", {"face": "proud" if p.state == "work" else "giggle"})
		"toolfail": p.react("laugh", "robotFailed")


func prompt(text: String) -> void:
	text = text.strip_edges()
	if text == "":
		return
	var letters := _rx("[a-zA-Z]").search_all(text).size()
	var caps := _rx("[A-Z]").search_all(text).size() / float(maxi(1, letters))
	var now := Time.get_datetime_dict_from_system()
	var time := "%d:%02d %s" % [now.hour % 12 if now.hour % 12 != 0 else 12, now.minute, "am" if now.hour < 12 else "pm"]   # your clock, right now
	if _m("(?i)\\b(stupid|dumb|idiot|useless|wtf|shit|fuck|damn|trash|garbage)\\b", text): p.react("tantrum", "defendRobot")
	elif caps > .6 and letters > 6: p.react("gasp", "caps")
	elif _m("(?i)\\b(piapia|cute panda|love you|good (panda|baby))\\b", text): p.react("face", "nameCalled", {"face": "love"})
	elif _m("(?i)\\b(still|again|not working|doesn'?t work|same error|broken)\\b", text):
		complaints += 1
		if complaints >= 3: p.react("laugh", "complainMany", {"n": complaints + 1})
		else: p.react("face", "complain", {"face": "eyeroll"})
	elif _m("(?i)\\b(just fix|fix it|make it work)\\b", text): p.react("face", "fixIt", {"face": "eyeroll"})
	elif _m("(?i)\\b(please|pls|thank|thanks|ty)\\b", text): p.react("face", "manners", {"face": "love"})
	elif _m("(?i)(ship it|lgtm|deploy|prod)", text) and now.weekday == 5: p.react("gasp", "fridayDeploy")
	elif now.hour < 5: p.react("face", "lateNight", {"face": "sleepy", "time": time})
	elif text.length() > 300: p.react("face", "novel", {"face": "debugging"})
	elif _m("(?i)\\bwhy\\b", text): p.react("face", "why", {"face": "confused"})
	else: p.react("face", "promptDefault", {"face": "content"})
