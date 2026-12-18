package com.vk.music.updater;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.Context;
import android.content.DialogInterface;
import android.os.Handler;
import android.os.Looper;
import android.util.TypedValue;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.TextView;
import android.widget.Toast;

import java.util.Locale;

final class UpdateDialog {
    private static final String TITLE = "Обновление VK Музыки";
    private static final int MODE_AVAILABLE = 1;
    private static final int MODE_PROGRESS = 2;
    private static final int MODE_READY = 3;
    private static final int MODE_ERROR = 4;

    private static AlertDialog dialog;
    private static Activity host;
    private static int mode;
    private static Handler handler;
    private static Runnable ticker;
    private static boolean suppressed;

    private UpdateDialog() {
    }

    static void allow() {
        suppressed = false;
    }

    static void showAvailable(final Activity activity, final Release release) {
        if (!usable(activity)) {
            return;
        }
        if (dialog != null && host == activity && mode == MODE_AVAILABLE) {
            return;
        }
        dismiss();
        host = activity;
        mode = MODE_AVAILABLE;
        LinearLayout root = root(activity);
        status(activity, root, "Доступна версия " + release.versionName + ", сборка " + release.modRevision + ".");
        detail(activity, root, "Размер " + formatBytes(release.size) + ". Загрузка продолжится в фоне.");
        AlertDialog d = new AlertDialog.Builder(activity)
                .setTitle(TITLE)
                .setView(root)
                .setPositiveButton("Обновить", new DialogInterface.OnClickListener() {
                    @Override
                    public void onClick(DialogInterface dialog, int which) {
                        UpdateChecker.startDownload(activity, release);
                    }
                })
                .setNegativeButton("Позже", new DialogInterface.OnClickListener() {
                    @Override
                    public void onClick(DialogInterface dialog, int which) {
                        activity.getSharedPreferences("vk_mod_updater", Context.MODE_PRIVATE).edit()
                                .putLong("skipped_code", release.versionCode)
                                .putInt("skipped_revision", release.modRevision)
                                .apply();
                    }
                })
                .create();
        d.setCanceledOnTouchOutside(false);
        attach(d);
        d.show();
    }

    static void showProgress(final Activity activity) {
        if (!usable(activity)) {
            return;
        }
        if (dialog != null && host == activity && mode == MODE_PROGRESS) {
            return;
        }
        dismiss();
        host = activity;
        mode = MODE_PROGRESS;
        final LinearLayout root = root(activity);
        final TextView status = status(activity, root, "Подготовка…");
        final ProgressBar bar = progress(activity, root);
        final TextView details = detail(activity, root, "");
        AlertDialog d = new AlertDialog.Builder(activity)
                .setTitle(TITLE)
                .setView(root)
                .setNeutralButton("Свернуть", new DialogInterface.OnClickListener() {
                    @Override
                    public void onClick(DialogInterface dialog, int which) {
                    }
                })
                .setNegativeButton("Отмена", new DialogInterface.OnClickListener() {
                    @Override
                    public void onClick(DialogInterface dialog, int which) {
                        UpdateService.cancel(activity);
                    }
                })
                .create();
        d.setCanceledOnTouchOutside(false);
        attach(d);
        d.show();
        render(status, bar, details);
        startTicker(activity, status, bar, details);
    }

    static void showReady(final Activity activity) {
        if (suppressed || !usable(activity)) {
            return;
        }
        if (dialog != null && host == activity && mode == MODE_READY) {
            return;
        }
        dismiss();
        host = activity;
        mode = MODE_READY;
        String version = DownloadState.versionName.length() > 0 ? " " + DownloadState.versionName : "";
        AlertDialog d = new AlertDialog.Builder(activity)
                .setTitle(TITLE)
                .setMessage("Обновление" + version + " скачано. Установить сейчас?")
                .setPositiveButton("Установить", new DialogInterface.OnClickListener() {
                    @Override
                    public void onClick(DialogInterface dialog, int which) {
                        if (UpdateChecker.install(activity)) {
                            suppressed = true;
                        }
                    }
                })
                .setNegativeButton("Позже", new DialogInterface.OnClickListener() {
                    @Override
                    public void onClick(DialogInterface dialog, int which) {
                        suppressed = true;
                    }
                })
                .create();
        d.setCanceledOnTouchOutside(false);
        attach(d);
        d.show();
    }

    static void showError(final Activity activity, String message) {
        if (!usable(activity)) {
            return;
        }
        dismiss();
        host = activity;
        mode = MODE_ERROR;
        AlertDialog d = new AlertDialog.Builder(activity)
                .setTitle(TITLE)
                .setMessage(message)
                .setPositiveButton("Повторить", new DialogInterface.OnClickListener() {
                    @Override
                    public void onClick(DialogInterface dialog, int which) {
                        UpdateChecker.retry(activity);
                    }
                })
                .setNegativeButton("Закрыть", new DialogInterface.OnClickListener() {
                    @Override
                    public void onClick(DialogInterface dialog, int which) {
                    }
                })
                .create();
        attach(d);
        d.show();
    }

    private static void startTicker(final Activity activity, final TextView status, final ProgressBar bar,
                                    final TextView details) {
        stopTicker();
        handler = new Handler(Looper.getMainLooper());
        ticker = new Runnable() {
            @Override
            public void run() {
                if (dialog == null || !usable(activity)) {
                    stopTicker();
                    return;
                }
                int phase = DownloadState.phase;
                if (phase == DownloadState.CANCELLED) {
                    dismiss();
                    Toast.makeText(activity, "Загрузка отменена", Toast.LENGTH_SHORT).show();
                    return;
                }
                if (phase == DownloadState.ERROR) {
                    String message = DownloadState.error;
                    dismiss();
                    showError(activity, message);
                    return;
                }
                if (phase == DownloadState.READY) {
                    dismiss();
                    if (UpdateChecker.install(activity)) {
                        suppressed = true;
                    }
                    return;
                }
                render(status, bar, details);
                handler.postDelayed(this, 400L);
            }
        };
        handler.post(ticker);
    }

    private static void render(TextView status, ProgressBar bar, TextView details) {
        long done = DownloadState.downloaded;
        long total = DownloadState.total;
        long speed = DownloadState.speed;
        int phase = DownloadState.phase;
        if (phase == DownloadState.CONNECTING) {
            status.setText("Подключение к серверу…");
            bar.setIndeterminate(true);
            details.setText(total > 0L ? "Размер " + formatBytes(total) : "");
            return;
        }
        if (phase == DownloadState.DOWNLOADING) {
            if (total > 0L) {
                int percent = (int) (done * 100L / total);
                status.setText("Загрузка " + percent + "%");
                bar.setIndeterminate(false);
                bar.setProgress(percent * 10);
            } else {
                status.setText("Загрузка…");
                bar.setIndeterminate(true);
            }
            details.setText(downloadDetails(done, total, speed));
            return;
        }
        if (phase == DownloadState.VERIFYING) {
            status.setText("Проверка файла…");
            bar.setIndeterminate(true);
            details.setText("Контрольная сумма SHA-256");
            return;
        }
        status.setText("Подготовка…");
        bar.setIndeterminate(true);
        details.setText("");
    }

    private static String downloadDetails(long done, long total, long speed) {
        StringBuilder text = new StringBuilder();
        if (total > 0L) {
            text.append(formatBytes(done)).append(" из ").append(formatBytes(total));
        } else {
            text.append(formatBytes(done));
        }
        if (speed > 0L) {
            text.append(" · ").append(formatBytes(speed)).append("/с");
            if (total > done) {
                text.append(" · осталось ").append(formatDuration((total - done) / speed));
            }
        }
        return text.toString();
    }

    private static String formatDuration(long seconds) {
        if (seconds < 1L) {
            return "меньше секунды";
        }
        if (seconds < 60L) {
            return seconds + " с";
        }
        long minutes = seconds / 60L;
        long rest = seconds % 60L;
        return rest > 0L ? minutes + " мин " + rest + " с" : minutes + " мин";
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

    private static LinearLayout root(Context context) {
        LinearLayout root = new LinearLayout(context);
        root.setOrientation(LinearLayout.VERTICAL);
        int padding = (int) TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, 20,
                context.getResources().getDisplayMetrics());
        root.setPadding(padding, padding, padding, 0);
        return root;
    }

    private static TextView status(Context context, LinearLayout root, String text) {
        TextView view = new TextView(context);
        view.setText(text);
        view.setTextSize(TypedValue.COMPLEX_UNIT_SP, 16);
        root.addView(view);
        return view;
    }

    private static ProgressBar progress(Context context, LinearLayout root) {
        ProgressBar bar = new ProgressBar(context, null, android.R.attr.progressBarStyleHorizontal);
        bar.setMax(1000);
        LinearLayout.LayoutParams params = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        int top = (int) TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, 16,
                context.getResources().getDisplayMetrics());
        params.topMargin = top;
        root.addView(bar, params);
        return bar;
    }

    private static TextView detail(Context context, LinearLayout root, String text) {
        TextView view = new TextView(context);
        view.setText(text);
        view.setTextSize(TypedValue.COMPLEX_UNIT_SP, 13);
        view.setAlpha(0.7f);
        LinearLayout.LayoutParams params = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        int top = (int) TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, 8,
                context.getResources().getDisplayMetrics());
        params.topMargin = top;
        root.addView(view, params);
        return view;
    }

    private static void attach(AlertDialog d) {
        dialog = d;
        d.setOnDismissListener(new DialogInterface.OnDismissListener() {
            @Override
            public void onDismiss(DialogInterface which) {
                if (dialog == which) {
                    dialog = null;
                    host = null;
                    mode = 0;
                    stopTicker();
                }
            }
        });
    }

    private static void dismiss() {
        AlertDialog d = dialog;
        dialog = null;
        host = null;
        mode = 0;
        stopTicker();
        if (d != null) {
            try {
                d.dismiss();
            } catch (Throwable ignored) {
            }
        }
    }

    private static void stopTicker() {
        if (handler != null && ticker != null) {
            handler.removeCallbacks(ticker);
        }
        ticker = null;
    }

    private static boolean usable(Activity activity) {
        return activity != null && !activity.isFinishing() && !activity.isDestroyed();
    }
}
