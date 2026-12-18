package com.vk.music.updater;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.os.StatFs;
import android.provider.Settings;
import android.widget.Toast;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.BufferedInputStream;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;

public final class UpdateChecker {
    private static final String API = "https://api.github.com/repos/DanyaVoredom/DanyExternal-Releases/releases?per_page=100";
    private static final String PREFS = "vk_mod_updater";
    private static final long CHECK_INTERVAL_MS = 5L * 60L * 1000L;
    private static final long FALLBACK_SIZE = 100L * 1024L * 1024L;
    private static final long SPACE_MARGIN = 20L * 1024L * 1024L;

    private UpdateChecker() {
    }

    public static void check(final Activity activity) {
        if (activity == null || activity.isFinishing() || activity.isDestroyed()) {
            return;
        }
        if (DownloadState.active()) {
            onMain(new Runnable() {
                @Override
                public void run() {
                    UpdateDialog.showProgress(activity);
                }
            });
            return;
        }
        if (DownloadState.phase == DownloadState.READY) {
            onMain(new Runnable() {
                @Override
                public void run() {
                    UpdateDialog.showReady(activity);
                }
            });
            return;
        }
        final Context app = activity.getApplicationContext();
        final SharedPreferences prefs = app.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
        long now = System.currentTimeMillis();
        if (now - prefs.getLong("last_check", 0L) < CHECK_INTERVAL_MS) {
            return;
        }
        prefs.edit().putLong("last_check", now).apply();
        new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    final Release release = fetchLatest();
                    if (release == null || !isNewer(app, release)) {
                        return;
                    }
                    if (prefs.getLong("skipped_code", -1L) == release.versionCode
                            && prefs.getInt("skipped_revision", -1) == release.modRevision) {
                        return;
                    }
                    onMain(new Runnable() {
                        @Override
                        public void run() {
                            UpdateDialog.showAvailable(activity, release);
                        }
                    });
                } catch (Throwable ignored) {
                }
            }
        }, "vk-mod-update").start();
    }

    static void startDownload(final Activity activity, final Release release) {
        if (activity == null || release == null || activity.isFinishing()) {
            return;
        }
        long required = release.size > 0L ? release.size : FALLBACK_SIZE;
        File dir = new File(activity.getCacheDir(), "updates");
        File part = new File(dir, "VK_Music_update.apk.part");
        long present = part.exists() ? part.length() : 0L;
        long available = new StatFs(activity.getCacheDir().getAbsolutePath()).getAvailableBytes();
        if (available < required - present + SPACE_MARGIN) {
            Toast.makeText(activity, "Недостаточно места для обновления", Toast.LENGTH_LONG).show();
            return;
        }
        DownloadState.reset();
        DownloadState.release = release;
        DownloadState.phase = DownloadState.CONNECTING;
        DownloadState.total = release.size;
        DownloadState.versionName = release.versionName;
        DownloadState.modRevision = release.modRevision;
        UpdateDialog.allow();
        requestNotificationPermission(activity);
        try {
            UpdateService.start(activity, release);
        } catch (Throwable error) {
            DownloadState.error = "Не удалось запустить загрузку";
            DownloadState.phase = DownloadState.ERROR;
            UpdateDialog.showError(activity, DownloadState.error);
            return;
        }
        UpdateDialog.showProgress(activity);
    }

    static void retry(Activity activity) {
        Release release = DownloadState.release;
        if (release == null) {
            Toast.makeText(activity, "Нет данных об обновлении", Toast.LENGTH_SHORT).show();
            return;
        }
        startDownload(activity, release);
    }

    static boolean install(Activity activity) {
        Uri uri = DownloadState.uri;
        if (uri == null) {
            return false;
        }
        if (!activity.getPackageManager().canRequestPackageInstalls()) {
            Toast.makeText(activity, "Разрешите установку из этого приложения", Toast.LENGTH_LONG).show();
            try {
                Intent settings = new Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                        Uri.parse("package:" + activity.getPackageName()));
                activity.startActivity(settings);
            } catch (Throwable ignored) {
            }
            return false;
        }
        try {
            Intent intent = new Intent(Intent.ACTION_VIEW);
            intent.setDataAndType(uri, "application/vnd.android.package-archive");
            intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
            activity.startActivity(intent);
            return true;
        } catch (Throwable error) {
            Toast.makeText(activity, "Не удалось открыть установщик", Toast.LENGTH_LONG).show();
            return false;
        }
    }

    private static void requestNotificationPermission(Activity activity) {
        if (Build.VERSION.SDK_INT < 33) {
            return;
        }
        try {
            if (activity.checkSelfPermission("android.permission.POST_NOTIFICATIONS")
                    != PackageManager.PERMISSION_GRANTED) {
                activity.requestPermissions(new String[]{"android.permission.POST_NOTIFICATIONS"}, 0x564b4d);
            }
        } catch (Throwable ignored) {
        }
    }

    private static void onMain(Runnable action) {
        if (Looper.myLooper() == Looper.getMainLooper()) {
            action.run();
        } else {
            new Handler(Looper.getMainLooper()).post(action);
        }
    }

    private static int localRevision(Context context) {
        int id = context.getResources().getIdentifier("vk_mod_revision", "integer", context.getPackageName());
        if (id == 0) {
            return 0;
        }
        return context.getResources().getInteger(id);
    }

    private static boolean isNewer(Context context, Release release) throws Exception {
        long localCode = context.getPackageManager().getPackageInfo(context.getPackageName(), 0).getLongVersionCode();
        if (release.versionCode > localCode) {
            return true;
        }
        return release.versionCode == localCode && release.modRevision > localRevision(context);
    }

    private static Release fetchLatest() throws Exception {
        JSONArray releases = new JSONArray(get(API));
        for (int r = 0; r < releases.length(); r++) {
            JSONObject release = releases.getJSONObject(r);
            if (release.optBoolean("draft", false) || release.optBoolean("prerelease", false)) {
                continue;
            }
            String tag = release.optString("tag_name", "");
            if (!tag.startsWith("vk-")) {
                continue;
            }
            JSONArray assets = release.getJSONArray("assets");
            String manifestUrl = null;
            for (int i = 0; i < assets.length(); i++) {
                JSONObject asset = assets.getJSONObject(i);
                if ("update.json".equals(asset.getString("name"))) {
                    manifestUrl = asset.getString("browser_download_url");
                    break;
                }
            }
            if (manifestUrl == null) {
                continue;
            }
            JSONObject manifest = new JSONObject(get(manifestUrl));
            Release result = new Release();
            result.versionName = manifest.getString("versionName");
            result.versionCode = manifest.getLong("versionCode");
            result.modRevision = manifest.optInt("modRevision", 0);
            result.sha256 = manifest.getString("sha256");
            result.size = manifest.optLong("size", 0L);
            String apkName = manifest.getString("apk");
            for (int i = 0; i < assets.length(); i++) {
                JSONObject asset = assets.getJSONObject(i);
                if (apkName.equals(asset.getString("name"))) {
                    result.apkUrl = asset.getString("browser_download_url");
                    return result;
                }
            }
        }
        return null;
    }

    private static String get(String address) throws Exception {
        HttpURLConnection connection = (HttpURLConnection) new URL(address).openConnection();
        connection.setConnectTimeout(15000);
        connection.setReadTimeout(20000);
        connection.setRequestProperty("User-Agent", "VKMusicModUpdater");
        connection.setRequestProperty("Accept", "application/vnd.github+json");
        try {
            int code = connection.getResponseCode();
            if (code != 200) {
                throw new IllegalStateException("http " + code);
            }
            InputStream input = new BufferedInputStream(connection.getInputStream());
            try {
                return readText(input);
            } finally {
                input.close();
            }
        } finally {
            connection.disconnect();
        }
    }

    private static String readText(InputStream input) throws Exception {
        ByteArrayOutputStream output = new ByteArrayOutputStream();
        byte[] buffer = new byte[8192];
        int read;
        while ((read = input.read(buffer)) != -1) {
            output.write(buffer, 0, read);
        }
        return output.toString("UTF-8");
    }
}
