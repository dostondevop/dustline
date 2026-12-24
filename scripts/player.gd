class_name P
extends RefCounted
## One player's money, power, rank and support powers.
var id := 0
var on := true               # takes part in this battle
var out := false             # defeated
var name := ""
var start := 0
var home := Vector2.ZERO
var units := 0
var money := Data.START_MONEY
var frac := 0.0
var made := 0
var used := 0
var xp := 0.0
var rank := 0
var points := 0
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

func rate() -> float: return Data.power_rate(made, used)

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
	if powers.has(n) or points < Data.POWERS[n].cost: return false
	points -= Data.POWERS[n].cost; powers[n] = 0.0; return true

func pack() -> Array: return [money, made, used, rank, points, powers, per_min(), units, killed, lost, earned]
func unpack(a: Array) -> void: money = a[0]; made = a[1]; used = a[2]; rank = a[3]; points = a[4]; powers = a[5]; net_min = a[6]; units = a[7]; killed = a[8]; lost = a[9]; earned = a[10]
