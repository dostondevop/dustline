class_name Lang
## Turns English texts into the chosen language. The host sends messages in English; every PC shows them in its own language.
const CODES := ["en", "ru", "uz"]
const NAMES := ["English", "Русский", "O‘zbekcha"]
static var words := {}
static var low := {}             # lower case English -> English
static var forms := []           # [regex, English] for texts with names or numbers inside
static var missing := {}         # tests: texts without a translation

static func at() -> int: return maxi(0, CODES.find(Cfg.v.lang))

static func _load() -> void:
	for l in Words.LIST.replace("\r", "").split("\n", false): var p := l.split("|"); words[p[0]] = p; low[p[0].to_lower()] = p[0]
	var keys := words.keys().filter(func(k): return k.contains("%")); keys.sort_custom(func(a, b): return a.length() > b.length())
	var esc := RegEx.create_from_string("[.*+?^${}()|\\[\\]\\\\]")
	for k in keys:
		var s: String = esc.sub(k, "\\$0", true).replace("%\\+d", "([+-]\\d+)").replace("%%", "%").replace("%s", "(.*?)").replace("%d", "(\\d+)"); forms.append([RegEx.create_from_string("^" + s + "$"), k])

## Any text, whole or line by line, also with names and numbers already filled in.
static func t(s: String) -> String:
	if at() == 0 or s == "": return s
	if words.is_empty(): _load()
	if words.has(s): return words[s][at()]
	if low.has(s.to_lower()): return words[low[s.to_lower()]][at()].to_lower()
	if s.contains("\n"): return "\n".join(Array(s.split("\n")).map(func(x): return t(x)))
	for f in forms:
		var m: RegExMatch = f[0].search(s)
		if m: var out: String = words[f[1]][at()].replace("%+d", "%s").replace("%d", "%s"); return out % Array(m.strings).slice(1).map(func(x): return t(x) if not x.is_valid_int() else x)
	missing[s] = true; return s

## Text with places to fill in.
static func f(s: String, a: Variant) -> String:
	if at() == 0: return s % a
	if words.is_empty(): _load()
	if not words.has(s): missing[s] = true; return s % a
	return words[s][at()] % a
