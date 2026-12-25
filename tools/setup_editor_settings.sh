#!/usr/bin/env bash
# Tulis path JDK/Android SDK/debug keystore ke editor settings Godot 4.8.
set -euo pipefail
TC="$HOME/workspace/toolchains"
F="$HOME/.config/godot/editor_settings-4.8.tres"
mkdir -p "$(dirname "$F")"
if [ ! -f "$F" ]; then
  printf '[gd_resource type="EditorSettings" format=3]\n\n[resource]\n' > "$F"
fi
python3 - "$F" "$TC" <<'PY'
import re, sys
path, tc = sys.argv[1], sys.argv[2]
s = open(path).read()
settings = {
    "export/android/java_sdk_path": f"{tc}/jdk-17",
    "export/android/android_sdk_path": f"{tc}/android-sdk",
    "export/android/debug_keystore": f"{tc}/debug.keystore",
    "export/android/debug_keystore_user": "androiddebugkey",
    "export/android/debug_keystore_pass": "android",
}
for key, val in settings.items():
    line = f'{key} = "{val}"'
    if re.search(rf"^{re.escape(key)} = .*$", s, re.M):
        s = re.sub(rf"^{re.escape(key)} = .*$", line, s, flags=re.M)
    else:
        s = s.rstrip("\n") + "\n" + line + "\n"
open(path, "w").write(s)
print("editor settings diperbarui:", path)
PY
grep -E "^export/android" "$F"
