extends Node










signal palette_changed


var dunkel: = false




var dunkel_wahl: = false

var BG: = Color("d7d1f0")
var BG_DARK: = Color("c9c2e8")
var INK: = Color("221f2b")
var INK_SOFT: = Color("6f6a80")
var OUTLINE: = Color("241f1d")

var CARD_WHITE: = Color("ffffff")
var CARD_TINT: = Color("efecfa")
var ROW_TINT: = Color("f2effc")







var YELLOW: = Color("ffb62e")
var SALMON: = Color("f96d62")
var BLUE: = Color("3aa0f2")
var GREEN: = Color("6abf23")
var PINK: = Color("f767ab")










const PLAYER_COLORS: Array[Color] = [Color("ffb62e"), Color("f96d62"), Color("3aa0f2"), Color("6abf23"), Color("f767ab"), Color("9a6cf2"), Color("1fb5ad"), Color("b5835a"), 
	Color("23985a"), Color("3f7d8c"), Color("998c17"), Color("8a8f9c"), Color("e32edc"), Color("cc5168"), Color("cc531f")]







const SPUR_FARBEN: Array[Color] = [Color("52dba0"), Color("b28dff"), Color("f2df55"), Color("4dd2ea"), 
	Color("ff86c4"), Color("a6e35a"), Color("9fb0c4"), Color("d9a679")]


func spur_farbe(i: int) -> Color:
	return SPUR_FARBEN[posmod(i, SPUR_FARBEN.size())]



const ON_ACCENT: = Color("221f2b")


const WHITE: = Color("ffffff")


var TRACK: = Color("e4e0ee")
var DISABLED_BG: = Color("f6f4fb")
var DISABLED_EDGE: = Color("a8a2b5")
var PAPER: = Color("fdfdfb")
var DOODLE_INK: = Color(0, 0, 0, 0.055)
var BUBBLE: = Color(1, 1, 1, 0.16)
var MUTED: = Color("c9c2d8")
var SELF_TINT: = Color("e2e0e8")
var HOVER_VEIL: = Color(0, 0, 0, 0.05)
var GLOSS: = Color(1, 1, 1, 0.8)
var RED_TEXT: = Color("c7362c")
var TWITCH: = Color("7d3fd6")
var STEP_PILL: = Color("6f5fa8")



const VIDEO_BG: = Color("14102a")
const PANEL_DARK: = Color("2a2438")


var ACCENT: = GREEN
var ACCENT_DARK: = Color("4e8f17")
var DANGER: = SALMON
var EDGE: = OUTLINE
var CARD_SOFT: = CARD_TINT





func palette_setzen(dark: bool) -> void :
	dunkel_wahl = dark
	if saison_nur_dunkel():
		dark = true
	dunkel = dark
	if dark:
		BG = Color("1e1935")
		BG_DARK = Color("15112a")
		INK = Color("f3effe")
		INK_SOFT = Color("a79fc4")
		OUTLINE = Color("0c0918")
		CARD_WHITE = Color("2c2647")
		CARD_TINT = Color("38315a")
		ROW_TINT = Color("38315a")
		TRACK = Color("3a3358")
		DISABLED_BG = Color("2a2440")
		DISABLED_EDGE = Color("4d4666")
		PAPER = Color("171324")
		DOODLE_INK = Color(1, 1, 1, 0.05)
		BUBBLE = Color(1, 1, 1, 0.05)
		MUTED = Color("564d78")
		SELF_TINT = Color("3a3359")
		HOVER_VEIL = Color(1, 1, 1, 0.06)
		GLOSS = Color(1, 1, 1, 0.28)
		RED_TEXT = Color("ff8578")
		TWITCH = Color("a677f5")
		STEP_PILL = Color("7a68b8")
		ACCENT_DARK = Color("4e8f17")
	else:
		BG = Color("d7d1f0")
		BG_DARK = Color("c9c2e8")
		INK = Color("221f2b")
		INK_SOFT = Color("6f6a80")
		OUTLINE = Color("241f1d")
		CARD_WHITE = Color("ffffff")
		CARD_TINT = Color("efecfa")
		ROW_TINT = Color("f2effc")
		TRACK = Color("e4e0ee")
		DISABLED_BG = Color("f6f4fb")
		DISABLED_EDGE = Color("a8a2b5")
		PAPER = Color("fdfdfb")
		DOODLE_INK = Color(0, 0, 0, 0.055)
		BUBBLE = Color(1, 1, 1, 0.16)
		MUTED = Color("c9c2d8")
		SELF_TINT = Color("e2e0e8")
		HOVER_VEIL = Color(0, 0, 0, 0.05)
		GLOSS = Color(1, 1, 1, 0.8)
		RED_TEXT = Color("c7362c")
		TWITCH = Color("7d3fd6")
		STEP_PILL = Color("6f5fa8")
		ACCENT_DARK = Color("4e8f17")


	YELLOW = Color("ffb62e")
	SALMON = Color("f96d62")
	BLUE = Color("3aa0f2")
	GREEN = Color("6abf23")
	PINK = Color("f767ab")



	if saison_daten != null:
		saison_daten.palette_setzen(self)



	ACCENT = GREEN
	DANGER = SALMON
	EDGE = OUTLINE
	CARD_SOFT = CARD_TINT
	_check_cache.clear()
	_icon_cache.clear()


	_grabber_tex = null
	_tooltip_theme_setzen()
	palette_changed.emit()









const Saison: = preload("res://ui/saison/Saison.gd")




var saison: = Saison.NORMAL

var saison_grund: = ""

var saison_daten: Script = null

func _saison_bestimmen() -> void :
	var d: = Time.get_date_dict_from_system()
	var wahl: Array = Saison.bestimmen(OS.get_cmdline_user_args(), Saison.SAISON_ERZWINGEN, 
		int(d.month), int(d.day))
	saison = wahl[0]
	saison_grund = wahl[1]
	saison_daten = Saison.daten(saison)
	var warum: = "Datum %02d.%02d." % [int(d.day), int(d.month)]
	if saison_grund == "kommandozeile":
		warum = "--saison=" + saison
	elif saison_grund == "konstante":
		warum = "SAISON_ERZWINGEN in ui/saison/Saison.gd"
	print("[Saison] %s (%s)" % [saison, warum])







func saison_setzen(neu: String) -> void :
	saison = neu if neu in Saison.ALLE else Saison.NORMAL
	saison_grund = "wechsel"
	saison_daten = Saison.daten(saison)
	print("[Saison] gewechselt auf %s" % saison)
	palette_setzen(dunkel_wahl)

	Music.saison_anwenden()




func saison_nur_dunkel() -> bool:
	if saison_daten == null:
		return false
	return bool(saison_daten.get_script_constant_map().get("NUR_DUNKEL", false))



func saison_bild(pfad: String) -> String:
	if saison_daten == null:
		return pfad
	return saison_daten.BILDER.get(pfad, pfad)




func saison_klang(pfad: String) -> String:
	if saison_daten == null:
		return pfad
	return saison_daten.get_script_constant_map().get("KLAENGE", {}).get(pfad, pfad)



func saison_ton(c: Color) -> Color:
	if saison_daten == null:
		return c
	return saison_daten.TOENE.get(c.to_html(false), c)



func saison_wert(name: String, normal: Variant) -> Variant:
	if saison_daten == null:
		return normal
	return saison_daten.WERTE.get(name, normal)













func saison_schrift(c: Color) -> Color:
	if saison_daten == null or dunkel:
		return c
	var tabelle: Dictionary = saison_daten.get_script_constant_map().get("SCHRIFT_HELL", {})
	return tabelle.get(c.to_html(false), c)

const ButtonGloss: = preload("res://ui/ButtonGloss.gd")
const ButtonBevel: = preload("res://ui/ButtonBevel.gd")

var font_black: FontFile
var font_bold: FontFile
var font_regular: FontFile





























const ERSATZ_BLACK_PFAD: = "res://ui/fonts/Rubik-Variable.ttf"
const ERSATZ_TEXT_PFAD: = "res://ui/fonts/Nunito-Variable.ttf"








const ERSATZ_BLACK_GEWICHT: = 875
const ERSATZ_BOLD_GEWICHT: = 840
const ERSATZ_REGULAR_GEWICHT: = 650

var ersatz_black: FontVariation
var ersatz_bold: FontVariation
var ersatz_regular: FontVariation

func _ready() -> void :

	_saison_bestimmen()


	_grafiken_vorladen()

	font_black = load("res://ui/fonts/LilitaOne.ttf")
	font_bold = load("res://ui/fonts/Baloo2-Bold.ttf")
	font_regular = load("res://ui/fonts/Baloo2-Medium.ttf")
	_ersatzschriften_setzen()
	var s: = get_node_or_null("/root/Settings")
	if s:
		palette_setzen(bool(s.data.get("dark_mode", false)))
		_vibe_waehlen = String(s.data.get("ui_vibe", "auto"))
		if _vibe_waehlen == "auto":
			_saison_bestimmen()
		else:
			saison_setzen(_vibe_waehlen)
	else:
		_tooltip_theme_setzen()



func _ersatzschriften_setzen() -> void :
	ersatz_black = _ersatzschrift(ERSATZ_BLACK_PFAD, ERSATZ_BLACK_GEWICHT)
	ersatz_bold = _ersatzschrift(ERSATZ_TEXT_PFAD, ERSATZ_BOLD_GEWICHT)
	ersatz_regular = _ersatzschrift(ERSATZ_TEXT_PFAD, ERSATZ_REGULAR_GEWICHT)
	font_black.fallbacks = [ersatz_black]
	font_bold.fallbacks = [ersatz_bold]
	font_regular.fallbacks = [ersatz_regular]





func _ersatzschrift(pfad: String, gewicht: int) -> FontVariation:
	var v: = FontVariation.new()
	v.base_font = load(pfad)
	var ts: = TextServerManager.get_primary_interface()
	v.variation_opentype = {ts.name_to_tag("wght"): gewicht}
	return v




func _tooltip_theme_setzen() -> void :
	var t: = Theme.new()
	var tp: = flat_style(CARD_WHITE, 8)
	tp.set_border_width_all(2)
	tp.border_color = OUTLINE
	tp.content_margin_left = 10
	tp.content_margin_right = 10
	tp.content_margin_top = 5
	tp.content_margin_bottom = 6
	t.set_stylebox("panel", "TooltipPanel", tp)
	t.set_font("font", "TooltipLabel", font_bold)
	t.set_font_size("font_size", "TooltipLabel", 15)
	t.set_color("font_color", "TooltipLabel", INK)
	get_tree().root.theme = t





func text_auf(bg: Color, weich: = false) -> Color:
	if bg.get_luminance() > 0.42:
		return Color(ON_ACCENT.r, ON_ACCENT.g, ON_ACCENT.b, 0.62) if weich else ON_ACCENT
	return INK_SOFT if weich else INK

var _icon_cache: = {}






func icon(pfad: String) -> Texture2D:
	_vorladung_pruefen(pfad)
	var tex: Texture2D = vorgeladen(pfad)
	if not dunkel:
		return tex
	if _icon_cache.has(pfad):
		return _icon_cache[pfad]
	var img: = tex.get_image()
	img.convert(Image.FORMAT_RGBA8)
	var hellste: = 0.0
	var schritt: int = maxi(img.get_width() / 48, 1)
	for y in range(0, img.get_height(), schritt):
		for x in range(0, img.get_width(), schritt):
			var c: = img.get_pixel(x, y)
			if c.a > 0.35:
				hellste = maxf(hellste, c.get_luminance())
	var out: Texture2D = tex
	if hellste < 0.35:

		img = img.duplicate() as Image
		for y in img.get_height():
			for x in img.get_width():
				var a: = img.get_pixel(x, y).a
				if a > 0.0:
					img.set_pixel(x, y, Color(INK.r, INK.g, INK.b, a))
		out = ImageTexture.create_from_image(img)
	_icon_cache[pfad] = out
	return out








var _symbol_texturen: = {}


var symbol_gebaut: = 0
var symbol_treffer: = 0

func _symbol_schluessel(datei: String, schatten: bool, pad_left: int, faerbe: Color) -> String:
	return "%s|%d|%d|%s" % [datei, 1 if schatten else 0, pad_left, faerbe.to_html(true)]
























func menue_symbol(datei: String, schatten: = true, pad_left: = 0, faerbe: = Color(0, 0, 0, 0)) -> Texture2D:
	if not schatten and pad_left == 0 and faerbe.a <= 0.0:
		_vorladung_pruefen("res://ui/icons/" + datei)
		return vorgeladen("res://ui/icons/" + datei)
	var schluessel: = _symbol_schluessel(datei, schatten, pad_left, faerbe)
	if _symbol_texturen.has(schluessel):
		symbol_treffer += 1
		return _symbol_texturen[schluessel]
	symbol_gebaut += 1
	var bild: = _symbol_bauen(datei, schatten, pad_left, faerbe)
	if bild == null:




		push_error("Menue-Symbol %s liess sich nicht aufbereiten, zeige es ohne Schatten" % datei)
		return vorgeladen("res://ui/icons/" + datei)
	var tex: = ImageTexture.create_from_image(bild)
	_symbol_texturen[schluessel] = tex
	return tex































func _symbol_bauen(datei: String, schatten: bool, pad_left: int, faerbe: Color) -> Image:
	_vorladung_pruefen("res://ui/icons/" + datei)

	var img: Image = (vorgeladen("res://ui/icons/" + datei) as Texture2D).get_image()
	if img == null:
		return null






	img = img.duplicate() as Image
	img.convert(Image.FORMAT_RGBA8)
	if faerbe.a > 0.0:
		for y in img.get_height():
			for x in img.get_width():
				var a0: = img.get_pixel(x, y).a
				if a0 > 0.0:
					img.set_pixel(x, y, Color(faerbe.r, faerbe.g, faerbe.b, a0))
	if not schatten and pad_left == 0:
		return img
	var w: = img.get_width()
	var h: = img.get_height()
	var pad: = 10
	var off: = 10 if schatten else 0
	var canvas: = Image.create(w + pad + pad_left, h + pad + off, false, Image.FORMAT_RGBA8)
	if schatten:
		var shadow: = Image.create(w, h, false, Image.FORMAT_RGBA8)
		for y in h:
			for x in w:
				var a: = img.get_pixel(x, y).a
				if a > 0.0:
					shadow.set_pixel(x, y, Color(0.13, 0.12, 0.17, a * 0.4))
		canvas.blend_rect(shadow, Rect2i(0, 0, w, h), Vector2i(pad_left + pad / 2, pad / 2 + off))
	canvas.blend_rect(img, Rect2i(0, 0, w, h), Vector2i(pad_left + pad / 2, pad / 2))
	return canvas















































const VORLADEN: = [
	"res://ui/char_woman.png", "res://ui/char_man.png", "res://ui/logo.png", 
	"res://ui/icons/menu_play.png", "res://ui/icons/menu_question.png", 
	"res://ui/icons/menu_mic.png", "res://ui/icons/menu_gear.png", 
	"res://ui/icons/menu_quit.png", "res://ui/icons/discord_white.png", 
	"res://ui/icons/spieler_1.png", "res://ui/icons/spieler_2.png", 
	"res://ui/icons/tab_speaker.svg", "res://ui/icons/tab_monitor.png", 
	"res://ui/icons/tab_globe.png", "res://ui/icons/mode_parallel.png", 
	"res://ui/icons/mode_charakter.png", "res://ui/icons/mode_szenario.png", 
	"res://ui/icons/fx_normal.png", "res://ui/icons/fx_hall.png", 
	"res://ui/icons/menu_folder.png", "res://ui/icons/menu_exit.png", 
	"res://ui/icons/brush.png", "res://ui/icons/popcorn.png", 
	"res://ui/icons/star.png", "res://ui/icons/link.png", 
	"res://ui/icons/invite_friends.png", "res://ui/icons/lock.png", 
	"res://ui/icons/reload.png", "res://ui/icons/steam_weiss.png", 
	"res://ui/icons/steam_schwarz.png", "res://ui/curtain.png", 
]



var symbole_ohne_vorladung: Array = []


var _vorladen_offen: Array = []


var vorladen_angefragt: = 0

func _grafiken_vorladen() -> void :














	if DisplayServer.get_name() == "headless":
		return
	for normal in VORLADEN:



		var pfad: = saison_bild(normal)



		if ResourceLoader.exists(pfad):
			ResourceLoader.load_threaded_request(pfad)
			_vorladen_offen.append(pfad)
			vorladen_angefragt += 1
	_vorladen_abschliessen.call_deferred()









func _vorladen_abschliessen() -> void :
	var noch: Array = []
	for pfad in _vorladen_offen:
		if ResourceLoader.load_threaded_get_status(pfad) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			noch.append(pfad)
		else:
			ResourceLoader.load_threaded_get(pfad)
	_vorladen_offen = noch
	if not noch.is_empty():
		get_tree().process_frame.connect(_vorladen_abschliessen, CONNECT_ONE_SHOT)



var vorladen_gewartet: = 0
var letzte_wartemarke: = ""













func vorgeladen(pfad: String) -> Resource:
	if not _vorladen_offen.has(pfad)\
	or ResourceLoader.load_threaded_get_status(pfad) != ResourceLoader.THREAD_LOAD_IN_PROGRESS\
	or Melder.aufruf_beschreiben() != "":
		return load(pfad)
	vorladen_gewartet += 1
	Melder.aufruf_an("warte auf Vorladen von " + pfad.get_file())
	letzte_wartemarke = Melder.aufruf_beschreiben()
	var res: = load(pfad)
	Melder.aufruf_aus()
	return res



func _vorladung_pruefen(pfad: String) -> void :
	if not VORLADEN.has(pfad) and not symbole_ohne_vorladung.has(pfad):
		symbole_ohne_vorladung.append(pfad)





func steam_icon() -> Texture2D:
	return vorgeladen("res://ui/icons/steam_weiss.png") if dunkel else vorgeladen("res://ui/icons/steam_schwarz.png")




static func karten_je_reihe(n: int, max_je_reihe: int) -> int:
	if n <= 0 or max_je_reihe <= 0:
		return 1
	var reihen: = ceili(float(n) / float(max_je_reihe))
	return ceili(float(n) / float(reihen))




static func fluss_breite(je_reihe: int, breite: float, abstand: float) -> float:
	return je_reihe * breite + maxi(je_reihe - 1, 0) * abstand + 1.0

func player_color(id: int) -> Color:
	var ids: Array = Net.players.keys()
	ids.sort()
	var idx: int = ids.find(id)
	return PLAYER_COLORS[idx % PLAYER_COLORS.size()] if idx >= 0 else PLAYER_COLORS[0]




func card_style(bg: Color = CARD_WHITE, radius: int = 18, shadow: = true) -> StyleBoxFlat:
	var sb: = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.set_border_width_all(3)
	sb.border_color = OUTLINE
	sb.content_margin_left = 20
	sb.content_margin_right = 20
	sb.content_margin_top = 16
	sb.content_margin_bottom = 16
	if shadow:
		sb.shadow_color = Color(OUTLINE.r, OUTLINE.g, OUTLINE.b, 0.92)
		sb.shadow_size = 1
		sb.shadow_offset = Vector2(0, 6)
	return sb


func row_style(bg: Color = ROW_TINT, radius: int = 12) -> StyleBoxFlat:
	var sb: = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.set_border_width_all(2)
	sb.border_color = Color(OUTLINE.r, OUTLINE.g, OUTLINE.b, 0.85)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb

func flat_style(bg: Color, radius: int = 10) -> StyleBoxFlat:
	var sb: = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb







func make_button(text: String, kind: String = "white", font_size: int = 24, fancy: = false) -> Button:
	var b: = Button.new()
	b.text = text
	pillify(b, kind, font_size, fancy)
	return b



func pillify(b: Button, kind: String = "white", font_size: int = 24, fancy: = false) -> void :

	b.focus_mode = Control.FOCUS_NONE

	b.button_down.connect( func():
		var vp: = b.get_viewport()
		if vp:
			vp.gui_release_focus())
	var bg: = CARD_WHITE
	match kind:
		"primary", "danger":
			bg = SALMON
		"yellow":
			bg = YELLOW
		"green", "accent":
			bg = GREEN
		"blue":
			bg = BLUE
		"pink":
			bg = PINK
		"ghost":
			bg = CARD_TINT


	var fg: = INK if kind in ["white", "ghost"] else ON_ACCENT

	var normal: = StyleBoxFlat.new()
	normal.bg_color = bg
	normal.set_corner_radius_all(28)
	normal.corner_detail = 20
	normal.anti_aliasing = true
	normal.anti_aliasing_size = 1.4
	if fancy:
		normal.set_border_width_all(4)
		normal.border_width_bottom = 8
	else:
		normal.set_border_width_all(3)
	normal.border_color = OUTLINE
	normal.content_margin_left = 26
	normal.content_margin_right = 26
	normal.content_margin_top = 8
	normal.content_margin_bottom = 10
	normal.shadow_color = Color(OUTLINE.r, OUTLINE.g, OUTLINE.b, 0.28 if fancy else 0.92)
	normal.shadow_size = 1
	normal.shadow_offset = Vector2(0, 5)
	var hover: = normal.duplicate()
	hover.bg_color = bg.lightened(0.06)
	hover.shadow_offset = Vector2(0, 6)
	var pressed: = normal.duplicate()
	pressed.bg_color = bg.darkened(0.05)
	pressed.shadow_offset = Vector2(0, 2)
	pressed.content_margin_top = 12
	pressed.content_margin_bottom = 6
	var disabled: = normal.duplicate()


	disabled.bg_color = bg.lerp(DISABLED_BG, 0.6)
	disabled.border_color = DISABLED_EDGE
	disabled.shadow_color = Color(0, 0, 0, 0)

	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("disabled", disabled)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_font_override("font", font_black)
	b.add_theme_font_size_override("font_size", font_size)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(c, fg)
	b.add_theme_color_override("font_disabled_color", Color(fg.r, fg.g, fg.b, 0.45))
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	b.pressed.connect( func(): Sfx.play("back" if kind == "ghost" else "click"))
	b.mouse_entered.connect( func():
		if not b.disabled:
			Sfx.play("hover", -14.0))

	if fancy:
		var bevel: Control = ButtonBevel.new()
		bevel.corner_radius = 28.0
		bevel.set_anchors_preset(Control.PRESET_FULL_RECT)
		b.add_child(bevel)

	if kind != "ghost":
		var gloss: Control = ButtonGloss.new()
		gloss.corner_radius = 28.0
		gloss.set_anchors_preset(Control.PRESET_FULL_RECT)
		b.add_child(gloss)

func make_label(text: String, size: int = 22, color: Color = INK, black: = false) -> Label:
	var l: = Label.new()
	l.text = text
	l.add_theme_font_override("font", font_black if black else font_bold)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l









func make_name_label(text: String, size: int = 22, color: Color = INK) -> Label:
	var l: = make_label(text, size, color, true)
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.tooltip_text = text
	l.mouse_filter = Control.MOUSE_FILTER_PASS
	return l


func make_title(text: String, size: int = 48, color: Color = INK) -> Label:
	var l: = make_label(text, size, color, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l







func glaetten(c: CanvasItem) -> void :
	c.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS





const HOVER_POP: = 1.05

func hover_pop(c: Control, staerke: = HOVER_POP) -> void :
	c.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var pop: = func(an: bool):

		var alt_tw: Tween = c.get_meta("hover_tween") if c.has_meta("hover_tween") else null
		if alt_tw and alt_tw.is_valid():
			alt_tw.kill()
		c.pivot_offset = c.size / 2.0
		var tw: = c.create_tween()
		c.set_meta("hover_tween", tw)
		tw.tween_property(c, "scale", Vector2.ONE * (staerke if an else 1.0), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	c.mouse_entered.connect( func(): pop.call(true))
	c.mouse_exited.connect( func(): pop.call(false))

func make_panel(style: StyleBoxFlat) -> PanelContainer:
	var p: = PanelContainer.new()
	p.add_theme_stylebox_override("panel", style)
	return p










func scroll_an_inhalt(scroll: ScrollContainer, box: Control, max_h: float) -> void :
	var anpassen: = func() -> void :
		if not is_instance_valid(scroll) or not is_instance_valid(box):
			return
		scroll.custom_minimum_size.y = minf(box.get_combined_minimum_size().y, max_h)
	box.minimum_size_changed.connect(anpassen)
	anpassen.call()


func make_headed_panel(title: String, radius: int = 18) -> Dictionary:
	var outer: = PanelContainer.new()
	outer.add_theme_stylebox_override("panel", card_style(CARD_WHITE, radius))
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	outer.add_child(v)
	var head: = make_label(title, 22, INK, true)
	v.add_child(head)
	var body: = VBoxContainer.new()
	body.add_theme_constant_override("separation", 10)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(body)


	return {"panel": outer, "body": body, "head": head}

func make_line_edit(placeholder: String, font_size: int = 24) -> LineEdit:
	var e: = LineEdit.new()
	e.placeholder_text = placeholder
	var sb: = flat_style(CARD_WHITE, 14)
	sb.set_border_width_all(3)
	sb.border_color = Color(OUTLINE.r, OUTLINE.g, OUTLINE.b, 0.8)
	sb.content_margin_left = 16
	sb.content_margin_top = 8
	sb.content_margin_bottom = 10
	e.add_theme_stylebox_override("normal", sb)
	var sbf: StyleBoxFlat = sb.duplicate()
	sbf.border_color = BLUE
	e.add_theme_stylebox_override("focus", sbf)
	e.add_theme_font_override("font", font_bold)
	e.add_theme_font_size_override("font_size", font_size)
	e.add_theme_color_override("font_color", INK)
	e.add_theme_color_override("font_placeholder_color", INK_SOFT)
	e.add_theme_color_override("caret_color", INK)
	return e

var _check_cache: = {}




func check_icon(color: Color = INK, px: int = 22) -> Texture2D:
	var key: = "%s_%d" % [color.to_html(false), px]
	if _check_cache.has(key):
		return _check_cache[key]
	var svg: = "<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24'>" + \
	"<path d='M4 13 L9.5 18.5 L20 6' fill='none' stroke='#%s' stroke-width='4.2' " % color.to_html(false) + \
	"stroke-linecap='round' stroke-linejoin='round'/></svg>"
	var tex: = svg_icon(svg, px / 24.0 * 3.0)
	_check_cache[key] = tex
	return tex

var _kopfhoerer_cache: = {}






func kopfhoerer_icon(color: Color = INK, px: int = 20) -> Texture2D:
	var key: = "%s_%d" % [color.to_html(false), px]
	if _kopfhoerer_cache.has(key):
		return _kopfhoerer_cache[key]
	var f: = color.to_html(false)

	var svg: = "<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24'>" + \
	"<path d='M4.5 15 V12 A7.5 7.5 0 0 1 19.5 12 V15' fill='none' stroke='#%s' stroke-width='2.6' stroke-linecap='round'/>" % f + \
	"<rect x='2.5' y='13' width='6' height='8.5' rx='2.4' fill='#%s'/>" % f + \
	"<rect x='15.5' y='13' width='6' height='8.5' rx='2.4' fill='#%s'/></svg>" % f
	var tex: = svg_icon(svg, px / 24.0 * 3.0)
	_kopfhoerer_cache[key] = tex
	return tex


func make_check_label(text: String, size: int = 16, color: Color = INK, px: int = 18) -> HBoxContainer:
	var h: = HBoxContainer.new()
	h.add_theme_constant_override("separation", 5)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	var ic: = TextureRect.new()
	ic.texture = check_icon(color, px)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.custom_minimum_size = Vector2(px, px)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ic)
	h.add_child(make_label(text, size, color, true))
	return h








class Haken extends Button:
	func _init() -> void :
		toggle_mode = true
		focus_mode = Control.FOCUS_NONE
		custom_minimum_size = Vector2(28, 28)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for st in ["normal", "hover", "pressed", "focus", "hover_pressed", "disabled"]:
			add_theme_stylebox_override(st, StyleBoxEmpty.new())
		toggled.connect( func(_an): queue_redraw())



		pressed.connect( func(): Sfx.play("click"))

	func _draw() -> void :
		var kasten: = UiTheme.flat_style(UiTheme.GREEN if button_pressed else UiTheme.CARD_WHITE, 8)
		kasten.set_border_width_all(3)
		kasten.border_color = UiTheme.OUTLINE
		draw_style_box(kasten, Rect2(Vector2.ZERO, size))
		if not button_pressed:
			return



		var rand: = 5.0
		draw_texture_rect(UiTheme.check_icon(Color.WHITE, int(size.x)), 
			Rect2(rand, rand, size.x - rand * 2.0, size.y - rand * 2.0), false)






func make_haken(text: String, size: int = 16, color: Color = INK) -> Dictionary:
	var zeile: = HBoxContainer.new()
	zeile.add_theme_constant_override("separation", 10)
	var kaestchen: = Haken.new()
	zeile.add_child(kaestchen)
	var l: = make_label(text, size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_STOP
	l.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	l.gui_input.connect( func(e: InputEvent):
		if kaestchen.disabled:
			return
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			kaestchen.button_pressed = not kaestchen.button_pressed
			Sfx.play("click"))
	zeile.add_child(l)
	return {"zeile": zeile, "haken": kaestchen}

var _chat_symbole: = {}






func chat_symbol(art: String, farbe: Color) -> Texture2D:
	var f: = farbe.to_html(false)
	var key: = "%s_%s" % [art, f]
	if _chat_symbole.has(key):
		return _chat_symbole[key]
	var strich: = "fill='none' stroke='#%s' stroke-width='2.4' stroke-linecap='round' stroke-linejoin='round'" % f
	var innen: = ""
	match art:
		"blase":
			innen = "<path d='M6.5 4.5 H17.5 A3.5 3.5 0 0 1 21 8 V13 A3.5 3.5 0 0 1 17.5 16.5 H11.5 L7 20.2 V16.5 H6.5 A3.5 3.5 0 0 1 3 13 V8 A3.5 3.5 0 0 1 6.5 4.5 Z' %s/>" % strich
			for x in [8.0, 12.0, 16.0]:
				innen += "<circle cx='%.1f' cy='10.5' r='1.45' fill='#%s'/>" % [x, f]
		"personen":
			innen = "<circle cx='12' cy='8' r='3.8' %s/>" % strich
			innen += "<path d='M4.5 20 C5.4 15.6 8.3 13.6 12 13.6 C15.7 13.6 18.6 15.6 19.5 20' %s/>" % strich
		"kreuz":
			innen = "<path d='M6.5 6.5 L17.5 17.5 M17.5 6.5 L6.5 17.5' %s stroke-width='3'/>" % strich.replace(" stroke-width='2.4'", "")
		"senden":
			innen = "<path d='M4.5 12 H18 M12.5 6 L18.5 12 L12.5 18' %s stroke-width='3.2'/>" % strich.replace(" stroke-width='2.4'", "")
	var svg: = "<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24'>%s</svg>" % innen
	var tex: = svg_icon(svg, 3.0)
	_chat_symbole[key] = tex
	return tex



func wuerfel_symbol(farbe: Color) -> Texture2D:
	var f: = farbe.to_html(false)
	var key: = "wuerfel_%s" % f
	if _chat_symbole.has(key):
		return _chat_symbole[key]
	var augen: = ""
	for p in [Vector2(8, 8), Vector2(16, 8), Vector2(12, 12), Vector2(8, 16), Vector2(16, 16)]:
		augen += "<circle cx='%d' cy='%d' r='1.8' fill='#%s'/>" % [p.x, p.y, f]
	var svg: = "<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24'>" + \
	"<rect x='3' y='3' width='18' height='18' rx='4.5' fill='none' stroke='#%s' stroke-width='2.4'/>%s</svg>" % [f, augen]
	var tex: = svg_icon(svg, 3.0)
	_chat_symbole[key] = tex
	return tex


func svg_icon(svg: String, scale: = 3.0) -> Texture2D:
	var img: = Image.new()
	img.load_svg_from_string(svg, scale)
	return ImageTexture.create_from_image(img)

var _grabber_tex: Texture2D


func make_slider(min_v: float, max_v: float, step: float) -> HSlider:
	var s: = HSlider.new()
	s.min_value = min_v
	s.max_value = max_v
	s.step = step
	s.custom_minimum_size = Vector2(0, 34)
	s.focus_mode = Control.FOCUS_NONE
	var track: = flat_style(TRACK, 9)
	track.content_margin_top = 6
	track.content_margin_bottom = 6
	s.add_theme_stylebox_override("slider", track)
	var fill: = flat_style(YELLOW, 9)
	s.add_theme_stylebox_override("grabber_area", fill)
	s.add_theme_stylebox_override("grabber_area_highlight", fill)
	if _grabber_tex == null:
		var svg: = "<svg xmlns='http://www.w3.org/2000/svg' width='32' height='32'>" + \
		"<circle cx='16' cy='16' r='12' fill='#%s' stroke='#%s' stroke-width='4'/></svg>" % [
			CARD_WHITE.to_html(false), OUTLINE.to_html(false)]
		var img: = Image.new()
		img.load_svg_from_string(svg)
		_grabber_tex = ImageTexture.create_from_image(img)
	s.add_theme_icon_override("grabber", _grabber_tex)
	s.add_theme_icon_override("grabber_highlight", _grabber_tex)
	s.add_theme_icon_override("grabber_disabled", _grabber_tex)
	return s




func make_avatar(pname: String, color: Color, px: int = 48, steam_id: int = 0) -> Control:
	var p: = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(px)




	sb.corner_detail = 32
	sb.set_border_width_all(3)
	sb.border_color = OUTLINE
	p.add_theme_stylebox_override("panel", sb)
	p.custom_minimum_size = Vector2(px, px)



	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var l: = make_label(pname.substr(0, 1).to_upper(), int(px * 0.5), WHITE, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p.add_child(l)
	if steam_id <= 0:
		return p
	var bild: = AvatarBild.new()
	bild.steam_id = steam_id
	bild.initiale = l
	p.add_child(bild)
	return p

















class AvatarBild extends Control:
	const SEGMENTE: = 64
	var steam_id: = 0
	var initiale: Label
	var _tex: Texture2D = null

	func _ready() -> void :
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		visible = false
		resized.connect(queue_redraw)
		SteamMgr.avatar_bereit.connect(_auf_avatar)
		_setzen(SteamMgr.avatar(steam_id))

	func _auf_avatar(id: int) -> void :
		if id == steam_id:
			_setzen(SteamMgr.avatar(steam_id))

	func _setzen(tex: Texture2D) -> void :
		if tex == null:
			return
		_tex = tex
		visible = true
		queue_redraw()
		if is_instance_valid(initiale):
			initiale.visible = false




		var panel: = get_parent() as PanelContainer
		if panel == null:
			return
		var sb: = panel.get_theme_stylebox("panel")
		if sb is StyleBoxFlat:
			var kopie: StyleBoxFlat = (sb as StyleBoxFlat).duplicate()
			kopie.bg_color = UiTheme.OUTLINE
			panel.add_theme_stylebox_override("panel", kopie)

	func _draw() -> void :
		if _tex == null or size.x <= 0.0 or size.y <= 0.0:
			return



		var r: = minf(size.x, size.y) * 0.5
		var m: = size * 0.5
		var punkte: = PackedVector2Array()
		var uvs: = PackedVector2Array()
		for i in SEGMENTE:
			var w: = TAU * float(i) / float(SEGMENTE)
			var richtung: = Vector2(cos(w), sin(w))
			punkte.append(m + richtung * r)

			uvs.append(Vector2(0.5, 0.5) + richtung * 0.5)
		var farben: = PackedColorArray([Color.WHITE])
		draw_polygon(punkte, farben, uvs, _tex)


func make_badge(text: String, bg: Color = CARD_TINT) -> Control:
	var sb: = flat_style(bg, 99)
	sb.corner_detail = 16
	sb.set_border_width_all(2)
	sb.border_color = OUTLINE
	var p: = make_panel(sb)

	var l: = make_label(text, 14, INK if bg == CARD_TINT else ON_ACCENT, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p.add_child(l)

	var d: = maxf(l.get_minimum_size().x, l.get_minimum_size().y) + 14.0
	p.custom_minimum_size = Vector2(d, d)
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return p


func make_icon_tile(emoji: String, color: Color, px: int = 56) -> Control:
	var sb: = flat_style(color, 14)
	sb.set_border_width_all(3)
	sb.border_color = OUTLINE
	sb.content_margin_left = 0
	sb.content_margin_right = 0
	sb.content_margin_top = 0
	sb.content_margin_bottom = 0
	var p: = make_panel(sb)
	p.custom_minimum_size = Vector2(px, px)
	var l: = make_label(emoji, int(px * 0.52))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p.add_child(l)
	return p


func make_crown(px: int) -> TextureRect:
	var t: = TextureRect.new()
	t.texture = icon("res://ui/icons/crown.png")
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(int(px * 1.29), px)
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return t



func make_select(font_size: = 20) -> OptionButton:
	var ob: = OptionButton.new()

	ob.focus_mode = Control.FOCUS_NONE
	ob.add_theme_font_override("font", font_bold)
	ob.add_theme_font_size_override("font_size", font_size)
	var sb: = flat_style(CARD_WHITE, 10)
	sb.set_border_width_all(2)
	sb.border_color = Color(OUTLINE.r, OUTLINE.g, OUTLINE.b, 0.8)
	for st in ["normal", "hover", "pressed"]:
		ob.add_theme_stylebox_override(st, sb)
	ob.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		ob.add_theme_color_override(c, INK)
	var pm: = ob.get_popup()
	var panel: = flat_style(CARD_WHITE, 10)
	panel.set_border_width_all(3)
	panel.border_color = OUTLINE
	panel.content_margin_left = 6
	panel.content_margin_right = 6
	panel.content_margin_top = 6
	panel.content_margin_bottom = 6
	pm.add_theme_stylebox_override("panel", panel)
	var hover: = flat_style(CARD_TINT, 8)
	hover.content_margin_left = 10
	hover.content_margin_right = 10
	hover.content_margin_top = 6
	hover.content_margin_bottom = 6
	pm.add_theme_stylebox_override("hover", hover)
	pm.add_theme_font_override("font", font_bold)
	pm.add_theme_font_size_override("font_size", 18)
	for c in ["font_color", "font_hover_color", "font_accelerator_color"]:
		pm.add_theme_color_override(c, INK)
	pm.add_theme_constant_override("v_separation", 2)
	pm.add_theme_constant_override("item_start_padding", 10)
	pm.add_theme_constant_override("item_end_padding", 10)
	pm.transparent_bg = true
	return ob


func plain_popup(ob: OptionButton) -> void :
	var pm: PopupMenu = ob.get_popup()
	for i in pm.item_count:
		pm.set_item_as_radio_checkable(i, false)



func style_file_dialog(fd: FileDialog, ok_text: String) -> void :
	var t: = Theme.new()


	var win: = StyleBoxFlat.new()
	win.bg_color = CARD_WHITE
	win.set_corner_radius_all(18)
	win.set_border_width_all(3)
	win.border_color = OUTLINE
	win.expand_margin_top = 48
	win.shadow_color = Color(OUTLINE.r, OUTLINE.g, OUTLINE.b, 0.45)
	win.shadow_size = 2
	win.shadow_offset = Vector2(0, 8)
	t.set_stylebox("embedded_border", "Window", win)
	t.set_stylebox("embedded_unfocused_border", "Window", win)
	t.set_color("title_color", "Window", INK)
	t.set_font("title_font", "Window", font_black)
	t.set_font_size("title_font_size", "Window", 24)
	var close_svg: = "<svg xmlns='http://www.w3.org/2000/svg' width='28' height='28'>" + \
	"<path d='M9 9 L19 19 M19 9 L9 19' stroke='#%s' stroke-width='4' stroke-linecap='round'/></svg>" % OUTLINE.to_html(false)
	t.set_icon("close", "Window", svg_icon(close_svg, 1.0))
	t.set_icon("close_pressed", "Window", svg_icon(close_svg, 1.0))

	t.set_constant("close_h_offset", "Window", 38)
	t.set_constant("close_v_offset", "Window", 30)




	var panel: = StyleBoxFlat.new()
	panel.bg_color = CARD_WHITE


	panel.set_border_width_all(3)
	panel.border_width_top = 0
	panel.border_color = OUTLINE
	panel.corner_radius_bottom_left = 18
	panel.corner_radius_bottom_right = 18
	panel.content_margin_left = 19
	panel.content_margin_right = 19
	panel.content_margin_top = 12
	panel.content_margin_bottom = 19
	t.set_stylebox("panel", "AcceptDialog", panel)


	var tp: = StyleBoxFlat.new()
	tp.bg_color = ROW_TINT
	tp.set_corner_radius_all(12)
	tp.set_border_width_all(2)
	tp.border_color = Color(OUTLINE.r, OUTLINE.g, OUTLINE.b, 0.85)
	tp.content_margin_left = 8
	tp.content_margin_right = 8
	tp.content_margin_top = 8
	tp.content_margin_bottom = 8
	t.set_stylebox("panel", "Tree", tp)
	t.set_stylebox("focus", "Tree", StyleBoxEmpty.new())
	t.set_stylebox("cursor", "Tree", StyleBoxEmpty.new())
	t.set_stylebox("cursor_unfocused", "Tree", StyleBoxEmpty.new())


	var sel: = flat_style(BLUE, 8)
	sel.expand_margin_left = 12
	t.set_stylebox("selected", "Tree", sel)
	t.set_stylebox("selected_focus", "Tree", sel)
	var hov: = flat_style(Color(BLUE.r, BLUE.g, BLUE.b, 0.12), 8)
	hov.expand_margin_left = 12
	t.set_stylebox("hovered", "Tree", hov)
	t.set_font("font", "Tree", font_bold)
	t.set_font_size("font_size", "Tree", 19)
	t.set_color("font_color", "Tree", INK)
	t.set_color("font_selected_color", "Tree", WHITE)
	t.set_color("guide_color", "Tree", Color(0, 0, 0, 0))
	t.set_constant("v_separation", "Tree", 10)

	t.set_color("folder_icon_color", "FileDialog", YELLOW.darkened(0.08))
	t.set_color("file_icon_color", "FileDialog", INK_SOFT)


	var le: = flat_style(CARD_WHITE, 12)
	le.set_border_width_all(2)
	le.border_color = Color(OUTLINE.r, OUTLINE.g, OUTLINE.b, 0.8)
	le.content_margin_left = 12
	t.set_stylebox("normal", "LineEdit", le)
	var lef: StyleBoxFlat = le.duplicate()
	lef.border_color = BLUE
	t.set_stylebox("focus", "LineEdit", lef)
	t.set_font("font", "LineEdit", font_bold)
	t.set_font_size("font_size", "LineEdit", 18)
	t.set_color("font_color", "LineEdit", INK)
	t.set_color("caret_color", "LineEdit", INK)



	var tb: = flat_style(CARD_TINT, 10)
	tb.set_border_width_all(2)
	tb.border_color = Color(OUTLINE.r, OUTLINE.g, OUTLINE.b, 0.55)
	t.set_stylebox("normal", "Button", tb)
	var tbh: StyleBoxFlat = tb.duplicate()
	tbh.bg_color = CARD_TINT.lightened(0.04)
	t.set_stylebox("hover", "Button", tbh)
	var tbp: StyleBoxFlat = tb.duplicate()
	tbp.bg_color = CARD_TINT.darkened(0.06)
	t.set_stylebox("pressed", "Button", tbp)
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_stylebox("disabled", "Button", flat_style(DISABLED_BG, 10))
	for c in ["icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color"]:
		t.set_color(c, "Button", INK)
	t.set_color("icon_disabled_color", "Button", Color(INK.r, INK.g, INK.b, 0.35))
	t.set_font("font", "Button", font_bold)
	t.set_font_size("font_size", "Button", 18)
	t.set_color("font_color", "Button", INK)


	t.set_stylebox("normal", "OptionButton", le)
	t.set_stylebox("hover", "OptionButton", lef)
	t.set_stylebox("pressed", "OptionButton", lef)
	t.set_stylebox("focus", "OptionButton", StyleBoxEmpty.new())
	t.set_font("font", "OptionButton", font_bold)
	t.set_font_size("font_size", "OptionButton", 17)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		t.set_color(c, "OptionButton", INK)
	var arrow_svg: = "<svg xmlns='http://www.w3.org/2000/svg' width='20' height='20'>" + \
	"<path d='M5 8 L10 13 L15 8' fill='none' stroke='#%s' stroke-width='3' stroke-linecap='round' stroke-linejoin='round'/></svg>" % OUTLINE.to_html(false)
	t.set_icon("arrow", "OptionButton", svg_icon(arrow_svg, 1.0))


	var pm: = StyleBoxFlat.new()
	pm.bg_color = CARD_WHITE
	pm.set_corner_radius_all(12)
	pm.set_border_width_all(2)
	pm.border_color = OUTLINE
	pm.content_margin_left = 6
	pm.content_margin_right = 6
	pm.content_margin_top = 6
	pm.content_margin_bottom = 6
	t.set_stylebox("panel", "PopupMenu", pm)
	t.set_stylebox("hover", "PopupMenu", flat_style(Color(BLUE.r, BLUE.g, BLUE.b, 0.15), 8))
	t.set_font("font", "PopupMenu", font_bold)
	t.set_font_size("font_size", "PopupMenu", 17)
	t.set_color("font_color", "PopupMenu", INK)
	t.set_color("font_hover_color", "PopupMenu", INK)


	t.set_font("font", "Label", font_bold)
	t.set_font_size("font_size", "Label", 18)
	t.set_color("font_color", "Label", INK)
	for sb_type in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("scroll", sb_type, flat_style(TRACK, 8))
		var grab: = flat_style(Color(INK_SOFT.r, INK_SOFT.g, INK_SOFT.b, 0.55), 8)
		t.set_stylebox("grabber", sb_type, grab)
		t.set_stylebox("grabber_highlight", sb_type, flat_style(INK_SOFT, 8))
		t.set_stylebox("grabber_pressed", sb_type, flat_style(INK_SOFT, 8))
	fd.theme = t
	fd.transparent_bg = true




	fd.ok_button_text = ok_text
	fd.cancel_button_text = "ABBRECHEN"
	pillify(fd.get_ok_button(), "green", 18)
	pillify(fd.get_cancel_button(), "ghost", 18)





	var fix_ok: = func():
		if fd.get_ok_button().text != ok_text:
			fd.get_ok_button().text = ok_text
	var dlg_tree: Tree = null
	for n0 in _descendants(fd.get_vbox()):
		if n0 is Tree:
			dlg_tree = n0
			break
	if dlg_tree:
		dlg_tree.item_selected.connect(fix_ok)
		dlg_tree.cell_selected.connect(fix_ok)
		dlg_tree.nothing_selected.connect(fix_ok)
		dlg_tree.item_activated.connect(fix_ok)
		dlg_tree.multi_selected.connect( func(_i, _c, _s): fix_ok.call())
	fd.dir_selected.connect( func(_d): fix_ok.call())



	fd.get_ok_button().minimum_size_changed.connect(fix_ok)
	var keeper: = Timer.new()
	keeper.wait_time = 0.05
	keeper.autostart = true
	fd.add_child(keeper)
	keeper.timeout.connect(fix_ok)


	var file_label: Label = null
	for n in _descendants(fd.get_vbox()):
		if n is Label:
			match n.text:
				"Directories & Files:":
					n.text = "Ordner & Dateien:"
				"File:":
					n.text = "Datei:"
					file_label = n
				"Path:":
					n.text = "Pfad:"

	if file_label:
		for sib0 in file_label.get_parent().get_children():
			if sib0 is LineEdit:
				sib0.text_changed.connect( func(_t): fix_ok.call())
				break




	if fd.file_mode == FileDialog.FILE_MODE_OPEN_FILE and file_label:
		var edit: LineEdit = null
		for sib in file_label.get_parent().get_children():
			if sib is LineEdit:
				edit = sib
				break
		var tree: Tree = null
		for n2 in _descendants(fd.get_vbox()):
			if n2 is Tree:
				tree = n2
				break
		if edit and tree:



			if "--test-file-search" in OS.get_cmdline_user_args():
				var sim: = Timer.new()
				sim.wait_time = 0.6
				sim.one_shot = true
				sim.autostart = true
				fd.add_child(sim)
				sim.timeout.connect( func():
					edit.text = "minecraft"
					edit.text_changed.emit(edit.text)

					var first: = tree.get_root().get_first_child() if tree.get_root() else null
					if first:
						first.select(0))
			edit.text_changed.connect( func(txt: String):
				var q: = txt.strip_edges().to_lower()
				var it: = tree.get_root().get_first_child() if tree.get_root() else null
				while it:
					it.visible = q == "" or q in it.get_text(0).to_lower()
					it = it.get_next())
			edit.text_submitted.connect( func(txt: String):
				var q: = txt.strip_edges().to_lower()
				if q == "":
					return
				var it: = tree.get_root().get_first_child() if tree.get_root() else null
				while it:
					if it.visible and q in it.get_text(0).to_lower():
						it.select(0)

						fd.get_ok_button().pressed.emit()
						return
					it = it.get_next())

func _descendants(node: Node) -> Array:
	var out: = []
	for c in node.get_children():
		out.append(c)
		out.append_array(_descendants(c))
	return out

func make_background() -> Control:
	var bg: = TextureRect.new()
	var grad: = Gradient.new()
	grad.colors = PackedColorArray([BG, BG_DARK])
	grad.offsets = PackedFloat32Array([0.0, 1.0])
	var gt: = GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_from = Vector2(0.5, 0.0)
	gt.fill_to = Vector2(0.5, 1.0)
	bg.texture = gt
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	return bg





















const SPERR_DIALOG: = {
	"sac": {
		"text": "Smart App Control blockiert die Werkzeuge des Spiels.\nStell es in Windows auf вЂћAusвЂњ.", 


		"warn": "вљ пёЏ Ausschalten ist endgГјltig, auГџer du installierst Windows neu.", 
		"fuss": "", 
	}, 
	"virenschutz": {
		"text": "Dein Virenschutz blockiert die Werkzeuge des Spiels. Trag den Spielordner als Ausnahme ein, dann lass Steam die Dateien prГјfen.", 
		"warn": "", 
		"fuss": "", 
	}, 







	"neutral": {


		"text": "Trag den Spielordner im Virenschutz als Ausnahme ein.\nHilft das nicht, schalte SmartВ AppВ Control aus.", 
		"warn": "вљ пёЏ Ausschalten ist endgГјltig, auГџer du installierst Windows neu.", 
		"fuss": "", 
	}, 
	"richtlinie": {
		"text": "Eine Richtlinie auf diesem PC blockiert die Werkzeuge des Spiels.", 
		"warn": "Bitte deinen Administrator, den Spielordner freizugeben.", 
		"fuss": "", 
	}, 
	"dateien": {
		"text": "Lass in Steam die Spieldateien ГјberprГјfen.", 
		"warn": "Passiert das wieder, trag den Spielordner im Virenschutz als Ausnahme ein.", 
		"fuss": "", 
	}, 
}

const SPERR_KNOPF_SPAETER: = "SPГ„TER"
const SPERR_KNOPF_SAC: = "JETZT DEAKTIVIEREN"
const SPERR_KNOPF_SAC_PRUEFEN: = "SMART APP CONTROL PRГњFEN"
const SPERR_KNOPF_ORDNER: = "SPIELORDNER Г–FFNEN"




const SPERR_KOPF_DATEIEN: = "Spieldateien beschГ¤digt"





func make_sac_dialog(kopftext: String, art: = "sac") -> Control:
	if not SPERR_DIALOG.has(art):
		art = "neutral"
	var texte: Dictionary = SPERR_DIALOG[art]
	var dlg: = Control.new()
	dlg.set_anchors_preset(Control.PRESET_FULL_RECT)
	dlg.z_index = 70

	dlg.set_meta("sperr_art", art)
	var dim: = ColorRect.new()
	dim.color = Color(0.13, 0.12, 0.17, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dlg.add_child(dim)
	var center: = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	dlg.add_child(center)
	var card: = UiTheme.make_panel(UiTheme.card_style(UiTheme.CARD_WHITE, 18))
	card.custom_minimum_size = Vector2(640, 0)
	center.add_child(card)
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	card.add_child(v)

	var kopf: = UiTheme.make_label(SPERR_KOPF_DATEIEN if art == "dateien" else kopftext, 24, UiTheme.INK, true)
	kopf.name = "Kopf"
	kopf.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kopf.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(kopf)

	var text: = UiTheme.make_label(String(texte.text), 17, UiTheme.INK_SOFT)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(text)

	if String(texte.warn) != "":
		var warn: = UiTheme.make_label(String(texte.warn), 15, UiTheme.INK_SOFT)
		warn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		warn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(warn)

	var row: = HBoxContainer.new()
	row.name = "Knoepfe"
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(row)
	var spaeter: = UiTheme.make_button(SPERR_KNOPF_SPAETER, "ghost", 18)
	spaeter.pressed.connect( func(): dlg.queue_free())
	row.add_child(spaeter)






	var ordner_stil: = {"virenschutz": "primary", "neutral": "primary", "richtlinie": "ghost", "dateien": "ghost"}
	if ordner_stil.has(art):
		var ordner: = UiTheme.make_button(SPERR_KNOPF_ORDNER, String(ordner_stil[art]), 18)
		ordner.pressed.connect( func():
			spielordner_oeffnen()
			dlg.queue_free())
		row.add_child(ordner)

	if art == "sac" or art == "neutral":
		var los: = UiTheme.make_button(SPERR_KNOPF_SAC if art == "sac" else SPERR_KNOPF_SAC_PRUEFEN, 
			"primary" if art == "sac" else "ghost", 18)
		los.pressed.connect( func():
			sac_einstellung_oeffnen()
			dlg.queue_free())
		row.add_child(los)

	if String(texte.fuss) != "":
		var fuss: = UiTheme.make_label(String(texte.fuss), 15, UiTheme.INK_SOFT)
		fuss.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fuss.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(fuss)
	print("[SAC] Hinweisfenster: %s" % art)
	return dlg



func spielordner_oeffnen() -> void :
	var ordner: = PackLoader.tool_path("")
	print("[SAC] Spielordner geoeffnet: %s" % ordner)
	OS.shell_show_in_file_manager(ordner, true)














const DISCORD_URL: = "https://discord.gg/dub-together"

func discord_oeffnen() -> void :
	print("[Discord] Einladung geoeffnet")
	OS.shell_open(DISCORD_URL)




func discord_icon() -> Texture2D:
	var pfad: = "res://ui/icons/discord_white.png" if dunkel else "res://ui/icons/discord_black.png"
	if not ResourceLoader.exists(pfad):
		return null
	return load(pfad)


func discord_knopf_ausstatten(b: Button, breite: = 22) -> void :
	var tex: = discord_icon()
	if tex == null:
		return
	b.icon = tex
	b.add_theme_constant_override("icon_max_width", breite)
	b.add_theme_constant_override("h_separation", 8)




func mikro_datenschutz_oeffnen() -> void :
	print("[Mikro] Windows-Datenschutzeinstellung geoeffnet")
	for adresse in ["ms-settings:privacy-microphone", "ms-settings:sound"]:
		if OS.shell_open(adresse) == OK:
			return
	OS.shell_open("https://support.microsoft.com/windows/windows-camera-microphone-and-privacy-a83257bc-e990-d54a-d212-b5e41beba857")





func mikro_pegel_oeffnen() -> void :
	print("[Mikro] Windows-Sound-Einstellungen geoeffnet")
	for adresse in ["ms-settings:sound", "ms-settings:sound-devices"]:
		if OS.shell_open(adresse) == OK:
			return
	OS.shell_open("https://support.microsoft.com/windows/fix-sound-problems-in-windows-73025246-b61c-40fb-671a-2535c7cd56c8")

func sac_einstellung_oeffnen() -> void :


	PackLoader.sac_einstellung_geoeffnet()
	for adresse in ["windowsdefender://smartapp/", "windowsdefender://appbrowser/"]:
		if OS.shell_open(adresse) == OK:
			return

	OS.shell_open("https://support.microsoft.com/windows/security/threat-malware-protection/smart-app-control-frequently-asked-questions")

v a r   _ v i b e _ w a e h l e n :   =   " a u t o "  
 