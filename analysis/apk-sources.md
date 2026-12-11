# APK source resolution

Checked 2026-12-11.

## State

- norobot: 8.55, APK `https://files.norobot.ru/VK-Music-8.55.apk`, 82,787,120 bytes, SHA256 `2ebed4652c2124e7060b6013f87de6c6e767c308fa213ca8252c677b87b5ca4e`, `last-modified` 2026-12-10. Reachability varies: a GitHub runner timed out at 13:11, then downloaded the APK successfully at 16:18 and 17:58 on 2026-12-11. The German VPS timed out earlier.
- RuStore: 8.54, versionCode 15329, `appVerUpdatedAt` 2026-12-02. `overallInfo` and `download-link` reachable globally.
- Samsung Galaxy Store: 8.54, `modifyDate` 2026-12-03. Version signal only; APK download requires the Galaxy Store client. A direct ODS `getDownloadInfo` probe with `SM-S928B`, MCC 250/SER and MCC 425/DBT returned error 9904, "this country or mcc is not supported by this content".
- APKMirror: 8.51. APKPure: 8.48 and Cloudflare 403 on downloads. APKCombo: 410. Google Play: 404 for `com.uma.musicvk` (with `hl=ru&gl=RU`).
- `base-8.55` exists since 2026-12-11, created by the publish run after `vk-8.55-32`. It holds the official 8.55 APK (82,787,120 bytes) as the exact fallback. When norobot is unreachable, RuStore still resolves 8.54 and the workflow skips because `vk-8.54-21` exists; the `base-8.55` mirror now covers exact 8.55 requests.

## RuStore API

`GET https://backapi.rustore.ru/applicationData/overallInfo/com.uma.musicvk` with `ruStoreVerCode: 111103`.

`POST https://backapi.rustore.ru/applicationData/v2/download-link`:

```json
{
  "appId": 313279,
  "firstInstall": true,
  "screenDensity": 420,
  "sdkVersion": 35,
  "withoutSplits": true,
  "supportedAbis": ["arm64-v8a", "armeabi-v7a"]
}
```

With `ruStoreVerCode: 111103` the response contains one universal APK:

- URL `https://static.rustore.ru/2026/12/2/43/0c8f99f0-7f98-4097-8496-a19d5ddb87de.apk`
- size 82,746,173
- versionCode 15329
- signature `59f04db2cce0467ef340ba22aeddebb49b6be80bb2be6fa6982467358fcdcc5a`

With `ruStoreVerCode: 1103100` the same endpoint returns a split `.zip` (74,559,197 bytes) on `static-m.rustore.ru`, and that host failed local TLS verification. Do not use 1103100 for downloads. The `.apk` object exists beside the `.zip` on `static.rustore.ru`, but the resolver rejects split archives instead of guessing.

## Verification

- `python -m unittest discover -s tests -v`: 31 tests pass.
- `ruff check apk_sources.py tests/test_apk_sources.py`: pass.
- PowerShell AST parse and workflow YAML parse: pass.
- Local `pwsh -File update_mod.ps1 -CheckOnly -ExpectedVersion 8.54` downloaded the RuStore APK, verified package `com.uma.musicvk`, versionName 8.54, versionCode 15329, size 82,746,173, and the pinned signer.
- Local `pwsh -File update_mod.ps1 -CheckOnly -ExpectedVersion 8.55 -ApkUrl http://127.0.0.1:8099/app.apk` downloaded the verified 8.55 APK, checked versionCode 15428 and the pinned signer, and logged `target ready`.
- GitHub Actions run 48823086976 (`workflow_dispatch`, branch `fix/apk-download-diagnostics`, `dry_run=true`, `force=true`, no version/URL) succeeded in 6m21s on `windows-latest`. `Check upstream` resolved 8.55, the build downloaded it from norobot, `verify_patch` and `verify_package` reported 0 failures, and publish/base-mirror steps were skipped.
- Local `pwsh` also downloaded and verified 8.55 from an explicit `apk_url`; earlier run 48802826686 did the same in CI. Neither published a release.
- After merging into `main`, push run 48842037949 succeeded in 5m57s, resolved 8.55 from norobot, verified `com.uma.musicvk` 8.55 versionCode 15428, reported 0 failures in `verify_patch` and `verify_package`, and published `vk-8.55-32` plus `base-8.55`.
- Release `vk-8.55-32` contains `VK_Music_8.55_patched.apk` (85,495,737 bytes, SHA256 `698de8717c85f92d103c0f5ee981b3f69668cd6cc8d051e0a439b277eb90601a`), `update.json`, and `patch_manifest.json`. The downloaded asset hash matches `update.json`, and `apksigner` reports a valid V3 signature with CN=VK Music Patch. `base-8.55` contains the official `VK_Music_8.55.apk` (82,787,120 bytes).

## Next

- `fix/apk-download-diagnostics` is merged into `main`; scheduled CI now uses the multi-source chain. `vk-8.55-32` is published and `base-8.55` exists.
- If norobot fails, the chain tries RuStore and then `base-8.55`; do not substitute 8.54 for a requested 8.55.
- Device installation of `vk-8.55-32` was not performed; it remains optional verification.
