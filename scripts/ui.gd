class_name UI
## Look of the interface: dark glass, thin letters.
static var font: SystemFont
static var bold: SystemFont
static var theme: Theme
const INK := Color(0.93, 0.92, 0.88)
const DIM := Color(0.68, 0.67, 0.62)
const GOLD := Color(0.95, 0.77, 0.40)
const RED := Color(0.95, 0.42, 0.33)
const GREEN := Color(0.55, 0.86, 0.52)

static func box(bg: Color, border := Color(1, 1, 1, 0.08), rad := 4, pad := 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = bg; s.border_color = border; s.set_border_width_all(1); s.set_corner_radius_all(rad); s.set_content_margin_all(pad); return s

static func setup() -> void:
	font = SystemFont.new(); font.font_names = ["Bahnschrift Light", "Bahnschrift", "Segoe UI", "Arial"]; font.font_weight = 350
	bold = SystemFont.new(); bold.font_names = ["Bahnschrift", "Segoe UI Semibold", "Segoe UI", "Arial"]; bold.font_weight = 600
	theme = Theme.new(); theme.default_font = font; theme.default_font_size = 20
	for c in ["Button", "CheckButton", "OptionButton"]:
		theme.set_stylebox("normal", c, box(Color(0.09, 0.09, 0.08, 0.82))); theme.set_stylebox("hover", c, box(Color(0.20, 0.19, 0.16, 0.92), Color(0.95, 0.77, 0.40, 0.55)))
		theme.set_stylebox("pressed", c, box(Color(0.30, 0.26, 0.17, 0.95), GOLD)); theme.set_stylebox("disabled", c, box(Color(0.06, 0.06, 0.06, 0.7), Color(1, 1, 1, 0.03))); theme.set_stylebox("focus", c, StyleBoxEmpty.new()); theme.set_stylebox("hover_pressed", c, box(Color(0.30, 0.26, 0.17, 0.95), GOLD))
		theme.set_color("font_color", c, INK); theme.set_color("font_hover_color", c, Color.WHITE); theme.set_color("font_pressed_color", c, GOLD); theme.set_color("font_disabled_color", c, Color(1, 1, 1, 0.3))
	theme.set_stylebox("panel", "PanelContainer", box(Color(0.045, 0.045, 0.04, 0.80), Color(1, 1, 1, 0.07), 6, 14)); theme.set_stylebox("panel", "TooltipPanel", box(Color(0.04, 0.04, 0.035, 0.96), Color(1, 1, 1, 0.15), 4, 10)); theme.set_color("font_color", "Label", INK); theme.set_color("font_color", "TooltipLabel", INK)

static func label(t: String, size := 20, c := INK, b := false) -> Label:
	var l := Label.new(); l.text = Lang.t(t); l.add_theme_font_size_override("font_size", size); l.add_theme_color_override("font_color", c)
	if b: l.add_theme_font_override("font", bold)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE; return l

static func button(t: String, f: Callable, size := 24, w := 320.0) -> Button:
	var b := Button.new(); b.text = Lang.t(t); b.custom_minimum_size = Vector2(w, size * 2.1); b.add_theme_font_size_override("font_size", size); b.pressed.connect(f); b.focus_mode = Control.FOCUS_NONE; return b
