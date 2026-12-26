#!/usr/bin/env python3
"""Validasi locale + tema + cek silang kunci data -> locale.

Cek:
- data/locales/id.json dan en.json: JSON objek string->string, tanpa
  kunci duplikat, himpunan kunci identik, placeholder {...} cocok
  (multiset) di setiap pasangan kunci;
- semua field *_key di data/**/*.json (di luar data/locales/) harus
  resolve di KEDUA locale; kunci yang hilang = gagal, bukan peringatan;
- data/themes/*.json: skema identik antar-tema (medieval = natal = ...),
  semua string diawali '#' adalah hex valid #RRGGBB, dan aset yang
  dirujuk benar-benar ada: path res:// (assets.ui_dir/bg_dir,
  assets.overrides, assets.decorations bila ada) serta nama prop di
  decoration.props (dicari sebagai <prop>.png di bawah assets/).
  assets.overrides/decorations adalah peta bebas nama->path: isinya
  boleh beda antar-tema dan boleh kosong (mis. medieval), yang wajib
  sama adalah keberadaan field dan tipe nilainya.

Pakai: python3 tools/validate_locales.py [--root DIR]
Keluar 0 bila valid, 1 bila ada kesalahan.
"""

import argparse
import json
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

HEX_RE = re.compile(r"^#[0-9A-Fa-f]{6}$")
PLACEHOLDER_RE = re.compile(r"\{([A-Za-z0-9_]+)\}")
# Field peta bebas di tema: kunci di dalamnya nama aset, bukan skema.
FREE_MAP_PATHS = {"assets.overrides", "assets.decorations"}


def load_json(path, errors):
    """Muat JSON; kunci duplikat di objek mana pun adalah error."""
    duplicates = []

    def hook(pairs):
        obj = {}
        for key, value in pairs:
            if key in obj:
                duplicates.append(key)
            obj[key] = value
        return obj

    try:
        data = json.loads(path.read_text(encoding="utf-8"),
                          object_pairs_hook=hook)
    except FileNotFoundError:
        errors.append(f"{path}: file tidak ditemukan")
        return None
    except json.JSONDecodeError as exc:
        errors.append(f"{path}: JSON tidak valid ({exc})")
        return None
    for key in duplicates:
        errors.append(f"{path}: kunci duplikat {key!r}")
    return data


def placeholders(text):
    return Counter(PLACEHOLDER_RE.findall(text))


def validate_locales(root, errors):
    locales = {}
    for lang in ("id", "en"):
        path = root / "data" / "locales" / f"{lang}.json"
        data = load_json(path, errors)
        if data is None:
            locales[lang] = {}
            continue
        if not isinstance(data, dict):
            errors.append(f"{path}: root harus objek kunci->teks")
            locales[lang] = {}
            continue
        for key, value in data.items():
            if not isinstance(value, str):
                errors.append(
                    f"{path}: nilai {key!r} harus string, "
                    f"bukan {type(value).__name__}")
        locales[lang] = {k: v for k, v in data.items()
                         if isinstance(v, str)}

    id_keys, en_keys = set(locales["id"]), set(locales["en"])
    for key in sorted(id_keys - en_keys):
        errors.append(f"locale: kunci {key!r} ada di id, hilang di en")
    for key in sorted(en_keys - id_keys):
        errors.append(f"locale: kunci {key!r} ada di en, hilang di id")
    for key in sorted(id_keys & en_keys):
        id_ph = placeholders(locales["id"][key])
        en_ph = placeholders(locales["en"][key])
        if id_ph != en_ph:
            errors.append(
                f"locale: placeholder {key!r} beda: "
                f"id {sorted(id_ph.elements())} vs "
                f"en {sorted(en_ph.elements())}")
    return locales


def collect_referenced_keys(root, errors):
    """Semua nilai field *_key di data/**/*.json di luar locales/."""
    refs = defaultdict(list)  # kunci -> [sumber, ...]
    data_dir = root / "data"
    for path in sorted(data_dir.rglob("*.json")):
        if "locales" in path.relative_to(data_dir).parts:
            continue
        data = load_json(path, errors)
        if data is None:
            continue
        rel = path.relative_to(root)

        def walk(obj, where):
            if isinstance(obj, dict):
                for field, value in obj.items():
                    if field.endswith("_key"):
                        if not isinstance(value, str) or not value:
                            errors.append(
                                f"{rel}{where}.{field}: *_key harus "
                                f"string tidak kosong, dapat {value!r}")
                        else:
                            refs[value].append(f"{rel}{where}.{field}")
                    walk(value, f"{where}.{field}")
            elif isinstance(obj, list):
                for i, value in enumerate(obj):
                    walk(value, f"{where}[{i}]")

        walk(data, "")
    return refs


def type_name(value):
    if isinstance(value, bool):
        return "bool"
    if isinstance(value, (int, float)):
        return "number"
    if isinstance(value, str):
        return "string"
    if isinstance(value, list):
        return "list"
    if isinstance(value, dict):
        return "object"
    return "null"


def schema_of(value, path=""):
    """Struktur kunci+tipe; isi peta bebas & panjang list tidak dihitung."""
    if path in FREE_MAP_PATHS:
        kinds = {type_name(v) for v in value.values()} \
            if isinstance(value, dict) else set()
        return ("free_map", frozenset(kinds))
    if isinstance(value, dict):
        return ("object", frozenset(
            (key, schema_of(val, f"{path}.{key}" if path else key))
            for key, val in value.items()))
    if isinstance(value, list):
        return ("list", frozenset(schema_of(v, path) for v in value))
    return (type_name(value),)


def schema_diff(a, b, path=""):
    """Jelaskan beda skema a vs b sebagai daftar pesan."""
    if a == b:
        return []
    where = path or "(root)"
    if a[0] != b[0]:
        return [f"{where}: tipe {a[0]} vs {b[0]}"]
    if a[0] == "object":
        a_map, b_map = dict(a[1]), dict(b[1])
        prefix = f"{path}." if path else ""
        msgs = [f"{prefix}{k}: hanya di tema pertama"
                for k in sorted(a_map.keys() - b_map.keys())]
        msgs += [f"{prefix}{k}: hanya di tema kedua"
                 for k in sorted(b_map.keys() - a_map.keys())]
        for key in sorted(a_map.keys() & b_map.keys()):
            msgs += schema_diff(a_map[key], b_map[key],
                                f"{path}.{key}" if path else key)
        return msgs
    if a[0] == "free_map":
        # Peta kosong (mis. overrides medieval) cocok dengan tipe apa pun.
        if not a[1] or not b[1]:
            return []
        return [f"{where}: tipe nilai peta {sorted(a[1])} vs {sorted(b[1])}"]
    if a[0] == "list":
        if not a[1] or not b[1]:
            return []
        return [f"{where}: tipe elemen list beda"]
    return [f"{where}: skema beda"]


def check_res_path(root, value, where, errors):
    rel = value[len("res://"):]
    target = (root / rel).resolve()
    if root.resolve() not in target.parents and target != root.resolve():
        errors.append(f"{where}: path {value!r} di luar root proyek")
    elif not target.exists():
        errors.append(f"{where}: aset dirujuk tidak ada: {value}")


def validate_themes(root, errors):
    theme_dir = root / "data" / "themes"
    paths = sorted(theme_dir.glob("*.json"))
    if not paths:
        errors.append(f"{theme_dir}: tidak ada file tema")
        return 0
    # Nama prop -> ada <prop>.png di suatu tempat di bawah assets/.
    asset_stems = {p.stem for p in (root / "assets").rglob("*.png")} \
        if (root / "assets").is_dir() else set()

    themes = {}
    for path in paths:
        data = load_json(path, errors)
        if data is None:
            continue
        if not isinstance(data, dict):
            errors.append(f"{path}: root tema harus objek")
            continue
        themes[path.name] = data
        rel = path.relative_to(root)

        def walk(obj, where):
            if isinstance(obj, dict):
                for field, value in obj.items():
                    walk(value, f"{where}.{field}" if where else field)
            elif isinstance(obj, list):
                for i, value in enumerate(obj):
                    walk(value, f"{where}[{i}]")
            elif isinstance(obj, str):
                if obj.startswith("#") and not HEX_RE.match(obj):
                    errors.append(
                        f"{rel}:{where}: hex tidak valid {obj!r} "
                        "(harus #RRGGBB)")
                if obj.startswith("res://"):
                    check_res_path(root, obj, f"{rel}:{where}", errors)

        walk(data, "")

        assets = data.get("assets") if isinstance(data.get("assets"), dict) \
            else {}
        for field in ("overrides", "decorations"):
            mapping = assets.get(field)
            if mapping is None:
                continue
            if not isinstance(mapping, dict):
                errors.append(
                    f"{rel}: assets.{field} harus objek nama->path "
                    "(boleh kosong)")
                continue
            for name, value in mapping.items():
                if not isinstance(value, str) \
                        or not value.startswith("res://"):
                    errors.append(
                        f"{rel}: assets.{field}.{name} harus path res://, "
                        f"dapat {value!r}")
        decoration = data.get("decoration") \
            if isinstance(data.get("decoration"), dict) else {}
        for prop in decoration.get("props") or []:
            if prop not in asset_stems:
                errors.append(
                    f"{rel}: decoration.props {prop!r} tidak ditemukan "
                    f"sebagai {prop}.png di bawah assets/")

    names = sorted(themes)
    if names:
        base = names[0]
        base_schema = schema_of(themes[base])
        for name in names[1:]:
            for msg in schema_diff(base_schema, schema_of(themes[name])):
                errors.append(f"skema tema {base} vs {name}: {msg}")
    return len(themes)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--root", type=Path,
        default=Path(__file__).resolve().parent.parent,
        help="root proyek (default: parent dari tools/)")
    args = parser.parse_args()
    root = args.root
    errors = []

    locales = validate_locales(root, errors)
    refs = collect_referenced_keys(root, errors)
    missing = {lang: sorted(k for k in refs if k not in locales[lang])
               for lang in ("id", "en")}
    for key in sorted(set(missing["id"]) | set(missing["en"])):
        langs = [lang for lang in ("id", "en") if key in missing[lang]]
        errors.append(
            f"kunci hilang di {'+'.join(langs)}: {key!r} "
            f"(dirujuk {', '.join(refs[key])})")
    n_themes = validate_themes(root, errors)

    resolved = len(refs) - len(set(missing["id"]) | set(missing["en"]))
    print(f"locale id={len(locales['id'])} en={len(locales['en'])} kunci; "
          f"*_key dirujuk data={len(refs)} unik, resolve={resolved}, "
          f"hilang id={len(missing['id'])} en={len(missing['en'])}; "
          f"tema={n_themes}")
    if errors:
        print(f"TIDAK VALID: {len(errors)} kesalahan")
        for error in errors:
            print(f"  - {error}")
        return 1
    print("VALID: himpunan kunci id=en, placeholder cocok, semua *_key "
          "resolve di kedua locale, skema tema identik, hex valid, "
          "aset tema yang dirujuk ada.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
