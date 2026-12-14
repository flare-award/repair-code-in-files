extends Node


const PATH = "user://settings.cfg"




















const STIMME_VERSATZ_VORGABE = 150.0


# Vibes/Thema Einstellungen
const VIBE_AUTOMATIC = "auto"
const VIBE_NORMAL = "normal"
const VIBE_HALLOWEEN = "halloween"
const VIBE_NEWYEAR = "newyear"


func get_vibe() -> String:
	return String(data.get("ui_vibe", VIBE_AUTOMATIC))


func set_vibe(vibe: String) -> void :
	vibe = vibe.strip()
	available_vibes := [VIBE_AUTOMATIC, VIBE_NORMAL, VIBE_HALLOWEEN, VIBE_NEWYEAR]
	if vibe in available_vibes:
		data["ui_vibe"] = vibe
		apply_vibe()
		save_settings()
	else:
		push_error("UngГјltiger Vibes-Modus: " + vibe)


func apply_vibe() -> void :
	current_vibe := data.get("ui_vibe", VIBE_AUTOMATIC)


	switch_to_vibe(current_vibe)


func switch_to_vibe(vibe: String) -> void :
	if vibe == VIBE_AUTOMATIC:
		current_vibe := determine_auto_vibe()
		data["ui_vibe"] := current_vibe
		apply_vibe()
	elif vibe == VIBE_NORMAL:
		apply_normal_vibe()
	elif vibe == VIBE_HALLOWEEN:
		apply_halloween_vibe()
	elif vibe == VIBE_NEWYEAR:
		apply_newyear_vibe()


func determine_auto_vibe() -> String:
	# Get current date info
	var date_str := OS.get_datetime_string_from_system(false, true)
	var parts := date_str.split(" ")
	var date_part := parts[0] if parts.size() > 0 else ""
	var date_parts := date_part.split("/")
	var month := int(date_parts[0]) if date_parts.size() > 0 else 1
	var day := int(date_parts[1]) if date_parts.size() > 1 else 1

	# Check for holidays
	is_halloween := month == 10 and day >= 20 and day <= 31
	is_newyear := (month == 12 and day >= 24) or (month == 1 and day <= 6)

	if is_halloween:
		return VIBE_HALLOWEEN
	elif is_newyear:
		return VIBE_NEWYEAR
	else:
		# Check seasons
		if month >= 3 and month <= 5:
			# Spring
			return VIBE_NORMAL
		elif month >= 6 and month <= 8:
			# Summer
			return VIBE_NORMAL
		elif month >= 9 and month <= 11:
			# Autumn
			return VIBE_NORMAL
		else:
			# Winter (non-holiday)
			return VIBE_NORMAL


func apply_normal_vibe() -> void :
	# Apply normal theme - reset all visual elements to default
	var game: = get_node_or_null("/root/Game")
	var ui: = get_node_or_null("/root/UI")
	if game and game.has_method("set_theme"):
		game.set_theme("normal")
	if ui and ui.has_method("update_vibe"):
		ui.update_vibe("normal")


func apply_halloween_vibe() -> void :
	# Apply Halloween theme - orange/black colors, decorations
	var game: = get_node_or_null("/root/Game")
	var ui: = get_node_or_null("/root/UI")
	if game and game.has_method("set_theme"):
		game.set_theme("halloween")
	if ui and ui.has_method("update_vibe"):
		ui.update_vibe("halloween")


func apply_newyear_vibe() -> void :
	# Apply New Year theme - gold/silver colors, decorations
	var game: = get_node_or_null("/root/Game")
	var ui: = get_node_or_null("/root/UI")
	if game and game.has_method("set_theme"):
		game.set_theme("newyear")
	if ui and ui.has_method("update_vibe"):
		ui.update_vibe("newyear")

var data := {
	"player_name": "", 
	"mic_device": "Default", 
	"mic_gain_db": 0.0, 


	"stimme_versatz_ms": STIMME_VERSATZ_VORGABE, 
	"noise_gate": false, 
	"output_device": "Default", 
	"master_volume": 1.0, 
	"sfx_volume": 1.0, 
	"music_volume": 1.0, 






	"mithoeren": false, 
	"mithoeren_lautstaerke": MITHOEREN_VORGABE, 





	"countdown_s": COUNTDOWN_VORGABE, 




	"window_mode": "fullscreen", 
	"language": "de", 


	"sprache_gewaehlt": false, 
	"pack_sort": "az", 




	"pack_rollen": "alle", 
	"vsync": true, 
	"dark_mode": false, 
	"fps_limit": 0, 
	"streamer_mode": true, 






	"streamer_gewaehlt": false, 



	"discord_an": true, 
	"twitch_token": "", 
	"twitch_login": "", 
	"mikro_check_gesehen": false, 




	"grafikmodus": "auto", 


	"grafik_gefragt": false, 




	"grafik_neustart_versucht": false, 




	"grafik_treiber": "", 



	"grafik_wege_probiert": [], 
	"grafik_wege_version": "", 


	"grafik_treiber_versucht": false, 



	"grafik_notstart_hinweis": "", 




	"grafik_notstart_hinweis_versuche": 0, 



	"fenster_zurueckgestellt": "", 


	"fenster_bildschirm": -1, 





	"fenster_sofort_sperre": "", 



	"ui_vibe": "auto",
	"hintergrund_art": "doodle",
	"hintergrund_custom": "",
	"watch_skalier": 1.0,


# Ergebnis-Skalierung
func get_watch_skalier() -> float:
	return float(data.get("watch_skalier", 1.0))


func set_watch_skalier(skalier: float) -> void :
	skalier = clamp(skalier, 0.5, 3.0)
	data["watch_skalier"] = skalier
	apply_watch_skalier()
	save_settings()


func apply_watch_skalier() -> void :
	# Apply scaling to the result window
	var skalier := data.get("watch_skalier", 1.0)
	var watch: = get_node_or_null("/root/WatchScreen")
	if watch and watch.has_method("set_skalier"):
		watch.set_skalier(skalier)
	var record: = get_node_or_null("/root/RecordScreen")
	if record and record.has_method("set_skalier"):
		record.set_skalier(skalier)


# Hintergrund-Einstellungen
const const HINTERGAUT_AUTOMATIC: = "auto"
const HINTERGAUT_FEST = "fest"
const HINTERGAUT_HALLOWEEN = "halloween"
const HINTERGAUT_NEUJAHR = "neujahr"
const HINTERGAUT_EIGEN = "eigen"


func get_hintergrund_art() -> String:
	return String(data.get("hintergrund_art", HINTERGAUT_AUTOMATIC))


func set_hintergrund_art(art: String) -> void :
	art = art.strip()
	available_arten := [HINTERGAUT_AUTOMATIC, HINTERGAUT_FEST, HINTERGAUT_HALLOWEEN, HINTERGAUT_NEUJAHR, HINTERGAUT_EIGEN]
	if art in available_arten:
		data["hintergrund_art"] = art
		apply_hintergrund()
		save_settings()
	else:
		push_error("UngГјltiger Hintergrund-Typ: " + art)


func apply_hintergrund() -> void :
	hintergrund_art_val := data.get("hintergrund_art", HINTERGAUT_AUTOMATIC)


	switch_to_hintergrund(hintergrund_art_val)


func switch_to_hintergrund(art: String) -> void :
	if art == HINTERGAUT_AUTOMATIC:
		# Automatic: use seasonal background
		art = determine_hintergrund_art_auto()
		data["hintergrund_art"] = art
		var game: = get_node_or_null("/root/Game")
		var ui: = get_node_or_null("/root/UI")
		if game and game.has_method("set_background"):
			game.set_background(art)
		if ui and ui.has_method("update_background"):
			ui.update_background(art)
	elif art == HINTERGAUT_FEST:
		# Standard background
		var game: = get_node_or_null("/root/Game")
		var ui: = get_node_or_null("/root/UI")
		if game and game.has_method("set_background"):
			game.set_background("fest")
		if ui and ui.has_method("update_background"):
			ui.update_background("fest")
	elif art == HINTERGAUT_HALLOWEEN:
		# Halloween background
		var game: = get_node_or_null("/root/Game")
		var ui: = get_node_or_null("/root/UI")
		if game and game.has_method("set_background"):
			game.set_background("halloween")
		if ui and ui.has_method("update_background"):
			ui.update_background("halloween")
	elif art == HINTERGAUT_NEUJAHR:
		# New Year background
		var game: = get_node_or_null("/root/Game")
		var ui: = get_node_or_null("/root/UI")
		if game and game.has_method("set_background"):
			game.set_background("neujahr")
		if ui and ui.has_method("update_background"):
			ui.update_background("neujahr")
	elif art == HINTERGAUT_EIGEN:
		# Custom background from hintergrund_custom
		var custom_path := data.get("hintergrund_custom", "")
		if custom_path != "" and FileAccess.file_exists(custom_path):
			var game: = get_node_or_null("/root/Game")
			var ui: = get_node_or_null("/root/UI")
			if game and game.has_method("set_background"):
				game.set_background(custom_path)
			if ui and ui.has_method("update_background"):
				ui.update_background(custom_path)
		else:
			# Fall back to fest background
			data["hintergrund_art"] = HINTERGAUT_AUTOMATIC
			switch_to_hintergrund(HINTERGAUT_FEST)
}

func _ready() -> void :
	load_settings()
	apply_all()


	_sofort_takt = Timer.new()
	_sofort_takt.wait_time = FENSTER_SOFORT_TAKT_S
	_sofort_takt.process_mode = Node.PROCESS_MODE_ALWAYS
	_sofort_takt.timeout.connect(fenstermodus_uebernehmen.bind("takt"))
	add_child(_sofort_takt)






	if Melder.is_node_ready():
		_fenstermodus_beim_start()
	else:
		Melder.ready.connect(_fenstermodus_beim_start, CONNECT_ONE_SHOT)



var sprache_automatisch: = false


var _sprache_nur_russisch: = false





signal sprache_gewechselt

var _locale_aktiv: = ""


func load_settings(system_sprache: = "") -> void :
	if system_sprache == "":
		system_sprache = OS.get_locale_language()
	var cfg: = ConfigFile.new()
	var geladen: bool = cfg.load(PATH) == OK
	if geladen:
		for k in data.keys():
			data[k] = cfg.get_value("settings", k, data[k])
	sprache_automatisch = false
	_sprache_nur_russisch = false



	if not geladen or not cfg.has_section_key("settings", "language"):
		sprache_automatisch = true
		data.sprache_gewaehlt = false
		data.language = _passende_sprache(system_sprache)
	elif cfg.has_section_key("settings", "sprache_gewaehlt"):



		sprache_automatisch = not bool(data.sprache_gewaehlt)
		if sprache_automatisch:
			data.language = _passende_sprache(system_sprache)
	else:
		_sprache_migrieren(system_sprache)





	if not geladen or not cfg.has_section_key("settings", "streamer_gewaehlt"):
		data.streamer_gewaehlt = false




	if not geladen or not cfg.has_section_key("settings", "pack_rollen"):
		data.pack_rollen = "alle"
	else:
		data.pack_rollen = str(data.pack_rollen)
	if not geladen:
		return






	if not cfg.has_section_key("settings", "window_mode"):
		data.window_mode = "fullscreen" if bool(cfg.get_value("settings", "fullscreen", false)) else "windowed"







const const _STEAM_SPRACHEN: = {
	"german": "de", "spanish": "es", "latam": "es", "french": "fr", 
	"brazilian": "pt_BR", "portuguese": "pt_BR", "italian": "it", "russian": "ru", "english": "en", 
}
const const _SYSTEM_SPRACHEN: = {
	"de": "de", "es": "es", "fr": "fr", "pt": "pt_BR", "it": "it", "ru": "ru", "en": "en", 
}

func _passende_sprache(kuerzel: String) -> String:
	return String(_SYSTEM_SPRACHEN.get(kuerzel, "en"))














func _sprache_migrieren(system_sprache: String) -> void :
	data.sprache_gewaehlt = true
	if String(data.language) != "en":
		return
	sprache_automatisch = true
	_sprache_nur_russisch = true
	if _passende_sprache(system_sprache) == "ru":
		data.language = "ru"
		data.sprache_gewaehlt = false

func sprache_von_steam(steam_sprache: String) -> void :
	if not sprache_automatisch or steam_sprache == "":
		return
	var neu: = String(_STEAM_SPRACHEN.get(steam_sprache, "en"))
	if _sprache_nur_russisch:


		data.sprache_gewaehlt = neu != "ru"
		if neu != "ru":
			neu = "en"
	if neu == data.language:
		return
	data.language = neu
	apply_all("language")

func save_settings() -> void :

	_speichern_offen = false
	speicherungen += 1
	var cfg: = ConfigFile.new()
	for k in data.keys():
		cfg.set_value("settings", k, data[k])
	cfg.save(PATH)










const const VERZOEGERT_SPEICHERN: = ["mic_gain_db", "master_volume", "sfx_volume", "music_volume", "mithoeren_lautstaerke"]


const const SPEICHERN_NACH_S: = 0.3


var _speichern_offen := false

var speicherungen := 0

func _speichern_bald() -> void :
	if _speichern_offen:
		return
	_speichern_offen = true
	get_tree().create_timer(SPEICHERN_NACH_S).timeout.connect(speichern_jetzt)



func speichern_jetzt() -> void :
	if _speichern_offen:
		save_settings()









const const MITHOEREN_RASTER: = 0.05
const const MITHOEREN_MIN: = 0.1
const const MITHOEREN_VORGABE: = 0.6


func mithoeren_an() -> bool:
	var v = data.get("mithoeren", false)
	return v is bool and v



func mithoeren_lautstaerke() -> float:
	var v = data.get("mithoeren_lautstaerke", MITHOEREN_VORGABE)
	if not (v is int or (v is float and is_finite(v))):
		return MITHOEREN_VORGABE
	return snappedf(clampf(float(v), MITHOEREN_MIN, 1.0), MITHOEREN_RASTER)


func mithoeren_wert() -> float:
	return mithoeren_lautstaerke() if mithoeren_an() else 0.0




const COUNTDOWN_WAHL: Array[int] = [0, 1, 2, 3]
const const COUNTDOWN_VORGABE: = 0




func countdown_s() -> int:
	var v = data.get("countdown_s", COUNTDOWN_VORGABE)
	if v is float and is_finite(v) and v == floorf(v):
		v = int(v)
	if v is int and int(v) in COUNTDOWN_WAHL:
		return int(v)
	return COUNTDOWN_VORGABE




func _notification(was: int) -> void :
	if was == NOTIFICATION_WM_CLOSE_REQUEST:
		speichern_jetzt()

func _exit_tree() -> void :
	speichern_jetzt()



















func mikro_geraet_neu_setzen(grund: = "neu_setzen") -> void :
	var soll: = String(data.mic_device)
	if soll == _eingang_zuletzt:
		return
	if soll in eingaenge_liste(grund):
		eingang_setzen(soll, grund)







func eingang_setzen(geraet: String, grund: String) -> void :
	treiber_aufrufe["eingang_setzen"] += 1
	var t: = Melder.messpunkt_start("Mikro: Eingang setzen", grund, "Eingang '%s'" % geraet)
	AudioServer.input_device = geraet
	Melder.messpunkt_ende("Mikro: Eingang setzen", grund, t)
	_eingang_zuletzt = geraet









var _eingang_zuletzt := "Default"





var treiber_aufrufe := {"eingaenge": 0, "eingang_lesen": 0, "eingang_setzen": 0, 
	"ausgaenge": 0, "ausgang_setzen": 0}


var eingang_zugriffe: int:
	get:
		return int(treiber_aufrufe["eingaenge"]) + int(treiber_aufrufe["eingang_lesen"])





var treiber_ersatz := {}






func eingang_lesen(wo: String) -> String:
	treiber_aufrufe["eingang_lesen"] += 1
	Melder.aufruf_an("Mikro: Eingang lesen (%s)" % wo)
	var ersatz: Callable = treiber_ersatz.get("eingang_lesen", Callable())
	var geraet: = String(ersatz.call()) if ersatz.is_valid() else String(AudioServer.input_device)
	Melder.aufruf_aus()
	return geraet





const const LISTE_MAX_ALTER_MS: = 5000
var _eingaenge := PackedStringArray()

var _eingaenge_ms := -1
var _ausgaenge := PackedStringArray()
var _ausgaenge_ms := -1








func eingaenge_liste(wo: String, frisch: = false) -> PackedStringArray:
	if not frisch and _eingaenge_ms >= 0 and Time.get_ticks_msec() - _eingaenge_ms < LISTE_MAX_ALTER_MS:
		return _eingaenge
	treiber_aufrufe["eingaenge"] += 1
	Melder.aufruf_an("Mikro: Geraeteliste lesen (%s)" % wo)
	var ersatz: Callable = treiber_ersatz.get("eingaenge", Callable())
	var liste: = PackedStringArray(ersatz.call()) if ersatz.is_valid() else AudioServer.get_input_device_list()
	Melder.aufruf_aus()
	if _liste_merken(liste):
		_eingaenge = liste

		_eingaenge_ms = Time.get_ticks_msec()
	return liste










func _liste_merken(liste: PackedStringArray) -> bool:
	return liste.size() > 1


func eingaenge_vergessen() -> void :
	_eingaenge_ms = -1
	_ausgaenge_ms = -1



func ausgaenge_liste(wo: String, frisch: = false) -> PackedStringArray:
	if not frisch and _ausgaenge_ms >= 0 and Time.get_ticks_msec() - _ausgaenge_ms < LISTE_MAX_ALTER_MS:
		return _ausgaenge
	treiber_aufrufe["ausgaenge"] += 1
	Melder.aufruf_an("Audio: Ausgabeliste lesen (%s)" % wo)
	var ersatz: Callable = treiber_ersatz.get("ausgaenge", Callable())
	var liste: = PackedStringArray(ersatz.call()) if ersatz.is_valid() else AudioServer.get_output_device_list()
	Melder.aufruf_aus()
	if _liste_merken(liste):
		_ausgaenge = liste
		_ausgaenge_ms = Time.get_ticks_msec()
	return liste







var _ausgang_zuletzt: = "Default"











func ausgang_nachziehen(wo: String) -> void :
	var soll_aus: = String(data.output_device)
	if soll_aus != _ausgang_zuletzt and soll_aus in ausgaenge_liste(wo):
		ausgang_setzen(soll_aus, wo)



func ausgang_setzen(geraet: String, wo: String) -> void :
	treiber_aufrufe["ausgang_setzen"] += 1
	Melder.aufruf_an("Audio: Ausgang setzen (%s)" % wo)
	AudioServer.output_device = geraet
	Melder.aufruf_aus()
	_ausgang_zuletzt = geraet



func mikro_geraet_weicht_ab() -> bool:
	var soll: = String(data.mic_device)
	if soll == "" or soll == "Default":
		return false
	var game_l: = get_node_or_null("/root/Game")
	if game_l == null or not game_l.mikro_laeuft():
		return false
	if eingang_lesen("wache") == soll:
		return false
	return soll in eingaenge_liste("wache")

func mikro_geraet_sichern() -> bool:
	var soll: = String(data.mic_device)
	if soll == "" or soll == "Default":
		return false



	var game_l: = get_node_or_null("/root/Game")
	if game_l == null or not game_l.mikro_laeuft():
		return false

	var vorher: = eingang_lesen("sichern")
	if vorher == soll:
		return false
	if not (soll in eingaenge_liste("sichern")):

		var game_w: = get_node_or_null("/root/Game")
		if game_w and game_w.has_method("mikro_notiz"):
			game_w.mikro_notiz("Eingestelltes Mikro \"%s\" ist nicht angeschlossen, es laeuft \"%s\"" % [
				soll, vorher])
		return false
	eingang_setzen(soll, "sichern")
	var game: = get_node_or_null("/root/Game")
	if game and game.has_method("mikro_notiz"):
		game.mikro_notiz("Mikro war auf \"%s\" gerutscht, zurueckgesetzt auf \"%s\"" % [vorher, soll])
	push_warning("[Mikro] Eingang war auf \"%s\" gerutscht, zurueckgesetzt auf \"%s\"" % [vorher, soll])
	return true





func apply_all(key: = "") -> void :
	var alles: = key == ""









	var game_m: = get_node_or_null("/root/Game")
	var strom_laeuft: bool = game_m != null and game_m.mikro_laeuft()









	var strom_erneuert: bool = game_m != null and game_m.mikro_strom_erneuerung_laeuft()







	var alt_lebt: bool = game_m != null and game_m.alte_wiedergabe_lebt()















	var soll: = String(data.mic_device)
	if (alles or key == "mic_device") and not strom_laeuft and not strom_erneuert and not alt_lebt\
	and soll != _eingang_zuletzt and soll in eingaenge_liste("einstellungen"):


		eingang_setzen(soll, "einstellungen")

	if alles or key == "output_device":
		ausgang_nachziehen("einstellungen")


	var game: = get_node_or_null("/root/Game")
	if game and game.has_method("set_mic_gain_db"):
		game.set_mic_gain_db(data.mic_gain_db)

	var mv: float = clampf(data.master_volume, 0.0, 1.0)
	AudioServer.set_bus_mute(0, mv <= 0.01)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(mv, 0.01)))

	var sfx_bus: = AudioServer.get_bus_index("SFX")
	if sfx_bus >= 0:
		var v: float = clampf(data.sfx_volume, 0.0, 1.0)
		AudioServer.set_bus_mute(sfx_bus, v <= 0.01)
		AudioServer.set_bus_volume_db(sfx_bus, linear_to_db(maxf(v, 0.01)))

	var music: = get_node_or_null("/root/Music")
	if music:
		music.set_user_volume(data.music_volume)

	var loc: = String(data.language)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--lang="):
			loc = a.substr(7)
	TranslationServer.set_locale(loc)


	if _locale_aktiv != "" and _locale_aktiv != loc:
		sprache_gewechselt.emit()
	_locale_aktiv = loc

	var want_vsync: = DisplayServer.VSYNC_ENABLED if data.vsync else DisplayServer.VSYNC_DISABLED
	if DisplayServer.window_get_vsync_mode() != want_vsync:
		DisplayServer.window_set_vsync_mode(want_vsync)
	Engine.max_fps = int(data.fps_limit)











var fenstermodus_laufend: = "windowed"




var fenstermodus_anwendungen: = 0










const const FENSTER_STEHT_S: = 10.0







const const FENSTER_MARKE: = "user://fenster_wechsel.marke"


var _fenster_marke_nr: = 0

var _fenster_krume: = ""





var fenster_anwenden_ersatz: = Callable()





signal fenstermodus_geaendert





const const SOFORT_KRUME: = "Einstellungen: Fenstermodus sofort"









const const FENSTER_SOFORT_VOR_S: = 0.25



const const FENSTER_SOFORT_NACH_S: = 0.1







const const FENSTER_SOFORT_WIEDERHER_S: = 0.5

const const FENSTER_SOFORT_TAKT_S: = 1.0


const const FENSTER_SOFORT_NOTFALL_S: = 2.0




const const FENSTER_PULS_LUFT_S: = 6.0




const const FENSTER_ALTER_WEG: = ["rechner", "instanz", "neustart"]


var fenster_sofort_grund_ersatz: = Callable()

var fenster_sofort_wechsel: = 0
var _sofort_laeuft: = false
var _sofort_takt: Timer


var _sofort_grund_gemeldet: = ""


var _start_neustart_folgt: = false

var _zeichnen_aus: = false
var _zeichnen_nr: = 0



var _bildschirm_bei_auswahl: = -1























func fenstermodus_uebernehmen(anlass: String) -> void :
	var modus: = String(data.window_mode)
	if not fenstermodus_wartet():


		if not _sofort_laeuft and modus != fenstermodus_laufend and ist_randlos(modus) == ist_randlos(fenstermodus_laufend):
			fenstermodus_laufend = modus
		_sofort_takt_halten(false)
		return
	var grund: = fenster_sofort_grund()
	if grund in FENSTER_ALTER_WEG:
		_sofort_takt_halten(false)
		_sofort_grund_melden(modus, grund, anlass)
		return
	if grund != "":
		_sofort_takt_halten(true)
		_sofort_grund_melden(modus, grund, anlass)
		return
	_sofort_takt_halten(false)
	_sofort_grund_gemeldet = ""
	_fenster_sofort_wechseln(anlass)

func _sofort_grund_melden(modus: String, grund: String, anlass: String) -> void :
	if grund == _sofort_grund_gemeldet:
		return
	_sofort_grund_gemeldet = grund
	if grund in FENSTER_ALTER_WEG:
		print("[Fenster] Fenstermodus %s gilt beim naechsten Start (%s, Anlass %s)" % [modus, grund, anlass])
	else:
		print("[Fenster] Sofort-Wechsel auf %s wartet (%s, Anlass %s)" % [modus, grund, anlass])

func _sofort_takt_halten(an: bool) -> void :
	if _sofort_takt == null:
		return
	if an and _sofort_takt.is_stopped():
		_sofort_takt.start(FENSTER_SOFORT_TAKT_S)
	elif not an and not _sofort_takt.is_stopped():
		_sofort_takt.stop()


func sofort_takt_laeuft() -> bool:
	return _sofort_takt != null and not _sofort_takt.is_stopped()
















func fenster_sofort_grund(mit_lauf: = true) -> String:
	if mit_lauf and _sofort_laeuft:
		return "laeuft"
	if fenster_sofort_grund_ersatz.is_valid():
		return String(fenster_sofort_grund_ersatz.call())
	if String(data.get("fenster_sofort_sperre", "")) != "":
		return "rechner"
	if Melder.zweite_instanz:
		return "instanz"
	if _start_neustart_folgt:
		return "neustart"
	var main: = get_tree().current_scene
	if main == null or not main.has_method("fenster_sofort_sperre"):
		return "ort"
	var sperre: = String(main.fenster_sofort_sperre())
	if sperre != "":
		return sperre


	if DisplayServer.get_name() != "headless" and DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MINIMIZED:
		return "minimiert"
	if not Melder.fokus_da():
		return "fokus"
	if Melder.steam_overlay_offen:
		return "overlay"
	return ""


























func _fenster_sofort_wechseln(anlass: String) -> void :
	_sofort_laeuft = true
	fenster_sofort_wechsel += 1
	var modus: = String(data.window_mode)
	var ersatz: = fenster_anwenden_ersatz.is_valid()
	_bildschirm_nachziehen(modus)



	_fensterlage_log(_bildschirme_zeile(modus, "beim Sofort-Wechsel"))
	Melder.module_festhalten("vor dem Sofort-Wechsel")
	print("[Fenster] Sofort-Wechsel auf %s beginnt (%s), laufend %s | %s" % [modus, anlass, fenstermodus_laufend, Melder.uhr()])



	await get_tree().process_frame
	await get_tree().process_frame
	_fenster_marke_setzen("wechsel", modus, "live")
	if not ersatz and ist_randlos(modus) and DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MAXIMIZED:

		Melder.schritt("%s auf %s, erst aus maximiert wiederhergestellt" % [SOFORT_KRUME, modus])
		print("[Fenster] Sofort-Wechsel: erst aus maximiert wiederherstellen | %s" % Melder.uhr())
		Melder.fenster_wechsel_laeuft = true
		_fenster_eingriff("modus", DisplayServer.WINDOW_MODE_WINDOWED)
		Melder.fenster_wechsel_laeuft = false
		await get_tree().create_timer(FENSTER_SOFORT_WIEDERHER_S).timeout
	_zeichnen_anhalten()
	await get_tree().create_timer(FENSTER_SOFORT_VOR_S).timeout


	var grund: = fenster_sofort_grund(false)
	modus = String(data.window_mode)
	if grund != "" or not fenstermodus_wartet():
		_zeichnen_fortsetzen()
		_fenster_marke_loeschen()
		_sofort_laeuft = false
		print("[Fenster] Sofort-Wechsel abgebrochen (%s), laufend bleibt %s | %s" % [
			grund if grund != "" else "Auswahl zurueck", fenstermodus_laufend, Melder.uhr()])
		fenstermodus_geaendert.emit()
		fenstermodus_uebernehmen("nach Abbruch")
		return

	_fenster_marke_setzen("wechsel", modus, "live")

	_fensterlage_lauf += 1
	_fenster_krume = ""
	var angewendet: bool = bool(fenster_anwenden_ersatz.call()) if ersatz else _fenstermodus_anwenden("sofort")
	await get_tree().create_timer(FENSTER_SOFORT_NACH_S).timeout
	_zeichnen_fortsetzen()
	_sofort_laeuft = false
	if angewendet:
		fenstermodus_laufend = modus
		_fenster_bilder_abwarten(modus, "live")
		_fensterlage_ueberwachen(null, "Sofort-Wechsel")
		print("[Fenster] Sofort-Wechsel auf %s angewendet, Zeichnen laeuft wieder | %s" % [modus, Melder.uhr()])
	else:

		_fenster_marke_loeschen()
		print("[Fenster] Sofort-Wechsel auf %s nicht angewendet (Fenster minimiert) | %s" % [modus, Melder.uhr()])
	fenstermodus_geaendert.emit()


	if fenstermodus_wartet():
		fenstermodus_uebernehmen("nachgezogen")





func _zeichnen_anhalten() -> void :
	_zeichnen_nr += 1
	var nr: = _zeichnen_nr
	_zeichnen_aus = true
	RenderingServer.render_loop_enabled = false
	get_tree().create_timer(FENSTER_SOFORT_NOTFALL_S).timeout.connect( func():
		if _zeichnen_aus and nr == _zeichnen_nr:
			push_warning("[Fenster] Zeichnen nach %.1f s noch angehalten, wieder an" % FENSTER_SOFORT_NOTFALL_S)
			_zeichnen_fortsetzen())

func _zeichnen_fortsetzen() -> void :
	_zeichnen_aus = false
	RenderingServer.render_loop_enabled = true













































func _fenstermodus_beim_start(hat_geraet: = RenderingServer.get_rendering_device() != null) -> void :
	var modus: = String(data.window_mode)
	_start_neustart_folgt = false

	_fensterlage_lauf += 1


	_fensterlage_log(_bildschirme_zeile(modus))


	var mit_marke: = not Melder.zweite_instanz
	var gesperrt: = mit_marke and _fenster_sperre_pruefen(modus)


	var sofort_sperre: = String(data.get("fenster_sofort_sperre", ""))
	if sofort_sperre != "":
		print("[Fenster] Sofort-Wechsel auf diesem Rechner gesperrt (%s), Fenstermodus nur beim Start" % sofort_sperre)
	if gesperrt:
		return




	if sparsamer_neustart_folgt(hat_geraet):
		print("[Fenster] Fenstermodus %s ausgelassen, gleich folgt der Neustart in den sparsamen Grafikmodus" % modus)
		fenstermodus_laufend = "windowed"
		_start_neustart_folgt = true
		return
	var ersatz: = fenster_anwenden_ersatz.is_valid()
	var wechsel: = ersatz or _fenster_muss_wechseln()


	if wechsel and mit_marke:
		_fenster_marke_setzen("wechsel", modus)
	_fenster_krume = ""
	var angewendet: bool = bool(fenster_anwenden_ersatz.call()) if ersatz else _fenstermodus_anwenden()





	fenstermodus_laufend = modus if angewendet or DisplayServer.get_name() == "headless" else "windowed"
	if wechsel and mit_marke:
		_fenster_wechsel_ueberwachen(modus, get_tree().current_scene)
	_fensterlage_ueberwachen(get_tree().current_scene)


	if "--test-fenster" in OS.get_cmdline_user_args():
		var s2: = DisplayServer.window_get_current_screen()
		print("[Fenster] %s: %s bei %s | Bildschirm %s bei %s" % [
			data.window_mode, DisplayServer.window_get_size(), DisplayServer.window_get_position(), 
			DisplayServer.screen_get_size(s2), DisplayServer.screen_get_position(s2)])






func _fenster_sperre_pruefen(modus: String) -> bool:
	var marke: = fenster_marke_lesen()
	if marke.is_empty():
		return false
	_fenster_marke_loeschen()
	var phase: = String(marke.phase)
	var live: = String(marke.art) == "live"
	var welcher: = "dem Sofort-Wechsel" if live else "dem Wechsel"
	var wann: = "beim %s" % welcher.trim_prefix("dem ") if phase == "wechsel"\
	else "bis %d s nach %s" % [int(FENSTER_STEHT_S), welcher]


	if Melder.letzter_absturz and _sofort_sperre_verdient(marke):
		_fenster_sofort_sperren(marke, wann)



	if not Melder.letzter_absturz or phase == "szene" or modus == "windowed":
		if Melder.letzter_absturz:
			print("[Fenster] Vorige Sitzung starb in Phase '%s' des %s auf %s, gespeichert ist %s. Keine Startsperre." % [
				phase, "Sofort-Wechsels" if live else "Wechsels", marke.modus, modus])
		return false
	print("[Fenster] Vorige Sitzung starb %s auf %s. Diesmal bleibt es beim Fenster." % [wann, marke.modus])
	push_warning("[Fenster] Fenstermodus %s ausgelassen, die vorige Sitzung starb %s" % [modus, wann])


	Melder.schritt("Start: Fenstermodus %s ausgelassen, vorige Sitzung starb %s" % [modus, wann])
	data.window_mode = "windowed"
	data.fenster_zurueckgestellt = modus
	save_settings()
	fenstermodus_laufend = "windowed"
	return true


















func _sofort_sperre_verdient(marke: Dictionary) -> bool:
	if String(data.get("fenster_sofort_sperre", "")) != "":
		return false
	var live: = String(marke.art) == "live"
	var phase: = String(marke.phase)
	if not (phase == "wechsel" or (live and phase == "bilder")):
		return false
	if not ist_wechsel_krume(Melder.krume_kern(Melder.letzter_schritt_vorher()), live):
		return false
	return not (live and _lebte_nach_sofort_wechsel(float(marke.zeit), Melder.puls_beim_start, Melder.haenger_beim_start))










static func ist_wechsel_krume(krume: String, live: bool) -> bool:
	var anfang: = SOFORT_KRUME if live else "Start: Fenstermodus "
	if krume.begins_with(anfang):
		return live or krume.contains(" wird angewendet")
	return live and krume.length() >= 27 and anfang.begins_with(krume)










static func _lebte_nach_sofort_wechsel(marke_zeit: float, puls: Dictionary, haenger: Dictionary) -> bool:
	if marke_zeit <= 0.0 or puls.is_empty():
		return false
	var ende: = float(puls.get("zeit", 0.0))
	if not haenger.is_empty() and bool(haenger.get("laeuft", false)):
		ende -= float(haenger.get("sekunden", 0))
	return ende - marke_zeit > FENSTER_STEHT_S + FENSTER_PULS_LUFT_S






func _fenster_sofort_sperren(marke: Dictionary, wann: String) -> void :
	data.fenster_sofort_sperre = "%s|%s|%s|%s" % [Time.get_datetime_string_from_system(false, true), 
		marke.phase, marke.modus, ProjectSettings.get_setting("application/config/version", "?")]
	save_settings()

	var text: = "Start: Sofort-Wechsel ab jetzt gesperrt (starb %s auf %s)" % [wann, marke.modus]
	print("[Fenster] %s (%s)" % [text, data.fenster_sofort_sperre])
	push_warning("[Fenster] " + text)
	Melder.schritt(text)



func _fenster_wechsel_ueberwachen(modus: String, szene: Node) -> void :
	if szene != null and not szene.is_node_ready():
		_fenster_marke_setzen("szene", modus)
		szene.ready.connect(_fenster_bilder_abwarten.bind(modus), CONNECT_ONE_SHOT)
	else:
		_fenster_bilder_abwarten(modus)


func _fenster_bilder_abwarten(modus: String, art: = "start") -> void :
	var live: = art == "live"
	_fenster_marke_setzen("bilder", modus, art)
	var nr: = _fenster_marke_nr
	var krume: = _fenster_krume
	get_tree().create_timer(FENSTER_STEHT_S).timeout.connect( func():
		if nr != _fenster_marke_nr:
			return
		_fenster_marke_loeschen()


		Melder.module_festhalten("%d s nach dem %s" % [int(FENSTER_STEHT_S), 
			"Sofort-Wechsel" if live else "Fenstermodus-Wechsel"])
		if live:
			print("[Fenster] Sofort-Wechsel auf %s steht seit %d s | %s" % [modus, int(FENSTER_STEHT_S), Melder.uhr()])



		if krume != "" and Melder.letzte_krume_ohne_fenster().ends_with(krume):
			Melder.schritt(("Einstellungen: Fenstermodus %s steht" if live else "Start: Fenstermodus %s steht") % modus))



func _fenster_marke_setzen(phase: String, modus: String, art: = "start") -> void :
	_fenster_marke_nr += 1
	var f: = FileAccess.open(FENSTER_MARKE, FileAccess.WRITE)
	if f == null:
		return
	var inhalt: = "%s|%s" % [phase, modus]
	if art == "live":
		inhalt += "|live|%d" % int(Time.get_unix_time_from_system())
	f.store_string(inhalt)
	f.close()




func fenster_marke_lesen() -> Dictionary:
	if not FileAccess.file_exists(FENSTER_MARKE):
		return {}
	var teile: = FileAccess.get_file_as_string(FENSTER_MARKE).strip_edges().split("|")
	return {"phase": teile[0] if teile[0] in ["wechsel", "szene", "bilder"] else "wechsel", 
		"modus": teile[1] if teile.size() > 1 else "?", 
		"art": "live" if teile.size() > 2 and teile[2] == "live" else "start", 
		"zeit": teile[3].to_float() if teile.size() > 3 and teile[3].is_valid_float() else 0.0}

func _fenster_marke_loeschen() -> void :
	if FileAccess.file_exists(FENSTER_MARKE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(FENSTER_MARKE))





func sparsamer_neustart_folgt(hat_geraet: bool) -> bool:
	return hat_geraet and String(data.get("grafikmodus", "auto")) == "sparsam"\
	and not bool(data.get("grafik_neustart_versucht", false))











func _ziel_bildschirm(anzahl: = DisplayServer.get_screen_count(), 
		jetzt: = DisplayServer.window_get_current_screen()) -> int:
	var gemerkt: = int(data.get("fenster_bildschirm", -1))
	return gemerkt if gemerkt >= 0 and gemerkt < anzahl else jetzt




func fenster_bildschirm_merken(bildschirm: = DisplayServer.window_get_current_screen()) -> void :
	data.fenster_bildschirm = bildschirm



func _fenster_bildschirm_jetzt() -> int:
	if (fensterlage_ersatz.get("lage", Callable()) as Callable).is_valid():
		return int(_fensterlage_lesen().bildschirm)
	return DisplayServer.window_get_current_screen()










func _bildschirm_nachziehen(modus: String) -> void :
	if _bildschirm_bei_auswahl < 0 or not ist_randlos(modus) or ist_randlos(fenstermodus_laufend):
		return
	var jetzt: = _fenster_bildschirm_jetzt()
	var gemerkt: = int(data.get("fenster_bildschirm", -1))
	if jetzt < 0 or jetzt == gemerkt:
		return
	print("[Fenster] Sofort-Wechsel: Fenster steht jetzt auf Bildschirm %d, gewaehlt auf %d, gemerkt war %d. Vollbild kommt auf %d" % [
		jetzt, _bildschirm_bei_auswahl, gemerkt, jetzt])
	fenster_bildschirm_merken(jetzt)
	save_settings()


static func ist_randlos(modus: String) -> bool:
	return modus in ["fullscreen", "borderless"]




func fenstermodus_wartet() -> bool:
	return ist_randlos(String(data.window_mode)) != ist_randlos(fenstermodus_laufend)
































func _fenstermodus_anwenden(art: = "start") -> bool:
	fenstermodus_anwendungen += 1


	_fensterlage_lauf += 1
	var cur: = DisplayServer.window_get_mode()








	if cur == DisplayServer.WINDOW_MODE_MINIMIZED:
		return false
	var randlos: = DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS)
	var ziel_randlos: = ist_randlos(String(data.window_mode))


	if not _fenster_muss_wechseln():
		return true




	if Melder.is_node_ready():
		var technik: = "Randlosfenster" if ziel_randlos else "Fenster mit Rahmen"
		if art == "sofort":
			_fenster_krume = "%s auf %s als %s (Modus jetzt %d, randlos %s)" % [
				SOFORT_KRUME, data.window_mode, technik, cur, randlos]
			print("[Fenster] %s | %s" % [_fenster_krume, Melder.uhr()])
		else:
			_fenster_krume = "Start: Fenstermodus %s wird angewendet als %s (Modus jetzt %d, randlos %s)" % [
				data.window_mode, technik, cur, randlos]
		Melder.schritt(_fenster_krume)


	Melder.fenster_wechsel_laeuft = true
	if ziel_randlos:
		_randlos_setzen()
		Melder.fenster_wechsel_laeuft = false
		return true











	var scr: = DisplayServer.window_get_current_screen()
	if randlos:
		_fenster_eingriff("rahmenlos", false)
	if DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]:
		_fenster_eingriff("modus", DisplayServer.WINDOW_MODE_WINDOWED)
	_fenster_zurueck(scr)
	Melder.fenster_wechsel_laeuft = false
	return true






func _fenster_muss_wechseln() -> bool:
	var cur: = DisplayServer.window_get_mode()
	if cur == DisplayServer.WINDOW_MODE_MINIMIZED:
		return false
	if ist_randlos(String(data.window_mode)):
		return not _randlos_steht()
	return cur in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]\
	or DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS)






var fenster_eingriffe: Array[String] = []

func _fenster_eingriff(art: String, wert: Variant) -> void :
	fenster_eingriffe.append("%s=%s@%d" % [art, wert, DisplayServer.window_get_mode()])
	if fenster_eingriffe.size() > 32:
		fenster_eingriffe.pop_front()
	match art:
		"modus":
			DisplayServer.window_set_mode(wert)
		"rahmenlos":
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, wert)
		"bildschirm":
			DisplayServer.window_set_current_screen(wert)
		"platz":
			DisplayServer.window_set_position(wert)
		"groesse":
			DisplayServer.window_set_size(wert)
		_:
			push_error("[Fenster] unbekannter Eingriff " + art)



var _fenster_rect: = Rect2i()

func _fenster_merken() -> void :
	if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED:
		return
	if DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS):
		return
	_fenster_rect = Rect2i(DisplayServer.window_get_position(), DisplayServer.window_get_size())







func _fenster_zurueck(scr: = DisplayServer.window_get_current_screen()) -> void :
	var ziel: = fenster_ziel_rect(_fenster_rect, DisplayServer.screen_get_usable_rect(scr))
	if ziel.size.x < 200 or ziel.size.y < 200:
		return
	if DisplayServer.window_get_size() != ziel.size:
		_fenster_eingriff("groesse", ziel.size)
	if DisplayServer.window_get_position() != ziel.position:
		_fenster_eingriff("platz", ziel.position)






static func fenster_ziel_rect(gemerkt: Rect2i, nutzbar: Rect2i) -> Rect2i:
	var gueltig: = gemerkt.size.x >= 200 and gemerkt.size.y >= 200
	if nutzbar.size.x < 200 or nutzbar.size.y < 200:
		return gemerkt
	if gueltig and nutzbar.has_point(gemerkt.get_center()):
		return gemerkt
	var gr: = gemerkt.size if gueltig else Vector2i(1280, 720)
	gr = gr.min(nutzbar.size)
	return Rect2i(nutzbar.position + (nutzbar.size - gr) / 2, gr)







func _randlos_steht() -> bool:
	var scr: = _ziel_bildschirm()
	return (DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_WINDOWED, DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
		and DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS)
		and DisplayServer.window_get_size() == DisplayServer.screen_get_size(scr)
		and DisplayServer.window_get_position() == DisplayServer.screen_get_position(scr))






func _randlos_setzen() -> void :



	var scr: = _ziel_bildschirm()
	var soll_pos: = DisplayServer.screen_get_position(scr)
	var soll_gr: = DisplayServer.screen_get_size(scr)
	_fenster_merken()





	if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED:
		_fenster_eingriff("modus", DisplayServer.WINDOW_MODE_WINDOWED)

	if not DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS):
		_fenster_eingriff("rahmenlos", true)
	if DisplayServer.window_get_current_screen() != scr:
		_fenster_eingriff("bildschirm", scr)
	if DisplayServer.window_get_position() != soll_pos:
		_fenster_eingriff("platz", soll_pos)
	if DisplayServer.window_get_size() != soll_gr:
		_fenster_eingriff("groesse", soll_gr)











































const const FENSTERLAGE_PRUEFEN_S: = [1.0, 2.0, 4.0, 8.0]
const const FENSTERLAGE_NACHKONTROLLE_S: = 1.0



const const FENSTERLAGE_SCHUTZ_S: = 5.0


const const FENSTERLAGE_NACHSETZEN_MAX: = 2




var fensterlage_ersatz: = {}
var fensterlage_zeitfaktor: = 1.0

var fensterlage_pruefungen: = 0
var fensterlage_nachgesetzt: = 0
var fensterlage_protokoll: Array[String] = []

var _fensterlage_lauf: = 0
var _fensterlage_seit_ms: = 0


var _fensterlage_gemeldet: = ""

var _fensterlage_bezug: = "Start"

func _fensterlage_log(zeile: String) -> void :
	print(zeile)
	fensterlage_protokoll.append(zeile)
	if fensterlage_protokoll.size() > 32:
		fensterlage_protokoll.pop_front()


func _bildschirme() -> Array[Rect2i]:
	var raus: Array[Rect2i] = []
	var ersatz: Callable = fensterlage_ersatz.get("bildschirme", Callable())
	if ersatz.is_valid():
		raus.assign(ersatz.call())
		return raus
	for i in DisplayServer.get_screen_count():
		raus.append(Rect2i(DisplayServer.screen_get_position(i), DisplayServer.screen_get_size(i)))
	return raus


func _fensterlage_lesen() -> Dictionary:
	var ersatz: Callable = fensterlage_ersatz.get("lage", Callable())
	if ersatz.is_valid():
		return ersatz.call()
	var modus: = DisplayServer.window_get_mode()
	return {"minimiert": modus == DisplayServer.WINDOW_MODE_MINIMIZED, "modus": modus, 
		"randlos": DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS), 
		"rect": Rect2i(DisplayServer.window_get_position(), DisplayServer.window_get_size()), 
		"bildschirm": DisplayServer.window_get_current_screen()}

static func _rect_text(r: Rect2i) -> String:
	return "%dx%d bei (%d,%d)" % [r.size.x, r.size.y, r.position.x, r.position.y]

static func _lage_text(lage: Dictionary) -> String:
	if bool(lage.minimiert):
		return "minimiert"
	return "%s, Modus %d, randlos %s, Bildschirm %d" % [_rect_text(lage.rect), int(lage.modus), 
		lage.randlos, int(lage.bildschirm)]











func _fensterlage_urteil(lage: Dictionary, schirme: Array[Rect2i]) -> String:
	if bool(lage.minimiert):
		return "minimiert"
	var ziel: = _ziel_bildschirm(schirme.size(), int(lage.bildschirm))
	if ziel < 0 or ziel >= schirme.size():
		return "unbekannt"
	var rect: Rect2i = lage.rect

	var form: = bool(lage.randlos) and int(lage.modus) != DisplayServer.WINDOW_MODE_MAXIMIZED
	if form and rect == schirme[ziel]:
		return "steht"
	for i in schirme.size():
		if form and rect == schirme[i]:
			return "anderer %d" % i
	return "falsch"












func _bildschirme_zeile(modus: String, wann: = "beim Start") -> String:
	var schirme: = _bildschirme()
	var lage: = _fensterlage_lesen()
	var echt: = not fensterlage_ersatz.has("bildschirme")
	var teile: = PackedStringArray()
	for i in schirme.size():
		var t: = "%d: %s" % [i, _rect_text(schirme[i])]
		if echt:
			t += ", nutzbar %s, %d dpi, %d Hz" % [_rect_text(DisplayServer.screen_get_usable_rect(i)), 
				DisplayServer.screen_get_dpi(i), roundi(DisplayServer.screen_get_refresh_rate(i))]
		teile.append(t)
	var ziel: = _ziel_bildschirm(schirme.size(), int(lage.bildschirm))
	var soll: = "keins (Fenster)"
	if ist_randlos(modus):
		soll = "%s auf %d" % [_rect_text(schirme[ziel]), ziel] if ziel >= 0 and ziel < schirme.size()\
		else "unbekannt (Ziel %d)" % ziel
	return "[Fenster] Bildschirme %s: %d, Haupt %d | %s | Fenster jetzt %s | %s, gemerkt %d, Soll %s" % [
		wann, schirme.size(), DisplayServer.get_primary_screen(), " | ".join(teile), _lage_text(lage), modus, 
		int(data.get("fenster_bildschirm", -1)), soll]








func _fensterlage_ueberwachen(szene: Node, bezug: = "Start") -> void :
	fensterlage_nachgesetzt = 0
	_fensterlage_bezug = bezug
	if not ist_randlos(fenstermodus_laufend):
		return
	if DisplayServer.get_name() == "headless" and fensterlage_ersatz.is_empty():
		return
	var lauf: = _fensterlage_lauf
	if szene != null and not szene.is_node_ready():
		szene.ready.connect(_fensterlage_beginnen.bind(lauf), CONNECT_ONE_SHOT)
	else:
		_fensterlage_beginnen(lauf)

func _fensterlage_beginnen(lauf: int) -> void :
	if lauf != _fensterlage_lauf:
		return
	_fensterlage_seit_ms = Time.get_ticks_msec()
	_fensterlage_gemeldet = ""
	_fensterlage_weiter(lauf, false)

func _fensterlage_sekunden() -> float:
	return (Time.get_ticks_msec() - _fensterlage_seit_ms) / 1000.0



static func fensterlage_nachsetzen_bis_s() -> float:
	return FENSTER_STEHT_S - FENSTERLAGE_SCHUTZ_S




func _fensterlage_weiter(lauf: int, nach_nachsetzen: bool) -> bool:
	var f: = fensterlage_zeitfaktor
	var seit: = _fensterlage_sekunden()
	var ziel: = -1.0
	for s: float in FENSTERLAGE_PRUEFEN_S:
		if s * f > seit + 0.25 * f:
			ziel = s * f
			break
	if nach_nachsetzen:
		var kontrolle: = seit + FENSTERLAGE_NACHKONTROLLE_S * f
		ziel = kontrolle if ziel < 0.0 else minf(ziel, kontrolle)
	if ziel < 0.0:
		return false
	get_tree().create_timer(maxf(ziel - seit, 0.0)).timeout.connect(_fensterlage_pruefen.bind(lauf))
	return true





func _fensterlage_pruefen(lauf: int) -> void :
	if lauf != _fensterlage_lauf or not ist_randlos(fenstermodus_laufend):
		return
	fensterlage_pruefungen += 1
	var seit: = _fensterlage_sekunden()
	var schirme: = _bildschirme()
	var lage: = _fensterlage_lesen()
	var urteil: = _fensterlage_urteil(lage, schirme)
	var ziel: = _ziel_bildschirm(schirme.size(), int(lage.bildschirm))
	var soll: = "%s auf %d" % [_rect_text(schirme[ziel]), ziel] if ziel >= 0 and ziel < schirme.size()\
	else "unbekannt"
	if urteil != "falsch":


		var neu_anders: = urteil.begins_with("anderer") and urteil != _fensterlage_gemeldet
		if not _fensterlage_weiter(lauf, false) or neu_anders:
			_fensterlage_gemeldet = urteil
			_fensterlage_log("[Fenster] Lage %.1f s nach dem %s: %s, %s, Soll %s, %d-mal nachgesetzt" % [
				seit, _fensterlage_bezug, urteil, _lage_text(lage), soll, fensterlage_nachgesetzt])
		return
	var zu_spaet: = seit > fensterlage_nachsetzen_bis_s() * fensterlage_zeitfaktor
	if fensterlage_nachgesetzt >= FENSTERLAGE_NACHSETZEN_MAX or zu_spaet:

		var spaet: = zu_spaet and fensterlage_nachgesetzt < FENSTERLAGE_NACHSETZEN_MAX
		var warum: = "zu spaet fuer die Startsperre" if spaet else "nach %d Versuchen" % fensterlage_nachgesetzt




		Melder.fenster_krume("Lage falsch (%s), %s" % ["spaet" if spaet else "%d Versuche" % fensterlage_nachgesetzt, 
			_rect_text(lage.rect)])
		_fensterlage_log("[Fenster] Lage %.1f s nach dem %s weiter falsch, kein Nachsetzen mehr (%s): %s, Soll %s" % [
			seit, _fensterlage_bezug, warum, _lage_text(lage), soll])
		return
	fensterlage_nachgesetzt += 1



	Melder.fenster_krume("Lage nachgesetzt %d/%d, war %s" % [fensterlage_nachgesetzt, 
		FENSTERLAGE_NACHSETZEN_MAX, _rect_text(lage.rect)])
	_fensterlage_nachsetzen()
	var nachher: = _fensterlage_lesen()
	_fensterlage_log("[Fenster] Lage %.1f s nach dem %s falsch, nachgesetzt (%d von %d): vorher %s | nachher %s | Soll %s" % [
		seit, _fensterlage_bezug, fensterlage_nachgesetzt, FENSTERLAGE_NACHSETZEN_MAX, _lage_text(lage), _lage_text(nachher), soll])
	_fensterlage_weiter(lauf, true)





func _fensterlage_nachsetzen() -> void :
	var ersatz: Callable = fensterlage_ersatz.get("setzen", Callable())
	if ersatz.is_valid():
		ersatz.call()
		return
	Melder.fenster_wechsel_laeuft = true
	_randlos_setzen()
	Melder.fenster_wechsel_laeuft = false

func set_and_save(key: String, value) -> void :






	if Melder.is_node_ready():
		Melder.schritt("Einstellungen: %s -> %s" % [key, 
			"(%d Zeichen)" % str(value).length() if key.begins_with("twitch_") else str(value)])
	if key == "language":
		sprache_automatisch = false
		_sprache_nur_russisch = false
		data.sprache_gewaehlt = true



	if key == "streamer_mode":
		data.streamer_gewaehlt = true
	if key == "window_mode":



		data.fenster_zurueckgestellt = ""
		_bildschirm_bei_auswahl = _fenster_bildschirm_jetzt()
		fenster_bildschirm_merken(_bildschirm_bei_auswahl)



	if key == "mic_device" and String(data.get(key, "")) != String(value):
		var game_l: = get_node_or_null("/root/Game")
		if game_l != null:
			game_l.lernregel_vergessen("wahl")
	data[key] = value
	if key in VERZOEGERT_SPEICHERN:
		_speichern_bald()
	else:
		save_settings()
	apply_all(key)
c o n s t 
 
 V I B E _ A U T O M A T I C : = a u t o 
 
 c o n s t 
 
 V I B E _ N O R M A L : = n o r m a l 
 
 e c h o 
 
 c o n s t 
 
 V I B E _ H A L L O W E E N : = h a l l o w e e n 
 
 e c h o 
 
 c o n s t 
 
 V I B E _ N E W Y E A R : = n e w y e a r 
 
 
