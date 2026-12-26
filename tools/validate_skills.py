#!/usr/bin/env python3
"""Validasi data/skills.json (metadata 15 node skill tree hybrid).

Pemeriksaan:
- tepat 15 node, id unik, field wajib ada;
- cabang valid (Kabur Cepat / Licin-Mengelak / Porter Tangguh), 5 per cabang;
- prerequisites menunjuk node yang ada, tanpa duplikat/diri sendiri, tanpa siklus;
- unlock_level bilangan bulat >= 1;
- effects objek tidak kosong, nilai numerik/bool/null;
- icon null atau path (res:// atau relatif proyek) yang berkasnya ada;
- name_key/desc_key persis skill.<id>.label / skill.<id>.desc (konvensi locale);
- evolves_to null atau node yang ada, bukan diri sendiri, rantai tanpa siklus,
  dan evolusi yang ditetapkan: dash_porter -> teleportasi (unlock_level 5).

Pakai: python3 tools/validate_skills.py [path/skills.json]
Keluar 0 bila valid, 1 bila ada kesalahan.
"""

import json
import sys
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
VALID_BRANCHES = ("Kabur Cepat", "Licin-Mengelak", "Porter Tangguh")
EXPECTED_NODE_COUNT = 15
EXPECTED_PER_BRANCH = 5
REQUIRED_FIELDS = (
    "id",
    "branch",
    "prerequisites",
    "unlock_level",
    "effects",
    "icon",
    "name_key",
    "desc_key",
    "evolves_to",
)


def find_cycle(graph):
    """Kembalikan satu siklus sebagai daftar id, atau None bila asiklik."""
    WHITE, GRAY, BLACK = 0, 1, 2
    color = {node: WHITE for node in graph}
    stack = []

    def visit(node):
        color[node] = GRAY
        stack.append(node)
        for nxt in graph.get(node, []):
            if nxt not in color:
                continue
            if color[nxt] == GRAY:
                return stack[stack.index(nxt):] + [nxt]
            if color[nxt] == WHITE:
                found = visit(nxt)
                if found:
                    return found
        stack.pop()
        color[node] = BLACK
        return None

    for node in graph:
        if color[node] == WHITE:
            found = visit(node)
            if found:
                return found
    return None


def main(argv):
    path = Path(argv[1]) if len(argv) > 1 else PROJECT_ROOT / "data" / "skills.json"
    errors = []

    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except FileNotFoundError:
        print(f"ERROR: berkas tidak ditemukan: {path}")
        return 1
    except json.JSONDecodeError as exc:
        print(f"ERROR: JSON tidak valid di {path}: {exc}")
        return 1

    skills = data.get("skills") if isinstance(data, dict) else None
    if not isinstance(skills, list):
        print("ERROR: root harus objek dengan field 'skills' berupa daftar.")
        return 1

    if len(skills) != EXPECTED_NODE_COUNT:
        errors.append(
            f"jumlah node {len(skills)}, diharapkan {EXPECTED_NODE_COUNT}."
        )

    by_id = {}
    for i, node in enumerate(skills):
        if not isinstance(node, dict):
            errors.append(f"skills[{i}] bukan objek.")
            continue
        node_id = node.get("id")
        label = node_id if isinstance(node_id, str) and node_id else f"skills[{i}]"
        for field in REQUIRED_FIELDS:
            if field not in node:
                errors.append(f"{label}: field wajib '{field}' hilang.")
        if not isinstance(node_id, str) or not node_id:
            errors.append(f"{label}: id harus string tidak kosong.")
            continue
        if node_id in by_id:
            errors.append(f"{node_id}: id duplikat.")
        by_id[node_id] = node

    branch_counts = {branch: 0 for branch in VALID_BRANCHES}
    for node_id, node in by_id.items():
        branch = node.get("branch")
        if branch not in VALID_BRANCHES:
            errors.append(
                f"{node_id}: cabang {branch!r} tidak valid "
                f"(harus salah satu {', '.join(VALID_BRANCHES)})."
            )
        else:
            branch_counts[branch] += 1

        prereqs = node.get("prerequisites")
        if not isinstance(prereqs, list) or not all(
            isinstance(p, str) for p in prereqs or []
        ):
            errors.append(f"{node_id}: prerequisites harus daftar string.")
            prereqs = []
        if len(set(prereqs)) != len(prereqs):
            errors.append(f"{node_id}: prerequisites mengandung duplikat.")
        for prereq in prereqs:
            if prereq == node_id:
                errors.append(f"{node_id}: prerequisites menunjuk diri sendiri.")
            elif prereq not in by_id:
                errors.append(f"{node_id}: prasyarat '{prereq}' tidak ada.")

        unlock = node.get("unlock_level")
        if isinstance(unlock, bool) or not isinstance(unlock, int) or unlock < 1:
            errors.append(f"{node_id}: unlock_level harus bilangan bulat >= 1.")

        effects = node.get("effects")
        if not isinstance(effects, dict) or not effects:
            errors.append(f"{node_id}: effects harus objek tidak kosong.")
        else:
            for key, value in effects.items():
                if value is not None and not isinstance(value, (int, float, bool)):
                    errors.append(
                        f"{node_id}: effects.{key} harus numerik/bool/null, "
                        f"bukan {type(value).__name__}."
                    )

        icon = node.get("icon")
        if icon is not None:
            if not isinstance(icon, str) or not icon:
                errors.append(f"{node_id}: icon harus null atau path string.")
            else:
                rel = icon[len("res://"):] if icon.startswith("res://") else icon
                icon_path = (PROJECT_ROOT / rel).resolve()
                if PROJECT_ROOT.resolve() not in icon_path.parents:
                    errors.append(f"{node_id}: icon '{icon}' di luar root proyek.")
                elif not icon_path.is_file():
                    errors.append(f"{node_id}: berkas icon tidak ada: {icon}")

        if node.get("name_key") != f"skill.{node_id}.label":
            errors.append(
                f"{node_id}: name_key harus 'skill.{node_id}.label', "
                f"bukan {node.get('name_key')!r}."
            )
        if node.get("desc_key") != f"skill.{node_id}.desc":
            errors.append(
                f"{node_id}: desc_key harus 'skill.{node_id}.desc', "
                f"bukan {node.get('desc_key')!r}."
            )

        evolves_to = node.get("evolves_to")
        if evolves_to is not None:
            if evolves_to == node_id:
                errors.append(f"{node_id}: evolves_to menunjuk diri sendiri.")
            elif evolves_to not in by_id:
                errors.append(
                    f"{node_id}: evolves_to '{evolves_to}' tidak ada."
                )

    for branch, count in branch_counts.items():
        if count != EXPECTED_PER_BRANCH:
            errors.append(
                f"cabang '{branch}' berisi {count} node, "
                f"diharapkan {EXPECTED_PER_BRANCH}."
            )

    prereq_graph = {
        node_id: [p for p in node.get("prerequisites", []) if p in by_id]
        for node_id, node in by_id.items()
        if isinstance(node.get("prerequisites"), list)
    }
    cycle = find_cycle(prereq_graph)
    if cycle:
        errors.append("siklus prasyarat: " + " -> ".join(cycle))

    evolution_graph = {
        node_id: [node["evolves_to"]]
        for node_id, node in by_id.items()
        if node.get("evolves_to") in by_id
    }
    cycle = find_cycle(evolution_graph)
    if cycle:
        errors.append("siklus evolusi: " + " -> ".join(cycle))

    dash = by_id.get("dash_porter", {})
    teleport = by_id.get("teleportasi", {})
    if dash.get("evolves_to") != "teleportasi":
        errors.append("dash_porter.evolves_to harus 'teleportasi'.")
    if teleport.get("unlock_level") != 5:
        errors.append("teleportasi.unlock_level harus 5.")

    if errors:
        print(f"TIDAK VALID: {path} ({len(errors)} kesalahan)")
        for error in errors:
            print(f"  - {error}")
        return 1

    icons = sum(1 for node in by_id.values() if node.get("icon"))
    print(
        f"VALID: {path} — {len(by_id)} node "
        f"({', '.join(f'{b} {branch_counts[b]}' for b in VALID_BRANCHES)}), "
        f"{icons} ikon PNG, {len(by_id) - icons} ikon null (emoji), "
        "prasyarat & evolusi tanpa siklus."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
