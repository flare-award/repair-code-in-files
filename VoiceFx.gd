extends Node













const Autotune: = preload("res://autoload/Autotune.gd")




const LIST: = [
	{"id": "", "label": "NORMAL", "icon": "res://ui/icons/fx_normal.png"}, 
	{"id": "chipmunk", "label": "CHIPMUNK", "icon": "res://ui/icons/fx_chipmunk.png"}, 
	{"id": "monster", "label": "MONSTER", "icon": "res://ui/icons/fx_monster.png"}, 
	{"id": "hall", "label": "HALL", "icon": "res://ui/icons/fx_hall.png"}, 
	{"id": "robot", "label": "ROBOTER", "icon": "res://ui/icons/fx_robot.png"}, 
	{"id": "phone", "label": "TELEFON", "icon": "res://ui/icons/fx_phone.png"}, 
	{"id": "autotune", "label": "AUTOTUNE", "icon": "res://ui/icons/fx_autotune.png"}, 


	{"id": "megafon", "label": "MEGAFON", "icon": "res://ui/icons/fx_megafon.png"}, 
	{"id": "achtbit", "label": "8-BIT", "icon": "res://ui/icons/fx_achtbit.png"}, 
	{"id": "alien", "label": "ALIEN", "icon": "res://ui/icons/fx_alien.png"}, 
]







const MIT_AUSKLANG: = {"hall": 0.6, "megafon": 0.1229}







const AUSGABE_RAND: = 1.0




const OHNE_FFMPEG: = ["autotune"]














const AUTOTUNE_HYSTERESE: = 0.25



const AUTOTUNE_SKALA: Array[int] = [0, 2, 4, 5, 7, 9, 11]


const AUTOTUNE_WEITE: = 1.0


const AUTOTUNE_MIN_TON: = 0




const FFMPEG: = {
	"chipmunk": "rubberband=pitch=1.5", 
	"monster": "rubberband=pitch=0.68", 










	"hall": "[0:a]aformat=channel_layouts=stereo,asplit[dry][c];[c]apad=pad_dur=0.6[cp];[cp][1:a]afir=dry=10:wet=10:gtype=peak,volume=-12dB[wet];[dry][wet]amix=inputs=2:weights=1 0.35:duration=longest:normalize=0,alimiter=limit=0.95[o]", 










	"robot": "sine=f=55:r=44100[c];[0:a]rubberband=pitch=0.92,highpass=f=180[v];[v][c]amultiply,acompressor=threshold=0.08:ratio=8:attack=5:release=40,volume=15,alimiter=limit=0.9[o]", 


	"phone": "highpass=f=500,highpass=f=500,lowpass=f=2700,lowpass=f=2700,aresample=8000,aresample=44100,equalizer=f=1500:width_type=o:width=1.2:g=9,acompressor=threshold=0.08:ratio=6:attack=5:release=60,volume=2.8", 





	"megafon": "highpass=f=650,highpass=f=650,lowpass=f=2900,lowpass=f=2900,equalizer=f=1250:width_type=o:width=0.8:g=9,acompressor=threshold=0.05:ratio=12:attack=1:release=40,volume=8,aeval='tanh(5*val(0))*0.7':c=same,aecho=0.9:0.7:1.4|2.9:0.45|0.3,equalizer=f=2400:width_type=q:width=4:g=6,lowpass=f=3600,aecho=0.9:0.8:120:0.22,volume=0.457,alimiter=limit=0.9", 

	"achtbit": "rubberband=pitch=1.12,acrusher=bits=5:mode=lin:aa=0:samples=6:mix=1,highpass=f=160,lowpass=f=7000,volume=1.15,alimiter=limit=0.9", 



	"alien": "sine=f=140:r=48000[s];[0:a]rubberband=pitch=1.18,asplit[a][b];[b][s]amultiply,volume=8[rm];[a][rm]amix=inputs=2:weights=1 0.6:normalize=0:duration=first,flanger=delay=2:depth=4:speed=1.5,volume=1.45,alimiter=limit=0.9[o]", 
}


const NEEDS_IR: = ["hall"]



const FALLBACK: = {
	"hall": "aecho=0.8:0.9:17|29|43|61|79|103|127|157:0.14|0.12|0.1|0.08|0.07|0.05|0.04|0.03", 
}

var _seq: = 0
var _ir: = ""


var _kerne: Array = []
var _kerne_lock: = Mutex.new()


func ffmpeg_filter(fx: String) -> String:
	return String(FFMPEG.get(fx, ""))






func _ensure_ir() -> String:
	if _ir != "" and FileAccess.file_exists(_ir):
		return _ir
	var tmp: = ProjectSettings.globalize_path("user://fx_tmp")
	DirAccess.make_dir_recursive_absolute(tmp)


	var p: = tmp.path_join("reverb_ir_v2.wav")
	if not FileAccess.file_exists(p):
		var gen: = "anoisesrc=d=0.9:c=pink:r=44100:s=11[l];" + \
		"anoisesrc=d=0.9:c=pink:r=44100:s=77[r];" + \
		"[l][r]amerge=inputs=2,volume='exp(-5.5*t)':eval=frame," + \
		"highpass=f=150,lowpass=f=5000,adelay=18|18[o]"
		var out: = []
		var code: = OS.execute(PackLoader.ffmpeg_path(), PackedStringArray([
			"-y", "-filter_complex", gen, "-map", "[o]", "-ac", "2", "-c:a", "pcm_s16le", p]), out, true)
		if PackLoader.nicht_gestartet(code, out):
			PackLoader.startfehler_melden(PackLoader.ffmpeg_path())
	if FileAccess.file_exists(p):
		_ir = p
	else:
		push_error("[VoiceFx] Impulsantwort konnte nicht erzeugt werden, Hall nutzt Ersatz-Kette")
	return _ir


func ausgabe_grenze(wav: AudioStreamWAV, fx: String) -> float:
	return wav.get_length() + float(MIT_AUSKLANG.get(fx, 0.0)) + AUSGABE_RAND

func has_fx(fx: String) -> bool:
	return FFMPEG.has(fx) or fx in OHNE_FFMPEG


func has_multiple_fx(fx_ids: Array[String]) -> bool:
	for fx in fx_ids:
		if not has_fx(fx):
			return false
	return true




func render_blocking(wav: AudioStreamWAV, fx_ids: Array[String]) -> AudioStreamWAV:
	# Apply multiple filters sequentially
	if fx_ids.empty():
		return wav

	var current_wav: AudioStreamWAV = wav
	for fx in fx_ids:
		if has_fx(fx):
			var chain: = ffmpeg_filter(fx)
			if current_wav == null:
				return null
			if chain == "":
				continue
			if current_wav == null or chain == "":
				return current_wav
			if "[%" in chain or "[[" in chain:
				var tmp: = ProjectSettings.globalize_path("user://fx_tmp")
				DirAccess.make_dir_recursive_absolute(tmp)
				var base: = "fx_multi_%d_%d" % [OS.get_process_id(), Time.get_ticks_msec()]
				var in_path: = tmp.path_join(base + "_in.wav")
				var out_path: = tmp.path_join(base + "_out.wav")
				if current_wav.save_to_wav(in_path) != OK:
					return current_wav
				var args: = ["-y", "-i", in_path]
				if fx in NEEDS_IR:
					var ir: = _ensure_ir()
					if ir != "":
						args.append_array(["-i", ir])
					else:
						var chain_fallback: = String(FALLBACK.get(fx, ""))
						if chain_fallback == "":
							current_wav = null
							continue
						chain = chain_fallback
				if "[%" in chain or "[[" in chain:
					args.append_array(["-filter_complex", chain, "-map", "[o]"])
				else:
					args.append_array(["-af", chain])
			var ziel_rate: int = mini(int(current_wav.mix_rate), 48000)
			var grenze: = ausgabe_grenze(current_wav, fx)
			args.append_array(["-c:a", "pcm_s16le", "-ar", str(ziel_rate), "-t", "%.3f" % grenze, out_path])
			var out: = []
			var code: = OS.execute(PackLoader.ffmpeg_path(), PackLoader.ffmpeg_nur_dateien(PackedStringArray(args)), out, true)
			if PackLoader.nicht_gestartet(code, out):
				PackLoader.startfehler_melden(PackLoader.ffmpeg_path())
			var res: AudioStreamWAV = null
			if code == 0 and FileAccess.file_exists(out_path):
				res = AudioStreamWAV.load_from_file(out_path)
			current_wav = res if res != null else current_wav
			if res == null and current_wav == null:
				return null
			DirAccess.remove_absolute(in_path) if FileAccess.file_exists(in_path) else null
			DirAccess.remove_absolute(out_path) if FileAccess.file_exists(out_path) else null
		else:
			# FX not available, skip but continue with next
			continue
	return current_wav


func render_blocking_single(wav: AudioStreamWAV, fx: String) -> AudioStreamWAV:
	# Original single-filter version for backwards compatibility
	if wav == null or fx == "":
		return wav
	if has_fx(fx):
		return render_blocking(wav, [fx])
	return wav
	if wav != null and fx == "autotune":
		return autotune_blocking(wav)
	var chain: = ffmpeg_filter(fx)
	if wav == null or chain == "":
		return wav
	var tmp: = ProjectSettings.globalize_path("user://fx_tmp")
	DirAccess.make_dir_recursive_absolute(tmp)
	_seq += 1


	var base: = "fx_%d_%d_%d" % [OS.get_process_id(), _seq, Time.get_ticks_msec()]
	var in_path: = tmp.path_join(base + "_in.wav")
	var out_path: = tmp.path_join(base + "_out.wav")
	if wav.save_to_wav(in_path) != OK:
		return wav
	var args: = ["-y", "-i", in_path]


	if fx in NEEDS_IR:
		var ir: = _ensure_ir()
		if ir != "":
			args.append_array(["-i", ir])
		else:
			chain = String(FALLBACK.get(fx, ""))
			if chain == "":
				return wav
	if "[" in chain:

		args.append_array(["-filter_complex", chain, "-map", "[o]"])
	else:
		args.append_array(["-af", chain])




	var ziel_rate: int = mini(int(wav.mix_rate), 48000)
	var grenze: = ausgabe_grenze(wav, fx)
	args.append_array(["-c:a", "pcm_s16le", "-ar", str(ziel_rate), "-t", "%.3f" % grenze, out_path])
	var out: = []
	var code: = OS.execute(PackLoader.ffmpeg_path(), PackLoader.ffmpeg_nur_dateien(PackedStringArray(args)), out, true)
	if PackLoader.nicht_gestartet(code, out):
		PackLoader.startfehler_melden(PackLoader.ffmpeg_path())
	var res: AudioStreamWAV = null
	if code == 0 and FileAccess.file_exists(out_path):
		res = AudioStreamWAV.load_from_file(out_path)
	if res == null:
		push_error("[VoiceFx] '%s' fehlgeschlagen (code %d): %s" % [fx, code, "\n".join(out)])
	elif res.get_length() >= grenze - 0.01:
		push_error("[VoiceFx] '%s' erst an der Ausgabegrenze %.1f s beendet" % [fx, grenze])
	DirAccess.remove_absolute(in_path)
	DirAccess.remove_absolute(out_path)
	return res if res != null else wav




func autotune_blocking(wav: AudioStreamWAV, staerke: Dictionary = {}) -> AudioStreamWAV:
	var kern: = Autotune.new()
	kern.hysterese = float(staerke.get("hysterese", AUTOTUNE_HYSTERESE))
	kern.skala = PackedInt32Array(staerke.get("skala", AUTOTUNE_SKALA))
	kern.weite = float(staerke.get("weite", AUTOTUNE_WEITE))
	kern.min_ton_rahmen = int(staerke.get("min_ton_rahmen", AUTOTUNE_MIN_TON))
	_kerne_lock.lock()
	_kerne.append(kern)
	_kerne_lock.unlock()
	var t0: = Time.get_ticks_msec()
	var res: AudioStreamWAV = kern.wav_verarbeiten(wav)
	_kerne_lock.lock()
	_kerne.erase(kern)
	_kerne_lock.unlock()
	if kern.abbrechen:
		print("[VoiceFx] autotune: abgebrochen nach %d ms" % (Time.get_ticks_msec() - t0))
		return wav
	if res == null:
		push_error("[VoiceFx] autotune: Take nicht lesbar (Format %d, %d Hz)" % [wav.format, wav.mix_rate])
		return wav



	print("[VoiceFx] autotune: %.2f s Take in %d ms, %d stimmhafte Abschnitte" % [
		wav.get_length(), Time.get_ticks_msec() - t0, int(kern.stats.get("abschnitte", 0))])
	return res




func autotune_abbrechen() -> void :
	_kerne_lock.lock()
	for k in _kerne:
		k.abbrechen = true
	_kerne_lock.unlock()

func label(fx: String) -> String:
	for e in LIST:
		if e.id == fx:
			return e.label
	return "NORMAL"


func icon(fx: String) -> String:
	for e in LIST:
		if e.id == fx:
			return e.icon
	return "res://ui/icons/fx_normal.png"
