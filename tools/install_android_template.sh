#!/usr/bin/env bash
# Pasang Android build template Godot 4.8 ke proyek (untuk Gradle build/AAB).
# Setara menu Project > Install Android Build Template di editor.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TPL="$HOME/.local/share/godot/export_templates/4.8.stable"
SRC="$TPL/android_source.zip"
if [ ! -f "$SRC" ]; then
  echo "android_source.zip tidak ditemukan di $TPL — jalankan install-toolchain.sh dulu" >&2
  exit 1
fi
mkdir -p "$ROOT/android/build"
rm -rf "$ROOT/android/build"
mkdir -p "$ROOT/android/build"
# android_source.zip Godot 4.8 berisi langsung isi folder build/
# (build.gradle, config.gradle, gradlew, src/, ...).
unzip -o -q "$SRC" -d "$ROOT/android/build"
if [ ! -f "$ROOT/android/build/build.gradle" ]; then
  echo "Struktur android_source.zip tidak terduga:" >&2
  ls "$ROOT/android/build" >&2
  exit 1
fi
printf '4.8.stable\n' > "$ROOT/android/.build_version"
# Template Godot 4.8 meng-hardcode screenOrientation="landscape" di manifest
# (dataLib/src/main + src/debug) dan menimpa screen/orientation=1 (portrait)
# dari export_presets.cfg — bug v0.13.1 tampil landscape di HP fisik.
# Game ini portrait; paksa portrait setiap template dipasang ulang.
grep -rl 'android:screenOrientation="landscape"' "$ROOT/android/build" \
  --include='AndroidManifest.xml' | while read -r manifest; do
  sed -i 's/android:screenOrientation="landscape"/android:screenOrientation="portrait"/g' "$manifest"
  echo "screenOrientation portrait: ${manifest#$ROOT/}"
done
if grep -rq 'android:screenOrientation="landscape"' "$ROOT/android/build" \
    --include='AndroidManifest.xml'; then
  echo "Masih ada screenOrientation landscape di template!" >&2
  exit 1
fi
# Pakai distribusi Gradle lokal bila tersedia (wrapper gagal lewat proxy VM).
GRADLE_ZIP="$HOME/workspace/toolchains/downloads/gradle-8.14.5-bin.zip"
if [ -s "$GRADLE_ZIP" ]; then
  sed -i "s|^distributionUrl=.*|distributionUrl=file\\://$GRADLE_ZIP|" \
    "$ROOT/android/build/gradle/wrapper/gradle-wrapper.properties"
fi
# RAM VM terbatas: turunkan heap Gradle dari default template.
# daemon=false + jvmargs yang sama persis dengan GRADLE_OPTS di
# build_android.sh agar Gradle jalan in-process (socket daemon lokal
# gagal di VM ini: client tidak bisa menerima pesan dari daemon).
sed -i 's|^org.gradle.jvmargs=.*|org.gradle.jvmargs=-Xmx1536m -XX:MaxMetaspaceSize=512m -Dfile.encoding=US-ASCII -Djava.net.preferIPv4Stack=true|' \
  "$ROOT/android/build/gradle.properties"
touch "$ROOT/android/build/.gdignore"
echo "Android build template terpasang di $ROOT/android/build"
grep -E "compileSdk|targetSdk|minSdk" "$ROOT/android/build/config.gradle" || true

printf 'org.gradle.workers.max=2\norg.gradle.parallel=false\norg.gradle.daemon=false\n' >> "$ROOT/android/build/gradle.properties"

# Repo Maven lokal (mirror via curl) + offline: Java tidak bisa lewat proxy VM.
MAVEN_LOCAL="$HOME/workspace/toolchains/maven-local"
if [ -d "$MAVEN_LOCAL" ]; then
  python3 - "$ROOT" "$MAVEN_LOCAL" <<'PYEOF'
import sys
root, repo = sys.argv[1], sys.argv[2]
for rel in ("android/build/settings.gradle", "android/build/build.gradle"):
    path = f"{root}/{rel}"
    s = open(path).read()
    if "maven-local" not in s:
        s = s.replace("repositories {",
                      f"repositories {{\n        maven {{ url = uri('file://{repo}') }}", 1)
        open(path, "w").write(s)
print("repo Maven lokal disisipkan ke template")
PYEOF
  printf 'org.gradle.offline=true\n' >> "$ROOT/android/build/gradle.properties"
fi
