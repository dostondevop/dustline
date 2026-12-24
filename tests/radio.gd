extends Node
## test=radio out=FOLDER/ : plays every line in all languages through the game's radio sound (needs a window, sound driver Dummy) and records what comes out.
var bad := 0
func arg(k: String, d: String) -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with(k + "="): return a.get_slice("=", 1)
	return d
func no(a: String, b: String) -> void: bad += 1; print("FAIL ", a, ": ", b)
func _ready() -> void:
	var r := Radio.new(); add_child(r); r.add_child(r.line); await get_tree().process_frame
	var rec := AudioEffectRecord.new(); var b := AudioServer.get_bus_index("Radio"); AudioServer.add_bus_effect(b, rec); Cfg.v.voices = true
	for c in Lang.CODES:
		Cfg.v.lang = c; rec.set_recording_active(true); var n := 0
		for k in Radio.SAY:
			r.free_at = 0.0; r.last.clear(); r.say(k); n += 1
			if not r.voice.playing: no("silent", c + " " + k)
			while r.voice.playing: await get_tree().process_frame
			await get_tree().create_timer(0.15).timeout
		rec.set_recording_active(false); rec.get_recording().save_to_wav(arg("out", "user://") + c + ".wav"); print("RADIO ", c, " said ", n)
	# news waits for the speaker, and the end of the battle does not
	Cfg.v.lang = "en"; r.last.clear(); r.free_at = 0.0; r.say("pick"); r.say("town", true)
	if r.waiting != "town": no("news did not wait", r.waiting)
	var t := Time.get_ticks_msec()
	while not r.last.has("town") and Time.get_ticks_msec() - t < 5000: await get_tree().process_frame
	if not r.last.has("town"): no("waiting news", "never said")
	r.free_at = 0.0; r.say("win", true)
	if not r.last.has("win"): no("end of battle", "not said")
	print("RADIO bad=", bad); get_tree().quit()
