#!/usr/bin/env bash
# Build riproducibile della watchface Cortana HUD (WFF v1, resource-only).
# Requisiti: JDK 17+ (JAVA_HOME) e Android SDK con build-tools 34 e
# platforms;android-34 (ANDROID_HOME). Nessun percorso locale assoluto.
set -euo pipefail
cd "$(dirname "$0")"

: "${JAVA_HOME:?Imposta JAVA_HOME (JDK 17+)}"
: "${ANDROID_HOME:?Imposta ANDROID_HOME (Android SDK)}"
BUILD_TOOLS="${BUILD_TOOLS:-$ANDROID_HOME/build-tools/34.0.0}"
ANDROID_JAR="${ANDROID_JAR:-$ANDROID_HOME/platforms/android-34/android.jar}"
AAPT2="$BUILD_TOOLS/aapt2"
ZIPALIGN="$BUILD_TOOLS/zipalign"
APKSIGNER="$BUILD_TOOLS/apksigner"
KEYTOOL="$JAVA_HOME/bin/keytool"
export PATH="$JAVA_HOME/bin:$PATH"

SRC="app/src/main"
OUT="build"
mkdir -p "$OUT/compiled"

# Keystore locale (mai committato: vedi .gitignore).
KEYSTORE="${KEYSTORE:-$OUT/cortana-local.keystore}"
PASS_FILE="$OUT/.keystore-password"
if [ -z "${KEYSTORE_PASSWORD:-}" ]; then
  if [ ! -f "$PASS_FILE" ]; then
    head -c 24 /dev/urandom | base64 | tr -d '\n' > "$PASS_FILE"
    chmod 600 "$PASS_FILE"
  fi
  KEYSTORE_PASSWORD="$(cat "$PASS_FILE")"
fi
if [ ! -f "$KEYSTORE" ]; then
  "$KEYTOOL" -genkeypair -keystore "$KEYSTORE" -alias cortana \
    -keyalg RSA -keysize 2048 -validity 10000 \
    -storepass "$KEYSTORE_PASSWORD" -keypass "$KEYSTORE_PASSWORD" \
    -dname "CN=Cortana HUD, O=Personal, C=IT" >/dev/null
fi

# Compila le risorse e linka l'APK resource-only.
"$AAPT2" compile --dir "$SRC/res" -o "$OUT/compiled/res.zip"
"$AAPT2" link \
  -o "$OUT/watchface-cortana-unsigned.apk" \
  -I "$ANDROID_JAR" \
  --manifest "$SRC/AndroidManifest.xml" \
  --min-sdk-version 33 --target-sdk-version 34 \
  --version-code 1 --version-name 1.0 \
  "$OUT/compiled/res.zip"

"$ZIPALIGN" -f 4 "$OUT/watchface-cortana-unsigned.apk" "$OUT/watchface-cortana-aligned.apk"
"$APKSIGNER" sign \
  --ks "$KEYSTORE" --ks-key-alias cortana \
  --ks-pass "pass:$KEYSTORE_PASSWORD" --key-pass "pass:$KEYSTORE_PASSWORD" \
  --out "$OUT/watchface-cortana.apk" \
  "$OUT/watchface-cortana-aligned.apk"
"$APKSIGNER" verify --verbose "$OUT/watchface-cortana.apk"
echo "APK pronto: $OUT/watchface-cortana.apk"
