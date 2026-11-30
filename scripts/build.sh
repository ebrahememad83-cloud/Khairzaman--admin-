#!/usr/bin/env bash
# يبني KHZ_ADMIN.apk موقّع بمفتاح ثابت (signing/khz-admin.jks) عشان أي تحديث يتثبّت فوق القديم.
set -euo pipefail
KS_PASS="jwIAqMeqVZENSWnXtzU0"
RUN="${GITHUB_RUN_NUMBER:-1}"
npm install --no-audit --no-fund
npx cap add android
npx capacitor-assets generate --android --iconBackgroundColor '#ffffff' --splashBackgroundColor '#ffffff' --splashBackgroundColorDark '#0a2431'
# رقم النسخة بيزيد مع كل بناء، وده شرط أندرويد عشان التحديث يتقبّل فوق النسخة القديمة
sed -i "s/versionCode 1/versionCode $RUN/; s/versionName \"1.0\"/versionName \"1.0.$RUN\"/" android/app/build.gradle
grep -n "versionCode\|versionName" android/app/build.gradle
npx cap sync android
(cd android && ./gradlew --no-daemon assembleRelease)
BT=$(ls -d "$ANDROID_HOME"/build-tools/* | sort -V | tail -1)
OUT=android/app/build/outputs/apk/release
"$BT/zipalign" -p -f 4 "$OUT/app-release-unsigned.apk" /tmp/aligned.apk
mkdir -p dist
"$BT/apksigner" sign --ks signing/khz-admin.jks --ks-pass "pass:$KS_PASS" --key-pass "pass:$KS_PASS" --out dist/KHZ_ADMIN.apk /tmp/aligned.apk
"$BT/apksigner" verify --print-certs dist/KHZ_ADMIN.apk
ls -la dist
