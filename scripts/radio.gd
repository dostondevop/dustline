class_name Radio
extends Node
## What the soldiers say. Shown as text; spoken too when audio/voice/<language>/<name><number>.wav exists. The radio sound is made here, so any clean recording works.
const SAY := {                    # English | Russian | Uzbek; the first is file number 1
	"pick": ["Ready.|На связи.|Tayyormiz.", "Listening.|Слушаю.|Eshitaman.", "Waiting for orders.|Жду приказа.|Buyruq kutyapmiz."],
	"pick_v": ["Crew ready.|Экипаж готов.|Ekipaj tayyor.", "Engine running.|Двигатель запущен.|Motor ishlayapti."],
	"pick_a": ["Pilot here.|Пилот на связи.|Uchuvchi aloqada."],
	"pick_d": ["Digger ready.|Экскаватор готов.|Ekskavator tayyor.", "What do we build?|Что строим?|Nima quramiz?"],
	"move": ["Moving.|Выдвигаемся.|Yo‘lga chiqdik.", "On our way.|Уже идём.|Ketyapmiz.", "Understood.|Понял.|Tushunarli."],
	"attack": ["Attacking.|Атакуем.|Hujum qilyapmiz.", "Target in sight.|Вижу цель.|Nishonni ko‘ryapman.", "Open fire!|Огонь!|O‘t oching!"],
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
const GAP := {"hit": 16.0, "fell": 12.0, "base": 20.0, "built": 6.0}
var line := UI.label("", 20, UI.GREEN)
var voice := AudioStreamPlayer.new()
var last := {}
var free_at := 0.0
var past := -1
var waiting := ""                 # one piece of news that came while somebody was speaking

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; voice.volume_db = -5.0
	if AudioServer.get_bus_index("Radio") < 0:                # a small loudspeaker: no lows, no highs, a little rough
		var b := AudioServer.bus_count; AudioServer.add_bus(); AudioServer.set_bus_name(b, "Radio"); var h := AudioEffectHighPassFilter.new(); h.cutoff_hz = 420.0; h.db = AudioEffectFilter.FILTER_12DB; var l := AudioEffectLowPassFilter.new(); l.cutoff_hz = 2900.0; l.db = AudioEffectFilter.FILTER_18DB; var d := AudioEffectDistortion.new(); d.mode = AudioEffectDistortion.MODE_OVERDRIVE; d.drive = 0.22; d.post_gain = -3.0
		var c := AudioEffectCompressor.new(); c.threshold = -20.0; c.ratio = 5.0; c.gain = 13.0
		for e in [h, l, d, c]: AudioServer.add_bus_effect(b, e)
	voice.bus = "Radio"; add_child(voice)

static func file(n: String, i: int, lang: String) -> String: return "res://audio/voice/%s/%s%d.wav" % [lang, n, i + 1]

func _process(_d: float) -> void:
	if waiting != "" and not voice.playing and Time.get_ticks_msec() / 1000.0 >= free_at: var n := waiting; waiting = ""; say(n, true)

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
	var p := file(n, i, Cfg.v.lang)
	if ResourceLoader.exists(p): voice.stream = load(p); voice.pitch_scale = randf_range(0.96, 1.04); voice.play()
