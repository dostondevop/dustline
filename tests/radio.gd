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
	if arg("who", "") != "":                              # who=tank: every line of one unit; who=pick_tank2,win1: these lines. lang=en: one language only
		var want := arg("who", "").split(",")
		for c in Lang.CODES:
			if arg("lang", c) != c: continue
			rec.set_recording_active(true)
			for k in Radio.SAY: for i in Radio.SAY[k].size():
				if not (k + str(i + 1)) in want and not k.get_slice("_", 1) in want: continue
				r.voice.stream = r.grab(k, i, c); r.voice.play(); await r.voice.finished; await get_tree().create_timer(0.35).timeout
			rec.set_recording_active(false); rec.get_recording().save_to_wav(arg("out", "user://") + c + ".wav")
		print("RADIO played"); get_tree().quit(); return
	for c in ["en"]:                                          # this version is English only
		Cfg.v.lang = c; rec.set_recording_active(true); var n := 0
		for k in Radio.SAY:
			if k.contains("_") and n % 4: n += 1; continue          # a quarter of the unit answers is enough to hear
			r.free_at = 0.0; r.last.clear(); r.say(k); n += 1
			if not r.voice.playing: no("silent", c + " " + k)
			while r.voice.playing: await get_tree().process_frame
			await get_tree().create_timer(0.15).timeout
		rec.set_recording_active(false); rec.get_recording().save_to_wav(arg("out", "user://") + c + ".wav"); print("RADIO ", c, " said ", n)
	for k in Data.UNITS: for x in ["pick", "move"]: if not Radio.SAY.has(x + "_" + Radio.WHO.get(k, r._voice(k))) and not Radio.SAY.has("move_" + Radio.WHO.get(k, r._voice(k))): no("no lines for", k)
	# a file dropped in the voices/ folder beside the game is used instead of the built-in one
	var vd := Radio.pack_dir().path_join("en"); DirAccess.make_dir_recursive_absolute(vd)
	var wav := AudioStreamWAV.new(); wav.format = AudioStreamWAV.FORMAT_16_BITS; wav.mix_rate = 22050; var sil := PackedByteArray(); sil.resize(4410 * 2); wav.data = sil
	var tmp := vd.path_join("pick_tank1.wav"); wav.save_to_wav(tmp); r.cache.clear()
	var got := r.grab("pick_tank", 0, "en")
	if got == null or not got is AudioStreamWAV or got.get_length() > 0.5: no("voice pack folder not used", str(got))
	DirAccess.remove_absolute(tmp); r.cache.clear()
	if not r.grab("pick_tank", 0, "en") is AudioStreamWAV: no("built-in voice not found after pack removed", "null")
	# news waits for the speaker, and the end of the battle does not
	Cfg.v.lang = "en"; r.last.clear(); r.free_at = 0.0; r.say("pick_tank"); r.say("town", true)
	if r.waiting != "town": no("news did not wait", r.waiting)
	var t := Time.get_ticks_msec()
	while not r.last.has("town") and Time.get_ticks_msec() - t < 5000: await get_tree().process_frame
	if not r.last.has("town"): no("waiting news", "never said")
	r.free_at = 0.0; r.say("win", true)
	if not r.last.has("win"): no("end of battle", "not said")
	print("RADIO bad=", bad); get_tree().quit()
