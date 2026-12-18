# Updater

`UpdateChecker.java` is the in-app update checker. It queries the latest GitHub release, compares `versionCode` and `modRevision`, and shows the update dialog. The dialog is built in code (`UpdateDialog.java`) and has a progress view with percent, downloaded size, speed and ETA.

`UpdateService.java` is a `dataSync` foreground service that downloads the release APK into `cache/updates`, so the download keeps running while the app is in the background and survives UI recreation. It resumes partial downloads with HTTP `Range`, verifies the SHA-256 before exposing the file, and shows progress and a cancel action in a notification. The finished APK is opened through the existing `<package>.fileprovider` (`cache/updates/...`). If the install permission is missing, both the dialog and the notification open `MANAGE_UNKNOWN_APP_SOURCES` and the dialog offers install again on return.

Shared state lives in `DownloadState.java` (`Release.java` is the parsed manifest). The dialog polls the state on the main thread; `MainActivity.onResume` reopens the progress dialog while a download is active.

The build does not compile Java. `vk_updater.py` copies the prebuilt smali from `updater/smali`, writes `res/values/vk_mod_revision.xml`, adds permissions (`REQUEST_INSTALL_PACKAGES`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_DATA_SYNC`, `POST_NOTIFICATIONS`), registers the service in `AndroidManifest.xml`, and injects the check call into `MainActivity.onCreate` and, when present, `MainActivity.onResume`. The check is throttled to once per 5 minutes. Before downloading, the updater checks free space in the cache directory using the manifest `size`, accounting for an existing partial file; downloads are rejected if there is not enough room.

## Regenerate smali

Use Android build-tools with `d8` and `baksmali` 2.5+:

```bash
SDK=/home/danypc/Android/Sdk
rm -rf /tmp/updater && mkdir -p /tmp/updater/classes /tmp/updater/dex /tmp/updater/smali
javac -source 8 -target 8 -encoding UTF-8 \
  -classpath "$SDK/platforms/android-36/android.jar" \
  -d /tmp/updater/classes updater/src/com/vk/music/updater/*.java
"$SDK/build-tools/36.1.0/d8" --min-api 28 \
  --lib "$SDK/platforms/android-36/android.jar" \
  --output /tmp/updater/dex $(find /tmp/updater/classes -name '*.class')
baksmali d /tmp/updater/dex/classes.dex -o /tmp/updater/smali
rm -rf updater/smali/com/vk/music/updater
mkdir -p updater/smali/com/vk/music/updater
cp /tmp/updater/smali/com/vk/music/updater/*.smali updater/smali/com/vk/music/updater/
```

The repository slug is substituted from `VKM_UPDATE_REPO` at build time. Local builds default to `FANATFANATA/vk-music-patcher`.

## Release manifest

The updater expects the latest release to contain `update.json`:

```json
{
  "versionName": "8.53",
  "versionCode": 15193,
  "modRevision": 123,
  "apk": "VK_Music_8.53_patched.apk",
  "sha256": "...",
  "size": 85319710
}
```

`sha256` is checked before the installer is opened. The package installer then enforces the signing certificate match.
