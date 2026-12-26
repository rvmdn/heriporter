#!/usr/bin/env python3
"""Validasi data/skins.json (skema skin bebas ganti, docs/SKIN-MC.md).

Cek: schema_version, default_skin ada di skins[], id skin unik, skin MC wajib
(canon/porter_isekai/kurir_bumi/kolor/porter_desa), 4 karakter prioritas wajib
(heri/penjaga_gerbang/wanita_desa/anak_desa) dan id-nya ada di
data/characters.json dengan skala sama, default_skin per karakter valid,
parts persis part_names, path part/full_ref non-null ada di disk dan relatif,
status konsisten (ready=semua part ada, pending=semua null, partial=campuran),
parts_target_dir mengikuti konvensi assets/skeleton_v4/<dir>, overrides
non-kosong menunjuk file nyata (prefix res:// ditoleransi).

Pemakaian: python3 tools/validate_skins.py [--root DIR]
Exit code 0 bila lolos, 1 bila ada error.
"""
import argparse
import json
import re
import sys
from pathlib import Path

REQUIRED_MC_SKINS = {"canon", "porter_isekai", "kurir_bumi", "kolor", "porter_desa"}
REQUIRED_CHARACTERS = {"heri", "penjaga_gerbang", "wanita_desa", "anak_desa"}
PART_NAMES = ["head", "torso", "arm_l", "arm_r", "leg_l", "leg_r"]
STATUSES = {"ready", "pending", "partial"}
ID_RE = re.compile(r"^[a-z0-9_]+$")


def load_json(path, errors):
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except FileNotFoundError:
        errors.append(f"{path}: file tidak ditemukan")
    except json.JSONDecodeError as exc:
        errors.append(f"{path}: JSON tidak valid ({exc})")
    return None


def check_path(root, value, where, errors):
    """Path aset non-null: harus relatif di dalam proyek dan ada di disk."""
    if not isinstance(value, str) or not value:
        errors.append(f"{where}: harus string path atau null, dapat {value!r}")
        return
    rel = value[len("res://"):] if value.startswith("res://") else value
    if Path(rel).is_absolute() or ".." in Path(rel).parts:
        errors.append(f"{where}: harus path relatif di dalam proyek: {value!r}")
    elif not (root / rel).is_file():
        errors.append(f"{where}: file tidak ada di disk: {value!r}")


def validate(root):
    errors = []
    data = load_json(root / "data" / "skins.json", errors)
    chars = load_json(root / "data" / "characters.json", errors)
    if not isinstance(data, dict):
        return errors, {}
    char_scale = {}
    if isinstance(chars, dict):
        for c in chars.get("characters", []):
            if isinstance(c, dict) and "id" in c:
                char_scale[c["id"]] = c.get("scale")

    if data.get("schema_version") != 2:
        errors.append(f"schema_version harus 2, dapat {data.get('schema_version')!r}")
    if data.get("part_names") != PART_NAMES:
        errors.append(f"part_names harus {PART_NAMES}, dapat {data.get('part_names')!r}")

    skins = data.get("skins")
    skin_ids = set()
    if not isinstance(skins, list) or not skins:
        errors.append("skins harus list non-kosong (dibaca scripts/metadata.gd)")
        skins = []
    for i, s in enumerate(skins):
        where = f"skins[{i}]"
        if not isinstance(s, dict):
            errors.append(f"{where}: harus object")
            continue
        sid = s.get("id")
        if not isinstance(sid, str) or not ID_RE.match(sid):
            errors.append(f"{where}: id tidak valid: {sid!r}")
            continue
        where = f"skin {sid!r}"
        if sid in skin_ids:
            errors.append(f"{where}: id duplikat")
        skin_ids.add(sid)
        if not s.get("skeleton_character"):
            errors.append(f"{where}: skeleton_character wajib (kontrak metadata.gd)")
        if not isinstance(s.get("overrides", {}), dict):
            errors.append(f"{where}: overrides harus object")
        else:
            for slot, path in s.get("overrides", {}).items():
                check_path(root, path, f"{where} overrides[{slot!r}]", errors)
        alias = s.get("alias_of")
        if alias is not None and alias not in REQUIRED_MC_SKINS:
            errors.append(f"{where}: alias_of {alias!r} bukan skin MC dikenal")
    missing = REQUIRED_MC_SKINS - skin_ids
    if missing:
        errors.append(f"skin MC wajib hilang: {sorted(missing)}")
    if data.get("default_skin") not in skin_ids:
        errors.append(f"default_skin {data.get('default_skin')!r} tidak ada di skins[]")

    characters = data.get("characters")
    if not isinstance(characters, dict):
        errors.append("characters harus object mapping karakter->skin->part")
        characters = {}
    missing = REQUIRED_CHARACTERS - set(characters)
    if missing:
        errors.append(f"karakter prioritas hilang: {sorted(missing)}")

    summary = {"ready": 0, "pending": 0, "partial": 0}
    for cid, entry in characters.items():
        where = f"character {cid!r}"
        if cid not in char_scale:
            errors.append(f"{where}: id tidak ada di data/characters.json")
        elif entry.get("scale") != char_scale[cid]:
            errors.append(
                f"{where}: scale {entry.get('scale')!r} != characters.json "
                f"{char_scale[cid]!r} (sinkronkan, jangan drift)")
        cskins = entry.get("skins") if isinstance(entry, dict) else None
        if not isinstance(cskins, dict) or not cskins:
            errors.append(f"{where}: skins harus object non-kosong")
            continue
        if entry.get("default_skin") not in cskins:
            errors.append(
                f"{where}: default_skin {entry.get('default_skin')!r} "
                f"tidak ada di skins karakter ini {sorted(cskins)}")
        if cid == "heri" and not REQUIRED_MC_SKINS <= set(cskins):
            errors.append(
                f"{where}: mapping MC harus memuat {sorted(REQUIRED_MC_SKINS)}, "
                f"dapat {sorted(cskins)}")
        for sid, skin in cskins.items():
            swhere = f"{where} skin {sid!r}"
            if not ID_RE.match(sid):
                errors.append(f"{swhere}: id skin tidak valid")
            parts = skin.get("parts") if isinstance(skin, dict) else None
            if not isinstance(parts, dict) or list(parts) != PART_NAMES:
                errors.append(f"{swhere}: parts harus persis {PART_NAMES} berurutan")
                continue
            present = 0
            for part, path in parts.items():
                if path is not None:
                    present += 1
                    check_path(root, path, f"{swhere} part {part!r}", errors)
            expected = ("ready" if present == len(PART_NAMES)
                        else "pending" if present == 0 else "partial")
            if skin.get("status") not in STATUSES:
                errors.append(f"{swhere}: status {skin.get('status')!r} tidak valid")
            elif skin["status"] != expected:
                errors.append(
                    f"{swhere}: status {skin['status']!r} tidak konsisten, "
                    f"{present}/{len(PART_NAMES)} part ada -> harus {expected!r}")
            else:
                summary[expected] += 1
            target = skin.get("parts_target_dir")
            if expected != "ready":
                if not isinstance(target, str) or not re.match(
                        r"^assets/skeleton_v4/[a-z0-9_]+$", target or ""):
                    errors.append(
                        f"{swhere}: skin belum ready wajib parts_target_dir "
                        f"'assets/skeleton_v4/<dir>', dapat {target!r}")
            if skin.get("full_ref") is not None:
                check_path(root, skin["full_ref"], f"{swhere} full_ref", errors)
    return errors, summary


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", default=str(Path(__file__).resolve().parent.parent))
    args = parser.parse_args()
    errors, summary = validate(Path(args.root))
    if errors:
        print(f"validate_skins: GAGAL ({len(errors)} error)")
        for e in errors:
            print(f"  - {e}")
        return 1
    print("validate_skins: OK — skin MC "
          f"{sorted(REQUIRED_MC_SKINS)}, karakter {sorted(REQUIRED_CHARACTERS)}, "
          f"set part ready={summary['ready']} partial={summary['partial']} "
          f"pending={summary['pending']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
