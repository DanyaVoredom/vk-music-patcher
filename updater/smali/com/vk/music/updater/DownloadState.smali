.class final Lcom/vk/music/updater/DownloadState;
.super Ljava/lang/Object;
.source "DownloadState.java"


# static fields
.field static final CANCELLED:I = 0x6

.field static final CONNECTING:I = 0x1

.field static final DOWNLOADING:I = 0x2

.field static final ERROR:I = 0x5

.field static final IDLE:I = 0x0

.field static final READY:I = 0x4

.field static final VERIFYING:I = 0x3

.field static volatile downloaded:J

.field static volatile error:Ljava/lang/String;

.field static volatile modRevision:I

.field static volatile phase:I

.field static volatile release:Lcom/vk/music/updater/Release;

.field static volatile speed:J

.field static volatile total:J

.field static volatile uri:Landroid/net/Uri;

.field static volatile versionName:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .registers 1

    .line 14
    const/4 v0, 0x0

    sput v0, Lcom/vk/music/updater/DownloadState;->phase:I

    .line 18
    const-string v0, ""

    sput-object v0, Lcom/vk/music/updater/DownloadState;->error:Ljava/lang/String;

    .line 20
    sput-object v0, Lcom/vk/music/updater/DownloadState;->versionName:Ljava/lang/String;

    return-void
.end method

.method private constructor <init>()V
    .registers 1

    .line 24
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 25
    return-void
.end method

.method static active()Z
    .registers 3

    .line 28
    sget v0, Lcom/vk/music/updater/DownloadState;->phase:I

    .line 29
    const/4 v1, 0x1

    if-eq v0, v1, :cond_d

    const/4 v2, 0x2

    if-eq v0, v2, :cond_d

    const/4 v2, 0x3

    if-ne v0, v2, :cond_c

    goto :goto_d

    :cond_c
    const/4 v1, 0x0

    :cond_d
    :goto_d
    return v1
.end method

.method static reset()V
    .registers 2

    .line 33
    const/4 v0, 0x0

    sput v0, Lcom/vk/music/updater/DownloadState;->phase:I

    .line 34
    const-wide/16 v0, 0x0

    sput-wide v0, Lcom/vk/music/updater/DownloadState;->downloaded:J

    .line 35
    sput-wide v0, Lcom/vk/music/updater/DownloadState;->total:J

    .line 36
    sput-wide v0, Lcom/vk/music/updater/DownloadState;->speed:J

    .line 37
    const-string v0, ""

    sput-object v0, Lcom/vk/music/updater/DownloadState;->error:Ljava/lang/String;

    .line 38
    const/4 v0, 0x0

    sput-object v0, Lcom/vk/music/updater/DownloadState;->uri:Landroid/net/Uri;

    .line 39
    return-void
.end method
