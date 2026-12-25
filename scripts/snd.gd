class_name Snd
extends Node
## Plays sounds: random variants, a duller echoing version for far away, left/right placement, engine beds for what is on the screen.
const SETS := {"rifle": 4, "mg": 4, "autocannon": 3, "cannon": 3, "boom": 4, "pop": 3, "splash": 2, "rocket": 2, "missile": 2}
const ONE := ["collapse", "drone", "jet", "ready", "alarm", "rank", "cash", "hurt", "click", "static", "order"]
const GAP := {"rifle": 55, "mg": 50, "autocannon": 60, "cannon": 70, "boom": 60, "pop": 60, "hurt": 200, "rocket": 80, "missile": 80, "click": 20}
const LOUD := {"rifle": -9.0, "mg": -7.0, "autocannon": -5.0, "cannon": -1.0, "boom": 0.0, "pop": -6.0, "rocket": -5.0, "missile": -5.0, "collapse": 0.0, "hurt": -9.0, "splash": -5.0, "jet": 1.0, "drone": -11.0}
const BEDS := {"tank": -13.0, "car": -17.0, "heli": -9.0, "boat": -14.0, "drone": -17.0}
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
	for n in ["wind", "night"]: var a := AudioStreamPlayer.new(); a.stream = loop(n); a.volume_db = -60.0; add_child(a); a.play(); beds[n] = [a, 0.0]

## Buttons and orders can still be heard while the battle stands still.
var still: AudioStreamPlayer
func play_ui(n: String) -> void:
	if still == null: still = AudioStreamPlayer.new(); still.process_mode = Node.PROCESS_MODE_ALWAYS; add_child(still)
	if not lib.has(n): return
	still.stream = lib[n]; still.volume_db = LOUD.get(n, -8.0) - 3.0; still.play()

func play(n: String, p: Vector2, cam: CameraRig, vol := 0.0) -> AudioStreamPlayer:
	if pool.is_empty(): return null
	var now := Time.get_ticks_msec(); if now - last.get(n, -999) < GAP.get(n, 40): return null
	var v: float = vol + LOUD.get(n, -8.0) - 3.0; var far := 0.0; var bus := "Master"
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
			var n := "heli" if e.kind == "heli" else ("drone" if e.armor == "drone" else ("boat" if e.data.get("layer", "") == "sea" else ("" if e.armor == "infantry" or e.kind == "jet" else ("car" if e.armor == "light" else "tank"))))
			if n != "": sum[n] += (1.0 if n == "heli" or n == "drone" or (e is Unit and absf(e.speed) > 0.6) else 0.22) / (1.0 + (d2 + h * h) / 900.0)
		for n in BEDS: beds[n][1] = minf(sqrt(sum[n]), 1.6)
		beds.wind[1] = 0.55 - 0.25 * w.dark; beds.night[1] = 0.5 * smoothstep(0.55, 0.85, w.dark) if w.land.season != "winter" else 0.0
	for n in beds:
		var a: AudioStreamPlayer = beds[n][0]; var now := lerpf(db_to_linear(a.volume_db), beds[n][1] * db_to_linear(BEDS.get(n, -20.0)), minf(1.0, dt * 4.0)); a.volume_db = linear_to_db(maxf(now, 0.0005))
		if n in BEDS: if now > 0.002 and not a.playing: a.play(randf() * 2.0) 
		if n in BEDS and now < 0.0015 and a.playing: a.stop()
