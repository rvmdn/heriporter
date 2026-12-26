#!/usr/bin/env bash
# Build APK debug + AAB debug-signed (BUKAN siap upload Play).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TC="$HOME/workspace/toolchains"
export JAVA_HOME="$TC/jdk-17"
export PATH="$JAVA_HOME/bin:$PATH"  # apksigner butuh `java` di PATH
export ANDROID_HOME="$TC/android-sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
# Gradle/Java gagal CONNECT lewat proxy terautentikasi VM ini, jadi jalankan
# proxy lokal tanpa auth yang meneruskan dengan kredensial dari env.
unset JAVA_TOOL_OPTIONS || true
export GRADLE_USER_HOME="$HOME/.gradle"
mkdir -p "$HOME/.gradle"
PROXY_PID=""
if [ -n "${https_proxy:-}" ]; then
  python3 tools/proxy_forward.py 18080 > /tmp/heri-proxy-forward.log 2>&1 &
  PROXY_PID=$!
  trap '[ -n "$PROXY_PID" ] && kill $PROXY_PID 2>/dev/null || true' EXIT
  sleep 1
  cat > "$HOME/.gradle/gradle.properties" <<'EOF'
systemProp.http.proxyHost=127.0.0.1
systemProp.http.proxyPort=18080
systemProp.http.nonProxyHosts=localhost,127.0.0.1
systemProp.https.proxyHost=127.0.0.1
systemProp.https.proxyPort=18080
systemProp.https.nonProxyHosts=localhost,127.0.0.1
EOF
  export GRADLE_OPTS="-Xmx1536m -XX:MaxMetaspaceSize=512m -Dfile.encoding=US-ASCII -Djava.net.preferIPv4Stack=true -Dhttp.proxyHost=127.0.0.1 -Dhttp.proxyPort=18080 -Dhttps.proxyHost=127.0.0.1 -Dhttps.proxyPort=18080 -Dhttp.nonProxyHosts=localhost,127.0.0.1 -Dhttps.nonProxyHosts=localhost,127.0.0.1"
else
  rm -f "$HOME/.gradle/gradle.properties"
  export GRADLE_OPTS="-Xmx1536m -XX:MaxMetaspaceSize=512m -Dfile.encoding=US-ASCII -Djava.net.preferIPv4Stack=true"
fi
# Distribusi Gradle diunduh via curl (wrapper Java gagal lewat proxy).
if [ ! -s "$TC/downloads/gradle-8.14.5-bin.zip" ]; then
  curl -fL --retry 3 -o "$TC/downloads/gradle-8.14.5-bin.zip.part" \
    https://services.gradle.org/distributions/gradle-8.14.5-bin.zip
  mv "$TC/downloads/gradle-8.14.5-bin.zip.part" "$TC/downloads/gradle-8.14.5-bin.zip"
fi
GODOT="$TC/godot-4.8/Godot_v4.8-stable_linux.x86_64"
cd "$ROOT"
bash tools/setup_editor_settings.sh
if [ ! -f "$TC/maven-local/.mirror-complete" ]; then
  python3 -u tools/mirror_maven.py && touch "$TC/maven-local/.mirror-complete"
fi
bash tools/install_android_template.sh
# /tmp tmpfs kecil (512M) penuh saat apksigner menyalin APK;
# arahkan temp Java/Godot ke disk workspace.
export TMPDIR="$ROOT/.tmp-build"
export _JAVA_OPTIONS="-Djava.io.tmpdir=$ROOT/.tmp-build"
mkdir -p "$TMPDIR" builds
echo "== Export APK debug =="
"$GODOT" --headless --path . --export-debug "Android APK Debug" builds/heri-porter-debug.apk
echo "== Export AAB (debug-signed, bukan siap upload) =="
"$GODOT" --headless --path . --export-debug "Android AAB (belum siap upload)" \
  builds/heri-porter-debug-signed.aab
echo "== Verifikasi =="
AAPT="$ANDROID_HOME/build-tools/36.1.0/aapt2"
APKSIGNER="$ANDROID_HOME/build-tools/36.1.0/apksigner"
"$AAPT" dump badging builds/heri-porter-debug.apk | head -8 || true
"$APKSIGNER" verify --verbose builds/heri-porter-debug.apk | head -6 || true
ls -la builds/
sha256sum builds/heri-porter-debug.apk builds/heri-porter-debug-signed.aab
echo "BUILD-ANDROID-SELESAI"
