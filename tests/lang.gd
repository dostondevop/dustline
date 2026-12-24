extends Node
## Every text in every language: nothing left in English, same places for numbers, nothing wider than the screen. args: lang=ru out=FOLDER (pictures)
var main: Node
var bad := 0
const SAME := ["DUSTLINE", "English", "Русский", "O‘zbekcha", "192.168.1.20", "Dusty"]
func wait(s: float) -> void: await get_tree().create_timer(s, true, false, true).timeout
func no(n: String, x: Variant) -> void: bad += 1; print("FAIL ", n, " ", x)
var out := ""
var part := 0                    # 1 menus only, 2 battle only
var shown := 0
func look(n: String) -> void:
	await wait(0.15); var scr := get_viewport().get_visible_rect().size; shown += 1
	for c in get_tree().root.find_children("*", "Control", true, false):
		if c.is_visible_in_tree() and (c is Label or c is Button) and c.text != "":
			var r: Rect2 = c.get_global_rect(); if r.end.x > scr.x + 1 or r.position.x < -1 or r.end.y > scr.y + 1: no("off the screen on " + n, [c.text.left(40), r])
			if c is Label and c.clip_text: no("cut", c.text)
	if out != "": await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s%s_%s.jpg" % [out, Cfg.v.lang, n], 0.9)
func _ready() -> void:
	var lang := "ru"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("lang="): lang = a.get_slice("=", 1)
		elif a.begins_with("part="): part = int(a.get_slice("=", 1))
		elif a.begins_with("out="): out = a.get_slice("=", 1)
	for l in Words.LIST.replace("\r", "").split("\n", false):
		var p := l.split("|"); if p.size() != 3: no("three languages", l); continue
		var re := RegEx.create_from_string("%[+]?[sd%]"); var f := p.duplicate(); for i in 3: f[i] = "".join(re.search_all(p[i]).map(func(m): return m.get_string()))
		if f[0] != f[1] or f[0] != f[2]: no("places for numbers", l)
	for k in Radio.SAY: for s in Radio.SAY[k]: if s.split("|").size() != 3: no("radio", s)
	for k in Radio.SAY: for i in Radio.SAY[k].size(): for c in Lang.CODES: if not ResourceLoader.exists(Radio.file(k, i, c)): no("voice file missing", Radio.file(k, i, c))
	Cfg.v.lang = lang; Cfg.v.quality = 0; Cfg.v.name = "Dusty"; DisplayServer.window_set_size(Vector2i(1920, 1080)); 
	if part != 2: await menus()
	if part != 1: await battle()
	var done := {}; for l in Words.LIST.replace("\r", "").split("\n", false): for x in l.split("|").slice(1): done[x.get_slice("%", 0).strip_edges()] = true
	for s in Lang.missing: if s not in SAME and RegEx.create_from_string("[A-Za-z]{2,}").search(s) and not done.keys().any(func(x): return x.length() > 3 and s.strip_edges().begins_with(x)): no("not translated", s)
	print("LANG ", lang, " bad=", bad, " screens=", shown, " texts=", Words.LIST.count("\n") - 1); get_tree().quit()
func menus() -> void:
	await main.open_menu(); await look("menu")
	for x in [["solo", "river", "winter", "night"], ["solo", MapGen.FIRST, "spring", "cycle"]]: Cfg.v.map = x[1]; Cfg.v.season = x[2]; Cfg.v.time = x[3]; main.menu.show_page(x[0]); await look("solo_" + x[1].left(3))
	for k in Maps.DEFS: Lang.t(Maps.def(k).about); Lang.t(Maps.def(k).name)
	for k in Seasons.RULES: Lang.t(Seasons.RULES[k].text)
	main.menu.show_page("settings"); var st: SettingsUI = main.menu.page.get_child(0)
	for n in st.pages: st.show_page(n); await look("set_" + n)
	main.menu.show_page("net"); Net.open("ring", "autumn", "dusk", 47831); await look("lobby"); Net.close(); main.menu.show_page("net"); await look("net"); main.menu.show_page(""); main.menu.ask_quit(); await look("quit")
func battle() -> void:
	await main.start(World.duel("river", "summer", "day", 1, 0)); var g: Play = main.play; g.autotest = true; var w := g.w; var home: Vector2 = w.players[0].home; w.players[0].money = 50000; await look("battle")
	var i := 0
	for k in Data.UNITS: i += 1; if Data.UNITS[k].get("layer", "") != "sea": var u := w.add_unit(k, 0, home + Vector2(i * 6 - 40, 34)); w.refresh(); g.select([u]); g.hud._process(1.0); await look("unit_" + k) if k in ["digger", "droneop", "tank"] else await get_tree().process_frame
	for k in Data.BUILDINGS: i += 1; var b := w.add_building(k, 0, home + Vector2(i * 9 - 160, 60), 0.0, true); g.select([b]); g.hud._process(1.0); await look("b_" + k) if k in ["factory", "barracks", "bunker"] else await get_tree().process_frame
	w.players[0].points = 2; g.hud._process(1.0); g.aim = "strike"; await wait(0.1); g.aim = "amove"; await wait(0.1); g.cancel(); g.start_place("tower"); await wait(0.1); g.cancel()
	for s in ["Not enough money", "Build this first: Supply depot", "Can't build there", "Town captured: +$300 a minute", "Computer 1 took one of your towns", "Computer 1 is defeated", "Under attack: Command post", "Lost: Battle tank", "Enemy building destroyed: Drone post", "Supply drop: $500 to whoever gets there first", "+$500 supplies", "Your army is full (150 units)", "Dusty left. The computer takes over", "Vehicle factory finished", "+$120 from the wreck", "Promoted to rank 2: you have a point to spend", "Rifle team is now Veteran", "Enemy airstrike incoming", "Enemy drone swarm"]: w.message.emit(s, Vector2.INF, false)
	await look("news"); g.pause(true); await look("pause"); g._sure("Leave this battle?", g.pause.bind(false)); await look("sure"); g.pause(false); w.finish(0); await wait(3.2); await look("end")
