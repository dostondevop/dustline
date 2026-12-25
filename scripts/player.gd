class_name P
extends RefCounted
## One player: army, money, power, rank, upgrades and support powers.
var army := "uz"
var d := {}                  # the rules as this army sees them (Data.for_army)
var ups := {}                # finished upgrades
var plv := {}                # how often a power was bought
var series := {}             # China: how many of the same vehicle in a row
var cache := {}
var dirty := false            # joined PC: the rules changed, strengthen the units on the next step
var flags := {}
var id := 0
var on := true               # takes part in this battle
var out := false             # defeated
var name := ""
var start := 0
var home := Vector2.ZERO
var units := 0
var smoke_t := -9.0           # next smoke grenade for a rescue
var money := Data.START_MONEY
var frac := 0.0
var made := 0
var used := 0
var xp := 0.0
var rank := 0
var points := 1
var powers := {}             # name -> seconds until ready
var ai: AI
var income_mul := 1.0
var log_in := []             # [time, amount]
var earned := 0
var killed := 0
var lost := 0
var trained := 0
var razed := 0
var taken := 0
var tally := []              # for the table after the battle: trained, destroyed, lost, buildings, towns, earned
func sums() -> Array: return [trained, killed, lost, razed, taken, earned]
var clock := 0.0
var last_alarm := -99.0
var net_min := -1

func pay(n: float) -> bool:
	if money < n: return false
	frac += n; var k := int(frac); frac -= k; money -= k; return true

func earn(n: float) -> void:
	var k := int(round(n * income_mul)); money += k; earned += k; log_in.append([clock, k])

func per_min() -> int:
	if net_min >= 0: return net_min
	while not log_in.is_empty() and log_in[0][0] < clock - 60.0: log_in.pop_front()
	var s := 0
	for e in log_in: s += e[1]
	return s

func rate() -> float: return 0.4 if blackout > clock else Data.power_rate(made, used)
var blackout := -1.0

func set_army(a: String) -> void: army = a if Army.ARMIES.has(a) else "uz"; d = Data.for_army(army); flags = d.flag.duplicate(); cache.clear()
func flag(f: String) -> bool: return flags.has(f)

## What a unit or building of this army is worth now, with every finished upgrade in it.
func eff(k: String) -> Dictionary:
	if cache.has(k): return cache[k]
	var bld: bool = d.buildings.has(k) or Data.BUILDINGS.has(k); var o: Dictionary = (d.units.get(k, d.buildings.get(k, Data.UNITS.get(k, Data.BUILDINGS.get(k, {}))))).duplicate(); var m: Dictionary = o.get("mul", {}).duplicate(); o["mul"] = m; var tg := Army.tags(k, o, bld)
	for n in ups:
		var f: Dictionary = Army.UPGRADES[n].fx
		if f.has("flag") or not ((f.has("for") and f["for"].has(k)) or (f.has("tag") and (tg.has(f.tag) or (f.tag == "capture" and o.has("capture"))))): continue
		for x in f:
			match x:
				"for", "tag": pass
				"hp", "speed", "sight": o[x] *= f[x]
				"dmg", "rof", "range", "arm": m[x] = m.get(x, 1.0) * f[x]
				_: o[x] = f[x]
	if d.of == "china" and series.get("k", "") == k and series.n > 0: o["cost"] = snappedi(o.cost * (1.0 - minf(0.04 * series.n, 0.25 if flag("lines") else 0.16)), 5)
	if k == "generator" and flag("rods"): o["power"] = int(o.power * 1.5)
	cache[k] = o; return o

## The unit of this army that does a certain job.
func role(tr: String) -> String:
	for k in d.units: if d.units[k].has(tr): return k
	return d.units.keys()[0]
func is_role(k: String, tr: String) -> bool: return Data.UNITS.has(k) and Data.UNITS[k].has(tr)

## China's assembly lines: vehicles of one type after another get cheaper.
func made_one(k: String) -> void:
	if d.of != "china" or Data.UNITS[k].get("inf", false): return
	if series.get("k", "") == k: series.n += 1
	else: series = {"k": k, "n": 1}
	cache.clear()

func add_up(n: String, w: World) -> void:
	if ups.has(n): return
	ups[n] = true; var f: Dictionary = Army.UPGRADES[n].fx
	if f.has("flag"): flags[f.flag] = true
	refit(w)
func refit(w: World) -> void:
	cache.clear()
	for e in w.ents: if e.team == id and not e.dead and not (e is Drone): e.fit()
	recount(w)

## Why this cannot be bought now, or "".
func lacks(q: Dictionary, w: World) -> String:
	if q.has("needs") and not w.has(id, q.needs): return "Needs: " + eff(q.needs).name
	return ""
## Price, time and name of a thing in a building's queue. Upgrades start with a plus.
func item(q: String) -> Dictionary: return Army.UPGRADES[q.substr(1)] if q.begins_with("+") else eff(q)

func recount(w: World) -> void:
	made = 0; used = 0
	for e in w.ents:
		if e.is_b and e.team == id and not e.dead and e.done:
			if e.data.power > 0: made += e.data.power
			else: used -= e.data.power

func add_xp(n: float, w: World) -> void:
	xp += n
	while rank < Data.RANKS.size() - 1 and xp >= Data.RANKS[rank + 1]:
		rank += 1; points += 1; w.say(id, "Promoted to rank %d: you have a point to spend" % (rank + 1)); w.ring_bell(id, "rank")

func buy(n: String) -> bool:
	if points < 1 or not can_buy(n): return false
	points -= 1; plv[n] = plv.get(n, 0) + 1; if not powers.has(n): powers[n] = 0.0
	cache.clear(); return true
func can_buy(n: String) -> bool: return d.powers.has(n) and rank + 1 >= d.powers[n].rank and plv.get(n, 0) < d.powers[n].get("up", 1)

func pack() -> Array: return [money, made, used, rank, points, powers, per_min(), units, killed, lost, earned, plv, ups, series, blackout]
func unpack(a: Array) -> void:
	money = a[0]; made = a[1]; used = a[2]; rank = a[3]; points = a[4]; powers = a[5]; net_min = a[6]; units = a[7]; killed = a[8]; lost = a[9]; earned = a[10]; plv = a[11]; blackout = a[14]
	if a[12].size() != ups.size() or a[13] != series:
		dirty = true; series = a[13]
		for n in a[12]: if not ups.has(n): ups[n] = true; var f: Dictionary = Army.UPGRADES[n].fx; if f.has("flag"): flags[f.flag] = true
		cache.clear()
