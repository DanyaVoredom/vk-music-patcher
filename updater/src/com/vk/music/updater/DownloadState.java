package com.vk.music.updater;

import android.net.Uri;

final class DownloadState {
    static final int IDLE = 0;
    static final int CONNECTING = 1;
    static final int DOWNLOADING = 2;
    static final int VERIFYING = 3;
    static final int READY = 4;
    static final int ERROR = 5;
    static final int CANCELLED = 6;

    static volatile int phase = IDLE;
    static volatile long downloaded;
    static volatile long total;
    static volatile long speed;
    static volatile String error = "";
    static volatile Uri uri;
    static volatile String versionName = "";
    static volatile int modRevision;
    static volatile Release release;

    private DownloadState() {
    }

    static boolean active() {
        int current = phase;
        return current == CONNECTING || current == DOWNLOADING || current == VERIFYING;
    }

    static void reset() {
        phase = IDLE;
        downloaded = 0L;
        total = 0L;
        speed = 0L;
        error = "";
        uri = null;
    }
}
