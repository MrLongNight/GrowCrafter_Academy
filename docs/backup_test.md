# Android Auto Backup – Testprotokoll

> **Ausführungsregel:** Die folgenden `adb`-Schritte sind ausschließlich als Testablauf für einen dedizierten Android-Emulator-Job in GitHub Actions gedacht. Keine lokale ADB-, Android-SDK- oder Flutter-Installation einrichten oder voraussetzen. Ein solcher Emulator-Job ist aktuell noch nicht Bestandteil der Workflows; bis er in GitHub Actions erfolgreich gelaufen ist, bleibt der reale Cloud-Backup-/Restore-Test offen.


Package: `com.mrlongnight.growcrafteracademy`

## Backup scope

- Included: `files/saves/` (primary save and `.bak`) and `files/logs/` (active and rotated logs).
- Excluded: `files/saves/save.json.tmp`.
- Cache, code-cache and no-backup directories are excluded by Android automatically.
- The save is measured in bytes on each write and must remain below the 25 MiB per-app Auto Backup quota.

The path is relative to the application files directory returned by the Android application-support directory provider.

## Static verification in CI

`test/data/save/android_backup_config_test.dart` checks the manifest attributes and both XML rule files. The Flutter quality workflow also runs the save-size quota test.

## Emulator verification

Run the following on an emulator with Android 11 (API 30) and again on Android 12+ (API 31 or newer). Use a debuggable build so `run-as` can seed a probe file in the same `files/saves/` directory.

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

Note: `bmgr restore` does not work with encrypted backups; uninstall/reinstall is used to trigger the normal restore flow. The emulator procedure above is documented but has not been executed in this coding environment because no Android emulator or `adb` device is available.
