.class final Lcom/vk/music/updater/UpdateService$CancelledException;
.super Ljava/lang/Exception;
.source "UpdateService.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/vk/music/updater/UpdateService;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "CancelledException"
.end annotation


# direct methods
.method private constructor <init>()V
    .registers 1

    .line 473
    invoke-direct {p0}, Ljava/lang/Exception;-><init>()V

    return-void
.end method

.method synthetic constructor <init>(Lcom/vk/music/updater/UpdateService$1;)V
    .registers 2

    .line 473
    invoke-direct {p0}, Lcom/vk/music/updater/UpdateService$CancelledException;-><init>()V

    return-void
.end method
