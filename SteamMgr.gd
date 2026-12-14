extends Node














const APP_ID: = 5020310

signal lobby_changed

signal workshop_changed

signal avatar_bereit(steam_id: int)

signal workshop_fortschritt(anteil: float, text: String)
signal workshop_fertig(ok: bool, meldung: String, file_id: int)

signal workshop_angelegt(file_id: int)



signal workshop_eintrag_fehlt(file_id: int, sicher: bool)


const WS_OEFFENTLICH: = 0
const WS_FREUNDE: = 1
const WS_PRIVAT: = 2
const WS_UNGELISTET: = 3


const WS_ABONNIERT: = 1
const WS_INSTALLIERT: = 4
const WS_VERALTET: = 8
const WS_LAEDT: = 16
const WS_WARTET: = 32

var active: = false
var fast_net: = false
var persona: = ""
var lobby_id: = 0
var _joining: = false





signal lobby_liste(eintraege: Array, fehler: String)












const OFFEN_SCHLUESSEL: = ["offen", "frei", "belegt", "max", "sprache", "modus", "pack", "name", "host"]



const LISTE_SCHLUESSEL: = ["game", "host", "netz", "offen", "frei", "belegt", "max", "sprache", "modus", "pack", "name"]

const SUCHE_MAX: = 50


const LISTE_WEG_TEXT: = "Diese Lobby ist nicht mehr offen. Aktualisier die Liste."











const CODE_WEG_TEXT: = "Diese Lobby gibt es nicht mehr. Frag den Host nach der neuen Lobby."




const BEITRITT_CODE_TEXT: = "Beitreten hat nicht geklappt (Code %d). Versuch es nochmal."



var oeffentlich: = false



var _oeffentlich_vorgemerkt: = false
var _offen_pflege_t: = 0.0


var _offen_geschrieben: = {}




var _suche_nr: = 0
var _suche_offen: = false

var _join_aus_liste: = false

var suche_frist_s: = 10.0




var mm: Object = null




signal mitglied_daten_geaendert(steam_id: int)


const PROFIL_SCHLUESSEL: = "pf"



var profil_mm: Object = null
var _pf_t: = 0.0
var _pf_lobby: = 0
var _pf_geschrieben: = ""

func _ready() -> void :



	Game.phase_changed.connect( func(p, _d) -> void :
		downloads_abgleichen()


		if _wache_faellig != "" and String(p) not in Net.RUNDEN_PHASEN:
			_wache_t = 0.0)


	if "--no-steam" in OS.get_cmdline_user_args():
		print("[Steam] --no-steam: Offline-Modus erzwungen")
		return
	OS.set_environment("SteamAppId", str(APP_ID))
	OS.set_environment("SteamGameId", str(APP_ID))
	if not Engine.has_singleton("Steam") and not ClassDB.class_exists("Steam"):
		print("[Steam] GodotSteam nicht im Build, Offline-Modus")
		return
	var res: Dictionary = Steam.steamInitEx()
	if int(res.get("status", -1)) != 0:
		print("[Steam] Init fehlgeschlagen: ", res.get("verbal", "?"), ", Offline-Modus (läuft der Steam-Client?)")
		return
	active = true
	fast_net = _tune_network()
	persona = Steam.getPersonaName()
	print("[Steam] Verbunden als '%s' (AppID %d)" % [persona, APP_ID])


	_chat_filter_vorbereiten.call_deferred()







	Steam.network_connection_status_changed.connect(_on_p2p_status)
	Steam.relay_network_status.connect(_on_relay_status)



	Steam.initRelayNetworkAccess()




	Settings.sprache_von_steam(steam_sprache_waehlen(String(Steam.getCurrentGameLanguage()), 
		String(Steam.getSteamUILanguage()), String(Steam.getAvailableGameLanguages())))

	for a in OS.get_cmdline_user_args():
		if a.begins_with("--check-app="):
			var aid: = int(a.substr(12))
			print("[Steam] besitzt App %d: %s | installiert: %s" % [
				aid, Steam.isSubscribedApp(aid), Steam.isAppInstalled(aid)])
	Steam.lobby_created.connect(_on_lobby_created)
	Steam.lobby_joined.connect(_on_lobby_joined)
	Steam.lobby_match_list.connect(_on_lobby_match_list)


	Steam.lobby_chat_update.connect(_on_lobby_chat_update)
	Steam.join_requested.connect(_on_join_requested)




	if Steam.has_signal("steam_server_disconnected"):
		Steam.connect("steam_server_disconnected", _on_steam_getrennt)
	if Steam.has_signal("steam_server_connected"):
		Steam.connect("steam_server_connected", _on_steam_verbunden)


	Steam.lobby_data_update.connect(_on_lobby_data_update)





	if Steam.has_signal("overlay_toggled"):
		Steam.connect("overlay_toggled", _on_overlay_toggled)


	if Steam.has_signal("persona_state_change"):
		Steam.connect("persona_state_change", _on_persona_state_change)

	var args: = OS.get_cmdline_args()
	for i in args.size():
		if args[i] == "+connect_lobby" and i + 1 < args.size():
			var lid: = int(args[i + 1])
			( func(): join_lobby(lid)).call_deferred()




















static func steam_sprache_waehlen(spiel: String, oberflaeche: String, verfuegbar: String) -> String:
	spiel = spiel.strip_edges().to_lower()
	oberflaeche = oberflaeche.strip_edges().to_lower()
	if spiel == "":
		return oberflaeche
	if spiel != "english" or oberflaeche == "" or oberflaeche == "english":
		return spiel
	for s: String in verfuegbar.split(",", false):
		if s.strip_edges().to_lower() == oberflaeche:
			return spiel
	return oberflaeche




func _workshop_lauschen() -> void :




	Steam.item_installed.connect(_on_item_installed)
	Steam.user_subscribed_items_list_changed.connect( func(_app_id): _workshop_neu())
	Steam.avatar_loaded.connect(_on_avatar_loaded)
	Steam.item_created.connect(_on_item_created)
	Steam.item_updated.connect(_on_item_updated)
	Steam.ugc_query_completed.connect(_on_ugc_query_completed)

func _on_item_installed(_a = null, _b = null, _c = null, _d = null) -> void :
	_workshop_neu()



func _on_overlay_toggled(aktiv = false, vom_spieler = false, _app_id = 0) -> void :
	Melder.steam_overlay_gemeldet(bool(aktiv), bool(vom_spieler))

	if not bool(aktiv):
		beziehung_pruefen.emit(0)



func _workshop_neu() -> void :
	_ws_takt = 0.2




func workshop_packs() -> Dictionary:
	var out: = {}
	if not active:
		return out
	for file_id in Steam.getSubscribedItems(false):
		var zustand: int = Steam.getItemState(int(file_id))
		if zustand & WS_INSTALLIERT == 0:
			continue
		var info: Dictionary = Steam.getItemInstallInfo(int(file_id))
		var ordner: = String(info.get("folder", ""))
		if ordner != "" and DirAccess.dir_exists_absolute(ordner):
			out["ws_%s" % file_id] = ordner
	return out





func workshop_abbestellen(file_id: int) -> bool:
	if not active or file_id <= 0:
		return false
	Steam.unsubscribeItem(file_id)
	return true





var _ws_daten: = {}
var _ws_handle: = 0
var _ws_id: = 0
var _ws_laeuft: = false
var _ws_letzter_status: = -1


var _ws_start_pfad: = ""
var _ws_start_byte: = -1

var _ws_sucht_grund: = false




var _ws_angelegt: = {}

func workshop_beschaeftigt() -> bool:
	return _ws_laeuft



func workshop_hochladen(daten: Dictionary) -> void :
	if _ws_laeuft:
		return



	var angefragt: = int(daten.get("file_id", 0))



	_ws_start_merken()
	if not active:
		workshop_fertig.emit(false, "Steam läuft nicht. Starte das Spiel über Steam.", angefragt)
		return
	var ordner: = String(daten.get("ordner", ""))
	if not DirAccess.dir_exists_absolute(ordner):
		workshop_fertig.emit(false, "Pack-Ordner nicht gefunden. Exportier das Pack neu.", angefragt)
		return
	_ws_daten = daten
	_ws_laeuft = true
	_ws_letzter_status = -1
	_ws_id = angefragt
	if _ws_id == 0:
		workshop_fortschritt.emit(0.02, "Workshop-Eintrag wird angelegt…")
		Steam.createItem(APP_ID, 0)
	else:
		_ws_inhalt_senden()











func _ws_start_merken() -> void :
	_ws_start_pfad = ws_protokoll_pfad()
	_ws_start_byte = ws_protokoll_laenge(_ws_start_pfad)

func _on_item_created(result: int, file_id: int, accept_tos: bool) -> void :
	if not _ws_laeuft:
		return
	if result != 1:
		_ws_abbrechen(_ws_fehlertext(result))
		return
	_ws_id = file_id
	_ws_angelegt[file_id] = true
	print("[Workshop] Eintrag %d angelegt | Zustimmung noetig: %s" % [file_id, accept_tos])



	workshop_angelegt.emit(file_id)



	if accept_tos:
		Steam.activateGameOverlayToWebPage(
			"steam://url/CommunityFilePage/%d" % file_id, 0)
	_ws_inhalt_senden()

func _ws_inhalt_senden() -> void :
	var ordner: = String(_ws_daten.get("ordner", ""))
	_ws_handle = Steam.startItemUpdate(APP_ID, _ws_id)


	var titel: = String(_ws_daten.get("titel", "Dub Pack")).substr(0, 128)
	var beschr: = String(_ws_daten.get("beschreibung", "")).substr(0, 7000)
	var ok_t: bool = Steam.setItemTitle(_ws_handle, titel)
	var ok_b: bool = Steam.setItemDescription(_ws_handle, beschr)
	var ok_c: bool = Steam.setItemContent(_ws_handle, ordner)

	var sicht: = int(_ws_daten.get("sichtbarkeit", WS_PRIVAT))
	var ok_v: = true
	if sicht >= 0:
		ok_v = Steam.setItemVisibility(_ws_handle, sicht)
	var ok_p: = true
	var vorschau: = String(_ws_daten.get("vorschau", ""))
	if vorschau != "" and FileAccess.file_exists(vorschau):

		var groesse: = FileAccess.get_file_as_bytes(vorschau).size()
		if groesse < 1000000:
			ok_p = Steam.setItemPreview(_ws_handle, vorschau)
		else:
			push_warning("[Workshop] Vorschaubild zu gross (%d KB), wird weggelassen" % (groesse / 1024))
	var tags: Array = _ws_daten.get("tags", [])
	if not tags.is_empty():
		Steam.setItemTags(_ws_handle, tags, false)
	print("[Workshop] Item %d | Handle %d | Zustand %d | Ordner %s" % [
		_ws_id, _ws_handle, Steam.getItemState(_ws_id), ordner])
	print("[Workshop] Setter: titel=%s beschr=%s inhalt=%s sicht=%s vorschau=%s" % [
		ok_t, ok_b, ok_c, ok_v, ok_p])
	if not ok_c:

		_ws_abbrechen(tr("Steam konnte den Pack-Ordner nicht lesen. Exportier das Pack neu."))
		return
	workshop_fortschritt.emit(0.05, "Wird vorbereitet…")
	Steam.submitItemUpdate(_ws_handle, String(_ws_daten.get("notiz", "")))

func _on_item_updated(result: int, need_tos: bool, file_id: int) -> void :
	if not _ws_laeuft or _ws_sucht_grund:
		return
	_ws_handle = 0
	if result != 1:
		push_error("[Workshop] Upload fehlgeschlagen: Ergebnis %d, Item %d" % [result, _ws_id])
		_ws_grund_melden(result, _ws_id)
		return
	_ws_laeuft = false
	if file_id != 0:
		_ws_id = file_id
	if need_tos:
		Steam.activateGameOverlayToWebPage(
			"steam://url/CommunityFilePage/%d" % _ws_id, 0)
		workshop_fertig.emit(true, "Hochgeladen! Bestätige noch die Workshop-Bedingungen im Steam-Fenster.", _ws_id)
		return
	workshop_fertig.emit(true, "Hochgeladen!", _ws_id)

func _ws_abbrechen(meldung: String) -> void :
	_ws_laeuft = false
	_ws_handle = 0
	workshop_fertig.emit(false, meldung, 0)



















func _ws_fehlertext(result: int) -> String:
	match result:
		2: return tr("Hochladen fehlgeschlagen (Fehler %d). Versuch es später nochmal.") % result
		3: return tr("Keine Verbindung zu Steam.")




		8: return tr("Steam lehnt das Pack ab (Fehler 8). Exportier es neu.")
		10: return tr("Steam ist gerade beschäftigt. Versuch es gleich nochmal.")
		20: return tr("Der Workshop antwortet nicht. Versuch es gleich nochmal.")
		21: return tr("Steam ist gerade nicht angemeldet. Versuch es gleich nochmal.")
		9: return tr("Datei nicht gefunden. Wurde das Pack zwischendurch verschoben?")
		15: return tr("Zugriff verweigert. Gehört dir dieser Workshop-Eintrag?")
		16: return tr("Zeitüberschreitung. Versuch es gleich nochmal.")




















		17: return tr("Steam lehnt den Upload ab. Prüf Titel und Beschreibung, versuch es nochmal oder frag den Steam-Support.")















		24: return tr("Steam sperrt deine Uploads (Fehler 24). Frag den Steam-Support.")





		25: return tr("Dein Steam-Cloud-Speicher ist voll (Fehler 25). Lösch alte Workshop-Einträge.")
		33: return tr("Steam war gerade nicht bereit (Fehler 33). Versuch es gleich nochmal.")
		44: return tr("Steam sperrt deine Uploads für ein paar Tage (Fehler 44).")
		84: return tr("Zu viele Anfragen an Steam (Fehler 84). Warte ein paar Minuten.")
		_: return tr("Hochladen fehlgeschlagen (Fehler %d).") % result












func _ws_meldung(result: int, art: String) -> String:
	match art:
		"timeout":
			return tr("Steam erreicht den Upload-Server nicht. Schalte zapret, GoodbyeDPI oder dein VPN aus, oder nimm einen Handy-Hotspot.")
		"banned":
			return _ws_fehlertext(17)
	return _ws_fehlertext(result)












const WS_PROTOKOLL_ENDE: = 256 * 1024


const WS_GRUND_WARTEN_MS: = 2000
const WS_GRUND_TAKT: = 0.25

var _ws_protokoll: = ""

var _ws_steampfad: = ""
var _ws_steampfad_gefragt: = false




func _ws_grund_melden(result: int, item_id: int) -> void :
	_ws_sucht_grund = true
	var grund: = {"art": "", "zeile": ""}
	var pfad: = ""
	var ab_byte: = _ws_start_byte
	if item_id > 0:
		pfad = _ws_start_pfad
		if pfad == "":

			pfad = ws_protokoll_pfad()
			ab_byte = 0
	if pfad != "":
		var bis: = Time.get_ticks_msec() + WS_GRUND_WARTEN_MS
		while true:
			grund = ws_protokoll_grund(ws_protokoll_ende(pfad, WS_PROTOKOLL_ENDE, ab_byte), APP_ID, item_id)
			if String(grund.art) != "" or Time.get_ticks_msec() >= bis:
				break
			await get_tree().create_timer(WS_GRUND_TAKT).timeout


		if String(grund.zeile) != "":
			print("[Workshop] Steam-Protokoll: " + String(grund.zeile))
		else:
			print("[Workshop] Steam-Protokoll: nichts zu Item %d" % item_id)
	else:
		print("[Workshop] Steam-Protokoll nicht gefunden")
	var meldung: = _ws_meldung(result, String(grund.art))













	var urteil: = ""
	if result == 9 and item_id > 0 and not _ws_angelegt.has(item_id) and not (String(grund.art) in ["timeout", "banned"]):
		urteil = await _ws_eintrag_klaeren(item_id)
		meldung = ws_urteil_meldung(urteil)
	_ws_sucht_grund = false
	_ws_laeuft = false
	if urteil == "weg" or urteil == "unklar":
		workshop_eintrag_fehlt.emit(item_id, urteil == "weg")
	workshop_fertig.emit(false, meldung, item_id)



























const WS_ABFRAGE_MS: = 10000

var ws_abfrage_ms: = WS_ABFRAGE_MS





var ws_abfrage_test: Callable = Callable()


var _ws_abfragen_offen: = {}
var _ws_abfrage_handle: = 0
var _ws_abfrage_antwort = null


func _ws_eintrag_klaeren(item_id: int) -> String:
	var lokal: = ws_lokal_pruefen(String(_ws_daten.get("ordner", "")), String(_ws_daten.get("vorschau", "")))
	if lokal != "":
		print("[Workshop] Ergebnis 9 fuer Item %d: lokales Problem (%s), Steam wird nicht gefragt" % [item_id, lokal])
		return "lokal"
	workshop_fortschritt.emit(0.05, "Prüfe, ob es den Workshop-Eintrag noch gibt…")
	_ws_abfrage_antwort = null
	var gesendet: = false
	if ws_abfrage_test.is_valid():
		_ws_abfrage_antwort = ws_abfrage_test.call(item_id)
		gesendet = true
	elif active:
		gesendet = _ws_details_senden(item_id)
	if gesendet:
		var bis: = Time.get_ticks_msec() + ws_abfrage_ms
		while _ws_abfrage_antwort == null and Time.get_ticks_msec() < bis:
			await get_tree().create_timer(0.1).timeout
	_ws_abfrage_handle = 0
	var antwort: Dictionary = _ws_abfrage_antwort if _ws_abfrage_antwort is Dictionary else {}
	_ws_abfrage_antwort = null
	var urteil: = ws_eintrag_urteil(antwort, item_id)
	var d = antwort.get("details", {})
	if not (d is Dictionary):
		d = {}


	print("[Workshop] Ergebnis 9 fuer Item %d: Nachfrage %s | Abfrage %s, %s Treffer, Cache %s | Eintrag %s, Ergebnis %s | Urteil %s" % [
		item_id, "gesendet" if gesendet else "nicht moeglich", 
		str(antwort.get("ergebnis", "-")), str(antwort.get("anzahl", "-")), str(antwort.get("zwischengespeichert", "-")), 
		str(d.get("file_id", "-")), str(d.get("result", "-")), urteil])
	return urteil

func _ws_details_senden(item_id: int) -> bool:
	var h: int = Steam.createQueryUGCDetailsRequest([item_id])

	if h == 0 or h == -1:
		return false


	Steam.setAllowCachedResponse(h, 0)
	_ws_abfragen_offen[h] = true
	_ws_abfrage_handle = h
	Steam.sendQueryUGCRequest(h)
	return true



func _on_ugc_query_completed(handle = 0, result = 0, anzahl = 0, _gesamt = 0, zwischengespeichert = false, _cursor = "") -> void :
	var h: = int(handle)
	if not _ws_abfragen_offen.has(h):
		return
	_ws_abfragen_offen.erase(h)
	var details: = {}
	if int(result) == 1 and int(anzahl) > 0:
		details = Steam.getQueryUGCResult(h, 0)
	Steam.releaseQueryUGCRequest(h)
	if h != _ws_abfrage_handle:
		return
	_ws_abfrage_antwort = {"ergebnis": int(result), "anzahl": int(anzahl), 
		"details": details, "zwischengespeichert": bool(zwischengespeichert)}




static func ws_lokal_pruefen(ordner: String, vorschau: String) -> String:
	if ordner == "" or not DirAccess.dir_exists_absolute(ordner):
		return "ordner fehlt"
	if DirAccess.open(ordner) == null:
		return "ordner nicht lesbar"
	if DirAccess.get_files_at(ordner).is_empty():
		return "ordner leer"
	if vorschau != "" and FileAccess.file_exists(vorschau):
		var f: = FileAccess.open(vorschau, FileAccess.READ)
		if f == null:
			return "vorschau nicht lesbar"
		f.close()
	return ""








static func ws_eintrag_urteil(antwort: Dictionary, item_id: int) -> String:
	if antwort.is_empty() or item_id <= 0:
		return "unklar"
	if int(antwort.get("ergebnis", 0)) != 1 or bool(antwort.get("zwischengespeichert", false)):
		return "unklar"
	if int(antwort.get("anzahl", 0)) != 1:
		return "unklar"
	var d = antwort.get("details", {})
	if not (d is Dictionary) or d.is_empty():
		return "unklar"


	var id: = int(d.get("file_id", 0))
	if id != 0 and id != item_id:
		return "unklar"
	match int(d.get("result", 0)):
		1:
			return "da"
		9:
			return "weg"
	return "unklar"


func ws_urteil_meldung(urteil: String) -> String:
	match urteil:
		"weg":
			return tr("Workshop-Eintrag fehlt. Lade das Pack als neuen Eintrag hoch.")
		"lokal":
			return tr("Steam findet eine Pack-Datei nicht (Fehler 9). Exportier das Pack neu.")
		"da":
			return tr("Steam findet eine Pack-Datei nicht (Fehler 9). Versuch es nochmal, sonst exportier das Pack neu.")
	return tr("Workshop-Eintrag vielleicht gelöscht (Fehler 9). Wenn nicht, versuch es später nochmal.")













func ws_protokoll_pfad() -> String:
	if _ws_protokoll != "":
		return _ws_protokoll
	return ws_protokoll_suchen(OS.get_executable_path())



func ws_protokoll_suchen(exe_pfad: String) -> String:
	return ws_protokoll_waehlen(ws_protokoll_kandidaten(exe_pfad, ws_steampfad()))




func ws_steampfad() -> String:
	if not _ws_steampfad_gefragt:
		_ws_steampfad_gefragt = true




		var reg: = Melder.treiber_programm(OS.get_environment("SystemRoot"))
		if OS.get_name() == "Windows" and reg != "":
			var out: = []
			var code: = OS.execute(reg, PackedStringArray(["query", "HKCU\\Software\\Valve\\Steam", "/v", "SteamPath"]), out)
			if PackLoader.nicht_gestartet(code, out):
				PackLoader.startfehler_melden(reg)
			if code == 0 and not out.is_empty():
				_ws_steampfad = ws_steampfad_lesen(String(out[0]))
	return _ws_steampfad







static func ws_protokoll_kandidaten(exe_pfad: String, steam_pfad: = "") -> PackedStringArray:
	var raus: = PackedStringArray()
	var exe: = exe_pfad.replace("\\", "/")
	var stelle: = exe.to_lower().find("/steamapps/common/")
	if stelle > 0:
		raus.append(exe.substr(0, stelle) + "/logs/workshop_log.txt")
	var steam: = steam_pfad.strip_edges().replace("\\", "/")
	while steam.ends_with("/"):
		steam = steam.left(-1)
	if steam != "":
		var aus_reg: = steam + "/logs/workshop_log.txt"

		var schon_da: = false
		for k: String in raus:
			if k.to_lower() == aus_reg.to_lower():
				schon_da = true
		if not schon_da:
			raus.append(aus_reg)
	return raus





static func ws_protokoll_waehlen(kandidaten: PackedStringArray) -> String:
	var bester: = ""
	var beste_zeit: = -1
	for k: String in kandidaten:
		if not FileAccess.file_exists(k):
			continue
		var zeit: = int(FileAccess.get_modified_time(k))
		if zeit > beste_zeit:
			bester = k
			beste_zeit = zeit
	return bester



static func ws_steampfad_lesen(reg_ausgabe: String) -> String:
	var muster: = RegEx.create_from_string("^SteamPath\\s+REG_(?:EXPAND_)?SZ\\s+(.+)$")
	for zeile: String in reg_ausgabe.split("\n"):
		var m: = muster.search(zeile.strip_edges())
		if m != null:
			return m.get_string(1).strip_edges()
	return ""


static func ws_protokoll_laenge(pfad: String) -> int:
	if pfad == "" or not FileAccess.file_exists(pfad):
		return -1
	var f: = FileAccess.open(pfad, FileAccess.READ)
	if f == null:
		return -1
	var laenge: = f.get_length()
	f.close()
	return laenge







static func ws_protokoll_ende(pfad: String, max_bytes: int, ab_byte: = -1) -> String:
	if pfad == "" or not FileAccess.file_exists(pfad):
		return ""
	var f: = FileAccess.open(pfad, FileAccess.READ)
	if f == null:
		return ""
	var laenge: = f.get_length()
	var ab: = maxi(0, laenge - max_bytes)
	if ab_byte > ab and ab_byte <= laenge:
		ab = ab_byte
	var angeschnitten: = false
	if ab > 0:
		f.seek(ab - 1)
		angeschnitten = f.get_8() != 10
	f.seek(ab)
	var roh: = f.get_buffer(laenge - ab)
	f.close()
	if angeschnitten:
		var umbruch: = roh.find(10)
		if umbruch < 0:
			return ""
		roh = roh.slice(umbruch + 1)
	return roh.get_string_from_utf8()










static func ws_protokoll_grund(text: String, app_id: int, item_id: int) -> Dictionary:
	var ergebnis: = {"art": "", "zeile": ""}
	if text == "" or item_id <= 0:
		return ergebnis
	var app_marke: = "[AppID %d] " % app_id
	var id_text: = str(item_id)
	var re_zeit: = RegEx.create_from_string("^\\[\\d{4}-\\d{2}-\\d{2} \\d{2}:\\d{2}:\\d{2}\\]\\s*")
	var re_start: = RegEx.create_from_string("^Upload starting for workshop item (\\d+)\\b")
	var re_fehl: = RegEx.create_from_string("^Upload workshop item (\\d+) failed \\((.*)\\)$")
	var re_ende: = RegEx.create_from_string("^Upload finished for workshop item (\\d+) : (.+)$")
	for roh: String in text.split("\n"):

		if not roh.contains(id_text) or not roh.contains(app_marke):
			continue
		var zeile: = roh.strip_edges()
		var m_zeit: = re_zeit.search(zeile)
		if m_zeit != null:
			zeile = zeile.substr(m_zeit.get_end())

		if not zeile.begins_with(app_marke):
			continue
		var rest: = zeile.substr(app_marke.length())
		var m: = re_start.search(rest)
		if m != null and m.get_string(1) == id_text:
			ergebnis = {"art": "", "zeile": ""}
			continue
		m = re_fehl.search(rest)
		if m != null and m.get_string(1) == id_text:
			var art: = "timeout" if m.get_string(2).to_lower().contains("timeout") else "fehler"
			ergebnis = {"art": art, "zeile": zeile.left(300)}
			continue
		m = re_ende.search(rest)
		if m != null and m.get_string(1) == id_text:
			var wert: = m.get_string(2).strip_edges().to_lower()
			var art: = "fehler"
			if wert == "ok":
				art = "ok"
			elif wert == "banned":
				art = "banned"
			elif wert.contains("timeout"):
				art = "timeout"
			ergebnis = {"art": art, "zeile": zeile.left(300)}
	return ergebnis


func _ws_fortschritt_pruefen() -> void :
	if not _ws_laeuft or _ws_handle == 0:
		return
	var p: Dictionary = Steam.getItemUpdateProgress(_ws_handle)
	var status: = int(p.get("status", 0))
	var fertig: = float(p.get("processed", 0))
	var gesamt: = maxf(float(p.get("total", 0)), 1.0)
	var text: = "Wird hochgeladen…"
	match status:
		1: text = "Wird vorbereitet…"
		2: text = "Dateien werden gepackt…"
		3: text = "Pack wird hochgeladen…"
		4: text = "Vorschaubild wird hochgeladen…"
		5: text = "Wird veröffentlicht…"



	var anteil: = 0.1 + 0.8 * clampf(fertig / gesamt, 0.0, 1.0)
	if status != _ws_letzter_status:
		_ws_letzter_status = status
		print("[Workshop] Schritt %d (%s), %d von %d Bytes" % [status, text, fertig, gesamt])
	workshop_fortschritt.emit(anteil, text)









var _ws_takt: = 0.0
var _ws_neue_titel: Array = []












const WS_RUHE_MS: = 2000

var _ws_stand: Dictionary = {}
var _ws_stand_seit: = 0




func ws_neuaufbau_faellig(jetzt: Dictionary, vorher: Dictionary, stand_seit_ms: int, jetzt_ms: int) -> bool:
	if jetzt == vorher:
		return false
	return jetzt_ms - stand_seit_ms >= WS_RUHE_MS

func _workshop_takt(dt: float) -> void :
	if not active:
		return
	_ws_takt -= dt
	if _ws_takt > 0.0:
		return
	_ws_takt = 0.5
	var vorher: Dictionary = PackLoader.workshop_dirs
	var jetzt: = workshop_packs()


	if jetzt != _ws_stand:
		_ws_stand = jetzt
		_ws_stand_seit = Time.get_ticks_msec()
	if not ws_neuaufbau_faellig(jetzt, vorher, _ws_stand_seit, Time.get_ticks_msec()):
		return
	_workshop_neuaufbau(jetzt, vorher)



func _workshop_neuaufbau(jetzt: Dictionary, vorher: Dictionary) -> void :
	print("[Workshop] %d Pack(s) fertig, Liste wird einmal neu aufgebaut" % jetzt.size())


	var neu_ids: Array = []
	for id in jetzt:
		if not vorher.has(id):
			neu_ids.append(id)



	PackLoader.workshop_auffrischen(jetzt)
	_ws_neue_titel = []
	for id in neu_ids:
		var pack: Dictionary = PackLoader.get_pack(String(id))
		if not pack.is_empty():
			_ws_neue_titel.append(String(pack.title))
	workshop_changed.emit()


func workshop_neue_titel() -> Array:
	return _ws_neue_titel



const WS_GEDULD_MS: = 90000


var _ws_seit: = {}




var ws_abos_quelle: Callable = Callable()
var ws_info_quelle: Callable = Callable()

func workshop_ladend() -> Array:
	var out: Array = []
	if not active and not ws_abos_quelle.is_valid():
		return out
	var jetzt_ms: = Time.get_ticks_msec()
	var gesehen: = {}
	var abos: Array = ws_abos_quelle.call() if ws_abos_quelle.is_valid() else Array(Steam.getSubscribedItems(false))
	for file_id in abos:
		var id: = int(file_id)
		var zustand: int = _ws_zustand(id)
		var fertig: bool = zustand & WS_INSTALLIERT != 0 and zustand & WS_VERALTET == 0
		if fertig:
			continue




		if zustand & (WS_ABONNIERT | WS_LAEDT | WS_WARTET | WS_VERALTET) == 0:
			continue
		gesehen[id] = true

		if not _ws_erstmals.has(id):
			_ws_erstmals[id] = jetzt_ms
		var anteil: = 0.0
		var info: Dictionary = ws_info_quelle.call(id) if ws_info_quelle.is_valid() else Steam.getItemDownloadInfo(id)

		var geladen: = float(info.get("downloaded", info.get("bytes_downloaded", 0)))
		var gesamt: = float(info.get("total", info.get("bytes_total", 0)))
		if gesamt > 0.0:
			anteil = clampf(geladen / gesamt, 0.0, 1.0)
		if gesamt > 0.0 or downloads_angehalten:






			_ws_seit[id] = jetzt_ms
		else:


			if not _ws_seit.has(id):
				_ws_seit[id] = jetzt_ms
			if jetzt_ms - int(_ws_seit[id]) > WS_GEDULD_MS:
				continue
		out.append({"id": id, "anteil": anteil})
	for id in _ws_seit.keys():
		if not gesehen.has(id):
			_ws_seit.erase(id)
	for id in _ws_erstmals.keys():
		if not gesehen.has(id):
			_ws_erstmals.erase(id)
	return out





var _avatare: = {}
var _avatar_laeuft: = {}


func eigene_id() -> int:
	return int(Steam.getSteamID()) if active else 0







const TEXTFILTER_KONTEXT_CHAT: = 2

const TEXTFILTER_KONTEXT_NAME: = 3


const BEZIEHUNG_BLOCKIERT: = [1, 5, 6]

var chat_filter_bereit: = false


var chat_filter_ersatz: Callable = Callable()

var beziehung_ersatz: Callable = Callable()

func _chat_filter_vorbereiten() -> void :
	if not active:
		return
	var t: = Melder.messpunkt_start("Steam: Textfilter vorbereiten", "start")
	chat_filter_bereit = bool(Steam.initFilterText())
	Melder.messpunkt_ende("Steam: Textfilter vorbereiten", "start", t)
	print("[Steam] Textfilter fuer den Chat %s" % ("bereit" if chat_filter_bereit else "nicht verfuegbar, Chat ungefiltert"))



func chat_filtern(text: String, absender_sid: int) -> String:
	if chat_filter_ersatz.is_valid():
		return String(chat_filter_ersatz.call(TEXTFILTER_KONTEXT_CHAT, absender_sid, text))
	if not active or not chat_filter_bereit or text == "":
		return text
	var roh: = String(Steam.filterText(Steam.TEXT_FILTERING_CONTEXT_CHAT, maxi(absender_sid, 0), text))
	if roh == "":
		return text
	return filter_ergebnis_lesen(roh)




func name_filtern(pname: String, sid: int) -> String:
	if chat_filter_ersatz.is_valid():
		return String(chat_filter_ersatz.call(TEXTFILTER_KONTEXT_NAME, sid, pname))
	if not active or not chat_filter_bereit or pname == "":
		return pname
	var roh: = String(Steam.filterText(Steam.TEXT_FILTERING_CONTEXT_NAME, maxi(sid, 0), pname))
	if roh == "":
		return pname
	return filter_ergebnis_lesen(roh)








static func filter_ergebnis_lesen(roh: String) -> String:
	var b: = PackedByteArray()
	for i in roh.length():
		var c: = roh.unicode_at(i)
		if c > 255:
			return roh
		b.append(c)
	for weg in mini(4, b.size()):
		var teil: = b.slice(0, b.size() - weg)
		if Net.utf8_gueltig(teil):
			return teil.get_string_from_utf8()
	return roh


func chat_blockiert(steam_id: int) -> bool:
	if steam_id <= 0:
		return false
	if beziehung_ersatz.is_valid():
		return int(beziehung_ersatz.call(steam_id)) in BEZIEHUNG_BLOCKIERT
	if not active:
		return false
	return int(Steam.getFriendRelationship(steam_id)) in BEZIEHUNG_BLOCKIERT






signal beziehung_pruefen(steam_id: int)


const BEZIEHUNG_FREUND: = 3
const BEZIEHUNG_ANFRAGE_OFFEN: = 4

const PERSONA_BEZIEHUNG: = 512

var overlay_ersatz: Callable = Callable()


var freund_ersatz: Callable = Callable()






func freund_stand(steam_id: int) -> String:
	if steam_id <= 0 or (active and steam_id == eigene_id()):
		return ""
	var b: = -1
	if beziehung_ersatz.is_valid():
		b = int(beziehung_ersatz.call(steam_id))
	elif active:
		b = int(Steam.getFriendRelationship(steam_id))
	else:
		return ""
	if b == BEZIEHUNG_FREUND or b in BEZIEHUNG_BLOCKIERT:
		return ""
	if b == BEZIEHUNG_ANFRAGE_OFFEN:
		return "gesendet"
	return "anfragen"





func freund_hinzufuegen(steam_id: int) -> void :
	if steam_id <= 0:
		return
	var overlay: bool
	if overlay_ersatz.is_valid():
		overlay = bool(overlay_ersatz.call())
	else:
		overlay = active and bool(Steam.isOverlayEnabled())
	var aufruf: Array = ["overlay", "friendadd", steam_id] if overlay else ["url", "steam://friends/add/%d" % steam_id]
	print("[Steam] Freundschaftsanfrage %s" % ("im Overlay" if overlay else "ueber den Steam-Client"))
	if freund_ersatz.is_valid():
		freund_ersatz.call(aufruf)
		return
	if not active:
		return

	match String(aufruf[0]):
		"overlay":
			Steam.activateGameOverlayToUser(String(aufruf[1]), int(aufruf[2]))
		"url":
			OS.shell_open(String(aufruf[1]))



func _on_persona_state_change(sid = 0, flags = 0, _rest = null) -> void :
	if int(flags) & PERSONA_BEZIEHUNG:
		beziehung_pruefen.emit(int(sid))



func avatar(steam_id: int) -> Texture2D:
	if steam_id <= 0 or not active:
		return null
	if _avatare.has(steam_id):
		return _avatare[steam_id]
	if not _avatar_laeuft.has(steam_id):
		_avatar_laeuft[steam_id] = true


		Steam.getPlayerAvatar(2, steam_id)
	return null

func _on_avatar_loaded(avatar_id: int, size: int, data) -> void :
	_avatar_laeuft.erase(avatar_id)
	if size <= 0:
		return
	var roh: = PackedByteArray(data)
	if roh.size() < size * size * 4:
		return
	var img: = Image.create_from_data(size, size, false, Image.FORMAT_RGBA8, roh)
	_avatare[avatar_id] = ImageTexture.create_from_image(_rund_schneiden(img))
	avatar_bereit.emit(avatar_id)



func _rund_schneiden(img: Image) -> Image:
	var w: = img.get_width()
	var h: = img.get_height()
	var mitte: = Vector2(w, h) * 0.5
	var r: float = minf(w, h) * 0.5
	for y in h:
		for x in w:
			var d: = Vector2(x + 0.5, y + 0.5).distance_to(mitte)
			if d <= r - 1.0:
				continue
			var c: = img.get_pixel(x, y)

			c.a *= clampf(r - d, 0.0, 1.0)
			img.set_pixel(x, y, c)
	return img


















func _tune_network() -> bool:
	var ok: = _netzwert_setzen(Steam.NETWORKING_CONFIG_SEND_BUFFER_SIZE, 8 * 1024 * 1024)
	ok = _netzwert_setzen(Steam.NETWORKING_CONFIG_RECV_BUFFER_SIZE, 8 * 1024 * 1024) and ok
	ok = _netzwert_setzen(Steam.NETWORKING_CONFIG_RECV_BUFFER_MESSAGES, 4096) and ok
	ok = _netzwert_setzen(Steam.NETWORKING_CONFIG_SEND_RATE_MIN, SENDE_RATE_MIN) and ok
	ok = _netzwert_setzen(Steam.NETWORKING_CONFIG_SEND_RATE_MAX, SENDE_RATE_MAX) and ok
	print("[Steam] Netzwerk-Tuning %s" % ("aktiv (8MB Puffer, 512 KB/s je Verbindung)" if ok else "FEHLGESCHLAGEN, bleibe bei kleinen Chunks"))
	_timeout_setzen()
	return ok


























const TIMEOUT_VERBUNDEN_MS: = 30000

const TIMEOUT_STEAM_MS: = 10000

var timeout_verbunden_ms: = TIMEOUT_STEAM_MS




func _timeout_setzen() -> bool:
	var t_ok: = _netzwert_setzen(Steam.NETWORKING_CONFIG_TIMEOUT_CONNECTED, TIMEOUT_VERBUNDEN_MS)
	timeout_verbunden_ms = TIMEOUT_VERBUNDEN_MS if t_ok else TIMEOUT_STEAM_MS
	print("[Steam] Timeout stehender Verbindungen: %s" % (
		"%d s" % (TIMEOUT_VERBUNDEN_MS / 1000) if t_ok
		else "FEHLGESCHLAGEN, Steam bleibt bei %d s" % (TIMEOUT_STEAM_MS / 1000)))
	return t_ok




var netz_setzer: Callable = Callable()

func _netzwert_setzen(wert: Steam.NetworkingConfigValue, zahl: int) -> bool:
	if netz_setzer.is_valid():
		return bool(netz_setzer.call(int(wert), zahl))
	return Steam.setGlobalConfigValueInt32(wert, zahl)













const SENDE_RATE_MIN: = 512 * 1024
const SENDE_RATE_MAX: = 20 * 1024 * 1024
const SENDE_RATE_VOLL_BIS: = 7
const SENDE_RATE_UNTEN: = 256 * 1024


static func sende_rate(verbindungen: int) -> Vector2i:
	if verbindungen <= SENDE_RATE_VOLL_BIS:
		return Vector2i(SENDE_RATE_MIN, SENDE_RATE_MAX)
	var r: = maxi(SENDE_RATE_UNTEN, SENDE_RATE_VOLL_BIS * SENDE_RATE_MIN / verbindungen)
	return Vector2i(r, r)



var verbindung_setzer: Callable = Callable()


var _rate_je_verbindung: = {}

var _rate_gemeldet: = Vector2i.ZERO






func sende_rate_pflegen(ist_host: bool) -> Array:
	var gesetzt: = []
	var stehen: = []
	for h in _p2p.keys():
		if int(_p2p[h]) == 3:
			stehen.append(int(h))
	for h in _rate_je_verbindung.keys():
		if not stehen.has(int(h)):
			_rate_je_verbindung.erase(h)
	if not ist_host:
		return gesetzt
	var soll: = sende_rate(stehen.size())
	var voll: = Vector2i(SENDE_RATE_MIN, SENDE_RATE_MAX)
	for h in stehen:
		var ist: Vector2i = _rate_je_verbindung.get(h, voll)
		if ist == soll:
			continue


		var ok: = true
		if soll.y < ist.y:
			ok = _verbindungswert_setzen(h, Steam.NETWORKING_CONFIG_SEND_RATE_MAX, soll.y) and ok
			ok = _verbindungswert_setzen(h, Steam.NETWORKING_CONFIG_SEND_RATE_MIN, soll.x) and ok
		else:
			ok = _verbindungswert_setzen(h, Steam.NETWORKING_CONFIG_SEND_RATE_MIN, soll.x) and ok
			ok = _verbindungswert_setzen(h, Steam.NETWORKING_CONFIG_SEND_RATE_MAX, soll.y) and ok
		_rate_je_verbindung[h] = soll
		gesetzt.append(h)
		if not ok:
			print("[Steam] Senderate fuer Verbindung %d nicht gesetzt" % h)
	if not gesetzt.is_empty() and soll != _rate_gemeldet:
		_rate_gemeldet = soll
		print("[Steam] Senderate je Verbindung: %d KB/s bis %d KB/s bei %d Verbindungen" % [
			soll.x / 1024, soll.y / 1024, stehen.size()])
	return gesetzt

func _verbindungswert_setzen(handle: int, wert: Steam.NetworkingConfigValue, zahl: int) -> bool:
	if verbindung_setzer.is_valid():
		return bool(verbindung_setzer.call(handle, int(wert), zahl))
	if not active:
		return false
	return Steam.setConnectionConfigValueInt32(handle, wert, zahl)

func _process(dt: float) -> void :



	Melder.bildabschnitt(Melder.Bildabschnitt.STEAM)
	_ws_fortschritt_pruefen()
	_workshop_takt(dt)
	if active:
		Steam.run_callbacks()
		_party_pflegen(dt)


	_offen_pflegen(dt)

	_lobby_wache(dt)

	_profil_pflegen(dt)

	_streamer_pflegen(dt)
	_messung_takt(dt)


	Net.abgang_takt(dt)
	_downloads_takt(dt)
	Melder.bildabschnitt(Melder.Bildabschnitt.PROZESS)


func player_name() -> String:
	if active and persona != "":
		return persona.substr(0, 16)
	var n: = String(Settings.data.player_name)
	return n if n != "" else "Spieler"






func create_lobby(oeffentlich_start: = false) -> void :


	if (active or mm != null) and lobby_id == 0:
		_oeffentlich_vorgemerkt = oeffentlich_start












		var privat: = not (oeffentlich_start and offen_erlaubt())
		var typ: = lobby_typ_fuer(privat, streamer_sperre())
		_typ_vorgemerkt = typ
		print("[Steam] Lobby wird erstellt, Typ %s (%s) | %s" % [lobby_typ_name(typ), 
			lobby_typ_grund(privat, streamer_an(), streamer_gewaehlt()), Melder.uhr()])
		var t: = Melder.messpunkt_start("Steam: createLobby", "hosten")
		_mm().createLobby(typ, Net.MAX_PLAYERS)
		Melder.messpunkt_ende("Steam: createLobby", "hosten", t)











































static func lobby_typ_fuer(privat: bool, sperre: bool) -> int:
	if privat and sperre:
		return Steam.LOBBY_TYPE_INVISIBLE
	return Steam.LOBBY_TYPE_PUBLIC







static func streamer_sperre_fuer(modus: bool, gewaehlt: bool) -> bool:
	return modus and gewaehlt


static func lobby_typ_name(typ: int) -> String:
	match typ:
		Steam.LOBBY_TYPE_PRIVATE:
			return "PRIVATE"
		Steam.LOBBY_TYPE_FRIENDS_ONLY:
			return "FRIENDS_ONLY"
		Steam.LOBBY_TYPE_PUBLIC:
			return "PUBLIC"
		Steam.LOBBY_TYPE_INVISIBLE:
			return "INVISIBLE"
	return "Typ %d" % typ




static func lobby_typ_grund(privat: bool, streamer: bool, gewaehlt: bool, gast: = false) -> String:
	return "%s, Streamer-Modus %s%s" % ["geschlossen" if privat else "oeffentlich", 
		("an" if gewaehlt else "an (Vorgabe)") if streamer else "aus", ", bei einem Gast an" if gast else ""]







const STREAMER_SCHLUESSEL: = "dstreamer"
var _streamer_pflege_t: = 0.0

var _streamer_geschrieben: = ""




func _streamer_pflegen(dt: float) -> void :
	if not (active or mm != null) or lobby_id == 0 or lobby_id == _party_lobby or not Net.connected:
		if lobby_id == 0:
			_streamer_geschrieben = ""
		return
	_streamer_pflege_t -= dt
	if _streamer_pflege_t > 0.0:
		return
	_streamer_pflege_t = 1.0
	var wert: = "1" if streamer_sperre() else "0"
	var merker: = "%d:%s" % [lobby_id, wert]
	if merker == _streamer_geschrieben:
		return
	_mm().setLobbyMemberData(lobby_id, STREAMER_SCHLUESSEL, wert)
	_streamer_geschrieben = merker
	print("[Steam] Streamer-Sperre %s in den Mitgliedsdaten (Modus %s)" % ["an" if wert == "1" else "aus", 
		("an" if streamer_gewaehlt() else "an (Vorgabe)") if streamer_an() else "aus"])


func _gast_streamer() -> bool:
	var m: = _mm()
	var ich: = int(m.getSteamID())
	for i in int(m.getNumLobbyMembers(lobby_id)):
		var wer: = int(m.getLobbyMemberByIndex(lobby_id, i))
		if wer == 0 or wer == ich:
			continue
		if String(m.getLobbyMemberData(lobby_id, wer, STREAMER_SCHLUESSEL)) == "1":
			return true
	return false



func streamer_an() -> bool:
	return bool(Settings.data.get("streamer_mode", true))



func streamer_gewaehlt() -> bool:
	var v = Settings.data.get("streamer_gewaehlt", false)
	return v is bool and v


func streamer_sperre() -> bool:
	return streamer_sperre_fuer(streamer_an(), streamer_gewaehlt())



var _typ_vorgemerkt: = -1


var lobby_typ: = -1

var _typ_abgelehnt: = -1







func _typ_pflegen(privat: bool) -> void :

	var sperre: = streamer_sperre()


	var gast: = privat and not sperre and _gast_streamer()
	var soll: = lobby_typ_fuer(privat, sperre or gast)
	if soll == lobby_typ:
		return
	var grund: = lobby_typ_grund(privat, streamer_an(), streamer_gewaehlt(), gast)
	var t: = Melder.messpunkt_start("Steam: setLobbyType", "lobbytyp")
	var ok: = bool(_mm().setLobbyType(lobby_id, soll))
	Melder.messpunkt_ende("Steam: setLobbyType", "lobbytyp", t)
	if ok:
		print("[Steam] Lobbytyp jetzt %s (%s) | %s" % [lobby_typ_name(soll), grund, Melder.uhr()])
		lobby_typ = soll
		_typ_abgelehnt = -1
	elif _typ_abgelehnt != soll:
		print("[Steam] Lobbytyp %s abgelehnt (%s), nicht Besitzer? Neuer Versuch im Sekundentakt | %s" % [
			lobby_typ_name(soll), grund, Melder.uhr()])
		_typ_abgelehnt = soll
























const HOST_MERKER: = "hostm"

func _on_lobby_created(status: int, new_lobby_id: int) -> void :
	if status == 1:
		lobby_id = new_lobby_id

		var m: = _mm()
		m.setLobbyData(lobby_id, "game", "dub_together")




		m.setLobbyData(lobby_id, HOST_MERKER, "1")
		m.setLobbyData(lobby_id, "netz", Net.netz_kennung())


		_party_lobby = lobby_id
		_party_schluessel = party_schluessel_neu()
		_party_pflege_t = 0.0
		_party_pflegen(0.0)


		oeffentlich = _oeffentlich_vorgemerkt
		_offen_geschrieben = {}
		_offen_pflege_t = 0.0


		lobby_typ = _typ_vorgemerkt
		_typ_abgelehnt = -1

		_lobby_seit_ms = Time.get_ticks_msec()
		_wache_felder_leeren()
		_erstellen_nachholen = {}
		var durch_wache: = _neu_durch_wache
		if _neu_durch_wache:




			var merk: = Time.get_ticks_msec()
			lobby_neu_ms = merk
			get_tree().create_timer(lobby_neu_hinweis_ms / 1000.0).timeout.connect( func() -> void :
				if lobby_neu_ms == merk:
					lobby_neu_ms = 0
				lobby_changed.emit())
			_neu_durch_wache = false
		print("[Steam] Lobby erstellt: %d (Code %s)%s%s | %s" % [lobby_id, Net.lobby_to_code(lobby_id), 
			", oeffentlich" if oeffentlich else "", ", neu durch die Lobby-Wache" if durch_wache else "", Melder.uhr()])
	else:







		var zusatz: = ""
		if (status == 3 or _neu_durch_wache) and Net.connected and Net.is_host() and Net.steam_session and not Game.solo:
			Melder.zaehlen(Melder.ZAEHL_WACHE, "erstellen_fehl_%d" % status)
			if status == 3:
				var versuche: = int(_erstellen_nachholen.get("versuche", 0))
				_erstellen_nachholen = {"offen": _oeffentlich_vorgemerkt, "versuche": versuche, "zuletzt": Time.get_ticks_msec()}
				if versuche < ERSTELLEN_NACHHOLEN_MAX:
					zusatz = ", neuer Versuch, sobald Steam wieder verbunden ist"
				else:
					_erstellen_nachholen["aufgegeben"] = true
					zusatz = ", keine weiteren Versuche bis zur naechsten Verbindung zu Steam"
					Melder.zaehlen(Melder.ZAEHL_WACHE, "erstellen_aufgegeben")
		print("[Steam] Lobby-Erstellung fehlgeschlagen (Status %d): Invites gehen nicht, Spiel läuft trotzdem%s | %s" % [
			status, zusatz, Melder.uhr()])
		_neu_durch_wache = false
	_oeffentlich_vorgemerkt = false
	_typ_vorgemerkt = -1
	lobby_changed.emit()
















const PARTY_SCHLUESSEL: = "dparty"
const PARTY_PRIVAT: = "dprivat"

var _party_lobby: = 0
var _party_schluessel: = ""
var _party_pflege_t: = 0.0



static func party_schluessel_neu() -> String:
	return Crypto.new().generate_random_bytes(16).hex_encode()






static func party_aus(schluessel_text: String, privat_text: String) -> Dictionary:
	var gueltig: = RegEx.create_from_string("^[0-9a-f]{32}$").search(schluessel_text) != null
	return {"schluessel": schluessel_text if gueltig else "", "privat": privat_text != "0"}



func discord_party() -> Dictionary:
	if not active or lobby_id == 0:
		return party_aus("", "")



	var g: = gastgeber_lesen(lobby_id)
	var host: = String(g.host).to_int()
	if host == 0:
		host = int(g.besitzer)
	return party_aus(String(Steam.getLobbyMemberData(lobby_id, host, PARTY_SCHLUESSEL)), 
		String(Steam.getLobbyMemberData(lobby_id, host, PARTY_PRIVAT)))






func _party_pflegen(dt: float) -> void :
	if lobby_id == 0 or lobby_id != _party_lobby:
		return
	_party_pflege_t -= dt
	if _party_pflege_t > 0.0:
		return
	_party_pflege_t = 1.0
	var m: = _mm()
	var ich: int = m.getSteamID()


	var privat: = "1" if bool(Settings.data.get("streamer_mode", true)) else "0"


	if ich != 0 and String(m.getLobbyMemberData(lobby_id, ich, "host")) != str(ich):
		m.setLobbyMemberData(lobby_id, "host", str(ich))
	if String(m.getLobbyMemberData(lobby_id, ich, PARTY_SCHLUESSEL)) != _party_schluessel:
		m.setLobbyMemberData(lobby_id, PARTY_SCHLUESSEL, _party_schluessel)
	if String(m.getLobbyMemberData(lobby_id, ich, PARTY_PRIVAT)) != privat:
		m.setLobbyMemberData(lobby_id, PARTY_PRIVAT, privat)











func _mm() -> Object:
	return mm if mm != null else Engine.get_singleton("Steam")




func _pf_mm() -> Object:
	if profil_mm != null:
		return profil_mm
	return Engine.get_singleton("Steam") if active else null


func profil_ich() -> int:
	return int(profil_mm.getSteamID()) if profil_mm != null else eigene_id()




func mitglied_lesen(steam_id: int) -> String:
	var m: = _pf_mm()
	if m == null or lobby_id == 0 or steam_id <= 0:
		return ""
	return String(m.getLobbyMemberData(lobby_id, steam_id, PROFIL_SCHLUESSEL))





func _on_lobby_data_update(_ok = 0, lobby = 0, mitglied = 0, _rest = null) -> void :
	if lobby_id == 0 or int(lobby) != lobby_id or int(mitglied) == int(lobby):
		return
	mitglied_daten_geaendert.emit(int(mitglied))






func _profil_pflegen(dt: float) -> void :
	var m: = _pf_mm()
	if m == null or lobby_id == 0 or not Net.steam_session:


		if lobby_id == 0:
			_pf_lobby = 0
		return
	_pf_t -= dt
	if _pf_t > 0.0:
		return
	_pf_t = 1.0
	var wert: String = Profil.mitglied_wert()
	if lobby_id == _pf_lobby and wert == _pf_geschrieben:
		return
	m.setLobbyMemberData(lobby_id, PROFIL_SCHLUESSEL, wert)
	_pf_lobby = lobby_id
	_pf_geschrieben = wert
	print("[Steam] Profil in Mitgliedsdaten, %d Zeichen" % wert.length())







func _profil_neu_schreiben() -> void :
	_pf_lobby = 0
	_streamer_geschrieben = ""
	_pf_t = 0.0





static func offen_erlaubt_fuer(aktiv: bool, ersatz: bool, args: PackedStringArray) -> bool:
	if ersatz:
		return true
	if not aktiv:
		return false
	for a in args:
		if a.begins_with("--test-"):
			return false
	return true

func offen_erlaubt() -> bool:
	return offen_erlaubt_fuer(active, mm != null, OS.get_cmdline_user_args())



func offen_wert() -> String:
	return "t" if "--offen-testkanal" in OS.get_cmdline_user_args() else "1"







static func offen_daten(z: Dictionary) -> Dictionary:
	var d: = {}
	for k in OFFEN_SCHLUESSEL:
		d[k] = ""
	d["offen"] = "0"
	d["frei"] = "0"
	if not bool(z.get("offen", false)) or not bool(z.get("steam_session", false)) or bool(z.get("solo", false)):
		return d
	var belegt: = int(z.get("belegt", 0))
	var max_spieler: = int(z.get("max", 0))
	d["offen"] = String(z.get("wert", "1"))
	d["frei"] = "1" if Net.ablehnungs_grund(belegt, max_spieler, String(z.get("phase", ""))) == "" else "0"
	d["belegt"] = str(belegt)
	d["max"] = str(max_spieler)
	d["sprache"] = String(z.get("sprache", "")).substr(0, 8)
	d["modus"] = String(z.get("modus", "")).substr(0, 16)
	d["pack"] = Net.text_bereinigen(String(z.get("pack", "")), 40, "")
	d["name"] = Net.text_bereinigen(String(z.get("name", "")), 32, "")

	var host: = String(z.get("host", ""))
	d["host"] = host if host.is_valid_int() and host.to_int() > 0 else ""
	return d



func _offen_zustand() -> Dictionary:
	var offen: = oeffentlich and offen_erlaubt()
	var titel: = ""
	var gastgeber_name: = ""
	var host: = ""
	if offen:
		titel = String(PackLoader.get_pack(String(Game.settings.get("pack_id", ""))).get("title", ""))
		gastgeber_name = String(Net.players.get(Net.my_id(), {}).get("name", ""))
		host = str(int(_mm().getSteamID()))
	return {"offen": offen, "steam_session": Net.steam_session, "solo": Game.solo, 

		"belegt": Net.players.size(), "max": Net.lobby_grenze(), "phase": String(Game.phase), 


		"sprache": String(Settings.data.get("language", "")), 
		"modus": "szenario" if Game.ist_szenario() else String(Game.settings.get("mode", "")), 
		"wert": offen_wert(), "pack": titel, "name": gastgeber_name, "host": host}





func _offen_pflegen(dt: float) -> void :
	if not (active or mm != null) or lobby_id == 0 or lobby_id != _party_lobby:
		return
	_offen_pflege_t -= dt
	if _offen_pflege_t > 0.0:
		return
	_offen_pflege_t = 1.0
	if not Net.connected or not Net.is_host():
		return
	var z: = _offen_zustand()
	var daten: = offen_daten(z)
	var m: = _mm()
	for k in OFFEN_SCHLUESSEL:
		var wert: = String(daten[k])
		if String(_offen_geschrieben.get(k, "")) == wert:
			continue
		if k == "offen":
			print("[Steam] Lobby %s" % ("jetzt oeffentlich (%s)" % wert if wert != "0" else "geschlossen"))
		m.setLobbyData(lobby_id, k, wert)
		_offen_geschrieben[k] = wert

	_typ_pflegen( not bool(z.get("offen", false)))



func oeffentlich_setzen(an: bool) -> void :
	oeffentlich = an
	_offen_pflege_t = 0.0
	Melder.schritt("Lobby: oeffentlich %s" % ("an" if an else "aus"))









func offene_lobbys_suchen() -> void :
	_suche_nr += 1
	var nr: = _suche_nr
	if not offen_erlaubt():
		_suche_offen = false
		lobby_liste.emit.call_deferred([], "steam")
		return
	_suche_offen = true
	var m: = _mm()
	m.addRequestLobbyListStringFilter("game", "dub_together", Steam.LOBBY_COMPARISON_EQUAL)
	m.addRequestLobbyListStringFilter("offen", offen_wert(), Steam.LOBBY_COMPARISON_EQUAL)
	m.addRequestLobbyListStringFilter("frei", "1", Steam.LOBBY_COMPARISON_EQUAL)
	m.addRequestLobbyListStringFilter("netz", Net.netz_kennung(), Steam.LOBBY_COMPARISON_EQUAL)
	m.addRequestLobbyListDistanceFilter(Steam.LOBBY_DISTANCE_FILTER_WORLDWIDE)
	m.addRequestLobbyListResultCountFilter(SUCHE_MAX)
	m.requestLobbyList()
	print("[Steam] Lobbysuche %d gestartet" % nr)
	Melder.schritt("Lobbysuche gestartet (%d)" % nr)
	get_tree().create_timer(suche_frist_s).timeout.connect( func() -> void :
		if nr != _suche_nr or not _suche_offen:
			return
		_suche_offen = false
		print("[Steam] Lobbysuche %d: keine Antwort nach %.1f s" % [nr, suche_frist_s])
		lobby_liste.emit([], "steam"))


func _on_lobby_match_list(lobbies: Array) -> void :
	if not _suche_offen:
		return
	_suche_offen = false
	var m: = _mm()
	var eigene_netz: = Net.netz_kennung()
	var wert: = offen_wert()
	var liste: = []
	for roh in lobbies:
		var id: = int(roh)
		var d: = {}
		for k in LISTE_SCHLUESSEL:
			d[k] = String(m.getLobbyData(id, k))
		var e: = lobby_eintrag(id, d, eigene_netz, lobby_id, wert)
		if e.is_empty():
			continue

		if Net.ist_gesperrt(String(e.host).to_int()):
			continue
		liste.append(e)
	liste = lobbys_ordnen(liste, String(Settings.data.get("language", "")))
	print("[Steam] Lobbysuche %d: %d Treffer, %d gezeigt" % [_suche_nr, lobbies.size(), liste.size()])
	Melder.schritt("Lobbysuche: %d Treffer, %d gezeigt" % [lobbies.size(), liste.size()])
	lobby_liste.emit(liste, "")






static func lobby_eintrag(id: int, d: Dictionary, eigene_netz: String, eigene_lobby: int, wert: String) -> Dictionary:
	if id == 0 or id == eigene_lobby:
		return {}
	if String(d.get("game", "")) != "dub_together" or String(d.get("offen", "")) != wert\
	or String(d.get("frei", "")) != "1" or String(d.get("netz", "")) != eigene_netz:
		return {}
	var b: = String(d.get("belegt", ""))
	var mx: = String(d.get("max", ""))
	if not b.is_valid_int() or not mx.is_valid_int():
		return {}
	var belegt: = b.to_int()
	var max_spieler: = mx.to_int()
	if max_spieler < 2 or max_spieler > 16 or belegt < 1 or belegt >= max_spieler:
		return {}
	var host: = String(d.get("host", ""))
	return {"id": id, "host": host if host.is_valid_int() else "", "belegt": belegt, "max": max_spieler, 
		"sprache": Net.text_bereinigen(String(d.get("sprache", "")), 8, ""), 
		"modus": Net.text_bereinigen(String(d.get("modus", "")), 16, ""), 
		"pack": Net.text_bereinigen(String(d.get("pack", "")), 40, ""), 
		"name": Net.text_bereinigen(String(d.get("name", "")), 32, "")}




static func lobbys_ordnen(liste: Array, sprache: String) -> Array:
	var eigene: = []
	var andere: = []
	for e in liste:
		if String(e.get("sprache", "")) == sprache:
			eigene.append(e)
		else:
			andere.append(e)
	return eigene + andere

var _fallback_ip: = ""

const LOBBY_VOLL: = 4

const LOBBY_GIBTS_NICHT: = 2




const BEITRITT_SPERRE_MS: = 15000
var _joining_seit_ms: = 0





func beitritt_moeglich() -> bool:
	return active or (beitritt_test and mm != null)




func beitritt_erlaubt(id: int) -> bool:
	if id == 0:
		return false


	if _joining and Time.get_ticks_msec() - _joining_seit_ms < BEITRITT_SPERRE_MS:
		return false


	if id == lobby_id and Net.connected:
		return false
	return true



var beitritt_test: = false



func join_lobby(id: int, fallback_ip: = "", aus_liste: = false) -> void :
	if not beitritt_moeglich() or id == 0:
		return
	if not beitritt_erlaubt(id):
		var grund: = "ein Beitritt laeuft seit %d ms" % (Time.get_ticks_msec() - _joining_seit_ms) if _joining\
		else "schon in dieser Lobby, Verbindung offen"
		print("[Steam] Beitritt zu %d uebersprungen (%s) | %s" % [id, grund, Melder.uhr()])
		if fallback_ip != "":
			Melder.zaehlen(Melder.ZAEHL_CODE, "uebersprungen")
		return




	print("[Steam] Trete Lobby %d bei… | %s | %s" % [id, beitritt_quelle(fallback_ip != "", aus_liste), Melder.uhr()])
	if fallback_ip != "":
		Melder.zaehlen(Melder.ZAEHL_CODE, "versucht")


	_wache_zuruecksetzen()


	Net.wieder_beitritt_beginnt(id)
	_joining = true
	_joining_seit_ms = Time.get_ticks_msec()
	_join_ziel = id

	if _join_abgebrochen == id:
		_join_abgebrochen = 0
	_fallback_ip = fallback_ip
	_join_aus_liste = aus_liste
	var t: = Melder.messpunkt_start("Steam: joinLobby", "beitritt%s" % (", mit Code" if fallback_ip != "" else ""))
	_mm().joinLobby(id)
	Melder.messpunkt_ende("Steam: joinLobby", "beitritt", t)



var _join_ziel: = 0
var _join_abgebrochen: = 0




static func beitritt_quelle(per_code: bool, aus_liste: bool) -> String:
	if aus_liste:
		return "Liste"
	return "Code" if per_code else "Einladung"





static func code_fehl_zeile(response: int) -> String:
	return "[Steam] Lobby-Beitritt mit Code fehlgeschlagen (Code %d), kein ENet-Versuch: Adresse aus dem Code liegt nicht im LAN | %s" % [
		response, Melder.uhr()]





















static func lobby_urteil(host_text: String, besitzer: int, netz_text: String, eigene_netz: String, _merker: = "") -> String:
	if host_text != "" and int(host_text) != besitzer:
		return "host_weg"
	if netz_text != "" and netz_text != eigene_netz:
		return "version"
	return ""











func gastgeber_lesen(id: int) -> Dictionary:
	var m: = _mm()
	var besitzer: = int(m.getLobbyOwner(id))
	var host: = String(m.getLobbyMemberData(id, besitzer, "host"))
	var quelle: = "Mitgliedsdaten" if host != "" else ""
	if host == "":
		host = String(m.getLobbyData(id, "host"))
		if host != "":
			quelle = "HOST_WEG" if host == HOST_WEG else "Lobbydaten"
	return {"besitzer": besitzer, "host": host, "merker": String(m.getLobbyData(id, HOST_MERKER)), "quelle": quelle}









func lobby_lage_text(id: int) -> String:
	if not (active or mm != null):
		return "Lobby: ohne Steam"
	var m: = _mm()
	var g: = gastgeber_lesen(id)
	var besitzer: = int(g.besitzer)
	var host: = String(g.host)
	var wer: = "keiner"
	if besitzer != 0:
		if besitzer == int(m.getSteamID()):
			wer = "ich"
		elif host == "":
			wer = "ohne Angabe"
		elif host.to_int() == besitzer:
			wer = "Host"
		else:
			wer = "nicht Host"
	return "Lobby: Besitzer %s, Host-Daten %s, Merker '%s', Mitglieder %d" % [wer, 
		String(g.quelle) if String(g.quelle) != "" else "leer", String(g.merker), int(m.getNumLobbyMembers(id))]





static func liste_noch_offen(offen_text: String, wert: String) -> bool:
	return offen_text == wert

func _on_lobby_joined(joined_id: int, _perms: int, _locked: bool, response: int) -> void :


	Melder.schritt("Steam: Antwort auf Lobby-Beitritt (Code %d, %s)" % [response, 
		"Beitritt laeuft" if _joining else "kein Beitritt offen"])


	if _wache_antwort_abfangen(joined_id, response):
		return

	if _wache_gast_rein_antwort(joined_id, response):
		return
	var vorher: = lobby_id
	if joined_id != 0 and joined_id == _join_abgebrochen:





		_join_abgebrochen = 0
		if response == 1:
			print("[Steam] Beitritt zu %d kam erst nach dem Abbruch an, verlasse die Lobby wieder" % joined_id)
			if active:
				_lobby_verlassen(joined_id, "zu_spaet")
		return
	if _joining and joined_id != _join_ziel:



		if response == 1:
			lobby_id = joined_id
		return
	lobby_id = joined_id
	if not _joining:
		return
	_joining = false
	var aus_liste: = _join_aus_liste
	_join_aus_liste = false


	var per_code: = _fallback_ip != ""
	var quelle: = beitritt_quelle(per_code, aus_liste)
	if response != 1:



		lobby_id = vorher










		if response == LOBBY_VOLL:
			print("[Steam] Lobby %d ist voll, kein Beitritt (%s) | %s" % [joined_id, quelle, Melder.uhr()])
			if per_code:
				Melder.zaehlen(Melder.ZAEHL_CODE, "voll")
			_fallback_ip = ""
			Net.verbindung_melden(Net.ablehnungs_text("voll"), false)
			return





		if aus_liste:
			print("[Steam] Lobby %d aus der Liste nicht mehr offen (Code %d) | %s" % [joined_id, response, Melder.uhr()])
			_fallback_ip = ""
			Net.verbindung_melden(LISTE_WEG_TEXT, false)
			return

		if _fallback_ip != "" and Net.adresse_im_lan(_fallback_ip):
			print("[Steam] Lobby-Beitritt fehlgeschlagen (Code %d), versuche ENet auf %s | %s" % [response, _fallback_ip, Melder.uhr()])
			Melder.zaehlen(Melder.ZAEHL_CODE, "enet")

			_vorherige_lobby_verlassen(vorher, 0)




			Net.join_game(_fallback_ip, player_name(), response)
			_fallback_ip = ""
			return





		if _fallback_ip != "":
			print(code_fehl_zeile(response))
			_fallback_ip = ""
			Melder.zaehlen(Melder.ZAEHL_CODE, "weg" if response == LOBBY_GIBTS_NICHT else "code_%d" % response)
			if response == LOBBY_GIBTS_NICHT:
				Net.verbindung_melden(CODE_WEG_TEXT, false)
				return
		else:



			print("[Steam] Lobby-Beitritt fehlgeschlagen (Code %d, %s) | %s" % [response, quelle, Melder.uhr()])
			if response == LOBBY_GIBTS_NICHT:
				Net.verbindung_melden(CODE_WEG_TEXT, false)
				return

		Net.verbindung_melden(tr(BEITRITT_CODE_TEXT) % response, false)
		return
	_fallback_ip = ""







	if aus_liste and not liste_noch_offen(String(_mm().getLobbyData(joined_id, "offen")), offen_wert()):
		print("[Steam] Lobby %d aus der Liste ist inzwischen geschlossen, kein Beitritt" % joined_id)
		if active:
			_lobby_verlassen(joined_id, "liste_zu")
		lobby_id = vorher
		Net.verbindung_melden(LISTE_WEG_TEXT, false)
		lobby_changed.emit()
		return


	var g: = gastgeber_lesen(joined_id)
	var owner: int = g.besitzer
	var host_text: = String(g.host)
	var netz_text: = String(_mm().getLobbyData(joined_id, "netz"))
	var urteil: = lobby_urteil(host_text, owner, netz_text, Net.netz_kennung(), String(g.merker))
	if urteil != "":
		print("[Steam] Lobby %d nicht verbunden: %s (Host laut Lobby '%s', Merker '%s', Besitzer %d, Netz '%s', eigenes '%s') | %s" % [
			joined_id, urteil, host_text, String(g.merker), owner, netz_text, Net.netz_kennung(), Melder.uhr()])
		if per_code:
			Melder.zaehlen(Melder.ZAEHL_CODE, urteil)
		_lobby_verlassen(joined_id, "urteil_" + urteil)
		lobby_id = vorher


		var satz: String = DiscordMgr.TEXT_VERSION
		if urteil == "host_weg":
			satz = LISTE_WEG_TEXT if aus_liste else CODE_WEG_TEXT
		Net.verbindung_melden(satz, false)
		lobby_changed.emit()
		return
	_vorherige_lobby_verlassen(vorher, joined_id)



	print("[Steam] Lobby beigetreten, verbinde mit Host %d | %s | %s" % [owner, lobby_lage_text(joined_id), Melder.uhr()])

	Net.beitritt_aus_liste = aus_liste
	Net.join_game_steam(owner, player_name())




	if aus_liste:
		Net.lobby_war_oeffentlich = true
	Net.lobby_oeffentlich_pruefen()









func _vorherige_lobby_verlassen(vorher: int, neu: int) -> void :
	if vorher == 0 or vorher == neu:
		return
	print("[Steam] Verlasse vorherige Lobby %d" % vorher)
	if vorher == _party_lobby:
		_offen_zuruecknehmen(vorher)
	if active:
		_lobby_verlassen(vorher, "wechsel")
	if lobby_id == vorher:
		lobby_id = 0






















































const LOBBY_BETRETEN: = 1
const LOBBY_VERLASSEN: = 2
const LOBBY_GETRENNT: = 4
const LOBBY_GEKICKT: = 8
const LOBBY_GEBANNT: = 16








const LOBBY_GETRENNT_STILLE_S: = 25.0









const LOBBY_VERLASSEN_STILLE_S: = 10.0




static func lobby_abgang(flags: int) -> String:
	if flags & LOBBY_BETRETEN != 0:
		return ""
	var teile: = PackedStringArray()
	if flags & LOBBY_VERLASSEN != 0:
		teile.append("verlassen")
	if flags & LOBBY_GETRENNT != 0:
		teile.append("getrennt")
	if flags & LOBBY_GEKICKT != 0:
		teile.append("gekickt")
	if flags & LOBBY_GEBANNT != 0:
		teile.append("gebannt")
	return "+".join(teile)




func _on_lobby_chat_update(lobby = 0, mitglied = 0, von = 0, flags = 0, _rest = null) -> void :
	lobby_mitglied_geaendert(int(lobby), int(mitglied), int(flags), int(von))


var eigene_id_ersatz: = 0











func lobby_mitglied_geaendert(lobby: int, mitglied: int, flags: int, von: = 0) -> bool:
	if lobby == 0 or lobby != lobby_id or mitglied == 0:
		return false
	var ich: = eigene_id_ersatz if eigene_id_ersatz != 0 else eigene_id()
	if mitglied == ich:
		return false
	var wie: = lobby_abgang(flags)
	if Net.connected and Net.steam_session and Net.is_host():
		print(lobby_ereignis_zeile(flags, wie, Net.peer_zu_steam_id(mitglied), von == 0 or von == mitglied))
	if wie == "":
		if flags & LOBBY_BETRETEN != 0:
			Net.steam_mitglied_zurueck(mitglied)
		return false
	return Net.steam_mitglied_weg(mitglied, wie)




static func lobby_ereignis_zeile(flags: int, wie: String, peer: int, selbst: bool) -> String:
	var was: = wie
	if was == "":
		was = "betreten" if flags & LOBBY_BETRETEN != 0 else "nichts"
	return "[Steam] Lobby-Ereignis: Flags %d (%s) | Peer %d | %s | %s" % [
		flags, was, peer, "selbst" if selbst else "von anderem", Melder.uhr()]




var _p2p: = {}




var _p2p_steam: = {}


var _p2p_seit: = {}
var _relay_zuletzt: = -99




func _on_p2p_status(handle = 0, info = {}, alt = -1, _rest = null) -> void :
	var d: Dictionary = info if info is Dictionary else {}
	var neu: = int(d.get("connection_state", 0))


	print(p2p_zeile(int(handle), d, int(alt)))
	p2p_ende_merken(d, int(alt))

	p2p_merken(int(handle), neu, int(d.get("identity", 0)))






func p2p_zeile(handle: int, d: Dictionary, alt: int) -> String:
	var neu: = int(d.get("connection_state", 0))
	var zeile: = "[P2P] Verbindung %d zu %s: %d -> %d | Grund %d %s | Kennung %d | %s" % [
		handle, str(d.get("identity", "?")), alt, neu, int(d.get("end_reason", 0)), 
		String(d.get("end_debug", "")), int(d.get("user_data", 0)), String(d.get("debug_description", ""))]
	if alt == 3 and (neu == 4 or neu == 5):
		zeile += " || " + messung_abbruch_text(handle, Time.get_ticks_msec())
	return zeile



func p2p_merken(handle: int, zustand: int, steam_id: = 0) -> void :
	if zustand >= 1 and zustand <= 3:
		if zustand == 3 and int(_p2p.get(handle, 0)) != 3:
			_p2p_seit[handle] = Time.get_ticks_msec()
		_p2p[handle] = zustand
		if steam_id != 0:
			_p2p_steam[handle] = steam_id
	else:
		_p2p.erase(handle)
		_p2p_steam.erase(handle)


	if zustand != 3:
		_p2p_seit.erase(handle)
		_ohne_id_geloggt.erase(handle)
		_messungen.erase(handle)
		_mess_geloggt.erase(handle)
		_mess_ein.erase(handle)



const MESS_FRISCH_MS: = 5000










func stille_s(steam_id: int, jetzt_ms: int) -> float:
	var kuerzeste: = -1.0
	for h in _p2p_steam:
		if int(_p2p_steam[h]) != steam_id or int(_p2p.get(h, 0)) != 3:
			continue
		var m: Dictionary = _messungen.get(h, {})
		if m.is_empty() or jetzt_ms - int(m.get("ms", - MESS_FRISCH_MS - 1)) > MESS_FRISCH_MS:
			return -1.0
		var seit: = int(_p2p_seit.get(h, jetzt_ms))
		var zuletzt: = maxi(int(_mess_ein.get(h, seit)), seit)
		var s: = maxf((jetzt_ms - zuletzt) / 1000.0, 0.0)
		if kuerzeste < 0.0 or s < kuerzeste:
			kuerzeste = s
	return kuerzeste

static func stille_text(s: float) -> String:
	return "Stille unbekannt" if s < 0.0 else "Eingang zuletzt vor %.1f s" % s




func p2p_steht_seit_ms(steam_id: int, jetzt_ms: int) -> int:
	var laengste: = -1
	if steam_id == 0:
		return laengste
	for h in _p2p_steam:
		if int(_p2p_steam[h]) != steam_id or int(_p2p.get(h, 0)) != 3:
			continue
		laengste = maxi(laengste, jetzt_ms - int(_p2p_seit.get(h, jetzt_ms)))
	return laengste


func p2p_handle_zu(steam_id: int) -> int:
	var erstes: = 0
	for h in _p2p_steam:
		if int(_p2p_steam[h]) != steam_id:
			continue
		if int(_p2p.get(h, 0)) == 3:
			return int(h)
		if erstes == 0:
			erstes = int(h)
	return erstes


var kennung_quelle: Callable = Callable()




func p2p_kennung(handle: int) -> int:
	if kennung_quelle.is_valid():
		return int(kennung_quelle.call(handle))
	if not active or handle == 0:
		return -1
	return int(Steam.getConnectionUserData(handle))






func zustaende_zu(steam_id: int) -> Array:
	var z: = []
	for h in _p2p_steam:
		if int(_p2p_steam[h]) == steam_id and _p2p.has(h):
			z.append(int(_p2p[h]))
	z.sort()
	return z






var _p2p_enden: = {}

func p2p_ende_merken(d: Dictionary, alt: int) -> void :
	var neu: = int(d.get("connection_state", 0))
	var kennung: = int(d.get("user_data", 0))
	if alt != 3 or not (neu == 4 or neu == 5) or kennung <= 0:
		return
	_p2p_enden[kennung] = {"grund": int(d.get("end_reason", 0)), "zustand": neu, 
		"ms": Time.get_ticks_msec()}



func p2p_ende_grund(kennung: int, max_alter_ms: = 15000) -> int:
	var e: Dictionary = _p2p_enden.get(kennung, {})
	if e.is_empty() or Time.get_ticks_msec() - int(e.ms) > max_alter_ms:
		return 0
	return int(e.grund)


func p2p_enden_vergessen() -> void :
	_p2p_enden = {}


















func p2p_entschaerfen() -> void :
	if not active:
		return
	for h in _p2p.keys():
		Steam.setConnectionUserData(int(h), 0)



func p2p_stand() -> String:
	if not active:
		return "ohne Steam"
	return "offene P2P %d, Relay %d" % [_p2p.size(), int(Steam.getRelayNetworkStatus())]























const MESS_TAKT_S: = 2.0
const MESS_LOG_S: = 10.0


const P2P_FLAG_RELAY: = 16


var mess_quelle: Callable = Callable()

var _messungen: = {}

var _mess_geloggt: = {}




var _mess_ein: = {}
var _mess_t: = 0.0
var _mess_log_t: = 0.0

func _messung_takt(dt: float) -> void :
	if not active and not mess_quelle.is_valid():
		return
	_mess_t -= dt
	if _mess_t > 0.0:
		return
	_mess_t = MESS_TAKT_S
	p2p_messen()
	_host_ohne_id_pruefen(Time.get_ticks_msec())

	sende_rate_pflegen(Net.connected and Net.steam_session and Net._peer_offen() and Net.is_host())
	_mess_log_t -= MESS_TAKT_S
	if _mess_log_t > 0.0:
		return
	_mess_log_t = MESS_LOG_S
	messung_protokollieren(Game.phase)







var _ohne_id_geloggt: = {}
const OHNE_ID_AB_MS: = 5000

func _host_ohne_id_pruefen(jetzt: int) -> void :
	if not (Net.connected and Net.steam_session and Net.is_host()):
		return
	var mp: = multiplayer.multiplayer_peer
	if mp == null or not mp.has_method("get_peer_id_for_steam_id"):
		return
	for h in _p2p.keys():
		if int(_p2p[h]) != 3 or _ohne_id_geloggt.has(h):
			continue
		var steht: = jetzt - int(_p2p_seit.get(h, jetzt))
		var sid: = int(_p2p_steam.get(h, 0))
		if steht < OHNE_ID_AB_MS or sid == 0 or int(mp.call("get_peer_id_for_steam_id", sid)) != 0:
			continue
		_ohne_id_geloggt[h] = true
		print("[P2P] Host: Verbindung %d steht seit %d ms, der Peer kennt noch keine Peer-Id dazu | Kennung %d | %s | %s" % [
			int(h), steht, p2p_kennung(int(h)), stille_text(stille_s(sid, jetzt)), Melder.uhr()])
		Melder.zaehlen(Melder.ZAEHL_BEITRITT, "host_ohne_id")


func p2p_messen() -> Array:
	var gefragt: = []
	var jetzt: = Time.get_ticks_msec()
	for h in _p2p.keys():
		if int(_p2p[h]) != 3:
			continue
		gefragt.append(int(h))
		var m: = _messung_holen(int(h))
		if m.is_empty():
			continue
		m["ms"] = jetzt
		_messungen[int(h)] = m
		if float(m.get("ein", 0.0)) > 0.0:
			_mess_ein[int(h)] = jetzt
	return gefragt





func _messung_holen(handle: int) -> Dictionary:
	if mess_quelle.is_valid():
		return Dictionary(mess_quelle.call(handle)).duplicate()
	if not active:
		return {}
	var rt: Dictionary = Steam.getConnectionRealTimeStatus(handle, 0, true)
	if int(rt.get("response", 0)) != Steam.RESULT_OK:
		return {}
	var s: Dictionary = rt.get("connection_status", {})
	var route: = "?"
	var info: Dictionary = Steam.getConnectionInfo(handle)
	if info.has("info_flags"):
		route = "SDR" if int(info.info_flags) & P2P_FLAG_RELAY != 0 else "ICE"
	return {
		"ping": int(s.get("ping", -1)), 
		"ql": float(s.get("local_quality", -1.0)), 
		"qr": float(s.get("remote_quality", -1.0)), 
		"offen": int(s.get("pending_reliable", 0)) + int(s.get("pending_unreliable", 0)), 
		"unbest": int(s.get("sent_unacknowledged_reliable", 0)), 
		"ein": float(s.get("bytes_in_per_second", 0.0)), 
		"aus": float(s.get("bytes_out_per_second", 0.0)), 
		"route": route, 
	}

static func _qualitaet_text(q: float) -> String:
	return "?" if q < 0.0 else "%.2f" % q




static func messung_text(m: Dictionary) -> String:
	return "Ping %d ms | Qualitaet lokal %s entfernt %s | ausstehend %.1f KB, unbestaetigt %.1f KB | ein %.1f KB/s, aus %.1f KB/s | Route=%s" % [
		int(m.get("ping", -1)), _qualitaet_text(float(m.get("ql", -1.0))), 
		_qualitaet_text(float(m.get("qr", -1.0))), int(m.get("offen", 0)) / 1024.0, 
		int(m.get("unbest", 0)) / 1024.0, float(m.get("ein", 0.0)) / 1024.0, 
		float(m.get("aus", 0.0)) / 1024.0, String(m.get("route", "?"))]




const PING_GRENZEN: = [80.0, 150.0, 300.0]
const PING_STUFEN: = ["a", "b", "c", "d"]
const QUALITAET_GRENZEN: = [0.5, 0.9]
const QUALITAET_STUFEN: = ["schlecht", "mittel", "gut"]



const PING_SPIEL_MS: = 20.0
const QUALITAET_SPIEL: = 0.05



const STAU_WENIG: = 64 * 1024
const STAU_VOLL: = 1024 * 1024



static func _stufe_mit_spiel(wert: float, grenzen: Array, namen: Array, vorher: String, spiel: float) -> String:
	var i: = 0
	while i < grenzen.size() and wert >= float(grenzen[i]):
		i += 1
	var alt: = namen.find(vorher)
	if alt < 0 or alt == i:
		return String(namen[i])
	var unten: = - INF if alt == 0 else float(grenzen[alt - 1]) - spiel
	var oben: = INF if alt == grenzen.size() else float(grenzen[alt]) + spiel
	if wert >= unten and wert < oben:
		return vorher
	return String(namen[i])






static func messung_stufe(m: Dictionary, vorher: = "") -> String:
	var alt: = vorher.split("|")
	if alt.size() != 4:
		alt = PackedStringArray(["", "", "", ""])
	var ping: = float(m.get("ping", -1))
	var p: = "?" if ping < 0.0 else _stufe_mit_spiel(ping, PING_GRENZEN, PING_STUFEN, alt[0], PING_SPIEL_MS)
	var q: = minf(float(m.get("ql", -1.0)), float(m.get("qr", -1.0)))
	var qs: = "?" if q < 0.0 else _stufe_mit_spiel(q, QUALITAET_GRENZEN, QUALITAET_STUFEN, alt[1], QUALITAET_SPIEL)
	var stau: = int(m.get("offen", 0)) + int(m.get("unbest", 0))
	var ss: = "leer" if stau < STAU_WENIG else ("wenig" if stau < STAU_VOLL else "voll")
	return "%s|%s|%s|%s" % [p, qs, ss, String(m.get("route", "?"))]



func messung_abbruch_text(handle: int, jetzt_ms: int) -> String:
	var m: Dictionary = _messungen.get(handle, {})
	if m.is_empty():
		return "Messung: keine"
	var text: = "Messung vor %.1f s: %s" % [(jetzt_ms - int(m.get("ms", jetzt_ms))) / 1000.0, messung_text(m)]
	if _mess_ein.has(handle):
		text += " | Eingang zuletzt vor %.1f s" % ((jetzt_ms - int(_mess_ein[handle])) / 1000.0)
	else:
		text += " | Eingang nie gemessen"
	return text



func messung_neueste_text(jetzt_ms: int) -> String:
	var bester: = -1
	var bester_ms: = -1
	for h in _messungen:
		var ms: = int(Dictionary(_messungen[h]).get("ms", 0))
		if ms > bester_ms:
			bester_ms = ms
			bester = int(h)
	return messung_abbruch_text(bester, jetzt_ms)





func messung_protokollieren(phase: String) -> Array:
	var zeilen: = []
	if phase not in Net.RUNDEN_PHASEN:
		_mess_geloggt = {}
		return zeilen
	for h in _messungen.keys():
		var m: Dictionary = _messungen[h]
		var vorher: = String(_mess_geloggt.get(h, ""))
		var stufe: = messung_stufe(m, vorher)
		if vorher == stufe:
			continue
		_mess_geloggt[h] = stufe
		var z: = "[P2P] Messung Verbindung %d (Phase %s): %s" % [int(h), phase, messung_text(m)]
		print(z)
		zeilen.append(z)
	return zeilen

































const DOWNLOAD_PAUSE_PHASEN: = ["thema", "casting", "record", "watch", "watch_next", "vote", "podium", "lobby"]


const DOWNLOAD_RUNDE_PHASEN: = ["thema", "casting", "record", "watch", "watch_next"]
const DOWNLOAD_TAKT_S: = 1.0



const WS_FRISCH_MS: = 300000
var downloads_angehalten: = false

var _ws_erstmals: = {}


var _ws_rueckstau: = {}
var _ws_rueckstau_steht: = false



var download_pause_setzer: Callable = Callable()
var ws_zustand_quelle: Callable = Callable()
var _download_t: = 0.0

var _download_hinweis: = ""





static func downloads_anhalten(phase: String, mitspieler: bool, solo: bool, rundenpack_laedt: bool, 
		gewollt_laedt: = false) -> bool:
	if solo or not mitspieler:
		return false
	if phase not in DOWNLOAD_PAUSE_PHASEN:
		return false
	if phase == "lobby" and gewollt_laedt:
		return false
	return not rundenpack_laedt



static func ws_rueckstau_bilden(ids: Array, erstmals: Dictionary, jetzt_ms: int, frisch_ms: int) -> Dictionary:
	var r: = {}
	for id in ids:
		if not erstmals.has(int(id)) or jetzt_ms - int(erstmals[int(id)]) > frisch_ms:
			r[int(id)] = true
	return r


static func ws_gewollt(ids: Array, rueckstau: Dictionary) -> bool:
	for id in ids:
		if not rueckstau.has(int(id)):
			return true
	return false



func ws_gewollt_laedt() -> bool:
	var ids: Array = workshop_ladend().map( func(e: Dictionary) -> int: return int(e.id))
	if not _ws_rueckstau_steht:
		_ws_rueckstau = ws_rueckstau_bilden(ids, _ws_erstmals, Time.get_ticks_msec(), WS_FRISCH_MS)
		_ws_rueckstau_steht = true
		if not ids.is_empty():
			print("[Workshop] Lobby mit Mitspielern: %d Download(s) warten bis danach, %d gerade abonniert, laeuft weiter" % [
				_ws_rueckstau.size(), ids.size() - _ws_rueckstau.size()])
	return ws_gewollt(ids, _ws_rueckstau)

func _ws_rueckstau_vergessen() -> void :
	_ws_rueckstau = {}
	_ws_rueckstau_steht = false






static func rundenpack_laedt_urteil(pack_id: String, pack_da: bool, ws_holt: String, ws_zustand: int) -> bool:
	if ws_holt != "":
		return true
	if pack_da or not pack_id.begins_with("ws_"):
		return false
	if ws_zustand & (WS_LAEDT | WS_WARTET) != 0:
		return true

	return ws_zustand & WS_ABONNIERT != 0\
	and (ws_zustand & WS_INSTALLIERT == 0 or ws_zustand & WS_VERALTET != 0)

func rundenpack_laedt() -> bool:
	var pid: = String(Game.settings.get("pack_id", ""))
	var pack_da: bool = not Game.pack.is_empty() and String(Game.pack.get("id", "")) == pid
	var zustand: = 0
	if not pack_da and pid.begins_with("ws_") and pid.substr(3).is_valid_int():
		zustand = _ws_zustand(int(pid.substr(3)))
	return rundenpack_laedt_urteil(pid, pack_da, Net.ws_holt, zustand)

func _ws_zustand(file_id: int) -> int:
	if ws_zustand_quelle.is_valid():
		return int(ws_zustand_quelle.call(file_id))
	if not active:
		return 0
	return int(Steam.getItemState(file_id))

func _downloads_takt(dt: float) -> void :
	_download_t -= dt
	if _download_t > 0.0:
		return
	_download_t = DOWNLOAD_TAKT_S
	downloads_abgleichen()


func downloads_abgleichen(grund: = "") -> void :
	if not active and not download_pause_setzer.is_valid():
		return
	var phase: = String(Game.phase)
	var mitspieler: bool = Net.connected and Net._menschen_ausser_mir() > 0
	if not mitspieler:
		_ws_rueckstau_vergessen()
	var laedt: = false
	var gewollt: = false
	if mitspieler and not Game.solo and phase in DOWNLOAD_PAUSE_PHASEN:
		laedt = rundenpack_laedt()
		if phase == "lobby" and not laedt:
			gewollt = ws_gewollt_laedt()
	var hinweis: = ""
	if laedt:
		hinweis = "Pack der Runde '%s' laedt noch aus dem Workshop%s" % [
			String(Game.settings.get("pack_id", "")), 
			" (%s)" % Net.ws_holt if Net.ws_holt != "" else ""]
	elif gewollt:
		hinweis = "gerade abonnierte Packs laden"
	if hinweis != _download_hinweis:
		_download_hinweis = hinweis
		if hinweis != "":
			print("[Workshop] Downloads bleiben frei (Phase %s): %s" % [phase, hinweis])
	var soll: = downloads_anhalten(phase, mitspieler, Game.solo, laedt, gewollt)
	if soll == downloads_angehalten:
		return
	if grund == "":
		if laedt:
			grund = "Pack der Runde laedt noch"
		elif gewollt:
			grund = "gerade abonnierte Packs laden"
		elif not soll and not mitspieler:
			grund = "keine Verbindung zu Mitspielern, Phase %s" % phase
		else:
			grund = "Phase %s" % phase
	_downloads_setzen(soll, grund)



func downloads_freigeben(grund: String, messpunkt: = true) -> void :
	_download_hinweis = ""
	_ws_rueckstau_vergessen()
	if downloads_angehalten:
		_downloads_setzen(false, grund, messpunkt)








func _downloads_setzen(anhalten: bool, grund: String, messpunkt: = true) -> void :
	downloads_angehalten = anhalten
	if download_pause_setzer.is_valid():
		download_pause_setzer.call(anhalten)
	elif active and messpunkt:
		var t: = Melder.messpunkt_start("Steam: suspendDownloads", grund)
		Steam.suspendDownloads(anhalten)
		Melder.messpunkt_ende("Steam: suspendDownloads", grund, t)
	elif active:
		Steam.suspendDownloads(anhalten)
	print("[Workshop] Downloads %s (%s)" % ["angehalten" if anhalten else "wieder frei", grund])






func _notification(was: int) -> void :
	if was == NOTIFICATION_WM_CLOSE_REQUEST:
		downloads_freigeben("Fenster geschlossen")
		_beim_beenden()

func _exit_tree() -> void :
	downloads_freigeben("Spiel endet", false)
	_beim_beenden()

func _on_relay_status(verfuegbar = 0, _ping = 0, _config = 0, _relay = 0, meldung = "", _rest = null) -> void :


	if int(verfuegbar) == _relay_zuletzt:
		return
	_relay_zuletzt = int(verfuegbar)
	print("[P2P] Relay-Netz: %d | %s" % [int(verfuegbar), str(meldung)])
	relay_geaendert.emit(int(verfuegbar))

















signal relay_geaendert(stand: int)



















const RELAY_WARTEN_MS: = 30000




const RELAY_HINWEIS_MS: = 3000



var relay_quelle: Callable = Callable()



func relay_stand() -> int:
	if relay_quelle.is_valid():
		return int(relay_quelle.call())
	if not active:
		return 0
	return int(Steam.getRelayNetworkStatus())






static func relay_klasse(stand: int) -> String:
	match stand:
		100:
			return "bereit"
		1, 2, 3, -10:
			return "wartet"
		-100, -101, -102:
			return "kaputt"
	return ""








static func relay_beitritt_urteil(stand: int, gewartet_ms: int, max_ms: int, verlust_alter_ms: = -1, 
		verlust_max_ms: = RELAY_NACH_VERLUST_WARTEN_MS) -> String:
	match relay_klasse(stand):
		"kaputt":
			if relay_nach_verlust(stand, verlust_alter_ms):
				return "warten" if gewartet_ms < verlust_max_ms else "abbrechen"
			return "abbrechen"
		"wartet":
			return "warten" if gewartet_ms < max_ms else "los"
	return "los"






static func relay_hinweis_zeigen(stand: int, gewartet_ms: int, hinweis_ms: int, verlust_alter_ms: = -1) -> bool:
	return (relay_klasse(stand) == "wartet" or relay_nach_verlust(stand, verlust_alter_ms)) and gewartet_ms >= hinweis_ms













const RELAY_NACH_VERLUST_MS: = 120000
const RELAY_NACH_VERLUST_WARTEN_MS: = 60000
const RELAY_ANSTOSS_MS: = 20000


var relay_anstoesse: = 0


static func relay_nach_verlust(stand: int, verlust_alter_ms: int) -> bool:
	return stand == -100 and verlust_alter_ms >= 0 and verlust_alter_ms <= RELAY_NACH_VERLUST_MS




static func steam_verlust_alter_ms(weg_ms: int, da_ms: int, jetzt_ms: int) -> int:
	if weg_ms <= 0:
		return -1
	if da_ms < weg_ms:
		return 0
	return maxi(jetzt_ms - da_ms, 0)

func steam_verlust_alter(jetzt_ms: int) -> int:
	return steam_verlust_alter_ms(_steam_weg_ms, _steam_da_ms, jetzt_ms)




static func steam_weg_vor_ms(weg_ms: int, jetzt_ms: int) -> int:
	if weg_ms <= 0:
		return -1
	return maxi(jetzt_ms - weg_ms, 0)

func steam_weg_vor(jetzt_ms: int) -> int:
	return steam_weg_vor_ms(_steam_weg_ms, jetzt_ms)



func relay_neu_anstossen(grund: String) -> void :
	relay_anstoesse += 1
	if not active:
		return
	print("[P2P] Relay-Netz wird neu angestossen (%s, Stand %d) | %s" % [grund, relay_stand(), Melder.uhr()])
	Steam.initRelayNetworkAccess()






static func relay_warnung_zeigen(stand: int, bisher: bool, ist_host: bool, solo: bool, steam_sitzung: bool) -> bool:
	if not ist_host or solo or not steam_sitzung:
		return false
	match relay_klasse(stand):
		"kaputt":
			return true
		"bereit":
			return false
	return bisher


func _on_join_requested(id: int, _friend_id: int) -> void :
	join_lobby(id)





func alte_lobby_loslassen() -> void :
	if lobby_id == 0:
		return
	print("[Steam] Verlasse die Lobby %d des gescheiterten Beitritts" % lobby_id)
	if active:
		_lobby_verlassen(lobby_id, "gescheitert")
	lobby_id = 0
	lobby_changed.emit()

















func _offen_zuruecknehmen(id: int) -> void :
	if (active or mm != null) and id != 0 and id == _party_lobby:
		var zu: = offen_daten({})
		for k in OFFEN_SCHLUESSEL:
			if k == "host":
				continue
			if String(_offen_geschrieben.get(k, zu[k])) != String(zu[k]):
				_mm().setLobbyData(id, k, String(zu[k]))

		if id != _host_weg_lobby:
			_host_weg_schreiben(id)
			_host_weg_lobby = id
	oeffentlich = false
	_offen_geschrieben = {}





const HOST_WEG: = "0"

var _host_weg_lobby: = 0




func _host_weg_schreiben(id: int) -> void :
	_mm().setLobbyData(id, "host", HOST_WEG)






func _beim_beenden() -> void :
	if lobby_id != 0 and lobby_id == _party_lobby:
		_offen_zuruecknehmen(lobby_id)

func leave_lobby() -> void :

	_wache_zuruecksetzen()
	_offen_zuruecknehmen(lobby_id)
	_join_aus_liste = false
	if active and lobby_id != 0:
		_lobby_verlassen(lobby_id, "verlassen")
	lobby_id = 0
	if _joining:
		_join_abgebrochen = _join_ziel
	_joining = false
	lobby_changed.emit()




func _lobby_verlassen(id: int, grund: String) -> void :
	var t: = Melder.messpunkt_start("Steam: leaveLobby", grund)
	_mm().leaveLobby(id)
	Melder.messpunkt_ende("Steam: leaveLobby", grund, t)









































const WACHE_TAKT_S: = 5.0


const WACHE_ALTER_MS: = 10000

const WACHE_SCHLECHT_MAX: = 2

const WIEDER_FRIST_MS: = 10000


const GAST_HOST_FRIST_MS: = 30000

const LOBBY_NEU_HINWEIS_MS: = 20000


const ERSTELLEN_NACHHOLEN_MAX: = 3
const ERSTELLEN_ABSTAND_MS: = 10000




const OFFEN_NEU_MARKE: = ""

var wache_takt_s: = WACHE_TAKT_S
var wache_alter_ms: = WACHE_ALTER_MS
var wieder_frist_ms: = WIEDER_FRIST_MS
var gast_host_frist_ms: = GAST_HOST_FRIST_MS
var lobby_neu_hinweis_ms: = LOBBY_NEU_HINWEIS_MS
var erstellen_abstand_ms: = ERSTELLEN_ABSTAND_MS

var wache_test: = false
var _wache_t: = 0.0
var _wache_schlecht: = 0
var _wache_urteil_zuletzt: = ""

var _wache_faellig: = ""

var _wieder: = {}

var _wieder_versucht: = 0

var _wieder_zu_spaet: = 0
var _lobby_seit_ms: = 0

var _neu_durch_wache: = false

var lobby_neu_ms: = 0

var _erstellen_nachholen: = {}

var _gast_host_fehlt_seit: = 0
var _gast_gesichert: = {}
var _gast_host_weg_lobby: = 0
var _gast_zurueck_versuche: = 0





var _steam_weg_ms: = 0
var _steam_da_ms: = 0
















const GAST_ZURUECK_FENSTER_MS: = 60000
const GAST_REIN_MAX: = 2


const GAST_REIN_ANTWORT_MS: = 10000

var _gast_rein: = {}

var _gast_rein_lobby: = 0
var _gast_rein_versuche: = 0


var _gast_rein_zu_spaet: = 0









static func gast_rein_urteil(eingeloggt: bool, ich: int, ich_drin: bool, seit_zurueck_ms: int, 
		versuche: int, antwort_offen: bool) -> String:
	if ich == 0 or not eingeloggt:
		return "warten"
	if ich_drin:
		return "drin"
	if antwort_offen:
		return "warten"
	if seit_zurueck_ms < 0 or seit_zurueck_ms > GAST_ZURUECK_FENSTER_MS:
		return "nichts"
	if versuche >= GAST_REIN_MAX:
		return "aufgegeben"
	return "beitreten"



static func steam_zurueck_seit_ms(weg_ms: int, da_ms: int, jetzt_ms: int) -> int:
	if weg_ms <= 0 or da_ms < weg_ms:
		return -1
	return jetzt_ms - da_ms


func _wache_gast_rein(m: Object, ich: int, eingeloggt: bool) -> void :
	var jetzt: = Time.get_ticks_msec()
	if not _gast_rein.is_empty() and jetzt - int(_gast_rein.get("seit", jetzt)) > GAST_REIN_ANTWORT_MS:
		print("[Steam] Lobby-Wache (Gast): keine Antwort auf den Wiederbeitritt zu %d nach %.1f s | %s" % [
			int(_gast_rein.lobby), GAST_REIN_ANTWORT_MS / 1000.0, Melder.uhr()])
		_gast_rein_zu_spaet = int(_gast_rein.lobby)
		_gast_rein = {}
	var seit: = steam_zurueck_seit_ms(_steam_weg_ms, _steam_da_ms, jetzt)
	if _gast_rein.is_empty() and (seit < 0 or seit > GAST_ZURUECK_FENSTER_MS):
		return
	if _gast_rein_lobby != lobby_id:
		_gast_rein_lobby = lobby_id
		_gast_rein_versuche = 0
	var drin: = lobby_mitglied(lobby_id, ich) if ich != 0 and eingeloggt else false
	match gast_rein_urteil(eingeloggt, ich, drin, seit, _gast_rein_versuche, not _gast_rein.is_empty()):
		"beitreten":
			_gast_rein_versuche += 1
			_gast_rein = {"lobby": lobby_id, "seit": jetzt}
			if _gast_rein_zu_spaet == lobby_id:
				_gast_rein_zu_spaet = 0
			print("[Steam] Lobby-Wache (Gast): nach dem Steam-Aussetzer nicht mehr in der Lobby %d, trete ihr wieder bei, die Verbindung zum Host bleibt (Versuch %d) | %s" % [
				lobby_id, _gast_rein_versuche, Melder.uhr()])
			Melder.schritt("Steam: Lobby-Wache (Gast), Wiederbeitritt")
			Melder.zaehlen(Melder.ZAEHL_WACHE, "gast_rein")
			var t: = Melder.messpunkt_start("Steam: joinLobby", "gast_rein")
			_mm().joinLobby(lobby_id)
			Melder.messpunkt_ende("Steam: joinLobby", "gast_rein", t)
		"aufgegeben":
			if _gast_rein_versuche == GAST_REIN_MAX:

				_gast_rein_versuche += 1
				print("[Steam] Lobby-Wache (Gast): nach %d Versuchen nicht wieder in der Lobby %d, die Verbindung zum Host bleibt | %s" % [
					GAST_REIN_MAX, lobby_id, Melder.uhr()])
				Melder.zaehlen(Melder.ZAEHL_WACHE, "gast_rein_aufgegeben")



func _wache_gast_rein_antwort(joined_id: int, response: int) -> bool:
	if joined_id == 0:
		return false


	if _joining and _join_ziel == joined_id:
		return false
	var laufend: = not _gast_rein.is_empty() and joined_id == int(_gast_rein.get("lobby", 0))
	var spaet: = _gast_rein.is_empty() and joined_id == _gast_rein_zu_spaet
	if not laufend and not spaet:
		return false
	var dauer: = Time.get_ticks_msec() - int(_gast_rein.get("seit", 0)) if laufend else -1
	_gast_rein = {}
	_gast_rein_zu_spaet = 0
	print("[Steam] Lobby-Wache (Gast): Antwort auf den Wiederbeitritt zu %d: Code %d%s | %s" % [
		joined_id, response, " nach %d ms" % dauer if laufend else ", zu spaet", Melder.uhr()])
	if response != 1:
		Melder.zaehlen(Melder.ZAEHL_WACHE, "gast_rein_code_%d" % response)
		return true
	if joined_id != lobby_id or not Net.connected or Net.is_host():

		print("[Steam] Lobby-Wache (Gast): nicht mehr in dieser Runde, verlasse die Lobby %d wieder | %s" % [joined_id, Melder.uhr()])
		if active or mm != null:
			_lobby_verlassen(joined_id, "gast_rein_vorbei")
		return true
	Melder.zaehlen(Melder.ZAEHL_WACHE, "gast_rein_ok")

	_party_pflege_t = 0.0
	_profil_neu_schreiben()
	return true




func _on_steam_getrennt(ergebnis = 0, _rest = null) -> void :
	_steam_weg_ms = Time.get_ticks_msec()
	print("[Steam] Verbindung zu Steam verloren (Ergebnis %d) | %s | %s" % [int(ergebnis), _wache_lage_kurz(), Melder.uhr()])
	Melder.schritt("Steam: Verbindung zu Steam verloren (%d)" % int(ergebnis))
	Melder.zaehlen(Melder.ZAEHL_WACHE, "offline")





func _on_steam_verbunden(_a = null, _b = null) -> void :
	_steam_da_ms = Time.get_ticks_msec()

	_gast_rein_versuche = 0
	var neu_versuchen: = bool(_erstellen_nachholen.get("aufgegeben", false))
	print("[Steam] Verbindung zu Steam wieder da | %s%s | %s" % [_wache_lage_kurz(), 
		", die Lobby-Erstellung wird wieder versucht" if neu_versuchen else "", Melder.uhr()])
	Melder.schritt("Steam: Verbindung zu Steam wieder da")
	Melder.zaehlen(Melder.ZAEHL_WACHE, "online")
	_wache_t = minf(_wache_t, 3.0)

	if relay_klasse(relay_stand()) == "kaputt":
		relay_neu_anstossen("Steam wieder da")
	if neu_versuchen:
		_erstellen_nachholen.erase("aufgegeben")
		_erstellen_nachholen["versuche"] = 0


func _wache_lage_kurz() -> String:
	var rolle: = "ohne Verbindung"
	if Net.connected:
		rolle = "Host" if Net.is_host() else "Gast"
	return "%s, Lobby %s, Phase %s" % [rolle, "ja" if lobby_id != 0 else "nein", String(Game.phase)]






static func lobby_wache_urteil(eingeloggt: bool, ich: int, besitzer: int, mitglieder: int, ich_drin: bool) -> String:
	if ich == 0:
		return "unbekannt"
	if not eingeloggt:
		return "offline"
	if mitglieder <= 0 or besitzer == 0 or not ich_drin:
		return "weg"
	if besitzer == ich:
		return "ok"
	return "besitz_weg"


func lobby_lage_lesen(id: int) -> Dictionary:
	var m: = _mm()
	var eingeloggt: = bool(m.loggedOn())
	var ich: = int(m.getSteamID())
	return {"eingeloggt": eingeloggt, "ich": ich, "besitzer": int(m.getLobbyOwner(id)), 
		"mitglieder": int(m.getNumLobbyMembers(id)), "ich_drin": lobby_mitglied(id, ich)}


func lobby_mitglied(id: int, sid: int) -> bool:
	if sid == 0:
		return false
	var m: = _mm()
	for i in int(m.getNumLobbyMembers(id)):
		if int(m.getLobbyMemberByIndex(id, i)) == sid:
			return true
	return false



func _gaeste_zahl() -> int:
	var n: = 0
	for id in Net.players:
		if int(id) != 1 and not bool(Net.players[id].get("bot", false)):
			n += 1
	for p in multiplayer.get_peers():
		if not Net.players.has(p):
			n += 1
	return n



func _lobby_wache(dt: float) -> void :
	if not (active or (wache_test and mm != null)):
		return
	_wache_t -= dt
	if _wache_t > 0.0:
		return
	_wache_t = wache_takt_s
	if Net.connected and Net.steam_session and not Game.solo:
		if Net.is_host():
			_wache_host()
		else:
			_wache_gast()
	else:
		_wache_zuruecksetzen()


	if not _wieder.is_empty():
		_wache_t = minf(_wache_t, 1.0)

func _wache_host() -> void :
	_gast_zuruecksetzen()
	if _joining:
		return
	if lobby_id == 0:
		_erstellen_nachholen_pruefen()
		return
	if lobby_id != _party_lobby:
		return
	if not _wieder.is_empty():
		_wieder_pruefen()
		return
	if Time.get_ticks_msec() - _lobby_seit_ms < wache_alter_ms:
		return
	var lage: = lobby_lage_lesen(lobby_id)
	var urteil: = lobby_wache_urteil(bool(lage.eingeloggt), int(lage.ich), int(lage.besitzer), 
		int(lage.mitglieder), bool(lage.ich_drin))
	match urteil:
		"ok":
			if _wache_schlecht > 0 or _wache_faellig != "":
				print("[Steam] Lobby-Wache: eigene Lobby %d wieder in Ordnung (von selbst) | %s" % [lobby_id, Melder.uhr()])
				_offen_alles_neu()

				_profil_neu_schreiben()
			_wache_felder_leeren()
			_wache_urteil_zuletzt = urteil
		"offline", "unbekannt":
			if urteil != _wache_urteil_zuletzt:
				print("[Steam] Lobby-Wache: eigene Lobby %d nicht pruefbar (%s), keine Massnahme | %s" % [
					lobby_id, urteil, Melder.uhr()])
			_wache_urteil_zuletzt = urteil
		_:
			_wache_schlecht += 1
			if _wache_schlecht == 1:
				var besitzer: = int(lage.besitzer)
				print("[Steam] Lobby-Wache: eigene Lobby %d %s (Besitzer %s, Mitglieder %d, ich drin %s) | %s" % [
					lobby_id, urteil, "keiner" if besitzer == 0 else ("ich" if besitzer == int(lage.ich) else "anderer"), 
					int(lage.mitglieder), "ja" if bool(lage.ich_drin) else "nein", Melder.uhr()])
			_wache_urteil_zuletzt = urteil
			if _wache_schlecht == WACHE_SCHLECHT_MAX:
				Melder.zaehlen(Melder.ZAEHL_WACHE, "verloren_weg" if urteil == "weg" else "verloren_besitz")
			if _wache_schlecht >= WACHE_SCHLECHT_MAX:
				_wache_handeln(urteil)


func _wache_handeln(urteil: String) -> void :
	if Game.phase in Net.RUNDEN_PHASEN:
		if _wache_faellig == "":
			print("[Steam] Lobby-Wache: in der Runde (%s), Wiederherstellung nach der Runde | %s" % [Game.phase, Melder.uhr()])
			Melder.schritt("Steam: Lobby-Wache, nach der Runde")
			Melder.zaehlen(Melder.ZAEHL_WACHE, "nachholen")
		_wache_faellig = urteil
		return
	var war_offen: = oeffentlich
	var gaeste: = _gaeste_zahl()
	if gaeste == 0:
		_wache_neu_erstellen(war_offen, "ohne Gaeste")
	elif _wieder_versucht == lobby_id:
		_wache_neu_erstellen(war_offen, "Wiederbeitritt schon versucht")
	elif urteil == "weg":
		_wache_wieder_beitreten(war_offen)
	else:
		_wieder = {"lobby": lobby_id, "stufe": "besitz", "seit": Time.get_ticks_msec(), "war_offen": war_offen}
		_wieder_versucht = lobby_id
		_wache_faellig = ""
		print("[Steam] Lobby-Wache: warte bis zu %.1f s auf den Besitz, %d Gaeste bleiben verbunden | %s" % [
			wieder_frist_ms / 1000.0, gaeste, Melder.uhr()])
		Melder.schritt("Steam: Lobby-Wache, warte auf den Besitz")





func _wache_wieder_beitreten(war_offen: bool) -> void :
	var alt: = lobby_id




	if _wieder_zu_spaet == alt:
		_wieder_zu_spaet = 0
	_wieder = {"lobby": alt, "stufe": "antwort", "seit": Time.get_ticks_msec(), "war_offen": war_offen}
	_wieder_versucht = alt
	_wache_faellig = ""
	print("[Steam] Lobby-Wache: trete der eigenen Lobby %d wieder bei, %d Gaeste bleiben verbunden | %s" % [
		alt, _gaeste_zahl(), Melder.uhr()])
	Melder.schritt("Steam: Lobby-Wache, Wiederbeitritt")
	var t: = Melder.messpunkt_start("Steam: joinLobby", "wache")
	_mm().joinLobby(alt)
	Melder.messpunkt_ende("Steam: joinLobby", "wache", t)




func _wache_antwort_abfangen(joined_id: int, response: int) -> bool:
	if joined_id != 0 and joined_id == _wieder_zu_spaet:
		_wieder_zu_spaet = 0
		if response == 1 and joined_id != lobby_id:
			print("[Steam] Lobby-Wache: Wiederbeitritt zu %d kam zu spaet, verlasse die Lobby wieder | %s" % [joined_id, Melder.uhr()])
			if active or mm != null:
				_lobby_verlassen(joined_id, "wache_zu_spaet")
		return true
	if _wieder.is_empty() or String(_wieder.get("stufe", "")) != "antwort" or joined_id != int(_wieder.get("lobby", 0)):
		return false
	var m: = _mm()
	var besitzer: = int(m.getLobbyOwner(joined_id))
	var ich: = int(m.getSteamID())
	print("[Steam] Lobby-Wache: Antwort auf den Wiederbeitritt zu %d: Code %d, Besitzer %s | %s" % [joined_id, response, 
		"keiner" if besitzer == 0 else ("ich" if besitzer == ich else "anderer"), Melder.uhr()])
	if response != 1:
		_wache_neu_erstellen(bool(_wieder.get("war_offen", false)), "Wiederbeitritt Code %d" % response)
		return true
	Melder.zaehlen(Melder.ZAEHL_WACHE, "wieder")


	_party_pflege_t = 0.0
	_profil_neu_schreiben()
	_wieder["stufe"] = "besitz"
	_wieder["seit"] = Time.get_ticks_msec()
	if besitzer != 0 and besitzer == ich:
		_wache_erfolg("wieder beigetreten")
	return true


func _wieder_pruefen() -> void :
	var alt: = int(_wieder.get("lobby", 0))
	var stufe: = String(_wieder.get("stufe", ""))
	var war_offen: = bool(_wieder.get("war_offen", false))
	var jetzt: = Time.get_ticks_msec()
	if stufe == "besitz":
		var m: = _mm()
		var ich: = int(m.getSteamID())
		if bool(m.loggedOn()) and ich != 0 and int(m.getLobbyOwner(alt)) == ich:
			_wache_erfolg("Besitz zurueck")
			return
	if jetzt - int(_wieder.get("seit", jetzt)) < wieder_frist_ms:
		return
	if stufe == "antwort":
		_wieder_zu_spaet = alt
	if Game.phase in Net.RUNDEN_PHASEN:
		print("[Steam] Lobby-Wache: %s nach %.1f s, in der Runde, Wiederherstellung nach der Runde | %s" % [
			"keine Antwort" if stufe == "antwort" else "Besitz nicht zurueck", wieder_frist_ms / 1000.0, Melder.uhr()])
		_wache_faellig = "weg" if stufe == "antwort" else "besitz_weg"
		_wieder = {}
		return
	if stufe == "antwort":
		print("[Steam] Lobby-Wache: keine Antwort auf den Wiederbeitritt zu %d nach %.1f s | %s" % [alt, wieder_frist_ms / 1000.0, Melder.uhr()])
		_wache_neu_erstellen(war_offen, "keine Antwort")
	else:
		_wache_neu_erstellen(war_offen, "Besitz nicht zurueck")





func _wache_neu_erstellen(war_offen: bool, grund: String) -> void :
	if Game.phase in Net.RUNDEN_PHASEN:
		_wache_faellig = "weg"
		_wieder = {}
		return







	if (active or mm != null) and not bool(_mm().loggedOn()):
		print("[Steam] Lobby-Wache: ohne Verbindung zu Steam keine neue Lobby statt %d (%s), neue Pruefung nach dem Wiederverbinden | %s" % [
			lobby_id, grund, Melder.uhr()])
		Melder.schritt("Steam: Lobby-Wache, ohne Verbindung zu Steam aufgeschoben")
		Melder.zaehlen(Melder.ZAEHL_WACHE, "offline_aufgeschoben")
		_wache_faellig = "weg"
		_wieder = {}
		return
	var alt: = lobby_id
	print("[Steam] Lobby-Wache: neue Lobby statt %d (%s), %d Gaeste, ihre Verbindungen bleiben | %s" % [
		alt, grund, _gaeste_zahl(), Melder.uhr()])
	Melder.schritt("Steam: Lobby-Wache, neue Lobby (%s)" % grund)
	Melder.zaehlen(Melder.ZAEHL_WACHE, "neu")
	if alt != 0 and (active or mm != null):
		_lobby_verlassen(alt, "wache_neu")
	lobby_id = 0
	_wache_felder_leeren()
	_neu_durch_wache = true
	create_lobby(war_offen)
	lobby_changed.emit()



func _wache_erfolg(grund: String) -> void :
	print("[Steam] Lobby-Wache: Lobby %d wieder in Ordnung (%s) | %s" % [lobby_id, grund, Melder.uhr()])
	Melder.schritt("Steam: Lobby-Wache, Lobby wieder in Ordnung")
	Melder.zaehlen(Melder.ZAEHL_WACHE, "wieder_ok")
	_offen_alles_neu()
	_party_pflege_t = 0.0





	_profil_neu_schreiben()
	_wache_felder_leeren()





func _offen_alles_neu() -> void :
	for k in OFFEN_SCHLUESSEL:
		_offen_geschrieben[k] = OFFEN_NEU_MARKE


	lobby_typ = -1
	_offen_pflege_t = 0.0
	if _host_weg_lobby == lobby_id:
		_host_weg_lobby = 0



func _erstellen_nachholen_pruefen() -> void :


	if _erstellen_nachholen.is_empty() or bool(_erstellen_nachholen.get("wartet", false))\
	or Game.phase in Net.RUNDEN_PHASEN:
		return
	var versuche: = int(_erstellen_nachholen.get("versuche", 0))
	var jetzt: = Time.get_ticks_msec()
	if versuche >= ERSTELLEN_NACHHOLEN_MAX or jetzt - int(_erstellen_nachholen.get("zuletzt", 0)) < erstellen_abstand_ms:
		return
	if not bool(_mm().loggedOn()):
		return
	versuche += 1
	_erstellen_nachholen["versuche"] = versuche
	_erstellen_nachholen["zuletzt"] = jetzt
	_erstellen_nachholen["wartet"] = true
	print("[Steam] Lobby-Wache: Lobby-Erstellung wird nachgeholt (Versuch %d) | %s" % [versuche, Melder.uhr()])
	Melder.schritt("Steam: Lobby-Wache, Erstellung nachgeholt (%d)" % versuche)
	Melder.zaehlen(Melder.ZAEHL_WACHE, "erstellen_nachgeholt")
	_neu_durch_wache = true
	create_lobby(bool(_erstellen_nachholen.get("offen", false)))

func _wache_felder_leeren() -> void :
	_wache_schlecht = 0
	_wache_urteil_zuletzt = ""
	_wache_faellig = ""
	_wieder = {}
	_wieder_versucht = 0


	_wache_t = minf(_wache_t, wache_takt_s)

func _gast_zuruecksetzen() -> void :
	_gast_host_fehlt_seit = 0
	_gast_gesichert = {}
	_gast_host_weg_lobby = 0
	_gast_zurueck_versuche = 0




func _wache_zuruecksetzen() -> void :
	if String(_wieder.get("stufe", "")) == "antwort":
		_wieder_zu_spaet = int(_wieder.get("lobby", 0))
	_wache_felder_leeren()
	_erstellen_nachholen = {}
	_gast_zuruecksetzen()

	if not _gast_rein.is_empty():
		_gast_rein_zu_spaet = int(_gast_rein.get("lobby", 0))
		_gast_rein = {}
	_gast_rein_lobby = 0
	_gast_rein_versuche = 0













func _wache_gast() -> void :
	if _joining or lobby_id == 0 or not Net._beitritt.is_empty():
		_gast_zuruecksetzen()
		return
	var m: = _mm()
	var ich: = int(m.getSteamID())


	if steam_zurueck_seit_ms(_steam_weg_ms, _steam_da_ms, Time.get_ticks_msec()) >= 0 or not _gast_rein.is_empty():
		_wache_gast_rein(m, ich, bool(m.loggedOn()))
	if ich == 0 or int(m.getLobbyOwner(lobby_id)) != ich or not bool(m.loggedOn()):
		_gast_zuruecksetzen()
		return
	var host: = Net.peer_steam_id(1)
	if host == 0:
		host = int(Net.players.get(1, {}).get("steam_id", 0))
	if host == 0 or host == ich:
		return
	if lobby_mitglied(lobby_id, host):
		if _gast_host_fehlt_seit != 0:
			print("[Steam] Lobby-Wache (Gast): Host ist wieder in der Lobby %d | %s" % [lobby_id, Melder.uhr()])
			_gast_host_fehlt_seit = 0
		if _gast_host_weg_lobby == lobby_id:
			var zu: = offen_daten({})
			zu["host"] = HOST_WEG
			for k in _gast_gesichert:
				if String(_gast_gesichert[k]) != String(zu.get(k, "")):
					m.setLobbyData(lobby_id, k, String(_gast_gesichert[k]))
			print("[Steam] Lobby-Wache (Gast): Lobbydaten der Lobby %d wiederhergestellt | %s" % [lobby_id, Melder.uhr()])
			Melder.zaehlen(Melder.ZAEHL_WACHE, "gast_wiederhergestellt")
			_gast_host_weg_lobby = 0
			_gast_gesichert = {}
		if _gast_zurueck_versuche < 3:
			_gast_zurueck_versuche += 1
			var ok: = bool(m.setLobbyOwner(lobby_id, host))
			print("[Steam] Lobby-Wache (Gast): Host ist drin, Besitz zurueck %s (Versuch %d) | %s" % [
				"ok" if ok else "fehlgeschlagen", _gast_zurueck_versuche, Melder.uhr()])
			Melder.zaehlen(Melder.ZAEHL_WACHE, "gast_zurueck")
		return
	var jetzt: = Time.get_ticks_msec()
	if _gast_host_fehlt_seit == 0:
		_gast_host_fehlt_seit = jetzt
		print("[Steam] Lobby-Wache (Gast): Besitzer der Lobby %d, der Host ist nicht drin | %s" % [lobby_id, Melder.uhr()])
		return
	if _gast_host_weg_lobby == lobby_id or jetzt - _gast_host_fehlt_seit < gast_host_frist_ms:
		return
	_gast_gesichert = {}
	for k in OFFEN_SCHLUESSEL:
		_gast_gesichert[k] = String(m.getLobbyData(lobby_id, k))
	var leer: = offen_daten({})
	for k in OFFEN_SCHLUESSEL:
		if k != "host" and String(_gast_gesichert[k]) != String(leer[k]):
			m.setLobbyData(lobby_id, k, String(leer[k]))
	_host_weg_schreiben(lobby_id)
	_gast_host_weg_lobby = lobby_id
	print("[Steam] Lobby-Wache (Gast): Host seit %.1f s nicht in der Lobby %d, fuer neue Gaeste als verlassen markiert | %s" % [
		(jetzt - _gast_host_fehlt_seit) / 1000.0, lobby_id, Melder.uhr()])
	Melder.zaehlen(Melder.ZAEHL_WACHE, "gast_host_weg")




func lobby_neu_hinweis() -> bool:
	return lobby_neu_ms > 0 and lobby_id != 0 and Time.get_ticks_msec() - lobby_neu_ms < lobby_neu_hinweis_ms





func workshop_seite_oeffnen() -> void :
	var url: = "https://steamcommunity.com/app/%d/workshop/" % APP_ID
	if active:
		Steam.activateGameOverlayToWebPage(url, 0)
	else:
		OS.shell_open(url)








func workshop_item_oeffnen(file_id: int) -> void :
	if file_id <= 0:
		return
	var url: = "https://steamcommunity.com/sharedfiles/filedetails/?id=%d" % file_id
	if active:
		Steam.activateGameOverlayToWebPage(url, 0)
	else:
		OS.shell_open(url)

func open_invite_overlay() -> void :
	if not active:
		return
	if lobby_id != 0:
		Steam.activateGameOverlayInviteDialog(lobby_id)
	else:
		Steam.activateGameOverlay("friends")


func friends_online() -> Array:
	var out: = []
	if not active:
		return out
	var n: int = Steam.getFriendCount(Steam.FRIEND_FLAG_IMMEDIATE)
	for i in n:
		var fid: int = Steam.getFriendByIndex(i, Steam.FRIEND_FLAG_IMMEDIATE)
		var state: int = Steam.getFriendPersonaState(fid)
		if state != Steam.PERSONA_STATE_OFFLINE:
			out.append({"id": fid, "name": Steam.getFriendPersonaName(fid)})
	out.sort_custom( func(a, b): return String(a.name).naturalnocasecmp_to(String(b.name)) < 0)
	return out


func invite_friend(steam_id: int) -> bool:
	if active and lobby_id != 0:
		return Steam.inviteUserToLobby(lobby_id, steam_id)
	return false
