#!/usr/bin/env python3
"""Validasi metadata data/stages|enemies|events|packages.json.

Cek: id unik per file, stage 1-20 lengkap, pola kunci locale persis
(stage.<id>.title, event.<id>.label/.desc, package.<id>.label/.desc;
keberadaan kuncinya di locale dicek tools/validate_locales.py),
referensi silang stage -> enemy/boss/event/package dan
enemy -> base/projectile valid,
boss_id menunjuk entri is_boss, skala chart persis (Heri=1.0) dan
skala non-null masuk akal, bobot spawn positif, angka reward/exp/
damage/telegraph tidak negatif.

Metadata ini hasil ekstraksi perilaku scripts/*.gd (game belum
membacanya). Exit 0 = valid, 1 = ada error. Warning tidak menggagalkan.
Pakai: python3 tools/validate_stages.py [dir_data]
"""
import json
import sys
from pathlib import Path

# SCALE_CHART scripts/main.gd (keputusan pengguna v0.8.0)
SCALE_CHART = {"slime": 0.45, "goblin": 0.65, "wolf": 0.7, "bandit": 0.95,
               "wizard": 0.95, "guard": 1.15, "golem": 2.6, "demon_king": 2.2}
SCALE_MIN, SCALE_MAX = 0.1, 3.0  # golem 2.6 terbesar; di luar ini hampir pasti salah

errors: list[str] = []
warnings: list[str] = []


def err(msg: str) -> None:
    errors.append(msg)


def load(data_dir: Path, name: str) -> dict:
    path = data_dir / name
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except FileNotFoundError:
        err(f"{name}: file tidak ditemukan di {data_dir}")
    except json.JSONDecodeError as exc:
        err(f"{name}: JSON tidak valid: {exc}")
    return {}


def index_unique(items: list, label: str) -> dict:
    out = {}
    for item in items:
        iid = item.get("id")
        if iid is None:
            err(f"{label}: entri tanpa id: {item!r:.80}")
        elif iid in out:
            err(f"{label}: id duplikat {iid!r}")
        else:
            out[iid] = item
    return out


def check_nonnegative(owner: str, field: str, value) -> None:
    if value is not None and (not isinstance(value, (int, float)) or value < 0):
        err(f"{owner}: {field} harus angka >= 0 atau null, dapat {value!r}")


def main() -> int:
    root = Path(__file__).resolve().parent.parent
    data_dir = Path(sys.argv[1]) if len(sys.argv) > 1 else root / "data"

    stages_doc = load(data_dir, "stages.json")
    enemies_doc = load(data_dir, "enemies.json")
    events_doc = load(data_dir, "events.json")
    packages_doc = load(data_dir, "packages.json")
    if errors:
        return report()

    stages = stages_doc.get("stages", [])
    intro = stages_doc.get("intro_chapters", [])
    enemies = index_unique(enemies_doc.get("enemies", []), "enemies")
    events = index_unique(events_doc.get("events", []), "events")
    packages = index_unique(packages_doc.get("packages", []), "packages")
    index_unique(intro, "intro_chapters")

    # --- musuh: skala chart persis + masuk akal, referensi internal ---
    for eid, chart_scale in SCALE_CHART.items():
        if eid not in enemies:
            err(f"enemies: musuh chart {eid!r} hilang")
        elif enemies[eid].get("scale") != chart_scale:
            err(f"enemies[{eid}]: scale {enemies[eid].get('scale')} != chart {chart_scale}")
    for eid, e in enemies.items():
        scale = e.get("scale")
        if scale is None:
            warnings.append(f"enemies[{eid}]: scale null (di luar SCALE_CHART)")
        elif not (SCALE_MIN <= scale <= SCALE_MAX):
            err(f"enemies[{eid}]: scale {scale} di luar rentang masuk akal "
                f"[{SCALE_MIN}, {SCALE_MAX}] (Heri=1.0)")
        base = e.get("base_enemy_id")
        if base is not None and base not in enemies:
            err(f"enemies[{eid}]: base_enemy_id {base!r} tidak ada")
        proj = (e.get("attack_pattern") or {}).get("projectile_id")
        if proj is not None and proj not in enemies:
            err(f"enemies[{eid}]: projectile_id {proj!r} tidak ada")
        if e.get("is_boss") and base is None:
            err(f"enemies[{eid}]: boss tanpa base_enemy_id")
        check_nonnegative(f"enemies[{eid}]", "damage", e.get("damage"))
        check_nonnegative(f"enemies[{eid}]", "exp_mult", e.get("exp_mult"))
        tele = e.get("telegraph") or {}
        check_nonnegative(f"enemies[{eid}]", "telegraph.duration_s",
                          tele.get("duration_s"))
        for dur in tele.get("duration_s_per_phase") or []:
            check_nonnegative(f"enemies[{eid}]", "telegraph.duration_s_per_phase", dur)

    # --- paket & event: pola kunci lokalisasi persis konvensi locale ---
    for pid, p in packages.items():
        if p.get("name_key") != f"package.{pid}.label":
            err(f"packages[{pid}]: name_key harus 'package.{pid}.label', "
                f"bukan {p.get('name_key')!r}")
        if p.get("desc_key") != f"package.{pid}.desc":
            err(f"packages[{pid}]: desc_key harus 'package.{pid}.desc', "
                f"bukan {p.get('desc_key')!r}")
        if not p.get("traits"):
            err(f"packages[{pid}]: traits kosong")
        for trait, value in (p.get("traits") or {}).items():
            if not isinstance(value, (int, float)) or value <= 0:
                err(f"packages[{pid}]: traits.{trait} harus > 0, dapat {value!r}")
    for evid, ev in events.items():
        if ev.get("name_key") != f"event.{evid}.label":
            err(f"events[{evid}]: name_key harus 'event.{evid}.label', "
                f"bukan {ev.get('name_key')!r}")
        if ev.get("desc_key") != f"event.{evid}.desc":
            err(f"events[{evid}]: desc_key harus 'event.{evid}.desc', "
                f"bukan {ev.get('desc_key')!r}")
        for key in ("trigger", "effect"):
            if ev.get(key) in (None, ""):
                err(f"events[{evid}]: {key} kosong")

    # --- stage 1-20 lengkap + referensi silang ---
    stage_ids = [s.get("id") for s in stages]
    if sorted(i for i in stage_ids if isinstance(i, int)) != list(range(1, 21)):
        err(f"stages: id harus tepat 1..20, dapat {sorted(map(str, stage_ids))}")
    if len(stage_ids) != len(set(stage_ids)):
        err("stages: id duplikat")
    boss_stages = {}
    for s in stages:
        sid = s.get("id")
        owner = f"stages[{sid}]"
        if s.get("name_key") != f"stage.{sid}.title":
            err(f"{owner}: name_key harus 'stage.{sid}.title', "
                f"bukan {s.get('name_key')!r}")
        if s.get("package_id") not in packages:
            err(f"{owner}: package_id {s.get('package_id')!r} tidak ada di packages.json")
        if s.get("event_id") not in events:
            err(f"{owner}: event_id {s.get('event_id')!r} tidak ada di events.json")
        spawns = s.get("enemy_spawns") or []
        if not spawns:
            err(f"{owner}: enemy_spawns kosong")
        for spawn in spawns:
            if spawn.get("enemy_id") not in enemies:
                err(f"{owner}: enemy_id {spawn.get('enemy_id')!r} tidak ada di enemies.json")
            weight = spawn.get("weight")
            if weight is not None and (not isinstance(weight, (int, float)) or weight <= 0):
                err(f"{owner}: weight spawn {spawn.get('enemy_id')} harus > 0 atau null")
            if weight is None and not s.get("boss_id"):
                err(f"{owner}: weight null hanya untuk serangan boss")
        boss_id = s.get("boss_id")
        if boss_id is not None:
            if boss_id not in enemies:
                err(f"{owner}: boss_id {boss_id!r} tidak ada di enemies.json")
            elif not enemies[boss_id].get("is_boss"):
                err(f"{owner}: boss_id {boss_id!r} bukan entri is_boss")
            elif enemies[boss_id].get("stage_id") not in (None, sid):
                err(f"{owner}: boss {boss_id!r} stage_id-nya "
                    f"{enemies[boss_id].get('stage_id')}, bukan {sid}")
            boss_stages[sid] = boss_id
        rewards = s.get("rewards") or {}
        for field in ("coins_base", "coins_from_package",
                      "xp_completion_first_clear", "xp_completion_replay"):
            check_nonnegative(owner, f"rewards.{field}", rewards.get(field))
        if s.get("chapter") is None and isinstance(sid, int) and sid <= 4:
            warnings.append(f"{owner}: chapter null padahal stage intro")

    # boss di enemies harus terpakai tepat di satu stage
    used_bosses = list(boss_stages.values())
    for eid, e in enemies.items():
        if e.get("is_boss") and used_bosses.count(eid) != 1:
            err(f"enemies[{eid}]: boss terpakai {used_bosses.count(eid)}x di stages, harus 1x")

    # intro: flow_position unik & panel ada
    positions = [i.get("flow_position") for i in intro]
    if len(positions) != len(set(positions)):
        err("intro_chapters: flow_position duplikat")
    for seg in intro:
        if not seg.get("panel_count"):
            err(f"intro_chapters[{seg.get('id')}]: panel_count kosong/0")

    print(f"stages={len(stages)} intro={len(intro)} enemies={len(enemies)} "
          f"events={len(events)} packages={len(packages)} bosses={boss_stages}")
    return report()


def report() -> int:
    for w in warnings:
        print(f"WARN  {w}")
    for e in errors:
        print(f"ERROR {e}")
    print("VALID" if not errors else f"TIDAK VALID: {len(errors)} error")
    return 0 if not errors else 1


if __name__ == "__main__":
    sys.exit(main())
