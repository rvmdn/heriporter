#!/usr/bin/env python3
"""Validasi data/characters.json dan data/codex.json.

Cek: JSON valid, field wajib & tipe, id unik, name_key/desc_key sesuai pola,
aset non-null (portrait/chibi/sprite) ada di disk, portrait_target/chibi_target
+ asset_status (ready/sheet_cek/pending) konsisten dengan file nyata, roster
karakter utama + monster wajib lengkap, skala 0.1-4.0,
canon_status valid, kategori codex valid, referensi character_id valid,
dan tidak ada spoiler rahasia Season 1 yang bocor ke metadata.

Pemakaian: python3 tools/validate_metadata.py [--root DIR]
Exit code 0 bila lolos, 1 bila ada error.
"""
import argparse
import json
import re
import sys
from pathlib import Path

CANON_STATUSES = {"LOCKED", "PROPOSED", "OPEN", "DRAFT"}
CODEX_CATEGORIES = {"monster", "bos", "region", "jenderal", "party", "istana"}
ASSET_FIELDS = ("portrait", "chibi", "sprite")
ASSET_STATUSES = {"ready", "sheet_cek", "pending"}
# Roster wajib arahan pengguna 2026-12-26: karakter utama + monster codex.
REQUIRED_CHARACTER_IDS = {
    "heri", "wanita_desa", "anak_desa", "penjaga_gerbang",  # Heri + trio desa
    "kakak_bumi", "kakak_ipar_bumi", "keponakan_bumi",  # keluarga bumi
    "pemimpin_bumi", "raja_isekai", "ratu_isekai",  # pemimpin bumi, raja, ratu isekai saja
    "heroine_putri", "istri_muda_raja",
    "slime", "slime_besar", "goblin", "serigala", "bandit", "penyihir",
    "kesatria_hitam", "golem", "raja_iblis",
}
# Frasa spoiler yang tidak boleh tampil di metadata publik Season 1.
FORBIDDEN_PHRASES = ("pemindah", "multiverse teleporter", "pelaku pemindahan")
ID_RE = re.compile(r"^[a-z0-9_]+$")


def load_json(path, errors):
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except FileNotFoundError:
        errors.append(f"{path}: file tidak ditemukan")
    except json.JSONDecodeError as exc:
        errors.append(f"{path}: JSON tidak valid ({exc})")
    return None


def check_no_spoiler(obj, where, errors):
    if isinstance(obj, str):
        low = obj.lower()
        for phrase in FORBIDDEN_PHRASES:
            if phrase in low:
                errors.append(f"{where}: mengandung frasa spoiler terlarang {phrase!r}")
    elif isinstance(obj, dict):
        for value in obj.values():
            check_no_spoiler(value, where, errors)
    elif isinstance(obj, list):
        for value in obj:
            check_no_spoiler(value, where, errors)


def validate_characters(root, data, errors):
    chars = data.get("characters") if isinstance(data, dict) else None
    if not isinstance(chars, list) or not chars:
        errors.append("characters.json: 'characters' harus list non-kosong")
        return set()
    ids = set()
    for i, c in enumerate(chars):
        where = f"characters[{i}]"
        if not isinstance(c, dict):
            errors.append(f"{where}: harus object")
            continue
        cid = c.get("id")
        if not isinstance(cid, str) or not ID_RE.match(cid):
            errors.append(f"{where}: id tidak valid: {cid!r}")
            continue
        where = f"character {cid!r}"
        if cid in ids:
            errors.append(f"{where}: id duplikat")
        ids.add(cid)
        if c.get("name_key") != f"char.{cid}.name":
            errors.append(f"{where}: name_key harus 'char.{cid}.name', dapat {c.get('name_key')!r}")
        for field in ASSET_FIELDS:
            if field not in c:
                errors.append(f"{where}: field {field!r} hilang (pakai null bila aset belum ada)")
                continue
            value = c[field]
            if value is None:
                continue
            if not isinstance(value, str) or not value:
                errors.append(f"{where}: {field} harus string path atau null")
                continue
            rel = Path(value)
            if rel.is_absolute() or ".." in rel.parts:
                errors.append(f"{where}: {field} harus path relatif di dalam proyek: {value!r}")
            elif not (root / rel).is_file():
                errors.append(f"{where}: {field} tidak ada di disk: {value!r}")
        for field in ("portrait_target", "chibi_target"):
            value = c.get(field)
            if not isinstance(value, str) or not value:
                errors.append(f"{where}: {field} harus string path konvensi final")
            elif Path(value).is_absolute() or ".." in Path(value).parts:
                errors.append(f"{where}: {field} harus path relatif di dalam proyek: {value!r}")
        status = c.get("asset_status")
        if not isinstance(status, dict) or set(status) != {"portrait", "chibi"}:
            errors.append(f"{where}: asset_status harus object {{portrait, chibi}}")
        else:
            for field in ("portrait", "chibi"):
                st = status[field]
                if st not in ASSET_STATUSES:
                    errors.append(f"{where}: asset_status.{field} {st!r} tidak valid")
                elif st == "pending" and c.get(field) is not None:
                    errors.append(f"{where}: asset_status.{field}=pending tapi {field} non-null")
                elif st in ("ready", "sheet_cek") and not c.get(field):
                    errors.append(f"{where}: asset_status.{field}={st} tapi {field} null")
                elif st == "ready" and c.get(field) != c.get(f"{field}_target"):
                    errors.append(
                        f"{where}: asset_status.{field}=ready tapi {field} != {field}_target "
                        "(file final belum di path konvensi; pakai sheet_cek)"
                    )
                elif st == "pending" and isinstance(c.get(f"{field}_target"), str) \
                        and (root / c[f"{field}_target"]).is_file():
                    errors.append(
                        f"{where}: asset_status.{field}=pending tapi file target sudah ada: "
                        f"{c[f'{field}_target']!r} (perbarui metadata)"
                    )
        scale = c.get("scale")
        if not isinstance(scale, (int, float)) or isinstance(scale, bool):
            errors.append(f"{where}: scale harus angka, dapat {scale!r}")
        elif not 0.1 <= scale <= 4.0:
            errors.append(f"{where}: scale {scale} di luar rentang 0.1-4.0")
        palette = c.get("palette")
        if not isinstance(palette, list) or not palette or not all(
            isinstance(p, str) and p for p in palette
        ):
            errors.append(f"{where}: palette harus list string non-kosong")
        if not isinstance(c.get("role"), str) or not c["role"]:
            errors.append(f"{where}: role harus string non-kosong")
        lock = c.get("design_lock")
        if not isinstance(lock, dict) or lock.get("status") != "LOCKED":
            errors.append(f"{where}: design_lock.status harus LOCKED")
        else:
            ref = lock.get("reference")
            if not isinstance(ref, str) or not (root / ref).is_file():
                errors.append(f"{where}: design_lock.reference tidak ada di disk: {ref!r}")
            mh = lock.get("must_have")
            if not isinstance(mh, list) or not mh or not all(isinstance(x, str) and x for x in mh):
                errors.append(f"{where}: design_lock.must_have harus list string non-kosong")
        if c.get("canon_status") not in CANON_STATUSES:
            errors.append(
                f"{where}: canon_status {c.get('canon_status')!r} tidak valid "
                f"(pilih dari {sorted(CANON_STATUSES)})"
            )
    missing = REQUIRED_CHARACTER_IDS - ids
    if missing:
        errors.append(f"characters.json: roster wajib hilang: {sorted(missing)}")
    return ids


def validate_codex(data, character_ids, errors):
    entries = data.get("entries") if isinstance(data, dict) else None
    if not isinstance(entries, list) or not entries:
        errors.append("codex.json: 'entries' harus list non-kosong")
        return 0
    ids = set()
    for i, e in enumerate(entries):
        where = f"entries[{i}]"
        if not isinstance(e, dict):
            errors.append(f"{where}: harus object")
            continue
        eid = e.get("id")
        if not isinstance(eid, str) or not ID_RE.match(eid):
            errors.append(f"{where}: id tidak valid: {eid!r}")
            continue
        where = f"codex {eid!r}"
        if eid in ids:
            errors.append(f"{where}: id duplikat")
        ids.add(eid)
        if e.get("category") not in CODEX_CATEGORIES:
            errors.append(
                f"{where}: category {e.get('category')!r} tidak valid "
                f"(pilih dari {sorted(CODEX_CATEGORIES)})"
            )
        if e.get("name_key") != f"codex.{eid}.name":
            errors.append(f"{where}: name_key harus 'codex.{eid}.name', dapat {e.get('name_key')!r}")
        if e.get("desc_key") != f"codex.{eid}.desc":
            errors.append(f"{where}: desc_key harus 'codex.{eid}.desc', dapat {e.get('desc_key')!r}")
        if e.get("canon_status") not in CANON_STATUSES:
            errors.append(
                f"{where}: canon_status {e.get('canon_status')!r} tidak valid "
                f"(pilih dari {sorted(CANON_STATUSES)})"
            )
        char_id = e.get("character_id")
        if char_id is not None and char_id not in character_ids:
            errors.append(f"{where}: character_id {char_id!r} tidak ada di characters.json")
    return len(entries)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--root",
        type=Path,
        default=Path(__file__).resolve().parent.parent,
        help="root proyek (default: parent dari tools/)",
    )
    args = parser.parse_args()
    root = args.root
    errors = []
    characters = load_json(root / "data" / "characters.json", errors)
    codex = load_json(root / "data" / "codex.json", errors)
    character_ids = set()
    n_entries = 0
    if characters is not None:
        check_no_spoiler(characters, "characters.json", errors)
        character_ids = validate_characters(root, characters, errors)
    if codex is not None:
        check_no_spoiler(codex, "codex.json", errors)
        n_entries = validate_codex(codex, character_ids, errors)
    if errors:
        print(f"GAGAL: {len(errors)} error")
        for err in errors:
            print(f"  - {err}")
        return 1
    print(
        f"OK: {len(character_ids)} karakter, {n_entries} entri codex; "
        "semua aset non-null ada, skala/canon/referensi valid."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
