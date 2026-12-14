# Android Auto Backup – Testprotokoll

> **Status 14.12.2026:** Der dedizierte Workflow `.github/workflows/dev-test-android-backup-restore.yml` ist vorhanden und testet API 30 sowie API 35 mit Androids lokalem Backup-Transport. Der bisher dokumentierte Lauf [48496508706](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48496508706) endete am 10.12.2026 mit `cancelled`; ein erfolgreicher Emulator-Restore ist damit nicht nachgewiesen. Workflow erneut manuell starten und beide Matrix-Jobs erfolgreich prüfen. Der lokale Transport ersetzt außerdem keinen separaten Test des produktiven Google-Cloud-Backups.
>
> Die folgenden `adb`-Schritte sind ausschließlich als Testablauf für einen dedizierten GitHub-Actions-Emulator-Job gedacht. Keine lokale ADB-, Android-SDK- oder Flutter-Installation einrichten oder voraussetzen.

Package: `com.mrlongnight.growcrafteracademy`

## Backup scope

- Included: `files/saves/` (primary save and `.bak`) and `files/logs/` (active and rotated logs).
- Excluded: `files/saves/save.json.tmp`.
- Cache, code-cache and no-backup directories are excluded by Android automatically.
- The save is measured in bytes on each write and must remain below the 25 MiB per-app Auto Backup quota.

The path is relative to the application files directory returned by the Android application-support directory provider.

## Static verification in CI

`test/data/save/android_backup_config_test.dart` checks the manifest attributes and both XML rule files. The Flutter quality workflow also runs the save-size quota test.

## Automated emulator verification

The GitHub Actions workflow builds a debuggable APK and runs `tool/android/verify_backup_restore.sh` on API 30 and API 35. The script selects Android's local transport, seeds files in `files/saves/` and `files/logs/`, triggers a backup, uninstalls/reinstalls the same APK, launches the app to trigger restore, and verifies both restored probes plus the absence of `files/saves/save.json.tmp`.

The manual procedure below remains available for diagnosis and for a separate Google Cloud Backup test.

1. Install the app and confirm Auto Backup is enabled:

   ```sh
   adb shell bmgr enable true
   adb shell bmgr list transports
   ```

2. Select Android's local test transport and initialize an encrypted local backup:

   ```sh
   adb shell bmgr transport com.android.localtransport/.LocalTransport
   adb shell settings put secure backup_local_transport_parameters 'is_encrypted=true'
   ```

3. Create a probe file and trigger backup:

   ```sh
   adb shell run-as com.mrlongnight.growcrafteracademy mkdir -p files/saves files/logs
   adb shell run-as com.mrlongnight.growcrafteracademy sh -c 'echo backup-probe > files/saves/backup-probe.txt'
   adb shell run-as com.mrlongnight.growcrafteracademy sh -c 'echo log-probe > files/logs/backup-probe.log'
   adb shell run-as com.mrlongnight.growcrafteracademy sh -c 'echo temp-probe > files/saves/save.json.tmp'
   adb shell bmgr backupnow com.mrlongnight.growcrafteracademy
   adb shell bmgr list sets
   ```

   The command must report a successful package backup.

4. Uninstall and reinstall the same APK to trigger restore, then verify the save probe:

   ```sh
   adb uninstall com.mrlongnight.growcrafteracademy
   adb install build/app/outputs/flutter-apk/app-debug.apk
   adb shell run-as com.mrlongnight.growcrafteracademy cat files/saves/backup-probe.txt
   ```

   Expected output: `backup-probe`.

5. Inspect backup logs and verify that both the save and log probes were restored while the temporary save file was not:

   ```sh
   adb logcat -d -s BackupManagerService
   adb shell run-as com.mrlongnight.growcrafteracademy cat files/saves/backup-probe.txt
   adb shell run-as com.mrlongnight.growcrafteracademy cat files/logs/backup-probe.log
   adb shell run-as com.mrlongnight.growcrafteracademy test ! -e files/saves/save.json.tmp
   ```

   Expected output: `backup-probe`, `log-probe`, and a successful temp-file absence check. Repeat on both API levels to exercise `fullBackupContent` and `dataExtractionRules`.

For a real cloud-backup test, use an emulator with Google Play services, a signed-in Google account and the system backup account enabled. The local transport is a deterministic configuration test, not a substitute for testing the production cloud transport.

Note: `bmgr restore` does not work with encrypted backups; uninstall/reinstall is used to trigger the normal restore flow. The automated emulator workflow is the source of truth for the local-transport restore result. Google Cloud Backup still requires a separate run with Google Play services, a signed-in Google account and the system backup account enabled.
