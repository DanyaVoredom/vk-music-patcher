.class public final Lcom/vk/music/updater/UpdateService;
.super Landroid/app/Service;
.source "UpdateService.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/vk/music/updater/UpdateService$CancelledException;
    }
.end annotation


# static fields
.field private static final ACTION_CANCEL:Ljava/lang/String; = "com.vk.music.updater.action.CANCEL"

.field private static final ACTION_START:Ljava/lang/String; = "com.vk.music.updater.action.START"

.field private static final BUFFER:I = 0x10000

.field private static final CHANNEL_ID:Ljava/lang/String; = "vk_mod_updater"

.field private static final EXTRA_REVISION:Ljava/lang/String; = "revision"

.field private static final EXTRA_SHA256:Ljava/lang/String; = "sha256"

.field private static final EXTRA_SIZE:Ljava/lang/String; = "size"

.field private static final EXTRA_URL:Ljava/lang/String; = "url"

.field private static final EXTRA_VERSION:Ljava/lang/String; = "version"

.field private static final NOTIFICATION_ID:I = 0x564b4d31

.field private static final PREFS:Ljava/lang/String; = "vk_mod_updater"

.field private static final READY_ID:I = 0x564b4d32


# instance fields
.field private volatile cancelled:Z

.field private worker:Ljava/lang/Thread;


# direct methods
.method public constructor <init>()V
    .registers 1

    .line 29
    invoke-direct {p0}, Landroid/app/Service;-><init>()V

    return-void
.end method

.method static synthetic access$000(Lcom/vk/music/updater/UpdateService;Ljava/lang/String;Ljava/lang/String;J)V
    .registers 5

    .line 29
    invoke-direct {p0, p1, p2, p3, p4}, Lcom/vk/music/updater/UpdateService;->download(Ljava/lang/String;Ljava/lang/String;J)V

    return-void
.end method

.method private buildNotification(IZLjava/lang/String;)Landroid/app/Notification;
    .registers 6

    .line 346
    nop

    .line 347
    new-instance v0, Landroid/app/Notification$Builder;

    const-string v1, "vk_mod_updater"

    invoke-direct {v0, p0, v1}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;Ljava/lang/String;)V

    .line 349
    const v1, 0x1080081

    invoke-virtual {v0, v1}, Landroid/app/Notification$Builder;->setSmallIcon(I)Landroid/app/Notification$Builder;

    .line 350
    const-string v1, "\u041e\u0431\u043d\u043e\u0432\u043b\u0435\u043d\u0438\u0435 VK \u041c\u0443\u0437\u044b\u043a\u0438"

    invoke-virtual {v0, v1}, Landroid/app/Notification$Builder;->setContentTitle(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    .line 351
    if-eqz p3, :cond_16

    goto :goto_1a

    :cond_16
    invoke-direct {p0, p1}, Lcom/vk/music/updater/UpdateService;->notificationText(I)Ljava/lang/String;

    move-result-object p3

    :goto_1a
    invoke-virtual {v0, p3}, Landroid/app/Notification$Builder;->setContentText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    .line 352
    const/4 p3, 0x1

    invoke-virtual {v0, p3}, Landroid/app/Notification$Builder;->setOngoing(Z)Landroid/app/Notification$Builder;

    .line 353
    invoke-virtual {v0, p3}, Landroid/app/Notification$Builder;->setOnlyAlertOnce(Z)Landroid/app/Notification$Builder;

    .line 354
    const/16 p3, 0x64

    invoke-virtual {v0, p3, p1, p2}, Landroid/app/Notification$Builder;->setProgress(IIZ)Landroid/app/Notification$Builder;

    .line 355
    invoke-direct {p0}, Lcom/vk/music/updater/UpdateService;->openAppIntent()Landroid/app/PendingIntent;

    move-result-object p1

    invoke-virtual {v0, p1}, Landroid/app/Notification$Builder;->setContentIntent(Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    .line 356
    new-instance p1, Landroid/app/Notification$Action$Builder;

    .line 357
    invoke-direct {p0}, Lcom/vk/music/updater/UpdateService;->cancelIntent()Landroid/app/PendingIntent;

    move-result-object p2

    const p3, 0x1080038

    const-string v1, "\u041e\u0442\u043c\u0435\u043d\u0430"

    invoke-direct {p1, p3, v1, p2}, Landroid/app/Notification$Action$Builder;-><init>(ILjava/lang/CharSequence;Landroid/app/PendingIntent;)V

    invoke-virtual {p1}, Landroid/app/Notification$Action$Builder;->build()Landroid/app/Notification$Action;

    move-result-object p1

    .line 356
    invoke-virtual {v0, p1}, Landroid/app/Notification$Builder;->addAction(Landroid/app/Notification$Action;)Landroid/app/Notification$Builder;

    .line 358
    invoke-virtual {v0}, Landroid/app/Notification$Builder;->build()Landroid/app/Notification;

    move-result-object p1

    return-object p1
.end method

.method static cancel(Landroid/content/Context;)V
    .registers 3

    .line 62
    new-instance v0, Landroid/content/Intent;

    const-class v1, Lcom/vk/music/updater/UpdateService;

    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    .line 63
    const-string v1, "com.vk.music.updater.action.CANCEL"

    invoke-virtual {v0, v1}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;

    .line 65
    :try_start_c
    invoke-virtual {p0, v0}, Landroid/content/Context;->startService(Landroid/content/Intent;)Landroid/content/ComponentName;
    :try_end_f
    .catchall {:try_start_c .. :try_end_f} :catchall_10

    .line 67
    goto :goto_11

    .line 66
    :catchall_10
    move-exception p0

    .line 68
    :goto_11
    return-void
.end method

.method private cancelIntent()Landroid/app/PendingIntent;
    .registers 4

    .line 439
    new-instance v0, Landroid/content/Intent;

    const-class v1, Lcom/vk/music/updater/UpdateService;

    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    .line 440
    const-string v1, "com.vk.music.updater.action.CANCEL"

    invoke-virtual {v0, v1}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;

    .line 441
    const/4 v1, 0x3

    const/high16 v2, 0xc000000

    invoke-static {p0, v1, v0, v2}, Landroid/app/PendingIntent;->getService(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;

    move-result-object v0

    return-object v0
.end method

.method private cancelNotification()V
    .registers 3

    .line 447
    :try_start_0
    const-string v0, "notification"

    invoke-virtual {p0, v0}, Lcom/vk/music/updater/UpdateService;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/NotificationManager;

    .line 448
    if-eqz v0, :cond_10

    .line 449
    const v1, 0x564b4d31

    invoke-virtual {v0, v1}, Landroid/app/NotificationManager;->cancel(I)V
    :try_end_10
    .catchall {:try_start_0 .. :try_end_10} :catchall_11

    .line 452
    :cond_10
    goto :goto_12

    .line 451
    :catchall_11
    move-exception v0

    .line 453
    :goto_12
    return-void
.end method

.method private static describe(Ljava/lang/Throwable;)Ljava/lang/String;
    .registers 3

    .line 190
    invoke-virtual {p0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v0

    .line 191
    if-eqz v0, :cond_c

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v1

    if-nez v1, :cond_14

    .line 192
    :cond_c
    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    .line 194
    :cond_14
    const-string p0, "sha256"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1f

    .line 195
    const-string p0, "\u0421\u043a\u0430\u0447\u0430\u043d\u043d\u044b\u0439 \u0444\u0430\u0439\u043b \u043f\u043e\u0432\u0440\u0435\u0436\u0434\u0451\u043d"

    return-object p0

    .line 197
    :cond_1f
    const-string p0, "cache"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-nez p0, :cond_6d

    const-string p0, "delete"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-nez p0, :cond_6d

    const-string p0, "rename"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_38

    goto :goto_6d

    .line 200
    :cond_38
    const-string p0, "http "

    invoke-virtual {v0, p0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result p0

    if-eqz p0, :cond_59

    .line 201
    new-instance p0, Ljava/lang/StringBuilder;

    invoke-direct {p0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "\u0421\u0435\u0440\u0432\u0435\u0440 \u0432\u0435\u0440\u043d\u0443\u043b "

    invoke-virtual {p0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const/4 v1, 0x5

    invoke-virtual {v0, v1}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 203
    :cond_59
    new-instance p0, Ljava/lang/StringBuilder;

    invoke-direct {p0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "\u041e\u0448\u0438\u0431\u043a\u0430 \u0441\u0435\u0442\u0438: "

    invoke-virtual {p0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 198
    :cond_6d
    :goto_6d
    const-string p0, "\u041e\u0448\u0438\u0431\u043a\u0430 \u0437\u0430\u043f\u0438\u0441\u0438 \u0432 \u043a\u044d\u0448"

    return-object p0
.end method

.method private download(Ljava/lang/String;Ljava/lang/String;J)V
    .registers 16

    .line 124
    new-instance v0, Ljava/io/File;

    invoke-virtual {p0}, Lcom/vk/music/updater/UpdateService;->getCacheDir()Ljava/io/File;

    move-result-object v1

    const-string v2, "updates"

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 125
    new-instance v1, Ljava/io/File;

    const-string v2, "VK_Music_update.apk.part"

    invoke-direct {v1, v0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 126
    new-instance v2, Ljava/io/File;

    const-string v3, "VK_Music_update.apk"

    invoke-direct {v2, v0, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 127
    const-string v3, "vk_mod_updater"

    const/4 v4, 0x0

    invoke-virtual {p0, v3, v4}, Lcom/vk/music/updater/UpdateService;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v3

    .line 129
    const-wide/16 v5, 0x0

    :try_start_22
    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v7

    if-nez v7, :cond_37

    invoke-virtual {v0}, Ljava/io/File;->mkdirs()Z

    move-result v0

    if-eqz v0, :cond_2f

    goto :goto_37

    .line 130
    :cond_2f
    new-instance p1, Ljava/io/IOException;

    const-string p2, "cache"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 132
    :cond_37
    :goto_37
    invoke-virtual {v1}, Ljava/io/File;->exists()Z

    move-result v0
    :try_end_3b
    .catch Lcom/vk/music/updater/UpdateService$CancelledException; {:try_start_22 .. :try_end_3b} :catch_131
    .catchall {:try_start_22 .. :try_end_3b} :catchall_11b

    const-string v7, "part_url"

    const-string v8, "part_sha"

    const/4 v9, 0x1

    const-string v10, ""

    if-eqz v0, :cond_64

    .line 133
    if-eqz p2, :cond_5e

    .line 134
    :try_start_46
    invoke-interface {v3, v8, v10}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p2, v0}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_5e

    if-eqz p1, :cond_5e

    .line 136
    invoke-interface {v3, v7, v10}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_5e

    move v4, v9

    goto :goto_5f

    :cond_5e
    nop

    .line 137
    :goto_5f
    if-nez v4, :cond_64

    .line 138
    invoke-virtual {v1}, Ljava/io/File;->delete()Z

    .line 141
    :cond_64
    invoke-interface {v3}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    if-nez p2, :cond_6c

    move-object v3, v10

    goto :goto_6d

    :cond_6c
    move-object v3, p2

    :goto_6d
    invoke-interface {v0, v8, v3}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    .line 142
    if-nez p1, :cond_74

    goto :goto_75

    :cond_74
    move-object v10, p1

    :goto_75
    invoke-interface {v0, v7, v10}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 143
    sput v9, Lcom/vk/music/updater/DownloadState;->phase:I

    .line 144
    invoke-direct {p0, p1, v1, p3, p4}, Lcom/vk/music/updater/UpdateService;->downloadTo(Ljava/lang/String;Ljava/io/File;J)V

    .line 145
    iget-boolean p1, p0, Lcom/vk/music/updater/UpdateService;->cancelled:Z

    const/4 p3, 0x0

    if-nez p1, :cond_115

    .line 148
    const/4 p1, 0x3

    sput p1, Lcom/vk/music/updater/DownloadState;->phase:I

    .line 149
    sput-wide v5, Lcom/vk/music/updater/DownloadState;->speed:J

    .line 150
    const-string p1, "\u041f\u0440\u043e\u0432\u0435\u0440\u043a\u0430 \u0444\u0430\u0439\u043b\u0430\u2026"

    const/4 p4, -0x1

    invoke-direct {p0, p4, v9, p1}, Lcom/vk/music/updater/UpdateService;->updateNotification(IZLjava/lang/String;)V

    .line 151
    if-eqz p2, :cond_10a

    invoke-static {v1}, Lcom/vk/music/updater/UpdateService;->sha256(Ljava/io/File;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p2, p1}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_10a

    .line 155
    iget-boolean p1, p0, Lcom/vk/music/updater/UpdateService;->cancelled:Z

    if-nez p1, :cond_104

    .line 158
    invoke-virtual {v2}, Ljava/io/File;->exists()Z

    move-result p1

    if-eqz p1, :cond_b6

    invoke-virtual {v2}, Ljava/io/File;->delete()Z

    move-result p1

    if-eqz p1, :cond_ae

    goto :goto_b6

    .line 159
    :cond_ae
    new-instance p1, Ljava/io/IOException;

    const-string p2, "delete"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 161
    :cond_b6
    :goto_b6
    invoke-virtual {v1, v2}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result p1

    if-eqz p1, :cond_fc

    .line 164
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string p2, "content://"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p0}, Lcom/vk/music/updater/UpdateService;->getPackageName()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, ".fileprovider/cache/updates/"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    .line 165
    invoke-virtual {v2}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    .line 164
    invoke-static {p1}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object p1

    sput-object p1, Lcom/vk/music/updater/DownloadState;->uri:Landroid/net/Uri;

    .line 166
    const/4 p1, 0x4

    sput p1, Lcom/vk/music/updater/DownloadState;->phase:I

    .line 167
    sget-wide p1, Lcom/vk/music/updater/DownloadState;->total:J

    sput-wide p1, Lcom/vk/music/updater/DownloadState;->downloaded:J

    .line 168
    sput-wide v5, Lcom/vk/music/updater/DownloadState;->speed:J

    .line 169
    sget-object p1, Lcom/vk/music/updater/DownloadState;->uri:Landroid/net/Uri;

    invoke-direct {p0, p1}, Lcom/vk/music/updater/UpdateService;->postReadyNotification(Landroid/net/Uri;)V

    .line 170
    invoke-direct {p0}, Lcom/vk/music/updater/UpdateService;->stopForegroundCompat()V

    .line 171
    invoke-virtual {p0}, Lcom/vk/music/updater/UpdateService;->stopSelf()V

    goto :goto_143

    .line 162
    :cond_fc
    new-instance p1, Ljava/io/IOException;

    const-string p2, "rename"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 156
    :cond_104
    new-instance p1, Lcom/vk/music/updater/UpdateService$CancelledException;

    invoke-direct {p1, p3}, Lcom/vk/music/updater/UpdateService$CancelledException;-><init>(Lcom/vk/music/updater/UpdateService$1;)V

    throw p1

    .line 152
    :cond_10a
    invoke-virtual {v1}, Ljava/io/File;->delete()Z

    .line 153
    new-instance p1, Ljava/io/IOException;

    const-string p2, "sha256"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 146
    :cond_115
    new-instance p1, Lcom/vk/music/updater/UpdateService$CancelledException;

    invoke-direct {p1, p3}, Lcom/vk/music/updater/UpdateService$CancelledException;-><init>(Lcom/vk/music/updater/UpdateService$1;)V

    throw p1
    :try_end_11b
    .catch Lcom/vk/music/updater/UpdateService$CancelledException; {:try_start_46 .. :try_end_11b} :catch_131
    .catchall {:try_start_46 .. :try_end_11b} :catchall_11b

    .line 179
    :catchall_11b
    move-exception p1

    .line 180
    invoke-static {p1}, Lcom/vk/music/updater/UpdateService;->describe(Ljava/lang/Throwable;)Ljava/lang/String;

    move-result-object p1

    sput-object p1, Lcom/vk/music/updater/DownloadState;->error:Ljava/lang/String;

    .line 181
    sput-wide v5, Lcom/vk/music/updater/DownloadState;->speed:J

    .line 182
    const/4 p1, 0x5

    sput p1, Lcom/vk/music/updater/DownloadState;->phase:I

    .line 183
    invoke-direct {p0}, Lcom/vk/music/updater/UpdateService;->cancelNotification()V

    .line 184
    invoke-direct {p0}, Lcom/vk/music/updater/UpdateService;->stopForegroundCompat()V

    .line 185
    invoke-virtual {p0}, Lcom/vk/music/updater/UpdateService;->stopSelf()V

    goto :goto_144

    .line 172
    :catch_131
    move-exception p1

    .line 173
    invoke-virtual {v1}, Ljava/io/File;->delete()Z

    .line 174
    const/4 p1, 0x6

    sput p1, Lcom/vk/music/updater/DownloadState;->phase:I

    .line 175
    sput-wide v5, Lcom/vk/music/updater/DownloadState;->speed:J

    .line 176
    invoke-direct {p0}, Lcom/vk/music/updater/UpdateService;->cancelNotification()V

    .line 177
    invoke-direct {p0}, Lcom/vk/music/updater/UpdateService;->stopForegroundCompat()V

    .line 178
    invoke-virtual {p0}, Lcom/vk/music/updater/UpdateService;->stopSelf()V

    .line 186
    :goto_143
    nop

    .line 187
    :goto_144
    return-void
.end method

.method private downloadTo(Ljava/lang/String;Ljava/io/File;J)V
    .registers 28
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 207
    move-object/from16 v1, p0

    move-object/from16 v0, p1

    invoke-virtual/range {p2 .. p2}, Ljava/io/File;->exists()Z

    move-result v2

    const-wide/16 v3, 0x0

    if-eqz v2, :cond_11

    invoke-virtual/range {p2 .. p2}, Ljava/io/File;->length()J

    move-result-wide v5

    goto :goto_12

    :cond_11
    move-wide v5, v3

    .line 208
    :goto_12
    invoke-static {v0, v5, v6}, Lcom/vk/music/updater/UpdateService;->open(Ljava/lang/String;J)Ljava/net/HttpURLConnection;

    move-result-object v2

    .line 209
    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v7

    .line 210
    cmp-long v8, v5, v3

    if-lez v8, :cond_33

    const/16 v8, 0x1a0

    if-ne v7, v8, :cond_33

    .line 211
    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 212
    invoke-virtual/range {p2 .. p2}, Ljava/io/File;->delete()Z

    .line 213
    nop

    .line 214
    invoke-static {v0, v3, v4}, Lcom/vk/music/updater/UpdateService;->open(Ljava/lang/String;J)Ljava/net/HttpURLConnection;

    move-result-object v2

    .line 215
    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v7

    move-wide v8, v3

    goto :goto_34

    .line 217
    :cond_33
    move-wide v8, v5

    :goto_34
    nop

    .line 218
    nop

    .line 222
    cmp-long v0, v8, v3

    const/4 v13, 0x0

    if-lez v0, :cond_5a

    const/16 v0, 0xce

    if-ne v7, v0, :cond_5a

    .line 223
    nop

    .line 224
    :try_start_40
    const-string v0, "Content-Range"

    invoke-virtual {v2, v0}, Ljava/net/HttpURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 225
    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->getContentLengthLong()J

    move-result-wide v6

    .line 224
    move-wide/from16 v10, p3

    invoke-static/range {v5 .. v11}, Lcom/vk/music/updater/UpdateService;->parseTotal(Ljava/lang/String;JJJ)J

    move-result-wide v5
    :try_end_50
    .catchall {:try_start_40 .. :try_end_50} :catchall_52

    const/4 v0, 0x1

    goto :goto_6d

    .line 263
    :catchall_52
    move-exception v0

    move-object v14, v2

    const/4 v15, 0x0

    const/16 v20, 0x0

    :goto_57
    move-object v2, v0

    goto/16 :goto_162

    .line 226
    :cond_5a
    const/16 v0, 0xc8

    if-ne v7, v0, :cond_143

    .line 227
    nop

    .line 228
    nop

    .line 229
    :try_start_60
    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->getContentLengthLong()J

    move-result-wide v5

    .line 230
    cmp-long v0, v5, v3

    if-lez v0, :cond_69

    goto :goto_6b

    :cond_69
    move-wide/from16 v5, p3

    .line 231
    :goto_6b
    move-wide v8, v3

    move v0, v13

    .line 234
    :goto_6d
    sput-wide v5, Lcom/vk/music/updater/DownloadState;->total:J

    .line 235
    sput-wide v8, Lcom/vk/music/updater/DownloadState;->downloaded:J

    .line 236
    const/4 v7, 0x2

    sput v7, Lcom/vk/music/updater/DownloadState;->phase:I
    :try_end_74
    .catchall {:try_start_60 .. :try_end_74} :catchall_13f

    .line 237
    cmp-long v7, v5, v3

    const-wide/16 v10, 0x64

    const/4 v15, -0x1

    if-lez v7, :cond_83

    mul-long v16, v8, v10

    move-wide/from16 v18, v3

    :try_start_7f
    div-long v3, v16, v5
    :try_end_81
    .catchall {:try_start_7f .. :try_end_81} :catchall_52

    long-to-int v3, v3

    goto :goto_86

    :cond_83
    move-wide/from16 v18, v3

    move v3, v15

    :goto_86
    if-gtz v7, :cond_8a

    const/4 v4, 0x1

    goto :goto_8b

    :cond_8a
    move v4, v13

    :goto_8b
    move-wide/from16 p3, v10

    :try_start_8d
    const-string v10, "\u0417\u0430\u0433\u0440\u0443\u0437\u043a\u0430\u2026"

    invoke-direct {v1, v3, v4, v10}, Lcom/vk/music/updater/UpdateService;->updateNotification(IZLjava/lang/String;)V

    .line 238
    new-instance v3, Ljava/io/BufferedInputStream;

    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v4

    const/high16 v10, 0x10000

    invoke-direct {v3, v4, v10}, Ljava/io/BufferedInputStream;-><init>(Ljava/io/InputStream;I)V
    :try_end_9d
    .catchall {:try_start_8d .. :try_end_9d} :catchall_13f

    .line 239
    :try_start_9d
    new-instance v4, Ljava/io/BufferedOutputStream;

    new-instance v11, Ljava/io/FileOutputStream;

    move-object/from16 v12, p2

    invoke-direct {v11, v12, v0}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;Z)V

    invoke-direct {v4, v11, v10}, Ljava/io/BufferedOutputStream;-><init>(Ljava/io/OutputStream;I)V
    :try_end_a9
    .catchall {:try_start_9d .. :try_end_a9} :catchall_138

    .line 240
    :try_start_a9
    new-array v0, v10, [B

    .line 241
    nop

    .line 242
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v10

    .line 243
    move-wide/from16 v16, v10

    move-wide v10, v8

    .line 245
    :goto_b3
    invoke-virtual {v3, v0}, Ljava/io/InputStream;->read([B)I

    move-result v12

    if-eq v12, v15, :cond_114

    .line 246
    iget-boolean v15, v1, Lcom/vk/music/updater/UpdateService;->cancelled:Z

    if-nez v15, :cond_109

    .line 249
    invoke-virtual {v4, v0, v13, v12}, Ljava/io/BufferedOutputStream;->write([BII)V

    .line 250
    int-to-long v13, v12

    add-long/2addr v8, v13

    .line 251
    sput-wide v8, Lcom/vk/music/updater/DownloadState;->downloaded:J

    .line 252
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v12
    :try_end_c8
    .catchall {:try_start_a9 .. :try_end_c8} :catchall_130

    .line 253
    move-object v14, v2

    move-object/from16 v20, v3

    sub-long v2, v12, v16

    const-wide/16 v21, 0x1f4

    cmp-long v21, v2, v21

    if-ltz v21, :cond_fd

    .line 254
    sub-long v10, v8, v10

    const-wide/16 v16, 0x3e8

    mul-long v10, v10, v16

    move-wide/from16 v21, v5

    move-object v6, v4

    const-wide/16 v4, 0x1

    :try_start_de
    invoke-static {v4, v5, v2, v3}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v2

    div-long/2addr v10, v2

    sput-wide v10, Lcom/vk/music/updater/DownloadState;->speed:J

    .line 255
    nop

    .line 256
    nop

    .line 257
    if-lez v7, :cond_ef

    mul-long v10, v8, p3

    div-long v10, v10, v21

    long-to-int v2, v10

    goto :goto_f0

    :cond_ef
    const/4 v2, -0x1

    .line 258
    :goto_f0
    if-gtz v7, :cond_f4

    const/4 v3, 0x1

    goto :goto_f5

    :cond_f4
    const/4 v3, 0x0

    :goto_f5
    const/4 v15, 0x0

    invoke-direct {v1, v2, v3, v15}, Lcom/vk/music/updater/UpdateService;->updateNotification(IZLjava/lang/String;)V

    move-wide v10, v8

    move-wide/from16 v16, v12

    goto :goto_100

    .line 253
    :cond_fd
    move-wide/from16 v21, v5

    move-object v6, v4

    .line 260
    :goto_100
    move-object v4, v6

    move-object v2, v14

    move-object/from16 v3, v20

    move-wide/from16 v5, v21

    const/4 v13, 0x0

    const/4 v15, -0x1

    goto :goto_b3

    .line 247
    :cond_109
    move-object v14, v2

    move-object/from16 v20, v3

    move-object v6, v4

    new-instance v0, Lcom/vk/music/updater/UpdateService$CancelledException;

    const/4 v15, 0x0

    invoke-direct {v0, v15}, Lcom/vk/music/updater/UpdateService$CancelledException;-><init>(Lcom/vk/music/updater/UpdateService$1;)V

    throw v0

    .line 261
    :cond_114
    move-object v14, v2

    move-object/from16 v20, v3

    move-object v6, v4

    invoke-virtual {v6}, Ljava/io/BufferedOutputStream;->flush()V
    :try_end_11b
    .catchall {:try_start_de .. :try_end_11b} :catchall_12e

    .line 263
    nop

    .line 265
    :try_start_11c
    invoke-virtual {v6}, Ljava/io/BufferedOutputStream;->close()V
    :try_end_11f
    .catchall {:try_start_11c .. :try_end_11f} :catchall_120

    .line 267
    goto :goto_121

    .line 266
    :catchall_120
    move-exception v0

    .line 269
    :goto_121
    nop

    .line 271
    :try_start_122
    invoke-virtual/range {v20 .. v20}, Ljava/io/InputStream;->close()V
    :try_end_125
    .catchall {:try_start_122 .. :try_end_125} :catchall_126

    .line 273
    goto :goto_127

    .line 272
    :catchall_126
    move-exception v0

    .line 275
    :goto_127
    invoke-virtual {v14}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 276
    nop

    .line 277
    sput-wide v18, Lcom/vk/music/updater/DownloadState;->speed:J

    .line 278
    return-void

    .line 263
    :catchall_12e
    move-exception v0

    goto :goto_135

    :catchall_130
    move-exception v0

    move-object v14, v2

    move-object/from16 v20, v3

    move-object v6, v4

    :goto_135
    move-object v2, v0

    move-object v15, v6

    goto :goto_162

    :catchall_138
    move-exception v0

    move-object v14, v2

    move-object/from16 v20, v3

    const/4 v15, 0x0

    goto/16 :goto_57

    :catchall_13f
    move-exception v0

    move-object v14, v2

    const/4 v15, 0x0

    goto :goto_15f

    .line 232
    :cond_143
    move-object v14, v2

    const/4 v15, 0x0

    :try_start_145
    new-instance v0, Ljava/io/IOException;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "http "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v7}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v0, v2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_15e
    .catchall {:try_start_145 .. :try_end_15e} :catchall_15e

    .line 263
    :catchall_15e
    move-exception v0

    :goto_15f
    move-object v2, v0

    move-object/from16 v20, v15

    :goto_162
    if-eqz v15, :cond_169

    .line 265
    :try_start_164
    invoke-virtual {v15}, Ljava/io/BufferedOutputStream;->close()V
    :try_end_167
    .catchall {:try_start_164 .. :try_end_167} :catchall_168

    .line 267
    goto :goto_169

    .line 266
    :catchall_168
    move-exception v0

    .line 269
    :cond_169
    :goto_169
    if-eqz v20, :cond_170

    .line 271
    :try_start_16b
    invoke-virtual/range {v20 .. v20}, Ljava/io/InputStream;->close()V
    :try_end_16e
    .catchall {:try_start_16b .. :try_end_16e} :catchall_16f

    .line 273
    goto :goto_170

    .line 272
    :catchall_16f
    move-exception v0

    .line 275
    :cond_170
    :goto_170
    invoke-virtual {v14}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 276
    throw v2
.end method

.method private static formatBytes(J)Ljava/lang/String;
    .registers 5

    .line 374
    const-wide/16 v0, 0x0

    cmp-long v0, p0, v0

    if-gtz v0, :cond_9

    .line 375
    const-string p0, "0 \u041c\u0411"

    return-object p0

    .line 377
    :cond_9
    const-wide/32 v0, 0x100000

    cmp-long v0, p0, v0

    if-gez v0, :cond_25

    .line 378
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    long-to-double p0, p0

    const-wide/high16 v1, 0x4090000000000000L    # 1024.0

    div-double/2addr p0, v1

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string p1, "%.0f \u041a\u0411"

    invoke-static {v0, p1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 380
    :cond_25
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    long-to-double p0, p0

    const-wide/high16 v1, 0x4130000000000000L    # 1048576.0

    div-double/2addr p0, v1

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string p1, "%.1f \u041c\u0411"

    invoke-static {v0, p1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    const/16 p1, 0x2e

    const/16 v0, 0x2c

    invoke-virtual {p0, p1, v0}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private installIntent(Landroid/net/Uri;)Landroid/content/Intent;
    .registers 4

    .line 415
    invoke-virtual {p0}, Lcom/vk/music/updater/UpdateService;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v0

    invoke-virtual {v0}, Landroid/content/pm/PackageManager;->canRequestPackageInstalls()Z

    move-result v0

    if-nez v0, :cond_2d

    .line 416
    new-instance p1, Landroid/content/Intent;

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "package:"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    .line 417
    invoke-virtual {p0}, Lcom/vk/music/updater/UpdateService;->getPackageName()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v0

    const-string v1, "android.settings.MANAGE_UNKNOWN_APP_SOURCES"

    invoke-direct {p1, v1, v0}, Landroid/content/Intent;-><init>(Ljava/lang/String;Landroid/net/Uri;)V

    goto :goto_3e

    .line 419
    :cond_2d
    new-instance v0, Landroid/content/Intent;

    const-string v1, "android.intent.action.VIEW"

    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    .line 420
    const-string v1, "application/vnd.android.package-archive"

    invoke-virtual {v0, p1, v1}, Landroid/content/Intent;->setDataAndType(Landroid/net/Uri;Ljava/lang/String;)Landroid/content/Intent;

    .line 421
    const/4 p1, 0x1

    invoke-virtual {v0, p1}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    move-object p1, v0

    .line 423
    :goto_3e
    const/high16 v0, 0x10000000

    invoke-virtual {p1, v0}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    .line 424
    return-object p1
.end method

.method private notificationText(I)Ljava/lang/String;
    .registers 8

    .line 362
    sget-wide v0, Lcom/vk/music/updater/DownloadState;->total:J

    .line 363
    sget-wide v2, Lcom/vk/music/updater/DownloadState;->downloaded:J

    .line 364
    if-gez p1, :cond_1e

    .line 365
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "\u0417\u0430\u0433\u0440\u0443\u0437\u043a\u0430 "

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-static {v2, v3}, Lcom/vk/music/updater/UpdateService;->formatBytes(J)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    return-object p1

    .line 367
    :cond_1e
    const-wide/16 v4, 0x0

    cmp-long v4, v0, v4

    if-lez v4, :cond_4e

    .line 368
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v4, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v4, "% \u00b7 "

    invoke-virtual {p1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-static {v2, v3}, Lcom/vk/music/updater/UpdateService;->formatBytes(J)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v2, " \u0438\u0437 "

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-static {v0, v1}, Lcom/vk/music/updater/UpdateService;->formatBytes(J)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    return-object p1

    .line 370
    :cond_4e
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, "%"

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method private static open(Ljava/lang/String;J)Ljava/net/HttpURLConnection;
    .registers 9
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 300
    nop

    .line 301
    const/4 v0, 0x0

    move v1, v0

    :goto_3
    const/16 v2, 0x8

    const-string v3, "redirect"

    if-ge v1, v2, :cond_91

    .line 302
    new-instance v2, Ljava/net/URL;

    invoke-direct {v2, p0}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object v2

    check-cast v2, Ljava/net/HttpURLConnection;

    .line 303
    const/16 v4, 0x4e20

    invoke-virtual {v2, v4}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    .line 304
    const v4, 0xea60

    invoke-virtual {v2, v4}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    .line 305
    invoke-virtual {v2, v0}, Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V

    .line 306
    const-string v4, "User-Agent"

    const-string v5, "VKMusicModUpdater"

    invoke-virtual {v2, v4, v5}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 307
    const-wide/16 v4, 0x0

    cmp-long v4, p1, v4

    if-lez v4, :cond_4d

    .line 308
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "bytes="

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, p1, p2}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v5, "-"

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    const-string v5, "Range"

    invoke-virtual {v2, v5, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 310
    :cond_4d
    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v4

    .line 311
    const/16 v5, 0x12d

    if-eq v4, v5, :cond_67

    const/16 v5, 0x12e

    if-eq v4, v5, :cond_67

    const/16 v5, 0x12f

    if-eq v4, v5, :cond_67

    const/16 v5, 0x133

    if-eq v4, v5, :cond_67

    const/16 v5, 0x134

    if-ne v4, v5, :cond_66

    goto :goto_67

    .line 320
    :cond_66
    return-object v2

    .line 312
    :cond_67
    :goto_67
    const-string v4, "Location"

    invoke-virtual {v2, v4}, Ljava/net/HttpURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 313
    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 314
    if-eqz v4, :cond_8b

    invoke-virtual {v4}, Ljava/lang/String;->length()I

    move-result v2

    if-eqz v2, :cond_8b

    .line 317
    new-instance v2, Ljava/net/URL;

    new-instance v3, Ljava/net/URL;

    invoke-direct {v3, p0}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    invoke-direct {v2, v3, v4}, Ljava/net/URL;-><init>(Ljava/net/URL;Ljava/lang/String;)V

    invoke-virtual {v2}, Ljava/net/URL;->toString()Ljava/lang/String;

    move-result-object p0

    .line 318
    nop

    .line 301
    add-int/lit8 v1, v1, 0x1

    goto/16 :goto_3

    .line 315
    :cond_8b
    new-instance p0, Ljava/io/IOException;

    invoke-direct {p0, v3}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p0

    .line 322
    :cond_91
    new-instance p0, Ljava/io/IOException;

    invoke-direct {p0, v3}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private openAppIntent()Landroid/app/PendingIntent;
    .registers 4

    .line 428
    invoke-virtual {p0}, Lcom/vk/music/updater/UpdateService;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v0

    invoke-virtual {p0}, Lcom/vk/music/updater/UpdateService;->getPackageName()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/content/pm/PackageManager;->getLaunchIntentForPackage(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v0

    .line 429
    if-nez v0, :cond_15

    .line 430
    new-instance v0, Landroid/content/Intent;

    const-class v1, Lcom/vk/music/updater/UpdateService;

    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    .line 432
    :cond_15
    const/high16 v1, 0x10000000

    invoke-virtual {v0, v1}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    .line 433
    const-string v1, "vk_mod_updater_open"

    const/4 v2, 0x1

    invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Z)Landroid/content/Intent;

    .line 434
    const/4 v1, 0x2

    const/high16 v2, 0xc000000

    invoke-static {p0, v1, v0, v2}, Landroid/app/PendingIntent;->getActivity(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;

    move-result-object v0

    return-object v0
.end method

.method private static parseTotal(Ljava/lang/String;JJJ)J
    .registers 11

    .line 281
    const-wide/16 v0, 0x0

    if-eqz p0, :cond_27

    .line 282
    const/16 v2, 0x2f

    invoke-virtual {p0, v2}, Ljava/lang/String;->lastIndexOf(I)I

    move-result v2

    .line 283
    if-ltz v2, :cond_27

    add-int/lit8 v2, v2, 0x1

    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v3

    if-ge v2, v3, :cond_27

    .line 285
    :try_start_14
    invoke-virtual {p0, v2}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide v2
    :try_end_20
    .catch Ljava/lang/NumberFormatException; {:try_start_14 .. :try_end_20} :catch_26

    .line 286
    cmp-long p0, v2, v0

    if-lez p0, :cond_25

    .line 287
    return-wide v2

    .line 290
    :cond_25
    goto :goto_27

    .line 289
    :catch_26
    move-exception p0

    .line 293
    :cond_27
    :goto_27
    cmp-long p0, p1, v0

    if-lez p0, :cond_2d

    .line 294
    add-long/2addr p3, p1

    return-wide p3

    .line 296
    :cond_2d
    return-wide p5
.end method

.method private postReadyNotification(Landroid/net/Uri;)V
    .registers 5

    .line 395
    nop

    .line 396
    :try_start_1
    new-instance v0, Landroid/app/Notification$Builder;

    const-string v1, "vk_mod_updater"

    invoke-direct {v0, p0, v1}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;Ljava/lang/String;)V

    .line 398
    const v1, 0x1080082

    invoke-virtual {v0, v1}, Landroid/app/Notification$Builder;->setSmallIcon(I)Landroid/app/Notification$Builder;

    .line 399
    const-string v1, "\u041e\u0431\u043d\u043e\u0432\u043b\u0435\u043d\u0438\u0435 VK \u041c\u0443\u0437\u044b\u043a\u0438"

    invoke-virtual {v0, v1}, Landroid/app/Notification$Builder;->setContentTitle(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    .line 400
    const-string v1, "\u0421\u043a\u0430\u0447\u0430\u043d\u043e. \u041d\u0430\u0436\u043c\u0438\u0442\u0435, \u0447\u0442\u043e\u0431\u044b \u0443\u0441\u0442\u0430\u043d\u043e\u0432\u0438\u0442\u044c."

    invoke-virtual {v0, v1}, Landroid/app/Notification$Builder;->setContentText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    .line 401
    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Landroid/app/Notification$Builder;->setOngoing(Z)Landroid/app/Notification$Builder;

    .line 402
    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/app/Notification$Builder;->setAutoCancel(Z)Landroid/app/Notification$Builder;

    .line 403
    invoke-direct {p0, p1}, Lcom/vk/music/updater/UpdateService;->installIntent(Landroid/net/Uri;)Landroid/content/Intent;

    move-result-object p1

    const/high16 v2, 0xc000000

    invoke-static {p0, v1, p1, v2}, Landroid/app/PendingIntent;->getActivity(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;

    move-result-object p1

    invoke-virtual {v0, p1}, Landroid/app/Notification$Builder;->setContentIntent(Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    .line 405
    const-string p1, "notification"

    invoke-virtual {p0, p1}, Lcom/vk/music/updater/UpdateService;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Landroid/app/NotificationManager;

    .line 406
    if-eqz p1, :cond_41

    .line 407
    invoke-virtual {v0}, Landroid/app/Notification$Builder;->build()Landroid/app/Notification;

    move-result-object v0

    const v1, 0x564b4d32

    invoke-virtual {p1, v1, v0}, Landroid/app/NotificationManager;->notify(ILandroid/app/Notification;)V
    :try_end_41
    .catchall {:try_start_1 .. :try_end_41} :catchall_42

    .line 410
    :cond_41
    goto :goto_43

    .line 409
    :catchall_42
    move-exception p1

    .line 411
    :goto_43
    return-void
.end method

.method private static sha256(Ljava/io/File;)Ljava/lang/String;
    .registers 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 326
    const-string v0, "SHA-256"

    invoke-static {v0}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v0

    .line 327
    new-instance v1, Ljava/io/BufferedInputStream;

    new-instance v2, Ljava/io/FileInputStream;

    invoke-direct {v2, p0}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    const/high16 p0, 0x10000

    invoke-direct {v1, v2, p0}, Ljava/io/BufferedInputStream;-><init>(Ljava/io/InputStream;I)V

    .line 329
    :try_start_12
    new-array p0, p0, [B

    .line 331
    :goto_14
    invoke-virtual {v1, p0}, Ljava/io/InputStream;->read([B)I

    move-result v2

    const/4 v3, -0x1

    const/4 v4, 0x0

    if-eq v2, v3, :cond_20

    .line 332
    invoke-virtual {v0, p0, v4, v2}, Ljava/security/MessageDigest;->update([BII)V
    :try_end_1f
    .catchall {:try_start_12 .. :try_end_1f} :catchall_52

    goto :goto_14

    .line 335
    :cond_20
    invoke-virtual {v1}, Ljava/io/InputStream;->close()V

    .line 336
    nop

    .line 337
    invoke-virtual {v0}, Ljava/security/MessageDigest;->digest()[B

    move-result-object p0

    .line 338
    new-instance v0, Ljava/lang/StringBuilder;

    array-length v1, p0

    mul-int/lit8 v1, v1, 0x2

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(I)V

    .line 339
    array-length v1, p0

    :goto_31
    if-ge v4, v1, :cond_4d

    aget-byte v2, p0, v4

    .line 340
    sget-object v3, Ljava/util/Locale;->US:Ljava/util/Locale;

    and-int/lit16 v2, v2, 0xff

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    filled-new-array {v2}, [Ljava/lang/Object;

    move-result-object v2

    const-string v5, "%02x"

    invoke-static {v3, v5, v2}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 339
    add-int/lit8 v4, v4, 0x1

    goto :goto_31

    .line 342
    :cond_4d
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 335
    :catchall_52
    move-exception p0

    invoke-virtual {v1}, Ljava/io/InputStream;->close()V

    .line 336
    throw p0
.end method

.method static start(Landroid/content/Context;Lcom/vk/music/updater/Release;)V
    .registers 6

    .line 47
    new-instance v0, Landroid/content/Intent;

    const-class v1, Lcom/vk/music/updater/UpdateService;

    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    .line 48
    const-string v1, "com.vk.music.updater.action.START"

    invoke-virtual {v0, v1}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;

    .line 49
    const-string v1, "url"

    iget-object v2, p1, Lcom/vk/music/updater/Release;->apkUrl:Ljava/lang/String;

    invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    .line 50
    const-string v1, "sha256"

    iget-object v2, p1, Lcom/vk/music/updater/Release;->sha256:Ljava/lang/String;

    invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    .line 51
    const-string v1, "size"

    iget-wide v2, p1, Lcom/vk/music/updater/Release;->size:J

    invoke-virtual {v0, v1, v2, v3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;J)Landroid/content/Intent;

    .line 52
    const-string v1, "version"

    iget-object v2, p1, Lcom/vk/music/updater/Release;->versionName:Ljava/lang/String;

    invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    .line 53
    const-string v1, "revision"

    iget p1, p1, Lcom/vk/music/updater/Release;->modRevision:I

    invoke-virtual {v0, v1, p1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;

    .line 54
    nop

    .line 55
    invoke-virtual {p0, v0}, Landroid/content/Context;->startForegroundService(Landroid/content/Intent;)Landroid/content/ComponentName;

    .line 59
    return-void
.end method

.method private startForegroundCompat(Landroid/app/Notification;)V
    .registers 5

    .line 457
    :try_start_0
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x1d

    const v2, 0x564b4d31

    if-lt v0, v1, :cond_e

    .line 458
    const/4 v0, 0x1

    invoke-virtual {p0, v2, p1, v0}, Lcom/vk/music/updater/UpdateService;->startForeground(ILandroid/app/Notification;I)V

    goto :goto_11

    .line 460
    :cond_e
    invoke-virtual {p0, v2, p1}, Lcom/vk/music/updater/UpdateService;->startForeground(ILandroid/app/Notification;)V
    :try_end_11
    .catchall {:try_start_0 .. :try_end_11} :catchall_12

    .line 463
    :goto_11
    goto :goto_13

    .line 462
    :catchall_12
    move-exception p1

    .line 464
    :goto_13
    return-void
.end method

.method private stopForegroundCompat()V
    .registers 2

    .line 468
    const/4 v0, 0x1

    :try_start_1
    invoke-virtual {p0, v0}, Lcom/vk/music/updater/UpdateService;->stopForeground(I)V
    :try_end_4
    .catchall {:try_start_1 .. :try_end_4} :catchall_5

    .line 470
    goto :goto_6

    .line 469
    :catchall_5
    move-exception v0

    .line 471
    :goto_6
    return-void
.end method

.method private updateNotification(IZLjava/lang/String;)V
    .registers 5

    .line 385
    :try_start_0
    const-string v0, "notification"

    invoke-virtual {p0, v0}, Lcom/vk/music/updater/UpdateService;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/NotificationManager;

    .line 386
    if-eqz v0, :cond_14

    .line 387
    invoke-direct {p0, p1, p2, p3}, Lcom/vk/music/updater/UpdateService;->buildNotification(IZLjava/lang/String;)Landroid/app/Notification;

    move-result-object p1

    const p2, 0x564b4d31

    invoke-virtual {v0, p2, p1}, Landroid/app/NotificationManager;->notify(ILandroid/app/Notification;)V
    :try_end_14
    .catchall {:try_start_0 .. :try_end_14} :catchall_15

    .line 390
    :cond_14
    goto :goto_16

    .line 389
    :catchall_15
    move-exception p1

    .line 391
    :goto_16
    return-void
.end method


# virtual methods
.method public onBind(Landroid/content/Intent;)Landroid/os/IBinder;
    .registers 2

    .line 120
    const/4 p1, 0x0

    return-object p1
.end method

.method public onCreate()V
    .registers 5

    .line 72
    invoke-super {p0}, Landroid/app/Service;->onCreate()V

    .line 73
    nop

    .line 74
    new-instance v0, Landroid/app/NotificationChannel;

    const-string v1, "\u041e\u0431\u043d\u043e\u0432\u043b\u0435\u043d\u0438\u044f VK \u041c\u0443\u0437\u044b\u043a\u0438"

    const/4 v2, 0x2

    const-string v3, "vk_mod_updater"

    invoke-direct {v0, v3, v1, v2}, Landroid/app/NotificationChannel;-><init>(Ljava/lang/String;Ljava/lang/CharSequence;I)V

    .line 76
    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Landroid/app/NotificationChannel;->setShowBadge(Z)V

    .line 77
    const-string v1, "notification"

    invoke-virtual {p0, v1}, Lcom/vk/music/updater/UpdateService;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/app/NotificationManager;

    .line 78
    if-eqz v1, :cond_1f

    .line 79
    invoke-virtual {v1, v0}, Landroid/app/NotificationManager;->createNotificationChannel(Landroid/app/NotificationChannel;)V

    .line 82
    :cond_1f
    return-void
.end method

.method public onDestroy()V
    .registers 2

    .line 114
    const/4 v0, 0x1

    iput-boolean v0, p0, Lcom/vk/music/updater/UpdateService;->cancelled:Z

    .line 115
    invoke-super {p0}, Landroid/app/Service;->onDestroy()V

    .line 116
    return-void
.end method

.method public onStartCommand(Landroid/content/Intent;II)I
    .registers 10

    .line 86
    const/4 p2, 0x1

    const/4 p3, 0x2

    if-eqz p1, :cond_19

    const-string v0, "com.vk.music.updater.action.CANCEL"

    invoke-virtual {p1}, Landroid/content/Intent;->getAction()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_19

    .line 87
    iput-boolean p2, p0, Lcom/vk/music/updater/UpdateService;->cancelled:Z

    .line 88
    invoke-direct {p0}, Lcom/vk/music/updater/UpdateService;->cancelNotification()V

    .line 89
    invoke-virtual {p0}, Lcom/vk/music/updater/UpdateService;->stopSelf()V

    .line 90
    return p3

    .line 92
    :cond_19
    if-nez p1, :cond_1f

    .line 93
    invoke-virtual {p0}, Lcom/vk/music/updater/UpdateService;->stopSelf()V

    .line 94
    return p3

    .line 96
    :cond_1f
    const/4 v0, 0x0

    const-string v1, "\u041f\u043e\u0434\u043a\u043b\u044e\u0447\u0435\u043d\u0438\u0435\u2026"

    invoke-direct {p0, v0, p2, v1}, Lcom/vk/music/updater/UpdateService;->buildNotification(IZLjava/lang/String;)Landroid/app/Notification;

    move-result-object p2

    invoke-direct {p0, p2}, Lcom/vk/music/updater/UpdateService;->startForegroundCompat(Landroid/app/Notification;)V

    .line 97
    iget-object p2, p0, Lcom/vk/music/updater/UpdateService;->worker:Ljava/lang/Thread;

    if-nez p2, :cond_55

    .line 98
    const-string p2, "url"

    invoke-virtual {p1, p2}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 99
    const-string p2, "sha256"

    invoke-virtual {p1, p2}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 100
    const-string p2, "size"

    const-wide/16 v0, 0x0

    invoke-virtual {p1, p2, v0, v1}, Landroid/content/Intent;->getLongExtra(Ljava/lang/String;J)J

    move-result-wide v4

    .line 101
    new-instance p1, Ljava/lang/Thread;

    new-instance v0, Lcom/vk/music/updater/UpdateService$1;

    move-object v1, p0

    invoke-direct/range {v0 .. v5}, Lcom/vk/music/updater/UpdateService$1;-><init>(Lcom/vk/music/updater/UpdateService;Ljava/lang/String;Ljava/lang/String;J)V

    const-string p2, "vk-mod-download"

    invoke-direct {p1, v0, p2}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    iput-object p1, p0, Lcom/vk/music/updater/UpdateService;->worker:Ljava/lang/Thread;

    .line 107
    iget-object p1, p0, Lcom/vk/music/updater/UpdateService;->worker:Ljava/lang/Thread;

    invoke-virtual {p1}, Ljava/lang/Thread;->start()V

    .line 109
    :cond_55
    return p3
.end method
