class_name Radio
extends Node
## What the soldiers say. Shown as text; spoken too when audio/voice/<language>/<name><number>.wav exists. The radio sound is made here, so any clean recording works.
const SAY := {                    # English | Russian | Uzbek; the first is file number 1. Orders are <what>_<who>.
	"pick_rifle": ["Rifles here. Boots are still warm.|Стрелки на связи. Сапоги ещё не остыли.|O‘qchilar aloqada. Etiklar hali sovimadi.", "Four of us, one plan.|Нас четверо, план один.|Biz to‘rt kishi, reja bitta.", "Go ahead, we hear you.|Говорите, слышим вас.|Gapiring, eshityapmiz."],
	"move_rifle": ["Packing up, moving out.|Собрались, выходим.|Yig‘ildik, chiqyapmiz.", "Stay low, keep going.|Пригнулись и вперёд.|Egilib, oldinga.", "Another walk, then.|Значит, опять пешком.|Demak, yana piyoda."],
	"attack_rifle": ["Pick a target and fire!|Выбрать цель и огонь!|Nishonni tanlang va oting!", "Keep their heads down!|Не давать им подняться!|Boshini ko‘tartirmang!", "Push them back!|Отбросить их!|Ularni orqaga suring!"],
	"pick_rpg": ["Tubes loaded. Stand clear.|Трубы заряжены. Отойдите.|Quvurlar o‘qlangan. Chetga turing.", "Got some armor for us?|Есть для нас броня?|Bizga zirhli nishon bormi?", "Heavy load, light mood.|Груз тяжёлый, настроение лёгкое.|Yuk og‘ir, kayfiyat yengil."],
	"move_rpg": ["Careful with the rockets.|Осторожно с ракетами.|Raketalarga ehtiyot bo‘ling.", "Carrying them over.|Несём туда.|O‘sha yoqqa olib boryapmiz.", "Slow, but we get there.|Медленно, но дойдём.|Sekin, lekin yetib boramiz."],
	"attack_rpg": ["Rocket away!|Ракета пошла!|Raketa ketdi!", "Aim for the side!|Целься в борт!|Yoniga nishonga ol!", "Open that tin can!|Вскрыть эту банку!|Bu tunukani yoring!"],
	"pick_droneop": ["Uh, yes? Batteries are full.|Э, да? Батареи заряжены.|Ha, labbay? Batareyalar to‘la.", "Please, no loud noises.|Только, пожалуйста, без шума.|Iltimos, shovqin qilmang.", "Signal is good. I think.|Сигнал хороший. Кажется.|Signal yaxshi. Shekilli."],
	"move_droneop": ["Going. Is it safe there?|Иду. А там безопасно?|Ketyapman. U yer xavfsizmi?", "Packing the goggles.|Убираю очки.|Ko‘zoynakni yig‘ishtiryapman.", "I will find a quiet corner.|Найду тихий уголок.|Tinchroq burchak topaman."],
	"attack_droneop": ["I see them on the screen!|Вижу их на экране!|Ularni ekranda ko‘ryapman!", "Hold still, please.|Стойте смирно, пожалуйста.|Qimirlamay turing, iltimos.", "Diving now!|Пикирую!|Sho‘ng‘iyapman!"],
	"pick_digger": ["What is it this time?|Ну что на этот раз?|Bu safar nima bo‘ldi?", "My tea was still hot.|Чай ещё не остыл.|Choyim hali issiq edi.", "Show me where to dig.|Покажи, где копать.|Qayerni qazishni ko‘rsating."],
	"move_digger": ["Fine, fine, I am going.|Ладно, ладно, еду.|Xo‘p, xo‘p, ketyapman.", "This machine is not a race car.|Это вам не гоночная машина.|Bu poyga mashinasi emas.", "Mind the bucket.|Берегись ковша.|Kovshdan ehtiyot bo‘ling."],
	"pick_truck": ["Supplies on wheels.|Снабжение на колёсах.|G‘ildirakdagi ta’minot.", "Tank is full, where to?|Бак полный, куда ехать?|Bak to‘la, qayerga?", "Fragile things on board.|На борту хрупкий груз.|Yuk mo‘rt, ehtiyot kerak."],
	"move_truck": ["I know a shortcut.|Знаю короткую дорогу.|Qisqa yo‘lni bilaman.", "Driving, driving.|Еду, еду.|Ketyapman, ketyapman.", "Hope that road is clear.|Надеюсь, дорога свободна.|Yo‘l ochiq bo‘lsa kerak."],
	"pick_gun": ["Gun truck, engine hot.|Пулемётная машина, мотор горячий.|Pulemyotli mashina, motor qizigan.", "Fast and loud. That is us.|Быстрые и громкие. Это мы.|Tez va shovqinli. Bu biz.", "Hold on to your hats.|Держите шапки.|Do‘ppini mahkam ushlang."],
	"move_gun": ["Foot down!|Газ в пол!|Gazni bos!", "See you there.|Увидимся на месте.|O‘sha yerda ko‘rishamiz.", "Leaving only dust.|Останется одна пыль.|Ortimizda faqat chang qoladi."],
	"attack_gun": ["Belt is in, firing!|Лента вставлена, огонь!|Lenta joyida, otyapmiz!", "Circle round them!|Обходи их кругом!|Ularni aylanib o‘t!", "Catch this!|Ловите!|Mana sizga!"],
	"pick_tank": ["Best crew in the army.|Лучший экипаж в армии.|Armiyadagi eng zo‘r ekipaj.", "Fifty tonnes of good manners.|Пятьдесят тонн хороших манер.|Ellik tonna odob.", "Barrel clean, crew hungry.|Ствол чистый, экипаж голодный.|Stvol toza, ekipaj och."],
	"move_tank": ["Tracks are turning.|Гусеницы пошли.|Zanjirlar aylandi.", "Roads are for others.|Дороги для других.|Yo‘llar boshqalarga.", "Make some room.|Освободите место.|Joy bo‘shating."],
	"attack_tank": ["Shell in, target ahead!|Снаряд в стволе, цель впереди!|Snaryad joyida, nishon oldinda!", "Knock on their door!|Постучим им в дверь!|Eshigini taqillatamiz!", "Turn that into scrap!|Превратить это в лом!|Buni temir-tersakka aylantiring!"],
	"pick_arty": ["Howitzer. Give me numbers.|Гаубица. Дайте координаты.|Gaubitsa. Koordinatani bering.", "Cover your ears.|Прикройте уши.|Quloqlaringizni yoping.", "Far away is close enough.|Далеко для нас близко.|Uzoq ham bizga yaqin."],
	"move_arty": ["Folding the legs.|Складываем опоры.|Tayanchlarni yig‘yapmiz.", "New position, new map.|Новая позиция, новая карта.|Yangi joy, yangi xarita.", "Do not rush the big gun.|Не торопите большую пушку.|Katta to‘pni shoshirmang."],
	"attack_arty": ["Sending it over the hill!|Отправляем через холм!|Tepalik oshirib yuboryapmiz!", "Mail is on the way.|Почта в пути.|Pochta yo‘lda.", "Count to ten.|Считайте до десяти.|O‘ngacha sanang."],
	"pick_aa": ["Watching the sky.|Смотрим в небо.|Osmonni kuzatyapmiz.", "Nothing flies past us.|Мимо нас не пролетят.|Bizdan hech narsa uchib o‘tmaydi.", "Radar is awake.|Радар не спит.|Radar uyg‘oq."],
	"move_aa": ["Moving the umbrella.|Переносим зонтик.|Soyabonni ko‘chiryapmiz.", "Radar down, wheels on.|Радар сложен, поехали.|Radar yig‘ildi, ketdik.", "Sky will wait a minute.|Небо минуту подождёт.|Osmon bir daqiqa kutadi."],
	"attack_aa": ["Lock is good, launching!|Захват есть, пуск!|Nishon ushlandi, uchirdik!", "Clear the sky!|Очистить небо!|Osmonni tozalang!", "You fly, you fall.|Взлетел, значит упадёшь.|Uchdingmi, yiqilasan."],
	"pick_heli": ["Rotors turning, all calm.|Винты крутятся, всё спокойно.|Parraklar aylanyapti, hammasi tinch.", "Nice view from here.|Отсюда хороший вид.|Bu yerdan manzara chiroyli.", "Helicopter, go ahead.|Вертолёт слушает.|Vertolyot eshitadi."],
	"move_heli": ["Gliding over.|Плавно перелетаем.|Ohista uchib o‘tyapmiz.", "Staying above the trees.|Идём над деревьями.|Daraxtlar ustidan uchyapmiz.", "Easy. On my way.|Спокойно. Лечу.|Xotirjam. Uchyapman."],
	"attack_heli": ["Coming in low.|Захожу низко.|Pastdan kiryapman.", "Rockets, both sides.|Ракеты с обоих бортов.|Ikki yondan raketa.", "They heard us too late.|Поздно они нас услышали.|Bizni kech eshitishdi."],
	"pick_jet": ["Jet ready. Clock is running.|Самолёт готов. Время идёт.|Samolyot tayyor. Vaqt ketyapti.", "Say the place, be quick.|Назовите место, быстрее.|Joyni ayting, tezroq.", "Blue sky, cold head.|Небо синее, голова холодная.|Osmon ko‘k, bosh sovuq."],
	"move_jet": ["Already there.|Уже там.|O‘sha yerdaman.", "Turning hard.|Резкий разворот.|Keskin burilyapman.", "Try to keep up.|Не отставайте.|Orqada qolmang."],
	"attack_jet": ["One pass is enough.|Хватит одного захода.|Bir marta kirish yetadi.", "Bombs ready, going in!|Бомбы готовы, захожу!|Bombalar tayyor, kiryapman!", "Look up. Too late.|Смотрите вверх. Поздно.|Tepaga qarang. Kech qoldingiz."],
	"pick_sea": ["Deck is clear, captain here.|Палуба чистая, капитан слушает.|Paluba toza, kapitan eshitadi.", "Wind is good, water is bad.|Ветер хороший, вода плохая.|Shamol yaxshi, suv yomon.", "The whole ship is listening.|Весь корабль слушает.|Butun kema eshityapti."],
	"move_sea": ["Anchor up.|Поднять якорь.|Langarni ko‘taring.", "New course set.|Новый курс задан.|Yangi yo‘nalish olindi.", "Steady over the waves.|Ровно по волнам.|To‘lqinlar ustidan bir tekis."],
	"attack_sea": ["All guns to the side!|Все орудия на борт!|Hamma to‘plar yonga!", "Send them to the fish!|Отправить их к рыбам!|Ularni baliqlarga jo‘nating!", "Range found, firing!|Дистанция есть, огонь!|Masofa aniq, otyapmiz!"],
	"enter": ["Going inside.|Заходим внутрь.|Ichkariga kiryapmiz.", "Taking cover.|Занимаем укрытие.|Panaga o‘tyapmiz."],
	"build": ["Starting work.|Начинаем работу.|Ishni boshladik."],
	"fly": ["Drone in the air.|Дрон в воздухе.|Dron havoda."],
	"hit": ["We are under fire!|Нас обстреливают!|Bizni o‘qqa tutishyapti!", "We need help!|Нужна помощь!|Yordam kerak!"],
	"base": ["The base is under attack!|База под атакой!|Baza hujum ostida!"],
	"fell": ["We lost a vehicle.|Потеряли машину.|Texnikani yo‘qotdik."],
	"town": ["The town is ours.|Город наш.|Shahar bizniki."],
	"built": ["Construction complete.|Строительство завершено.|Qurilish tugadi."],
	"win": ["Victory! Well done.|Победа! Отличная работа.|G‘alaba! Barakalla."],
	"lose": ["We have to fall back.|Приходится отступать.|Chekinishga majburmiz."],
}
const WHO := {"boat": "sea", "ship": "sea"}      # every other unit speaks under its own name
const GAP := {"hit": 16.0, "fell": 12.0, "base": 20.0, "built": 6.0}
var line := UI.label("", 20, UI.GREEN)
var voice := AudioStreamPlayer.new()
var last := {}
var free_at := 0.0
var past := -1
var waiting := ""                 # one piece of news that came while somebody was speaking
var cache := {}                   # a line is read from disk once, then kept

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; voice.volume_db = -5.0
	if AudioServer.get_bus_index("Radio") < 0:                # a small loudspeaker: no lows, no highs, slightly rough, but every word clear
		var b := AudioServer.bus_count; AudioServer.add_bus(); AudioServer.set_bus_name(b, "Radio"); var h := AudioEffectHighPassFilter.new(); h.cutoff_hz = 330.0; h.db = AudioEffectFilter.FILTER_12DB; var l := AudioEffectLowPassFilter.new(); l.cutoff_hz = 4300.0; l.db = AudioEffectFilter.FILTER_18DB; var d := AudioEffectDistortion.new(); d.mode = AudioEffectDistortion.MODE_OVERDRIVE; d.drive = 0.06; d.post_gain = -3.0
		var c := AudioEffectCompressor.new(); c.threshold = -20.0; c.ratio = 5.0; c.gain = 13.0
		var q := AudioEffectEQ6.new(); q.set_band_gain_db(3, 1.0); q.set_band_gain_db(4, 5.0)      # lift the consonants (3 kHz), they carry the words
		for e in [h, d, l, q, c]: AudioServer.add_bus_effect(b, e)
	voice.bus = "Radio"; add_child(voice)

static func file(n: String, i: int, lang: String) -> String: return "res://audio/voice/%s/%s%d.wav" % [lang, n, i + 1]
static func pack_dir() -> String: return OS.get_executable_path().get_base_dir().path_join("voices")   # the player's own voices, next to the game

## The sound for a line: a file the player dropped in voices/<language>/<name><number>.(ogg|wav|mp3), or the built-in one.
func grab(n: String, i: int, lang: String) -> AudioStream:
	var key := "%s/%s%d" % [lang, n, i]
	if cache.has(key): return cache[key]
	var s: AudioStream = null; var base := pack_dir().path_join(lang).path_join("%s%d" % [n, i + 1])
	for ext in [".ogg", ".wav", ".mp3"]:
		if not FileAccess.file_exists(base + ext): continue
		if ext == ".ogg": s = AudioStreamOggVorbis.load_from_file(base + ext)
		elif ext == ".mp3": s = AudioStreamMP3.load_from_file(base + ext)
		else: s = AudioStreamWAV.load_from_file(base + ext)
		break
	if s == null and ResourceLoader.exists(file(n, i, lang)): s = load(file(n, i, lang))
	cache[key] = s; return s

func _process(_d: float) -> void:
	if waiting != "" and not voice.playing and Time.get_ticks_msec() / 1000.0 >= free_at: var n := waiting; waiting = ""; say(n, true)

## Units of other countries speak with the voice of the same trade.
func _voice(k: String) -> String:
	if SAY.has("move_" + k): return k
	var d: Dictionary = Data.UNITS.get(k, {}); if d.is_empty(): return "rifle"
	if d.has("builder"): return "digger"
	if d.has("haul"): return "truck"
	if d.has("jet"): return "jet"
	if d.get("layer", "") == "air": return "heli"
	if d.has("inf"): return "rpg" if Men.hold(k) == "rpg" else "rifle"
	var wp: Dictionary = Data.WEAPONS.get(d.get("weapon", "mg"), {})
	if wp.has("min"): return "arty"
	if d.has("jam") or d.get("weapon", "") == "sam": return "aa"
	return "tank" if d.armor == "heavy" else "gun"

## The answer of one kind of unit. Those without weapons just say that they are going.
func answer(what: String, kind: String) -> void:
	var who: String = WHO.get(kind, _voice(kind)); say(what + "_" + who if SAY.has(what + "_" + who) else "move_" + who)

## Orders are answered at once; news waits until the radio is free.
func say(n: String, news := false) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if news and voice.playing:
		if n in ["win", "lose"]: voice.stop()
		else: waiting = n; return
	if now < free_at or now - last.get(n, -99.0) < GAP.get(n, 2.5): return
	last[n] = now; free_at = now + (1.6 if news else 0.7); var l: Array = SAY[n]; var i := randi() % l.size()
	if i == past and l.size() > 1: i = (i + 1) % l.size()
	past = i; line.text = l[i].split("|")[Lang.at()]; line.modulate.a = 1.0; var tw := line.create_tween(); tw.tween_interval(2.2); tw.tween_property(line, "modulate:a", 0.0, 0.5)
	if Cfg.headless or not Cfg.v.voices: return
	var s := grab(n, i, Cfg.v.lang)
	if s: voice.stream = s; voice.pitch_scale = randf_range(0.96, 1.04); voice.play()
