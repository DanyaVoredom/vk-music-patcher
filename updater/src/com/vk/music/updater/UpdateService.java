package com.vk.music.updater;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.ServiceInfo;
import android.net.Uri;
import android.os.Build;
import android.os.IBinder;
import android.os.SystemClock;
import android.provider.Settings;

import java.io.BufferedInputStream;
import java.io.BufferedOutputStream;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.security.MessageDigest;
import java.util.Locale;

public final class UpdateService extends Service {
    private static final String ACTION_START = "com.vk.music.updater.action.START";
    private static final String ACTION_CANCEL = "com.vk.music.updater.action.CANCEL";
    private static final String EXTRA_URL = "url";
    private static final String EXTRA_SHA256 = "sha256";
    private static final String EXTRA_SIZE = "size";
    private static final String EXTRA_VERSION = "version";
    private static final String EXTRA_REVISION = "revision";
    private static final String PREFS = "vk_mod_updater";
    private static final String CHANNEL_ID = "vk_mod_updater";
    private static final int NOTIFICATION_ID = 0x564b4d31;
    private static final int READY_ID = 0x564b4d32;
    private static final int BUFFER = 65536;

    private volatile boolean cancelled;
    private Thread worker;

    static void start(Context context, Release release) {
        Intent intent = new Intent(context, UpdateService.class);
        intent.setAction(ACTION_START);
        intent.putExtra(EXTRA_URL, release.apkUrl);
        intent.putExtra(EXTRA_SHA256, release.sha256);
        intent.putExtra(EXTRA_SIZE, release.size);
        intent.putExtra(EXTRA_VERSION, release.versionName);
        intent.putExtra(EXTRA_REVISION, release.modRevision);
        if (Build.VERSION.SDK_INT >= 26) {
            context.startForegroundService(intent);
        } else {
            context.startService(intent);
        }
    }

    static void cancel(Context context) {
        Intent intent = new Intent(context, UpdateService.class);
        intent.setAction(ACTION_CANCEL);
        try {
            context.startService(intent);
        } catch (Throwable ignored) {
        }
    }

    @Override
    public void onCreate() {
        super.onCreate();
        if (Build.VERSION.SDK_INT >= 26) {
            NotificationChannel channel = new NotificationChannel(CHANNEL_ID, "Обновления VK Музыки",
                    NotificationManager.IMPORTANCE_LOW);
            channel.setShowBadge(false);
            NotificationManager manager = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
            if (manager != null) {
                manager.createNotificationChannel(channel);
            }
        }
    }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        if (intent != null && ACTION_CANCEL.equals(intent.getAction())) {
            cancelled = true;
            cancelNotification();
            stopSelf();
            return START_NOT_STICKY;
        }
        if (intent == null) {
            stopSelf();
            return START_NOT_STICKY;
        }
        startForegroundCompat(buildNotification(0, true, "Подключение…"));
        if (worker == null) {
            final String url = intent.getStringExtra(EXTRA_URL);
            final String sha = intent.getStringExtra(EXTRA_SHA256);
            final long size = intent.getLongExtra(EXTRA_SIZE, 0L);
            worker = new Thread(new Runnable() {
                @Override
                public void run() {
                    download(url, sha, size);
                }
            }, "vk-mod-download");
            worker.start();
        }
        return START_NOT_STICKY;
    }

    @Override
    public void onDestroy() {
        cancelled = true;
        super.onDestroy();
    }

    @Override
    public IBinder onBind(Intent intent) {
        return null;
    }

    private void download(String url, String sha, long knownSize) {
        File dir = new File(getCacheDir(), "updates");
        File part = new File(dir, "VK_Music_update.apk.part");
        File target = new File(dir, "VK_Music_update.apk");
        SharedPreferences prefs = getSharedPreferences(PREFS, MODE_PRIVATE);
        try {
            if (!dir.exists() && !dir.mkdirs()) {
                throw new IOException("cache");
            }
            if (part.exists()) {
                boolean same = sha != null
                        && sha.equalsIgnoreCase(prefs.getString("part_sha", ""))
                        && url != null
                        && url.equals(prefs.getString("part_url", ""));
                if (!same) {
                    part.delete();
                }
            }
            prefs.edit().putString("part_sha", sha == null ? "" : sha)
                    .putString("part_url", url == null ? "" : url).apply();
            DownloadState.phase = DownloadState.CONNECTING;
            downloadTo(url, part, knownSize);
            if (cancelled) {
                throw new CancelledException();
            }
            DownloadState.phase = DownloadState.VERIFYING;
            DownloadState.speed = 0L;
            updateNotification(-1, true, "Проверка файла…");
            if (sha == null || !sha.equalsIgnoreCase(sha256(part))) {
                part.delete();
                throw new IOException("sha256");
            }
            if (cancelled) {
                throw new CancelledException();
            }
            if (target.exists() && !target.delete()) {
                throw new IOException("delete");
            }
            if (!part.renameTo(target)) {
                throw new IOException("rename");
            }
            DownloadState.uri = Uri.parse("content://" + getPackageName()
                    + ".fileprovider/cache/updates/" + target.getName());
            DownloadState.phase = DownloadState.READY;
            DownloadState.downloaded = DownloadState.total;
            DownloadState.speed = 0L;
            postReadyNotification(DownloadState.uri);
            stopForegroundCompat();
            stopSelf();
        } catch (CancelledException cancelledError) {
            part.delete();
            DownloadState.phase = DownloadState.CANCELLED;
            DownloadState.speed = 0L;
            cancelNotification();
            stopForegroundCompat();
            stopSelf();
        } catch (Throwable error) {
            DownloadState.error = describe(error);
            DownloadState.speed = 0L;
            DownloadState.phase = DownloadState.ERROR;
            cancelNotification();
            stopForegroundCompat();
            stopSelf();
        }
    }

    private static String describe(Throwable error) {
        String message = error.getMessage();
        if (message == null || message.length() == 0) {
            message = error.getClass().getSimpleName();
        }
        if ("sha256".equals(message)) {
            return "Скачанный файл повреждён";
        }
        if ("cache".equals(message) || "delete".equals(message) || "rename".equals(message)) {
            return "Ошибка записи в кэш";
        }
        if (message.startsWith("http ")) {
            return "Сервер вернул " + message.substring(5);
        }
        return "Ошибка сети: " + message;
    }

    private void downloadTo(String address, File part, long knownSize) throws Exception {
        long offset = part.exists() ? part.length() : 0L;
        HttpURLConnection connection = open(address, offset);
        int code = connection.getResponseCode();
        if (offset > 0L && code == 416) {
            connection.disconnect();
            part.delete();
            offset = 0L;
            connection = open(address, 0L);
            code = connection.getResponseCode();
        }
        InputStream input = null;
        BufferedOutputStream output = null;
        try {
            long total;
            boolean append;
            if (offset > 0L && code == 206) {
                append = true;
                total = parseTotal(connection.getHeaderField("Content-Range"),
                        connection.getContentLengthLong(), offset, knownSize);
            } else if (code == 200) {
                append = false;
                offset = 0L;
                long length = connection.getContentLengthLong();
                total = length > 0L ? length : knownSize;
            } else {
                throw new IOException("http " + code);
            }
            DownloadState.total = total;
            DownloadState.downloaded = offset;
            DownloadState.phase = DownloadState.DOWNLOADING;
            updateNotification(total > 0L ? (int) (offset * 100L / total) : -1, total <= 0L, "Загрузка…");
            input = new BufferedInputStream(connection.getInputStream(), BUFFER);
            output = new BufferedOutputStream(new FileOutputStream(part, append), BUFFER);
            byte[] buffer = new byte[BUFFER];
            long done = offset;
            long markTime = SystemClock.elapsedRealtime();
            long markBytes = done;
            int read;
            while ((read = input.read(buffer)) != -1) {
                if (cancelled) {
                    throw new CancelledException();
                }
                output.write(buffer, 0, read);
                done += read;
                DownloadState.downloaded = done;
                long now = SystemClock.elapsedRealtime();
                if (now - markTime >= 500L) {
                    DownloadState.speed = (done - markBytes) * 1000L / Math.max(1L, now - markTime);
                    markTime = now;
                    markBytes = done;
                    int percent = total > 0L ? (int) (done * 100L / total) : -1;
                    updateNotification(percent, total <= 0L, null);
                }
            }
            output.flush();
        } finally {
            if (output != null) {
                try {
                    output.close();
                } catch (Throwable ignored) {
                }
            }
            if (input != null) {
                try {
                    input.close();
                } catch (Throwable ignored) {
                }
            }
            connection.disconnect();
        }
        DownloadState.speed = 0L;
    }

    private static long parseTotal(String contentRange, long contentLength, long offset, long knownSize) {
        if (contentRange != null) {
            int slash = contentRange.lastIndexOf('/');
            if (slash >= 0 && slash + 1 < contentRange.length()) {
                try {
                    long total = Long.parseLong(contentRange.substring(slash + 1).trim());
                    if (total > 0L) {
                        return total;
                    }
                } catch (NumberFormatException ignored) {
                }
            }
        }
        if (contentLength > 0L) {
            return offset + contentLength;
        }
        return knownSize;
    }

    private static HttpURLConnection open(String address, long offset) throws Exception {
        String current = address;
        for (int hop = 0; hop < 8; hop++) {
            HttpURLConnection connection = (HttpURLConnection) new URL(current).openConnection();
            connection.setConnectTimeout(20000);
            connection.setReadTimeout(60000);
            connection.setInstanceFollowRedirects(false);
            connection.setRequestProperty("User-Agent", "VKMusicModUpdater");
            if (offset > 0L) {
                connection.setRequestProperty("Range", "bytes=" + offset + "-");
            }
            int code = connection.getResponseCode();
            if (code == 301 || code == 302 || code == 303 || code == 307 || code == 308) {
                String location = connection.getHeaderField("Location");
                connection.disconnect();
                if (location == null || location.length() == 0) {
                    throw new IOException("redirect");
                }
                current = new URL(new URL(current), location).toString();
                continue;
            }
            return connection;
        }
        throw new IOException("redirect");
    }

    private static String sha256(File file) throws Exception {
        MessageDigest digest = MessageDigest.getInstance("SHA-256");
        InputStream input = new BufferedInputStream(new java.io.FileInputStream(file), BUFFER);
        try {
            byte[] buffer = new byte[BUFFER];
            int read;
            while ((read = input.read(buffer)) != -1) {
                digest.update(buffer, 0, read);
            }
        } finally {
            input.close();
        }
        byte[] bytes = digest.digest();
        StringBuilder result = new StringBuilder(bytes.length * 2);
        for (byte value : bytes) {
            result.append(String.format(Locale.US, "%02x", value & 0xff));
        }
        return result.toString();
    }

    private Notification buildNotification(int percent, boolean indeterminate, String text) {
        Notification.Builder builder = Build.VERSION.SDK_INT >= 26
                ? new Notification.Builder(this, CHANNEL_ID)
                : new Notification.Builder(this);
        builder.setSmallIcon(android.R.drawable.stat_sys_download);
        builder.setContentTitle("Обновление VK Музыки");
        builder.setContentText(text != null ? text : notificationText(percent));
        builder.setOngoing(true);
        builder.setOnlyAlertOnce(true);
        builder.setProgress(100, percent, indeterminate);
        builder.setContentIntent(openAppIntent());
        builder.addAction(new Notification.Action.Builder(
                android.R.drawable.ic_menu_close_clear_cancel, "Отмена", cancelIntent()).build());
        return builder.build();
    }

    private String notificationText(int percent) {
        long total = DownloadState.total;
        long downloaded = DownloadState.downloaded;
        if (percent < 0) {
            return "Загрузка " + formatBytes(downloaded);
        }
        if (total > 0L) {
            return percent + "% · " + formatBytes(downloaded) + " из " + formatBytes(total);
        }
        return percent + "%";
    }

    private static String formatBytes(long value) {
        if (value <= 0L) {
            return "0 МБ";
        }
        if (value < 1024L * 1024L) {
            return String.format(Locale.US, "%.0f КБ", value / 1024.0);
        }
        return String.format(Locale.US, "%.1f МБ", value / (1024.0 * 1024.0)).replace('.', ',');
    }

    private void updateNotification(int percent, boolean indeterminate, String text) {
        try {
            NotificationManager manager = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
            if (manager != null) {
                manager.notify(NOTIFICATION_ID, buildNotification(percent, indeterminate, text));
            }
        } catch (Throwable ignored) {
        }
    }

    private void postReadyNotification(Uri uri) {
        try {
            Notification.Builder builder = Build.VERSION.SDK_INT >= 26
                    ? new Notification.Builder(this, CHANNEL_ID)
                    : new Notification.Builder(this);
            builder.setSmallIcon(android.R.drawable.stat_sys_download_done);
            builder.setContentTitle("Обновление VK Музыки");
            builder.setContentText("Скачано. Нажмите, чтобы установить.");
            builder.setOngoing(false);
            builder.setAutoCancel(true);
            builder.setContentIntent(PendingIntent.getActivity(this, 1, installIntent(uri),
                    PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE));
            NotificationManager manager = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
            if (manager != null) {
                manager.notify(READY_ID, builder.build());
            }
        } catch (Throwable ignored) {
        }
    }

    private Intent installIntent(Uri uri) {
        Intent intent;
        if (!getPackageManager().canRequestPackageInstalls()) {
            intent = new Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.parse("package:" + getPackageName()));
        } else {
            intent = new Intent(Intent.ACTION_VIEW);
            intent.setDataAndType(uri, "application/vnd.android.package-archive");
            intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
        }
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        return intent;
    }

    private PendingIntent openAppIntent() {
        Intent intent = getPackageManager().getLaunchIntentForPackage(getPackageName());
        if (intent == null) {
            intent = new Intent(this, UpdateService.class);
        }
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        intent.putExtra("vk_mod_updater_open", true);
        return PendingIntent.getActivity(this, 2, intent,
                PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
    }

    private PendingIntent cancelIntent() {
        Intent intent = new Intent(this, UpdateService.class);
        intent.setAction(ACTION_CANCEL);
        return PendingIntent.getService(this, 3, intent,
                PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
    }

    private void cancelNotification() {
        try {
            NotificationManager manager = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
            if (manager != null) {
                manager.cancel(NOTIFICATION_ID);
            }
        } catch (Throwable ignored) {
        }
    }

    private void startForegroundCompat(Notification notification) {
        try {
            if (Build.VERSION.SDK_INT >= 29) {
                startForeground(NOTIFICATION_ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC);
            } else {
                startForeground(NOTIFICATION_ID, notification);
            }
        } catch (Throwable ignored) {
        }
    }

    private void stopForegroundCompat() {
        try {
            stopForeground(STOP_FOREGROUND_REMOVE);
        } catch (Throwable ignored) {
        }
    }

    private static final class CancelledException extends Exception {
    }
}
