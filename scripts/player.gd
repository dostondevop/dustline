class_name P
extends RefCounted
## One side's money, power, rank and support powers.
var id := 0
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
var clock := 0.0

func pay(n: float) -> bool:
	if money < n: return false
	frac += n; var k := int(frac); frac -= k; money -= k; return true

func earn(n: float) -> void:
	var k := int(round(n * income_mul)); money += k; earned += k; log_in.append([clock, k])

func per_min() -> int:
	while not log_in.is_empty() and log_in[0][0] < clock - 60.0: log_in.pop_front()
	var s := 0
	for e in log_in: s += e[1]
	return s

func rate() -> float: return Data.power_rate(made, used)

func recount(w: World) -> void:
	made = 0; used = 0
	for e in w.ents:
		if e is Building and e.team == id and not e.dead and e.done:
			if e.data.power > 0: made += e.data.power
			else: used -= e.data.power

func add_xp(n: float, w: World) -> void:
	xp += n
	while rank < Data.RANKS.size() - 1 and xp >= Data.RANKS[rank + 1]:
		rank += 1; points += 1
		if id == 0: w.say("Promoted to rank %d: you have a point to spend" % (rank + 1), Vector2.INF); w.snd("rank", Vector2.INF)

func buy(n: String) -> bool:
	if powers.has(n) or points < Data.POWERS[n].cost: return false
	points -= Data.POWERS[n].cost; powers[n] = 0.0; return true
