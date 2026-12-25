extends Node
## Games over the local network. One PC is the host and runs the rules; the others send orders and
## receive compact reports ten times a second. Nothing leaves the local network.
signal lobby_changed
signal starting(cfg: Dictionary)
signal go
signal closed(why: String)
signal left(slot: int, who: String)
const PORT := 47771
const FIND := 47772
const VER := "dustline-12"
const RATE := 0.1
const SPAN := 640.0
var on := false
var host := false
var playing := false
var lobby := {}                # {map, season, time, slots:[{kind, name, color, side, diff, ready}]}
var slot := 0
var peers := {}                # peer id -> slot
var waiting := {}
var w: World
var find := {}                 # address -> {name, map, now, max, t}
var udp: PacketPeerUDP
var beat := 0.0
var net_t := 0.0
var slow := 0
var sent := {}                 # peer -> {ent id -> last record}
var bytes_out := 0
var bytes_in := 0
var pilot_t := 0.0
var lag := 0.0

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	multiplayer.peer_disconnected.connect(_gone); multiplayer.server_disconnected.connect(func(): _shut("The host closed the game or the connection was lost")); multiplayer.connection_failed.connect(func(): _shut("Could not reach that PC. Check that the host's firewall allows Dustline"))
	multiplayer.connected_to_server.connect(func(): _hello.rpc_id(1, VER, my_name()))

func my_name() -> String: return Cfg.v.name if Cfg.v.name != "" else "Player"
static func clean(s: String) -> String:
	var o := ""
	for c in s.strip_edges().left(18): if c.unicode_at(0) >= 32: o += c
	return o if o != "" else "Player"

## Broadcast address of every home or office network this PC is on (cable, Wi-Fi, hotspot).
func _nets() -> Array:
	var l := ["255.255.255.255"]
	for a in IP.get_local_addresses():
		if a.begins_with("192.168.") or a.begins_with("10.") or (a.begins_with("172.") and int(a.get_slice(".", 1)) in range(16, 32)): var b := a.get_slice(".", 0) + "." + a.get_slice(".", 1) + "." + a.get_slice(".", 2) + ".255"; if not l.has(b): l.append(b)
	return l

# --- lobby --------------------------------------------------------------------------------------------------

func open(map: String, season: String, tod: String, port := PORT) -> bool:
	close(); var p := ENetMultiplayerPeer.new()
	if p.create_server(port, 7, 4) != OK: return false
	multiplayer.multiplayer_peer = p; on = true; host = true; slot = 0; lobby = {"map": map, "season": season, "time": tod, "slots": []}; set_map(map); lobby.slots[0] = _human(my_name(), 0, 0); lobby.slots[0].army = Cfg.v.army
	udp = PacketPeerUDP.new(); udp.set_broadcast_enabled(true); udp.set_dest_address("255.255.255.255", FIND); return true

func _human(n: String, color: int, sd: int) -> Dictionary: return {"kind": "human", "name": n, "color": color, "side": sd, "diff": 1, "ready": false, "army": "uz"}
func set_map(map: String) -> void:
	lobby.map = map; var n: int = Maps.def(map).players; var l: Array = lobby.slots
	while l.size() < n: l.append({"kind": "open", "name": "", "color": l.size(), "side": l.size(), "diff": 1, "ready": false, "army": "uz"})
	for i in range(l.size() - 1, n - 1, -1):                    # people move into free places of a smaller map
		if l[i].kind == "human":
			for j in n:
				if l[j].kind == "human": continue
				l[j] = l[i]
				for p in peers: if peers[p] == i: peers[p] = j
				break
		l.remove_at(i)
	for p in peers.keys(): if peers[p] >= l.size(): _bye.rpc_id(p, "The new map is too small for everyone"); peers.erase(p)
	push()

func push() -> void:
	if host: for p in peers: _lobby.rpc_id(p, lobby, peers[p])
	lobby_changed.emit()

func join(ip: String, port := PORT) -> bool:
	close(); var p := ENetMultiplayerPeer.new()
	if p.create_client(ip.strip_edges(), port, 4) != OK: return false
	multiplayer.multiplayer_peer = p; on = true; host = false; return true

func close() -> void:
	if multiplayer.multiplayer_peer is ENetMultiplayerPeer:
		if host: for p in peers: _bye.rpc_id(p, "The host closed the game")
		if multiplayer.multiplayer_peer.get_connection_status() != MultiplayerPeer.CONNECTION_DISCONNECTED: multiplayer.multiplayer_peer.poll(); multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new(); on = false; host = false; playing = false; peers.clear(); waiting.clear(); sent.clear(); lobby = {}; w = null
	if udp: udp.close(); udp = null

func _shut(why: String) -> void: if on: close(); closed.emit(why)

## Look for games on the local network.
func search(yes: bool) -> void:
	find.clear(); if on: return
	if udp: udp.close(); udp = null
	if yes: udp = PacketPeerUDP.new(); if udp.bind(FIND) != OK: udp = null

@rpc("any_peer", "call_remote", "reliable")
func _hello(ver: String, n: String) -> void:
	if not host: return
	var p := multiplayer.get_remote_sender_id(); if peers.has(p): return
	if ver != VER: _bye.rpc_id(p, "The two PCs have different versions of the game"); return
	if playing: _bye.rpc_id(p, "That game has already started"); return
	for i in lobby.slots.size():
		if lobby.slots[i].kind == "open":
			var used: Array = lobby.slots.filter(func(s): return s.kind != "open").map(func(s): return s.color); var c: int = i
			while used.has(c): c = (c + 1) % 8
			peers[p] = i; lobby.slots[i] = _human(clean(n), c, lobby.slots[i].side); _patience(p); push(); return
	_bye.rpc_id(p, "That game is full")

## Loading a map can take a while; do not drop anyone for it.
func _patience(p: int) -> void:
	var e: ENetPacketPeer = (multiplayer.multiplayer_peer as ENetMultiplayerPeer).get_peer(p); if e: e.set_timeout(64, 20000, 60000)

@rpc("authority", "call_remote", "reliable")
func _lobby(l: Dictionary, my: int) -> void:
	var first := lobby.is_empty(); lobby = l; slot = my; _patience(1); lobby_changed.emit(); if first: edit("army", Cfg.v.army)
@rpc("authority", "call_remote", "reliable")
func _bye(why: String) -> void: _shut(why)

## A player changes their own colour, team or ready mark.
func edit(k: String, x: Variant) -> void:
	if host: _apply_edit(0, k, x)
	else: _edit.rpc_id(1, k, x)
@rpc("any_peer", "call_remote", "reliable")
func _edit(k: String, x: Variant) -> void: var p := multiplayer.get_remote_sender_id(); if host and not playing and peers.has(p): _apply_edit(peers[p], k, x)
func _apply_edit(i: int, k: String, x: Variant) -> void:
	var s: Dictionary = lobby.slots[i]
	if k == "color" and x is int and x >= 0 and x < 8 and not lobby.slots.any(func(q): return q != s and q.kind != "open" and q.color == x): s.color = x
	elif k == "side" and x is int and x >= 0 and x < 8: s.side = x
	elif k == "ready" and x is bool: s.ready = x
	elif k == "army" and x is String and Army.ARMIES.has(x): s.army = x
	push()

func can_start() -> String:
	var l: Array = lobby.slots.filter(func(s): return s.kind == "human" or s.kind == "ai"); if l.size() < 2: return "Waiting for another player"
	if l.all(func(s): return s.side == l[0].side): return "Everyone is on the same team"
	for i in lobby.slots.size(): if i > 0 and lobby.slots[i].kind == "human" and not lobby.slots[i].ready: return "Waiting for %s to be ready" % lobby.slots[i].name
	return ""

func make_cfg(my: int) -> Dictionary:
	var l := []
	for i in lobby.slots.size(): var s: Dictionary = lobby.slots[i]; l.append({"name": s.name if s.kind == "human" else "Computer %d" % i, "color": s.color, "side": s.side, "ai": s.kind == "ai", "diff": s.diff, "army": s.get("army", "uz"), "start": i, "on": s.kind == "human" or s.kind == "ai"})
	return {"map": lobby.map, "season": lobby.season, "time": lobby.time, "players": l, "me": my, "net": true, "puppet": my != 0}

func begin() -> void:
	if not host or can_start() != "": return
	playing = true; waiting.clear(); sent.clear(); if udp: udp.close(); udp = null
	for p in peers: waiting[p] = true; _start.rpc_id(p, make_cfg(peers[p]))
	starting.emit(make_cfg(0))
@rpc("authority", "call_remote", "reliable")
func _start(c: Dictionary) -> void: playing = true; starting.emit(c)

## Called on every PC when its map is loaded. The battle starts when all are there.
func loaded(world: World) -> void:
	w = world; w.set_physics_process(false)
	if host: _all_in()
	else: _here.rpc_id(1)
@rpc("any_peer", "call_remote", "reliable")
func _here() -> void: if host: waiting.erase(multiplayer.get_remote_sender_id()); _all_in()
func _all_in() -> void:
	if w == null or not waiting.is_empty() or w.is_physics_processing(): return
	for p in peers: _go.rpc_id(p)
	w.set_physics_process(true); go.emit()
@rpc("authority", "call_remote", "reliable")
func _go() -> void: if w: w.set_physics_process(true); go.emit()

func _gone(p: int) -> void:
	if not host or not peers.has(p): return
	var i: int = peers[p]; var n: String = lobby.slots[i].name; peers.erase(p); sent.erase(p); waiting.erase(p)
	if not playing: lobby.slots[i] = {"kind": "open", "name": "", "color": i, "side": i, "diff": 1, "ready": false, "army": "uz"}; push(); return
	if w and is_instance_valid(w) and not w.over:               # the others play on; the computer takes the army over
		if not w.players[i].out: w.give_ai(i, 1); w.say(-1, "%s left. The computer takes over" % n, w.players[i].home, true)
		for e in w.ents: if e is Drone and e.team == i: e.pilot = false
	left.emit(i, n); _all_in()

# --- battle ---------------------------------------------------------------------------------------------------

func send_cmd(n: String, a: Array) -> void: if on and not host: _cmd.rpc_id(1, n, a)
@rpc("any_peer", "call_remote", "reliable", 1)
func _cmd(n: String, a: Array) -> void: var p := multiplayer.get_remote_sender_id(); if host and w and is_instance_valid(w) and peers.has(p): w.do_cmd(peers[p], n, a)

@rpc("any_peer", "call_remote", "unreliable_ordered", 3)
func _pilot(id: int, yaw: float, tilt: float, thr: float) -> void:
	var p := multiplayer.get_remote_sender_id(); if not host or w == null or not is_instance_valid(w) or not peers.has(p): return
	var e := w.get_ent(id); if e is Drone and e.team == peers[p] and e.pilot and is_finite(yaw) and is_finite(tilt) and is_finite(thr): e.yaw = yaw; e.tilt = clampf(tilt, -1.45, 0.9); e.throttle = clampf(thr, 0.0, 1.0)
func pilot(d: Drone, dt: float) -> void:
	pilot_t -= dt; if on and not host and pilot_t <= 0.0: pilot_t = 0.05; _pilot.rpc_id(1, d.id, d.yaw, d.tilt, d.throttle)

@rpc("authority", "call_remote", "reliable", 1)
func _events(b: PackedByteArray) -> void:
	bytes_in += b.size(); if w == null or not is_instance_valid(w): return
	var l: Variant = bytes_to_var(b.decompress_dynamic(4000000, FileAccess.COMPRESSION_GZIP)); if l is Array: for a in l: w.apply(a)

@rpc("authority", "call_remote", "reliable", 1)
func _state(a: Array) -> void:
	if w == null or not is_instance_valid(w): return
	w.time = a[0]; w.players[w.me].unpack(a[1])
	for i in a[2].size(): var t: Dictionary = w.towns[i]; var o: int = t.owner; t.owner = a[2][i][0]; t.prog = a[2][i][1]; t.by = a[2][i][2]; if o != t.owner: w.paint_town(t)

@rpc("authority", "call_remote", "unreliable", 2)
func _snap(b: PackedByteArray) -> void:
	bytes_in += b.size(); if w == null or not is_instance_valid(w): return
	var n := b.size() / 13
	for i in n:
		var o := i * 13; var e: Variant = w.by_id.get(b.decode_u16(o)); if not is_instance_valid(e) or e.dead: continue
		var f := b[o + 8]; e.net_hidden = f & 1; if f & 1: continue
		var q := Vector2(b.decode_u16(o + 2), b.decode_u16(o + 4)) / 65535.0 * SPAN - Vector2(SPAN, SPAN) * 0.5; e.hp = maxf(1.0, b[o + 7] / 255.0 * e.maxhp); e.lit = f & 2; e.net_fight = f & 4
		var x := b[o + 9]; var tid := b.decode_u16(o + 10); e.target = w.by_id.get(tid) if tid > 0 else null
		if e.is_b:
			if not e.done: e.prog = x / 255.0
		else:
			e.net_yaw = b[o + 6] / 256.0 * TAU
			if e.armor == "drone" or e.armor == "air": e.net_y = x * 0.25 - 4.0
			elif e is Unit: e.load_n = x
			if e is Unit: e.cloaked = f & 8 > 0; e.stun = w.time + 0.6 if f & 16 else e.stun
			var d: float = e.p2.distance_to(q); if d > 25.0 and not e.armor in ["drone", "air"]: e.p2 = q; e.reset_physics_interpolation()
			e.net_p = q; e.net_v = d / (RATE * 1.15)
			if e is Unit and e.kind == "droneop": e.drone_cd = b[o + 12] * 0.25

@rpc("authority", "call_remote", "unreliable", 2)
func _shots(b: PackedByteArray) -> void:
	bytes_in += b.size(); if w == null or not is_instance_valid(w): return
	var all := Data.WLIST
	for i in b.size() / 12:
		var o := i * 12; var by: Variant = w.by_id.get(b.decode_u16(o)); var tg: Variant = w.by_id.get(b.decode_u16(o + 2)); if not is_instance_valid(by) or by.dead or not is_instance_valid(tg) or tg.dead: continue
		var k := b[o + 4]; if k >= all.size(): continue
		var wp: Dictionary = all[k]; by.recoil = wp.get("recoil", 0.0); w.fire(by, tg, wp, by.muzzle(), Vector3(b.decode_u16(o + 6) / 65535.0 * SPAN - SPAN * 0.5, b.decode_u16(o + 10) * 0.01 - 20.0, b.decode_u16(o + 8) / 65535.0 * SPAN - SPAN * 0.5), b[o + 5] > 0, 0.0)

static func _u(v: float) -> int: return clampi(int((v + SPAN * 0.5) / SPAN * 65535.0), 0, 65535)

func _rec(e: Ent) -> PackedByteArray:
	var b := PackedByteArray(); b.resize(13); b.encode_u16(0, e.id); b.encode_u16(2, _u(e.p2.x)); b.encode_u16(4, _u(e.p2.y)); b[6] = int(fposmod(e.rotation.y, TAU) / TAU * 256.0) & 255; b[7] = clampi(ceili(e.hp / e.maxhp * 255.0), 0, 255)
	var x := 0; var fight := false
	if e.is_b: x = int(clampf(e.prog, 0, 1) * 255.0)
	elif e.armor == "drone" or e.armor == "air": x = clampi(int((e.position.y + 4.0) * 4.0), 0, 255); fight = e is Air and not e.parked
	else: x = e.load_n; fight = e.crouch > 0.5 or (e.data.has("builder") and e.order == "build" and e.arrived)
	b[8] = (2 if e.lit else 0) | (4 if fight else 0) | (8 if e.cloaked else 0) | (16 if e.stun > w.time else 0); b[9] = x; b.encode_u16(10, e.target.id if is_instance_valid(e.target) and not e.target.dead else 0)
	if e is Unit and e.kind == "droneop": b[12] = clampi(int(ceilf(e.drone_cd * 4.0)), 0, 255)
	return b

var third := 0
var report_us := 0
## Called every step. A third of the units is reported each time, so each unit goes out ten times a second
## and the work is spread evenly.
func _report() -> void:
	var t0 := Time.get_ticks_usec(); third = (third + 1) % 3
	if third == 0: slow += 1
	_units(); if third == 0: _rest()
	report_us = Time.get_ticks_usec() - t0

func _units() -> void:
	if not w.events.is_empty():
		var b := var_to_bytes(w.events).compress(FileAccess.COMPRESSION_GZIP); w.events.clear(); for p in peers: _events.rpc_id(p, b); bytes_out += b.size()
	var recs := {}; var hid := PackedByteArray(); hid.resize(13); hid[8] = 1
	for e in w.ents: if e.id % 3 == third and not (e.is_b and e.civ and e.hp >= e.maxhp): recs[e.id] = [e, _rec(e)]
	for p in peers:
		var t: int = peers[p]; var sd := w.side[t]; if not sent.has(p): sent[p] = {}
		var old: Dictionary = sent[p]; var out := PackedByteArray()
		for id in recs:
			var e: Ent = recs[id][0]; var r: PackedByteArray = recs[id][1]
			if e.team < 8 and w.side[e.team] != sd and (not w.land.visible_to(t, e.p2) or e.hidden_from(sd)):       # never tell a player about units they cannot see
				if e.is_b and not e.cloaked: continue
				r = hid.duplicate(); r.encode_u16(0, id)
			if old.get(id) == r and (id + slow) % 12 != 0: continue     # unchanged; repeated now and then in case a packet was lost
			old[id] = r; out.append_array(r); if out.size() > 1170: _snap.rpc_id(p, out); bytes_out += out.size(); out = PackedByteArray()
		if not out.is_empty(): _snap.rpc_id(p, out); bytes_out += out.size()
		if slow % 100 == 0: for id in old.keys(): if id % 3 == third and not recs.has(id): old.erase(id)

func _rest() -> void:
	var shots: Array = w.shot_log; w.shot_log = []
	for p in peers:
		var t: int = peers[p]; var sb := PackedByteArray()
		for s in shots:
			if not (w.land.visible_to(t, s[5]) or w.land.visible_to(t, s[6])): continue
			var o := sb.size(); sb.resize(o + 12); sb.encode_u16(o, s[0]); sb.encode_u16(o + 2, s[1]); sb[o + 4] = s[2]; sb[o + 5] = 1 if s[4] else 0; sb.encode_u16(o + 6, _u(s[3].x)); sb.encode_u16(o + 8, _u(s[3].z)); sb.encode_u16(o + 10, clampi(int((s[3].y + 20.0) * 100.0), 0, 65535))
			if sb.size() > 1170: _shots.rpc_id(p, sb); bytes_out += sb.size(); sb = PackedByteArray()
		if not sb.is_empty(): _shots.rpc_id(p, sb); bytes_out += sb.size()
		if slow % 3 == 0: _state.rpc_id(p, [w.time, w.players[t].pack(), w.towns.map(func(x): return [x.owner, x.prog, x.by])])

func _physics_process(_dt: float) -> void:
	if not on or not host or not playing or w == null or not is_instance_valid(w) or not w.is_physics_processing(): return
	_report()

func _process(dt: float) -> void:
	if udp == null: return
	beat -= dt
	if on and host and beat <= 0.0:
		beat = 1.0; var n: int = lobby.slots.filter(func(s): return s.kind != "open").size(); var msg := JSON.stringify({"g": VER, "n": lobby.slots[0].name, "m": lobby.map, "k": n, "x": lobby.slots.size()}).to_utf8_buffer()
		for a in _nets(): udp.set_dest_address(a, FIND); udp.put_packet(msg)
	elif not on:
		while udp.get_available_packet_count() > 0:
			var raw := udp.get_packet(); var ip := udp.get_packet_ip(); if raw.size() > 600: continue
			var d: Variant = JSON.parse_string(raw.get_string_from_utf8())
			if d is Dictionary and d.get("g") == VER and Maps.valid(str(d.get("m", ""))): var fresh := not find.has(ip); find[ip] = {"name": clean(str(d.get("n", ""))), "map": d.m, "now": int(d.get("k", 1)), "max": int(d.get("x", 2)), "t": Time.get_ticks_msec()}; if fresh: lobby_changed.emit()
		if beat <= 0.0: beat = 1.0; for ip in find.keys(): if Time.get_ticks_msec() - find[ip].t > 4000: find.erase(ip); lobby_changed.emit()
