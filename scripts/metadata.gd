class_name MetaData
extends RefCounted

## Loader lapisan metadata (data/*.json): locale + tema.
## Bahasa/tema baru = tambah file JSON, tanpa rombak kode.
## Fallback teks: bahasa aktif -> id -> kunci mentah (terlihat di QC,
## tidak diam-diam kosong). Tema tak dikenal -> medieval.

const LANGUAGES := ["id", "en"]
const THEMES := ["medieval", "natal"]
const DEFAULT_LANGUAGE := "id"
const DEFAULT_THEME := "medieval"

static var _language := DEFAULT_LANGUAGE
static var _theme_id := DEFAULT_THEME
static var _locales := {}  # lang -> Dictionary
static var _theme := {}
static var _titles: Array = []  # definisi data/titles.json (lazy)
static var _skins: Array = []
static var _mounts: Array = []  # definisi data/skins.json (lazy)
static var _skin_tex_cache := {}  # path override -> Texture2D


static func _load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_warning("Metadata hilang: " + path)
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_warning("Metadata tak terbaca: " + path)
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	return parsed if parsed is Dictionary else {}


static func _locale(lang: String) -> Dictionary:
	if not _locales.has(lang):
		_locales[lang] = _load_json("res://data/locales/%s.json" % lang)
	return _locales[lang]


static func set_language(lang: String) -> String:
	_language = lang if lang in LANGUAGES else DEFAULT_LANGUAGE
	_locale(_language)
	_locale(DEFAULT_LANGUAGE)
	return _language


static func language() -> String:
	return _language


static func t(key: String, params: Dictionary = {}) -> String:
	var text := str(_locale(_language).get(key, ""))
	if text == "" and _language != DEFAULT_LANGUAGE:
		text = str(_locale(DEFAULT_LANGUAGE).get(key, ""))
	if text == "":
		return key
	for p in params:
		text = text.replace("{%s}" % str(p), str(params[p]))
	return text


static func set_theme(theme_id: String) -> String:
	_theme_id = theme_id if theme_id in THEMES else DEFAULT_THEME
	_theme = _load_json("res://data/themes/%s.json" % _theme_id)
	if _theme.is_empty() and _theme_id != DEFAULT_THEME:
		_theme_id = DEFAULT_THEME
		_theme = _load_json("res://data/themes/%s.json" % DEFAULT_THEME)
	return _theme_id


static func theme_id() -> String:
	return _theme_id


static func theme() -> Dictionary:
	if _theme.is_empty():
		set_theme(_theme_id)
	return _theme


static func palette_color(name: String, fallback: Color) -> Color:
	var palette: Dictionary = theme().get("palette", {})
	var hex := str(palette.get(name, ""))
	return Color.html(hex) if hex.begins_with("#") else fallback


static func decoration_paths() -> Array:
	# Path aset dekorasi tema aktif (natal: untaian lampu, salju tepi,
	# pohon, topi Santa, dst. dari assets.overrides/decorations).
	var assets: Dictionary = theme().get("assets", {})
	var out: Array = []
	for section in ["decorations", "overrides"]:
		var entries: Variant = assets.get(section, {})
		if entries is Dictionary:
			for k in entries:
				var path := str(entries[k])
				if path.begins_with("res://") and ResourceLoader.exists(path) \
						and path not in out:
					out.append(path)
	return out


# --- Title Heri (data/titles.json, docs/TITLES-DRAFT.md) ---
# Title aktif = tier tertinggi yang syarat unlock generiknya terpenuhi,
# diturunkan dari save setiap kali ditanya (tanpa field current_title,
# retroaktif untuk save lama). Tanpa unlock = selalu terbuka.

static func mounts() -> Array:
	if _mounts.is_empty():
		var raw: Variant = _load_json("res://data/equipment.json").get("mounts", [])
		_mounts = raw if raw is Array else []
	return _mounts


static func mount_by_id(id: String) -> Dictionary:
	for m in mounts():
		if m is Dictionary and str(m.get("id", "")) == id:
			return m
	return mounts()[0] if not mounts().is_empty() else {}


static func titles() -> Array:
	if _titles.is_empty():
		var raw: Variant = _load_json("res://data/titles.json").get("titles", [])
		_titles = raw if raw is Array else []
	return _titles


static func _unlock_met(unlock: Dictionary, save: Dictionary) -> bool:
	var value: Variant = save.get(str(unlock.get("field", "")), 0)
	if unlock.has("key"):
		value = (value as Dictionary).get(str(unlock["key"]), 0) \
			if value is Dictionary else 0
	var num := 0.0
	if value is bool:
		num = 1.0 if value else 0.0
	elif value is int or value is float:
		num = float(value)
	return num >= float(unlock.get("gte", 1))


static func active_title(save: Dictionary) -> Dictionary:
	var best: Dictionary = {}
	for entry in titles():
		if not (entry is Dictionary):
			continue
		var unlock: Variant = entry.get("unlock", {})
		if unlock is Dictionary and not unlock.is_empty() \
				and not _unlock_met(unlock, save):
			continue
		if int(entry.get("tier", 0)) > int(best.get("tier", 0)):
			best = entry
	return best


static func active_title_id(save: Dictionary) -> String:
	return str(active_title(save).get("id", "kang_paket"))


static func active_title_label(save: Dictionary) -> String:
	var entry := active_title(save)
	return t(str(entry.get("label_key", "title.kang_paket")))


# --- Skin MC (data/skins.json, docs/SKIN-MC.md) ---
# MC bebas ganti skin: satu skeleton manusia bersama, skin mengganti
# set part skeleton + aset slot (outfit/portrait/adegan hasil/CG).
# Resolusi slot: override skin -> fallback canon pemanggil. Skin baru
# cukup mengisi slot yang diganti; slot kosong tetap canon, jadi
# sprite cutscene sekali pakai tidak menghalangi ganti skin.

static func skins() -> Array:
	if _skins.is_empty():
		var raw: Variant = _load_json("res://data/skins.json").get("skins", [])
		_skins = raw if raw is Array else []
	return _skins


static func skin_entry(skin_id: String) -> Dictionary:
	for entry in skins():
		if entry is Dictionary and str(entry.get("id", "")) == skin_id:
			return entry
	for entry in skins():
		if entry is Dictionary and str(entry.get("id", "")) == "canon":
			return entry
	return {}


static func valid_skin_id(skin_id: String) -> String:
	return str(skin_entry(skin_id).get("id", "canon"))


static func skin_skeleton_character(skin_id: String) -> String:
	return str(skin_entry(skin_id).get("skeleton_character", "heri"))


static func skin_override_path(skin_id: String, slot: String) -> String:
	var overrides: Variant = skin_entry(skin_id).get("overrides", {})
	if overrides is Dictionary:
		return str(overrides.get(slot, ""))
	return ""


static func skin_texture(skin_id: String, slot: String,
		fallback: Texture2D) -> Texture2D:
	var path := skin_override_path(skin_id, slot)
	if path == "" or not ResourceLoader.exists(path):
		return fallback
	if not _skin_tex_cache.has(path):
		_skin_tex_cache[path] = load(path)
	return _skin_tex_cache[path]
