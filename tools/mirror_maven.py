#!/usr/bin/env python3
"""Mirror dependensi Maven Gradle ke folder lokal via curl.

Alasan: Java/Gradle di VM ini tidak bisa CONNECT lewat proxy egress
terautentikasi (respons penolakan, bukan 407), sedangkan curl bisa.
Gradle kemudian membaca repo file:// ini secara offline.

Pemakaian: mirror_maven.py [group:artifact:version ...]
Tanpa argumen memakai seed bawaan Godot 4.8 Android template.
"""
import json
import os
import re
import subprocess
import sys
import xml.etree.ElementTree as ET

DEST = os.path.expanduser("~/workspace/toolchains/maven-local")
REPOS = [
    "https://dl.google.com/dl/android/maven2",
    "https://repo.maven.apache.org/maven2",
    "https://plugins.gradle.org/m2",
]
SEEDS = [
    "com.android.application:com.android.application.gradle.plugin:8.13.2",
    "com.android.library:com.android.library.gradle.plugin:8.13.2",
    "com.android.fused-library:com.android.fused-library.gradle.plugin:8.13.2",
    "com.android.asset-pack:com.android.asset-pack.gradle.plugin:8.13.2",
    "org.jetbrains.kotlin.android:org.jetbrains.kotlin.android.gradle.plugin:2.1.21",
    "androidx.fragment:fragment:1.8.6",
    "androidx.core:core-splashscreen:1.0.1",
    "androidx.documentfile:documentfile:1.1.0",
    "com.android.tools.build:aapt2:8.13.2-14304508",
    "com.google.j2objc:j2objc-annotations:3.0.0",
    "commons-codec:commons-codec:1.11",
    "commons-logging:commons-logging:1.2",
    "org.checkerframework:checker-qual:3.43.0",
    "org.jetbrains.kotlin:kotlin-stdlib-jdk8:1.8.0",
    "org.jetbrains.kotlin:kotlin-stdlib-common:2.1.21",
]
# Artefak classifier yang tidak muncul di POM/.module
CLASSIFIER_FILES = [
    ("com.android.tools.build", "aapt2", "8.13.2-14304508",
     "aapt2-8.13.2-14304508-linux.jar"),
]
NS = {"m": "http://maven.apache.org/POM/4.0.0"}


def path_for(g, a, v, filename):
    return os.path.join(DEST, g.replace(".", "/"), a, v, filename)


def fetch(g, a, v, filename):
    """Unduh file dari repo pertama yang punya. Return path atau None."""
    dest = path_for(g, a, v, filename)
    if os.path.exists(dest) and os.path.getsize(dest) > 0:
        return dest
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    rel = f"{g.replace('.', '/')}/{a}/{v}/{filename}"
    for repo in REPOS:
        r = subprocess.run(["curl", "-fsSL", "--retry", "2", "-o", dest + ".part",
                            f"{repo}/{rel}"], capture_output=True)
        if r.returncode == 0 and os.path.getsize(dest + ".part") > 0:
            os.rename(dest + ".part", dest)
            return dest
        if os.path.exists(dest + ".part"):
            os.remove(dest + ".part")
    return None


def text(el, tag):
    child = el.find(f"m:{tag}", NS)
    return child.text.strip() if child is not None and child.text else None


def subst(value, props):
    if not value:
        return value
    for _ in range(5):
        m = re.search(r"\$\{([^}]+)\}", value)
        if not m or m.group(1) not in props:
            break
        value = value.replace(m.group(0), props[m.group(1)])
    return value


def parse_pom(g, a, v, seen_parents):
    """Return (packaging, [deps]) dari POM, termasuk parent & BOM import."""
    pom = fetch(g, a, v, f"{a}-{v}.pom")
    if not pom:
        print(f"  POM TIDAK KETEMU {g}:{a}:{v}")
        return "jar", []
    root = ET.parse(pom).getroot()
    props = {"project.groupId": g, "project.artifactId": a, "project.version": v,
             "pom.groupId": g, "pom.version": v}
    props_el = root.find("m:properties", NS)
    if props_el is not None:
        for child in props_el:
            tag = child.tag.split("}")[-1]
            if child.text:
                props[tag] = child.text.strip()
    packaging = text(root, "packaging") or "jar"
    dm = {}
    deps = []

    parent = root.find("m:parent", NS)
    if parent is not None:
        pg, pa, pv = text(parent, "groupId"), text(parent, "artifactId"), text(parent, "version")
        if (pg, pa, pv) not in seen_parents:
            seen_parents.add((pg, pa, pv))
            _, parent_deps = parse_pom(pg, pa, pv, seen_parents)
            deps.extend(parent_deps)

    dm_el = root.find("m:dependencyManagement/m:dependencies", NS)
    if dm_el is not None:
        for dep in dm_el.findall("m:dependency", NS):
            dg = subst(text(dep, "groupId"), props)
            da = subst(text(dep, "artifactId"), props)
            dv = subst(text(dep, "version"), props)
            scope = text(dep, "scope")
            dtype = text(dep, "type") or "jar"
            if scope == "import" and dtype == "pom" and dv:
                # BOM: ambil dependencyManagement-nya sebagai versi default
                _, bom_deps = parse_pom(dg, da, dv, seen_parents)
                for bg, ba, bv in bom_deps:
                    dm.setdefault((bg, ba), bv)
                deps.append((dg, da, dv))
            elif dv:
                dm[(dg, da)] = dv

    deps_el = root.find("m:dependencies", NS)
    if deps_el is not None:
        for dep in deps_el.findall("m:dependency", NS):
            scope = text(dep, "scope") or "compile"
            if scope in ("test", "provided", "system"):
                continue
            if text(dep, "optional") == "true":
                continue
            dg = subst(text(dep, "groupId"), props)
            da = subst(text(dep, "artifactId"), props)
            dv = subst(text(dep, "version"), props) or dm.get((dg, da))
            if dg and da and dv and not dv.startswith("${"):
                # versi range: ambil batas bawah
                dv = dv.strip("[]()").split(",")[0].strip()
                if dv:
                    deps.append((dg, da, dv))
    return packaging, deps


def parse_module(g, a, v):
    mod = fetch(g, a, v, f"{a}-{v}.module")
    if not mod:
        return []
    try:
        data = json.load(open(mod))
    except (ValueError, OSError):
        return []
    deps = []
    for variant in data.get("variants", []):
        for f in variant.get("files", []):
            name = f.get("name")
            if name:
                fetch(g, a, v, name)
        if variant.get("name", "") not in ("apiElements", "runtimeElements",
                                           "jvmApiElements", "jvmRuntimeElements",
                                           "releaseApiElements", "releaseRuntimeElements",
                                           "debugApiElements", "debugRuntimeElements"):
            continue
        for dep in variant.get("dependencies", []):
            ver = dep.get("version", {})
            dv = ver.get("requires") or ver.get("prefers") or ver.get("strictly")
            if dv:
                deps.append((dep["group"], dep["module"], dv.strip("[]()").split(",")[0].strip()))
    return deps


def main():
    seeds = sys.argv[1:] or SEEDS
    queue = []
    for s in seeds:
        g, a, v = s.split(":")
        queue.append((g, a, v))
    done = set()
    queued = set(queue)
    missing = []
    while queue:
        g, a, v = queue.pop(0)
        if (g, a, v) in done:
            continue
        done.add((g, a, v))
        packaging, deps = parse_pom(g, a, v, set())
        deps += parse_module(g, a, v)
        if packaging in ("jar", "aar", "bundle"):
            ext = "aar" if packaging == "aar" else "jar"
            if not fetch(g, a, v, f"{a}-{v}.{ext}"):
                # coba ekstensi lain
                other = "jar" if ext == "aar" else "aar"
                if not fetch(g, a, v, f"{a}-{v}.{other}"):
                    missing.append(f"{g}:{a}:{v} ({packaging})")
        print(f"[{len(done)}] {g}:{a}:{v} ({packaging}) -> {len(deps)} deps")
        for dep in deps:
            if dep not in done and dep not in queued:
                queued.add(dep)
                queue.append(dep)
    for g, a, v, fn in CLASSIFIER_FILES:
        if not fetch(g, a, v, fn):
            missing.append(f"{g}:{a}:{v} {fn}")
    print(f"MIRROR-SELESAI artefak={len(done)} missing={len(missing)}")
    for m in missing:
        print("  MISSING", m)
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main())
