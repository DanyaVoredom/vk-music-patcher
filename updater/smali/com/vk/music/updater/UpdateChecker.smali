.class public final Lcom/vk/music/updater/UpdateChecker;
.super Ljava/lang/Object;
.source "UpdateChecker.java"


# static fields
.field private static final API:Ljava/lang/String; = "https://api.github.com/repos/DanyaVoredom/DanyExternal-Releases/releases?per_page=100"

.field private static final CHECK_INTERVAL_MS:J = 0x493e0L

.field private static final FALLBACK_SIZE:J = 0x6400000L

.field private static final PREFS:Ljava/lang/String; = "vk_mod_updater"

.field private static final SPACE_MARGIN:J = 0x1400000L


# direct methods
.method private constructor <init>()V
    .registers 1

    .line 33
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 34
    return-void
.end method

.method static synthetic access$000()Lcom/vk/music/updater/Release;
    .registers 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 26
    invoke-static {}, Lcom/vk/music/updater/UpdateChecker;->fetchLatest()Lcom/vk/music/updater/Release;

    move-result-object v0

    return-object v0
.end method

.method static synthetic access$100(Landroid/content/Context;Lcom/vk/music/updater/Release;)Z
    .registers 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 26
    invoke-static {p0, p1}, Lcom/vk/music/updater/UpdateChecker;->isNewer(Landroid/content/Context;Lcom/vk/music/updater/Release;)Z

    move-result p0

    return p0
.end method

.method static synthetic access$200(Ljava/lang/Runnable;)V
    .registers 1

    .line 26
    invoke-static {p0}, Lcom/vk/music/updater/UpdateChecker;->onMain(Ljava/lang/Runnable;)V

    return-void
.end method

.method public static check(Landroid/app/Activity;)V
    .registers 10

    .line 37
    if-eqz p0, :cond_68

    invoke-virtual {p0}, Landroid/app/Activity;->isFinishing()Z

    move-result v0

    if-nez v0, :cond_68

    invoke-virtual {p0}, Landroid/app/Activity;->isDestroyed()Z

    move-result v0

    if-eqz v0, :cond_f

    goto :goto_68

    .line 40
    :cond_f
    invoke-static {}, Lcom/vk/music/updater/DownloadState;->active()Z

    move-result v0

    if-eqz v0, :cond_1e

    .line 41
    new-instance v0, Lcom/vk/music/updater/UpdateChecker$1;

    invoke-direct {v0, p0}, Lcom/vk/music/updater/UpdateChecker$1;-><init>(Landroid/app/Activity;)V

    invoke-static {v0}, Lcom/vk/music/updater/UpdateChecker;->onMain(Ljava/lang/Runnable;)V

    .line 47
    return-void

    .line 49
    :cond_1e
    sget v0, Lcom/vk/music/updater/DownloadState;->phase:I

    const/4 v1, 0x4

    if-ne v0, v1, :cond_2c

    .line 50
    new-instance v0, Lcom/vk/music/updater/UpdateChecker$2;

    invoke-direct {v0, p0}, Lcom/vk/music/updater/UpdateChecker$2;-><init>(Landroid/app/Activity;)V

    invoke-static {v0}, Lcom/vk/music/updater/UpdateChecker;->onMain(Ljava/lang/Runnable;)V

    .line 56
    return-void

    .line 58
    :cond_2c
    invoke-virtual {p0}, Landroid/app/Activity;->getApplicationContext()Landroid/content/Context;

    move-result-object v0

    .line 59
    const-string v1, "vk_mod_updater"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v1

    .line 60
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2

    .line 61
    const-wide/16 v4, 0x0

    const-string v6, "last_check"

    invoke-interface {v1, v6, v4, v5}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v4

    sub-long v4, v2, v4

    const-wide/32 v7, 0x493e0

    cmp-long v4, v4, v7

    if-gez v4, :cond_4d

    .line 62
    return-void

    .line 64
    :cond_4d
    invoke-interface {v1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v4

    invoke-interface {v4, v6, v2, v3}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    move-result-object v2

    invoke-interface {v2}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 65
    new-instance v2, Ljava/lang/Thread;

    new-instance v3, Lcom/vk/music/updater/UpdateChecker$3;

    invoke-direct {v3, v0, v1, p0}, Lcom/vk/music/updater/UpdateChecker$3;-><init>(Landroid/content/Context;Landroid/content/SharedPreferences;Landroid/app/Activity;)V

    const-string p0, "vk-mod-update"

    invoke-direct {v2, v3, p0}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    .line 86
    invoke-virtual {v2}, Ljava/lang/Thread;->start()V

    .line 87
    return-void

    .line 38
    :cond_68
    :goto_68
    return-void
.end method

.method private static fetchLatest()Lcom/vk/music/updater/Release;
    .registers 11
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 195
    new-instance v0, Lorg/json/JSONArray;

    const-string v1, "https://api.github.com/repos/DanyaVoredom/DanyExternal-Releases/releases?per_page=100"

    invoke-static {v1}, Lcom/vk/music/updater/UpdateChecker;->get(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Lorg/json/JSONArray;-><init>(Ljava/lang/String;)V

    .line 196
    const/4 v1, 0x0

    move v2, v1

    :goto_d
    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v3

    const/4 v4, 0x0

    if-ge v2, v3, :cond_ca

    .line 197
    invoke-virtual {v0, v2}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v3

    .line 198
    const-string v5, "draft"

    invoke-virtual {v3, v5, v1}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;Z)Z

    move-result v5

    if-nez v5, :cond_c6

    const-string v5, "prerelease"

    invoke-virtual {v3, v5, v1}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;Z)Z

    move-result v5

    if-eqz v5, :cond_2a

    .line 199
    goto/16 :goto_c6

    .line 201
    :cond_2a
    const-string v5, "tag_name"

    const-string v6, ""

    invoke-virtual {v3, v5, v6}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 202
    const-string v6, "vk-"

    invoke-virtual {v5, v6}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v5

    if-nez v5, :cond_3c

    .line 203
    goto/16 :goto_c6

    .line 205
    :cond_3c
    const-string v5, "assets"

    invoke-virtual {v3, v5}, Lorg/json/JSONObject;->getJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v3

    .line 206
    nop

    .line 207
    move v5, v1

    :goto_44
    invoke-virtual {v3}, Lorg/json/JSONArray;->length()I

    move-result v6

    const-string v7, "browser_download_url"

    const-string v8, "name"

    if-ge v5, v6, :cond_66

    .line 208
    invoke-virtual {v3, v5}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v6

    .line 209
    const-string v9, "update.json"

    invoke-virtual {v6, v8}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    invoke-virtual {v9, v10}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-eqz v9, :cond_63

    .line 210
    invoke-virtual {v6, v7}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 211
    goto :goto_66

    .line 207
    :cond_63
    add-int/lit8 v5, v5, 0x1

    goto :goto_44

    .line 214
    :cond_66
    :goto_66
    if-nez v4, :cond_69

    .line 215
    goto :goto_c6

    .line 217
    :cond_69
    new-instance v5, Lorg/json/JSONObject;

    invoke-static {v4}, Lcom/vk/music/updater/UpdateChecker;->get(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    invoke-direct {v5, v4}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 218
    new-instance v4, Lcom/vk/music/updater/Release;

    invoke-direct {v4}, Lcom/vk/music/updater/Release;-><init>()V

    .line 219
    const-string v6, "versionName"

    invoke-virtual {v5, v6}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    iput-object v6, v4, Lcom/vk/music/updater/Release;->versionName:Ljava/lang/String;

    .line 220
    const-string v6, "versionCode"

    invoke-virtual {v5, v6}, Lorg/json/JSONObject;->getLong(Ljava/lang/String;)J

    move-result-wide v9

    iput-wide v9, v4, Lcom/vk/music/updater/Release;->versionCode:J

    .line 221
    const-string v6, "modRevision"

    invoke-virtual {v5, v6, v1}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v6

    iput v6, v4, Lcom/vk/music/updater/Release;->modRevision:I

    .line 222
    const-string v6, "sha256"

    invoke-virtual {v5, v6}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    iput-object v6, v4, Lcom/vk/music/updater/Release;->sha256:Ljava/lang/String;

    .line 223
    const-string v6, "size"

    const-wide/16 v9, 0x0

    invoke-virtual {v5, v6, v9, v10}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v9

    iput-wide v9, v4, Lcom/vk/music/updater/Release;->size:J

    .line 224
    const-string v6, "apk"

    invoke-virtual {v5, v6}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 225
    move v6, v1

    :goto_a8
    invoke-virtual {v3}, Lorg/json/JSONArray;->length()I

    move-result v9

    if-ge v6, v9, :cond_c6

    .line 226
    invoke-virtual {v3, v6}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v9

    .line 227
    invoke-virtual {v9, v8}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    invoke-virtual {v5, v10}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v10

    if-eqz v10, :cond_c3

    .line 228
    invoke-virtual {v9, v7}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    iput-object v0, v4, Lcom/vk/music/updater/Release;->apkUrl:Ljava/lang/String;

    .line 229
    return-object v4

    .line 225
    :cond_c3
    add-int/lit8 v6, v6, 0x1

    goto :goto_a8

    .line 196
    :cond_c6
    :goto_c6
    add-int/lit8 v2, v2, 0x1

    goto/16 :goto_d

    .line 233
    :cond_ca
    return-object v4
.end method

.method private static get(Ljava/lang/String;)Ljava/lang/String;
    .registers 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 237
    new-instance v0, Ljava/net/URL;

    invoke-direct {v0, p0}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object p0

    check-cast p0, Ljava/net/HttpURLConnection;

    .line 238
    const/16 v0, 0x3a98

    invoke-virtual {p0, v0}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    .line 239
    const/16 v0, 0x4e20

    invoke-virtual {p0, v0}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    .line 240
    const-string v0, "User-Agent"

    const-string v1, "VKMusicModUpdater"

    invoke-virtual {p0, v0, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 241
    const-string v0, "Accept"

    const-string v1, "application/vnd.github+json"

    invoke-virtual {p0, v0, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 243
    :try_start_23
    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v0

    .line 244
    const/16 v1, 0xc8

    if-ne v0, v1, :cond_44

    .line 247
    new-instance v0, Ljava/io/BufferedInputStream;

    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/io/BufferedInputStream;-><init>(Ljava/io/InputStream;)V
    :try_end_34
    .catchall {:try_start_23 .. :try_end_34} :catchall_5d

    .line 249
    :try_start_34
    invoke-static {v0}, Lcom/vk/music/updater/UpdateChecker;->readText(Ljava/io/InputStream;)Ljava/lang/String;

    move-result-object v1
    :try_end_38
    .catchall {:try_start_34 .. :try_end_38} :catchall_3f

    .line 251
    :try_start_38
    invoke-virtual {v0}, Ljava/io/InputStream;->close()V
    :try_end_3b
    .catchall {:try_start_38 .. :try_end_3b} :catchall_5d

    .line 254
    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 249
    return-object v1

    .line 251
    :catchall_3f
    move-exception v1

    :try_start_40
    invoke-virtual {v0}, Ljava/io/InputStream;->close()V

    .line 252
    throw v1

    .line 245
    :cond_44
    new-instance v1, Ljava/lang/IllegalStateException;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "http "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v1
    :try_end_5d
    .catchall {:try_start_40 .. :try_end_5d} :catchall_5d

    .line 254
    :catchall_5d
    move-exception v0

    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 255
    throw v0
.end method

.method static install(Landroid/app/Activity;)Z
    .registers 6

    .line 131
    sget-object v0, Lcom/vk/music/updater/DownloadState;->uri:Landroid/net/Uri;

    .line 132
    const/4 v1, 0x0

    if-nez v0, :cond_6

    .line 133
    return v1

    .line 135
    :cond_6
    invoke-virtual {p0}, Landroid/app/Activity;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v2

    invoke-virtual {v2}, Landroid/content/pm/PackageManager;->canRequestPackageInstalls()Z

    move-result v2

    const/4 v3, 0x1

    if-nez v2, :cond_42

    .line 136
    const-string v0, "\u0420\u0430\u0437\u0440\u0435\u0448\u0438\u0442\u0435 \u0443\u0441\u0442\u0430\u043d\u043e\u0432\u043a\u0443 \u0438\u0437 \u044d\u0442\u043e\u0433\u043e \u043f\u0440\u0438\u043b\u043e\u0436\u0435\u043d\u0438\u044f"

    invoke-static {p0, v0, v3}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v0

    invoke-virtual {v0}, Landroid/widget/Toast;->show()V

    .line 138
    :try_start_1a
    new-instance v0, Landroid/content/Intent;

    const-string v2, "android.settings.MANAGE_UNKNOWN_APP_SOURCES"

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "package:"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    .line 139
    invoke-virtual {p0}, Landroid/app/Activity;->getPackageName()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v3

    invoke-direct {v0, v2, v3}, Landroid/content/Intent;-><init>(Ljava/lang/String;Landroid/net/Uri;)V

    .line 140
    invoke-virtual {p0, v0}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V
    :try_end_3f
    .catchall {:try_start_1a .. :try_end_3f} :catchall_40

    .line 142
    goto :goto_41

    .line 141
    :catchall_40
    move-exception p0

    .line 143
    :goto_41
    return v1

    .line 146
    :cond_42
    :try_start_42
    new-instance v2, Landroid/content/Intent;

    const-string v4, "android.intent.action.VIEW"

    invoke-direct {v2, v4}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    .line 147
    const-string v4, "application/vnd.android.package-archive"

    invoke-virtual {v2, v0, v4}, Landroid/content/Intent;->setDataAndType(Landroid/net/Uri;Ljava/lang/String;)Landroid/content/Intent;

    .line 148
    invoke-virtual {v2, v3}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    .line 149
    invoke-virtual {p0, v2}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V
    :try_end_54
    .catchall {:try_start_42 .. :try_end_54} :catchall_55

    .line 150
    return v3

    .line 151
    :catchall_55
    move-exception v0

    .line 152
    const-string v0, "\u041d\u0435 \u0443\u0434\u0430\u043b\u043e\u0441\u044c \u043e\u0442\u043a\u0440\u044b\u0442\u044c \u0443\u0441\u0442\u0430\u043d\u043e\u0432\u0449\u0438\u043a"

    invoke-static {p0, v0, v3}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p0

    invoke-virtual {p0}, Landroid/widget/Toast;->show()V

    .line 153
    return v1
.end method

.method private static isNewer(Landroid/content/Context;Lcom/vk/music/updater/Release;)Z
    .registers 9
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 187
    invoke-virtual {p0}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v0

    invoke-virtual {p0}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v1

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/content/pm/PackageManager;->getPackageInfo(Ljava/lang/String;I)Landroid/content/pm/PackageInfo;

    move-result-object v0

    invoke-virtual {v0}, Landroid/content/pm/PackageInfo;->getLongVersionCode()J

    move-result-wide v0

    .line 188
    iget-wide v3, p1, Lcom/vk/music/updater/Release;->versionCode:J

    cmp-long v3, v3, v0

    const/4 v4, 0x1

    if-lez v3, :cond_19

    .line 189
    return v4

    .line 191
    :cond_19
    iget-wide v5, p1, Lcom/vk/music/updater/Release;->versionCode:J

    cmp-long v0, v5, v0

    if-nez v0, :cond_28

    iget p1, p1, Lcom/vk/music/updater/Release;->modRevision:I

    invoke-static {p0}, Lcom/vk/music/updater/UpdateChecker;->localRevision(Landroid/content/Context;)I

    move-result p0

    if-le p1, p0, :cond_28

    move v2, v4

    :cond_28
    return v2
.end method

.method private static localRevision(Landroid/content/Context;)I
    .registers 5

    .line 179
    invoke-virtual {p0}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;

    move-result-object v0

    const-string v1, "integer"

    invoke-virtual {p0}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v2

    const-string v3, "vk_mod_revision"

    invoke-virtual {v0, v3, v1, v2}, Landroid/content/res/Resources;->getIdentifier(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I

    move-result v0

    .line 180
    if-nez v0, :cond_14

    .line 181
    const/4 p0, 0x0

    return p0

    .line 183
    :cond_14
    invoke-virtual {p0}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;

    move-result-object p0

    invoke-virtual {p0, v0}, Landroid/content/res/Resources;->getInteger(I)I

    move-result p0

    return p0
.end method

.method private static onMain(Ljava/lang/Runnable;)V
    .registers 3

    .line 171
    invoke-static {}, Landroid/os/Looper;->myLooper()Landroid/os/Looper;

    move-result-object v0

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    if-ne v0, v1, :cond_e

    .line 172
    invoke-interface {p0}, Ljava/lang/Runnable;->run()V

    goto :goto_1a

    .line 174
    :cond_e
    new-instance v0, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    invoke-virtual {v0, p0}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 176
    :goto_1a
    return-void
.end method

.method private static readText(Ljava/io/InputStream;)Ljava/lang/String;
    .registers 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 259
    new-instance v0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V

    .line 260
    const/16 v1, 0x2000

    new-array v1, v1, [B

    .line 262
    :goto_9
    invoke-virtual {p0, v1}, Ljava/io/InputStream;->read([B)I

    move-result v2

    const/4 v3, -0x1

    if-eq v2, v3, :cond_15

    .line 263
    const/4 v3, 0x0

    invoke-virtual {v0, v1, v3, v2}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_9

    .line 265
    :cond_15
    const-string p0, "UTF-8"

    invoke-virtual {v0, p0}, Ljava/io/ByteArrayOutputStream;->toString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static requestNotificationPermission(Landroid/app/Activity;)V
    .registers 4

    .line 158
    const-string v0, "android.permission.POST_NOTIFICATIONS"

    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v2, 0x21

    if-ge v1, v2, :cond_9

    .line 159
    return-void

    .line 162
    :cond_9
    :try_start_9
    invoke-virtual {p0, v0}, Landroid/app/Activity;->checkSelfPermission(Ljava/lang/String;)I

    move-result v1

    if-eqz v1, :cond_19

    .line 164
    filled-new-array {v0}, [Ljava/lang/String;

    move-result-object v0

    const v1, 0x564b4d

    invoke-virtual {p0, v0, v1}, Landroid/app/Activity;->requestPermissions([Ljava/lang/String;I)V
    :try_end_19
    .catchall {:try_start_9 .. :try_end_19} :catchall_1a

    .line 167
    :cond_19
    goto :goto_1b

    .line 166
    :catchall_1a
    move-exception p0

    .line 168
    :goto_1b
    return-void
.end method

.method static retry(Landroid/app/Activity;)V
    .registers 3

    .line 122
    sget-object v0, Lcom/vk/music/updater/DownloadState;->release:Lcom/vk/music/updater/Release;

    .line 123
    if-nez v0, :cond_f

    .line 124
    const-string v0, "\u041d\u0435\u0442 \u0434\u0430\u043d\u043d\u044b\u0445 \u043e\u0431 \u043e\u0431\u043d\u043e\u0432\u043b\u0435\u043d\u0438\u0438"

    const/4 v1, 0x0

    invoke-static {p0, v0, v1}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p0

    invoke-virtual {p0}, Landroid/widget/Toast;->show()V

    .line 125
    return-void

    .line 127
    :cond_f
    invoke-static {p0, v0}, Lcom/vk/music/updater/UpdateChecker;->startDownload(Landroid/app/Activity;Lcom/vk/music/updater/Release;)V

    .line 128
    return-void
.end method

.method static startDownload(Landroid/app/Activity;Lcom/vk/music/updater/Release;)V
    .registers 9

    .line 90
    if-eqz p0, :cond_8a

    if-eqz p1, :cond_8a

    invoke-virtual {p0}, Landroid/app/Activity;->isFinishing()Z

    move-result v0

    if-eqz v0, :cond_c

    goto/16 :goto_8a

    .line 93
    :cond_c
    iget-wide v0, p1, Lcom/vk/music/updater/Release;->size:J

    const-wide/16 v2, 0x0

    cmp-long v0, v0, v2

    if-lez v0, :cond_17

    iget-wide v0, p1, Lcom/vk/music/updater/Release;->size:J

    goto :goto_1a

    :cond_17
    const-wide/32 v0, 0x6400000

    .line 94
    :goto_1a
    new-instance v4, Ljava/io/File;

    invoke-virtual {p0}, Landroid/app/Activity;->getCacheDir()Ljava/io/File;

    move-result-object v5

    const-string v6, "updates"

    invoke-direct {v4, v5, v6}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 95
    new-instance v5, Ljava/io/File;

    const-string v6, "VK_Music_update.apk.part"

    invoke-direct {v5, v4, v6}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 96
    invoke-virtual {v5}, Ljava/io/File;->exists()Z

    move-result v4

    if-eqz v4, :cond_36

    invoke-virtual {v5}, Ljava/io/File;->length()J

    move-result-wide v2

    .line 97
    :cond_36
    new-instance v4, Landroid/os/StatFs;

    invoke-virtual {p0}, Landroid/app/Activity;->getCacheDir()Ljava/io/File;

    move-result-object v5

    invoke-virtual {v5}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v5

    invoke-direct {v4, v5}, Landroid/os/StatFs;-><init>(Ljava/lang/String;)V

    invoke-virtual {v4}, Landroid/os/StatFs;->getAvailableBytes()J

    move-result-wide v4

    .line 98
    sub-long/2addr v0, v2

    const-wide/32 v2, 0x1400000

    add-long/2addr v0, v2

    cmp-long v0, v4, v0

    const/4 v1, 0x1

    if-gez v0, :cond_5b

    .line 99
    const-string p1, "\u041d\u0435\u0434\u043e\u0441\u0442\u0430\u0442\u043e\u0447\u043d\u043e \u043c\u0435\u0441\u0442\u0430 \u0434\u043b\u044f \u043e\u0431\u043d\u043e\u0432\u043b\u0435\u043d\u0438\u044f"

    invoke-static {p0, p1, v1}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p0

    invoke-virtual {p0}, Landroid/widget/Toast;->show()V

    .line 100
    return-void

    .line 102
    :cond_5b
    invoke-static {}, Lcom/vk/music/updater/DownloadState;->reset()V

    .line 103
    sput-object p1, Lcom/vk/music/updater/DownloadState;->release:Lcom/vk/music/updater/Release;

    .line 104
    sput v1, Lcom/vk/music/updater/DownloadState;->phase:I

    .line 105
    iget-wide v0, p1, Lcom/vk/music/updater/Release;->size:J

    sput-wide v0, Lcom/vk/music/updater/DownloadState;->total:J

    .line 106
    iget-object v0, p1, Lcom/vk/music/updater/Release;->versionName:Ljava/lang/String;

    sput-object v0, Lcom/vk/music/updater/DownloadState;->versionName:Ljava/lang/String;

    .line 107
    iget v0, p1, Lcom/vk/music/updater/Release;->modRevision:I

    sput v0, Lcom/vk/music/updater/DownloadState;->modRevision:I

    .line 108
    invoke-static {}, Lcom/vk/music/updater/UpdateDialog;->allow()V

    .line 109
    invoke-static {p0}, Lcom/vk/music/updater/UpdateChecker;->requestNotificationPermission(Landroid/app/Activity;)V

    .line 111
    :try_start_74
    invoke-static {p0, p1}, Lcom/vk/music/updater/UpdateService;->start(Landroid/content/Context;Lcom/vk/music/updater/Release;)V
    :try_end_77
    .catchall {:try_start_74 .. :try_end_77} :catchall_7c

    .line 117
    nop

    .line 118
    invoke-static {p0}, Lcom/vk/music/updater/UpdateDialog;->showProgress(Landroid/app/Activity;)V

    .line 119
    return-void

    .line 112
    :catchall_7c
    move-exception p1

    .line 113
    const-string p1, "\u041d\u0435 \u0443\u0434\u0430\u043b\u043e\u0441\u044c \u0437\u0430\u043f\u0443\u0441\u0442\u0438\u0442\u044c \u0437\u0430\u0433\u0440\u0443\u0437\u043a\u0443"

    sput-object p1, Lcom/vk/music/updater/DownloadState;->error:Ljava/lang/String;

    .line 114
    const/4 p1, 0x5

    sput p1, Lcom/vk/music/updater/DownloadState;->phase:I

    .line 115
    sget-object p1, Lcom/vk/music/updater/DownloadState;->error:Ljava/lang/String;

    invoke-static {p0, p1}, Lcom/vk/music/updater/UpdateDialog;->showError(Landroid/app/Activity;Ljava/lang/String;)V

    .line 116
    return-void

    .line 91
    :cond_8a
    :goto_8a
    return-void
.end method
