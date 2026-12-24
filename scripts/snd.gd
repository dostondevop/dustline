class_name Snd
extends Node
var pool: Array[AudioStreamPlayer] = []
var lib := {}
var last := {}
var k := 0
const GAP := {"rifle": 60, "mg": 60, "cannon": 70, "boom": 60, "pop": 60, "hurt": 200, "rocket": 80, "click": 20}
func _ready() -> void:
	if Cfg.headless: return
	for i in 26: var a := AudioStreamPlayer.new(); add_child(a); pool.append(a)
	for n in ["rifle", "mg", "cannon", "rocket", "boom", "pop", "collapse", "drone", "jet", "ready", "alarm", "rank", "cash", "hurt", "click", "static", "wind", "order", "fly"]:
		var f := "res://audio/%s.wav" % n
		if ResourceLoader.exists(f): lib[n] = load(f)
func play(n: String, p: Vector2, cam: CameraRig, vol := 0.0) -> AudioStreamPlayer:
	if not lib.has(n) or pool.is_empty(): return null
	var now := Time.get_ticks_msec(); if now - last.get(n, -999) < GAP.get(n, 40): return null
	var v := vol - 6.0
	if p != Vector2.INF and cam: v -= cam.at.distance_to(p) * 0.16 + clampf((cam.dist - 30.0) * 0.055, 0, 9)
	if v < -34.0: return null
	last[n] = now; k = (k + 1) % pool.size(); var a := pool[k]; a.stream = lib[n]; a.volume_db = v; a.pitch_scale = randf_range(0.9, 1.1) if p != Vector2.INF else 1.0; a.play(); return a
