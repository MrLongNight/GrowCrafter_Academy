#!/usr/bin/env bash
set -euo pipefail

PACKAGE="com.mrlongnight.growcrafteracademy"
APK="build/app/outputs/flutter-apk/app-debug.apk"
SAVE_PROBE="backup-restore-save-probe"
LOG_PROBE="backup-restore-log-probe"

adb wait-for-device
test -f "$APK"

adb shell bmgr enable true
adb shell bmgr transport com.android.localtransport/.LocalTransport
adb shell settings put secure backup_local_transport_parameters 'is_encrypted=true'
adb install "$APK"

adb shell "run-as $PACKAGE sh -c 'mkdir -p files/saves files/logs && printf \"%s\" \"$SAVE_PROBE\" > files/saves/ci-restore-probe.txt && printf \"%s\" \"$LOG_PROBE\" > files/logs/ci-restore-probe.log && printf \"%s\" must-not-restore > files/saves/save.json.tmp'"

backup_output="$(adb shell bmgr backupnow "$PACKAGE" 2>&1)"
printf '%s\n' "$backup_output"
if ! grep -qi 'success' <<<"$backup_output"; then
  echo "Android local transport backup did not report success." >&2
  exit 1
fi

adb uninstall "$PACKAGE"
adb install "$APK"
adb shell monkey -p "$PACKAGE" 1 >/dev/null

restored=false
for attempt in $(seq 1 45); do
  save_value="$(adb shell run-as "$PACKAGE" cat files/saves/ci-restore-probe.txt 2>/dev/null | tr -d '\r' || true)"
  if [[ "$save_value" == "$SAVE_PROBE" ]]; then
    restored=true
    break
  fi
  sleep 1
done

if [[ "$restored" != true ]]; then
  echo "Save probe was not restored by Android Auto Backup." >&2
  adb logcat -d -s BackupManagerService
  exit 1
fi

log_value="$(adb shell run-as "$PACKAGE" cat files/logs/ci-restore-probe.log | tr -d '\r')"
if [[ "$log_value" != "$LOG_PROBE" ]]; then
  echo "Log probe was not restored by Android Auto Backup." >&2
  exit 1
fi

if adb shell run-as "$PACKAGE" test -e files/saves/save.json.tmp; then
  echo "Temporary save file was unexpectedly restored." >&2
  exit 1
fi

echo "Android Auto Backup save/log restore passed; temporary save excluded."
