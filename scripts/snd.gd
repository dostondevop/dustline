class_name Snd
extends Node
## Plays sounds: random variants, a duller echoing version for far away, left/right placement, engine beds for what is on the screen.
const SETS := {"rifle": 4, "mg": 4, "autocannon": 3, "cannon": 3, "boom": 4, "pop": 3, "splash": 2, "rocket": 2, "missile": 2}
const ONE := ["laser", "flame", "build", "select", "collapse", "drone", "jet", "ready", "alarm", "rank", "cash", "hurt", "click", "static", "order"]
const GAP := {"rifle": 55, "mg": 50, "autocannon": 60, "cannon": 70, "boom": 60, "pop": 60, "hurt": 200, "rocket": 80, "missile": 80, "click": 20}
const LOUD := {"rifle": -9.0, "mg": -7.0, "autocannon": -5.0, "cannon": -1.0, "boom": 0.0, "pop": -6.0, "rocket": -5.0, "missile": -5.0, "collapse": 0.0, "hurt": -9.0, "splash": -5.0, "jet": 1.0, "drone": -11.0}
const BEDS := {"tank": -13.0, "car": -17.0, "heli": -9.0, "boat": -14.0, "drone": -17.0, "jet": -8.0}
const CLOSE := {"tank": 1.0, "car": -3.0, "heli": 3.0, "boat": 0.0, "drone": -4.0, "jet": 5.0}      # machines right in front of the camera
var near: Array[AudioStreamPlayer] = []
var whose: Array = [null, null, null, null]
var duck := 0.0                  # everything else steps back a little while something rolls past
static var lib := {}
var pool: Array[AudioStreamPlayer] = []
var beds := {}
var last := {}
var k := 0
var t := 0.0
var w: World

static func loop(n: String) -> AudioStream:
	var s: AudioStreamWAV = load("res://audio/%s.wav" % n); s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_begin = 0; s.loop_end = int(s.get_length() * s.mix_rate); return s

func _ready() -> void:
	if Cfg.headless: return
	if AudioServer.bus_count == 1:                             # five places from left to right, and a limiter so big battles never crackle
		for i in 5: AudioServer.add_bus(); AudioServer.set_bus_name(i + 1, "P%d" % i); var p := AudioEffectPanner.new(); p.pan = (i - 2) * 0.32; AudioServer.add_bus_effect(i + 1, p)
		var c := AudioEffectCompressor.new(); c.threshold = -14.0; c.ratio = 3.0; c.attack_us = 3000.0; c.release_ms = 180.0; c.gain = 2.0; AudioServer.add_bus_effect(0, c); var l := AudioEffectHardLimiter.new(); l.ceiling_db = -0.6; AudioServer.add_bus_effect(0, l)
	if lib.is_empty():
		for n in SETS:
			for i in SETS[n]: lib[n + str(i + 1)] = load("res://audio/%s%d.wav" % [n, i + 1])
			var f := []; for i in 4: if ResourceLoader.exists("res://audio/%s_far%d.wav" % [n, i + 1]): f.append(load("res://audio/%s_far%d.wav" % [n, i + 1]))
			if f.size() > 0: lib[n + "_far"] = f
		for n in ONE: lib[n] = load("res://audio/%s.wav" % n)
	for i in 30: var a := AudioStreamPlayer.new(); add_child(a); pool.append(a)
	for n in BEDS: var a := AudioStreamPlayer.new(); a.stream = loop("eng_" + n); a.volume_db = -60.0; add_child(a); beds[n] = [a, 0.0]
	for i in 4: var a := AudioStreamPlayer.new(); a.volume_db = -60.0; add_child(a); near.append(a)
	for n in ["wind", "night"]: var a := AudioStreamPlayer.new(); a.stream = loop(n); a.volume_db = -60.0; add_child(a); a.play(); beds[n] = [a, 0.0]

func play(n: String, p: Vector2, cam: CameraRig, vol := 0.0) -> AudioStreamPlayer:
	if pool.is_empty(): return null
	var now := Time.get_ticks_msec(); if now - last.get(n, -999) < GAP.get(n, 40): return null
	var v: float = vol + LOUD.get(n, -8.0) - 3.0 - duck * (4.0 if n not in ["click", "alarm", "ready", "order", "rank", "cash"] else 0.0); var far := 0.0; var bus := "Master"
	if p != Vector2.INF and cam:
		var d := cam.at.distance_to(p); v -= d * 0.13 + clampf((cam.dist - 30.0) * 0.05, 0, 9); far = smoothstep(70.0, 150.0, d + (cam.dist - 40.0) * 0.6)
		var x := (p - cam.at).dot(Vector2.RIGHT.rotated(-cam.yaw)) / maxf(cam.dist * 0.55, 25.0); bus = "P%d" % clampi(roundi(x * 2.0 + 2.0), 0, 4)
	if v < -36.0: return null
	var s: AudioStream
	if SETS.has(n): s = lib[n + "_far"].pick_random() if far > 0.5 and lib.has(n + "_far") else lib[n + str(randi() % SETS[n] + 1)]
	else: s = lib.get(n)
	if s == null: return null
	last[n] = now; k = (k + 1) % pool.size()
	for i in 6:                                                # do not cut off a sound that still rings if another player is free
		if not pool[k].playing: break
		k = (k + 1) % pool.size()
	var a := pool[k]; a.stream = s; a.bus = bus; a.volume_db = v; a.pitch_scale = randf_range(0.93, 1.07) if p != Vector2.INF else 1.0; a.play(); return a

## Five times a second: how much of each engine can be heard from here.
func _process(dt: float) -> void:
	if beds.is_empty() or w == null or w.cam == null: return
	t -= dt
	if t <= 0.0:
		t = 0.2; var sum := {}; for n in BEDS: sum[n] = 0.0
		var h := w.cam.dist * 0.75; var r2 := pow(h + 60.0, 2.0)
		for e in w.ents:
			if e.is_b or not e.visible or e.dead: continue
			var d2: float = e.p2.distance_squared_to(w.cam.at)
			if d2 > r2: continue
			var n := voice(e); if n == "": continue
			if whose.has(e): continue
			sum[n] += (1.0 if n == "heli" or n == "drone" or (e is Unit and absf(e.speed) > 0.6) else 0.22) / (1.0 + (d2 + h * h) / 900.0)
		_close(); for n in BEDS: beds[n][1] = minf(sqrt(sum[n]), 1.6)
		beds.wind[1] = 0.55 - 0.25 * w.dark; beds.night[1] = 0.5 * smoothstep(0.55, 0.85, w.dark) if w.land.season != "winter" else 0.0
	_near(dt)
	for n in beds:
		var a: AudioStreamPlayer = beds[n][0]; var now := lerpf(db_to_linear(a.volume_db), beds[n][1] * db_to_linear(BEDS.get(n, -20.0)), minf(1.0, dt * 4.0)); a.volume_db = linear_to_db(maxf(now, 0.0005))
		if n in BEDS: if now > 0.002 and not a.playing: a.play(randf() * 2.0) 
		if n in BEDS and now < 0.0015 and a.playing: a.stop()

static func voice(e: Ent) -> String:
	if e.armor == "drone": return "drone"
	if e.data.get("layer", "") == "sea": return "boat"
	if e.layer == "air": return "drone" if e.data.has("plane") else (("jet" if not (e as Air).parked else "") if e.data.has("jet") else "heli")
	return "" if e.armor == "infantry" else ("car" if e.armor == "light" else "tank")

## The four machines nearest to the eye get a player each: louder, placed left or right, and the pitch follows the engine.
func _close() -> void:
	var c := w.cam.position; var best := []
	for e in w.ents:
		if e.is_b or not e.visible or e.dead or voice(e) == "": continue
		var d := c.distance_to(e.position); if d < 48.0: best.append([d - (12.0 if whose.has(e) else 0.0), e])
	best.sort_custom(func(a, b): return a[0] < b[0]); var keep := best.slice(0, 4).map(func(x): return x[1])
	for i in 4: if whose[i] != null and (not is_instance_valid(whose[i]) or not keep.has(whose[i])): whose[i] = null
	for e in keep:
		if whose.has(e): continue
		var i := whose.find(null); if i < 0: break
		whose[i] = e; near[i].stream = loop("eng_" + voice(e)); near[i].volume_db = -50.0; near[i].play(randf() * 1.5)

func _near(dt: float) -> void:
	var top := 0.0
	for i in 4:
		var a := near[i]; var e: Variant = whose[i]; var v := 0.0
		if e != null and is_instance_valid(e) and not e.dead and e.visible:
			var u: Ent = e; var d := w.cam.position.distance_to(u.position); var rev: float = clampf(absf(u.speed) / maxf(u.data.get("speed", 8.0), 1.0), 0.0, 1.0) if u is Unit else 0.7; var n := voice(u)
			if n != "":
				v = db_to_linear(CLOSE[n] - 6.0) * clampf(1.0 - d / 50.0, 0.0, 1.0) * (0.55 + 0.45 * rev if n in ["tank", "car", "boat"] else 1.0); top = maxf(top, clampf(1.0 - d / 32.0, 0.0, 1.0) * (0.4 + 0.6 * rev))
				var g: float = u.gas if u is Unit else 0.5; a.pitch_scale = lerpf(a.pitch_scale, 0.86 + 0.22 * rev + 0.20 * g if n in ["tank", "car", "boat"] else 0.92 + 0.14 * rev, minf(1.0, dt * 4.0))
				var x := (u.p2 - w.cam.at).dot(Vector2.RIGHT.rotated(-w.cam.yaw)) / maxf(w.cam.dist * 0.55, 14.0); a.bus = "P%d" % clampi(roundi(x * 2.0 + 2.0), 0, 4)
		var now := lerpf(db_to_linear(a.volume_db), v, minf(1.0, dt * 6.0)); a.volume_db = linear_to_db(maxf(now, 0.0005)); if a.playing and now < 0.001 and v == 0.0: a.stop()
	duck = lerpf(duck, top, minf(1.0, dt * 3.0))
