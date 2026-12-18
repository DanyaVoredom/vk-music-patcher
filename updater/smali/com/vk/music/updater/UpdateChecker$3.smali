.class Lcom/vk/music/updater/UpdateChecker$3;
.super Ljava/lang/Object;
.source "UpdateChecker.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/vk/music/updater/UpdateChecker;->check(Landroid/app/Activity;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$activity:Landroid/app/Activity;

.field final synthetic val$app:Landroid/content/Context;

.field final synthetic val$prefs:Landroid/content/SharedPreferences;


# direct methods
.method constructor <init>(Landroid/content/Context;Landroid/content/SharedPreferences;Landroid/app/Activity;)V
    .registers 4
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 65
    iput-object p1, p0, Lcom/vk/music/updater/UpdateChecker$3;->val$app:Landroid/content/Context;

    iput-object p2, p0, Lcom/vk/music/updater/UpdateChecker$3;->val$prefs:Landroid/content/SharedPreferences;

    iput-object p3, p0, Lcom/vk/music/updater/UpdateChecker$3;->val$activity:Landroid/app/Activity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .registers 6

    .line 69
    :try_start_0
    # invokes: Lcom/vk/music/updater/UpdateChecker;->fetchLatest()Lcom/vk/music/updater/Release;
    invoke-static {}, Lcom/vk/music/updater/UpdateChecker;->access$000()Lcom/vk/music/updater/Release;

    move-result-object v0

    .line 70
    if-eqz v0, :cond_38

    iget-object v1, p0, Lcom/vk/music/updater/UpdateChecker$3;->val$app:Landroid/content/Context;

    # invokes: Lcom/vk/music/updater/UpdateChecker;->isNewer(Landroid/content/Context;Lcom/vk/music/updater/Release;)Z
    invoke-static {v1, v0}, Lcom/vk/music/updater/UpdateChecker;->access$100(Landroid/content/Context;Lcom/vk/music/updater/Release;)Z

    move-result v1

    if-nez v1, :cond_f

    goto :goto_38

    .line 73
    :cond_f
    iget-object v1, p0, Lcom/vk/music/updater/UpdateChecker$3;->val$prefs:Landroid/content/SharedPreferences;

    const-string v2, "skipped_code"

    const-wide/16 v3, -0x1

    invoke-interface {v1, v2, v3, v4}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v1

    iget-wide v3, v0, Lcom/vk/music/updater/Release;->versionCode:J

    cmp-long v1, v1, v3

    if-nez v1, :cond_2d

    iget-object v1, p0, Lcom/vk/music/updater/UpdateChecker$3;->val$prefs:Landroid/content/SharedPreferences;

    const-string v2, "skipped_revision"

    .line 74
    const/4 v3, -0x1

    invoke-interface {v1, v2, v3}, Landroid/content/SharedPreferences;->getInt(Ljava/lang/String;I)I

    move-result v1

    iget v2, v0, Lcom/vk/music/updater/Release;->modRevision:I

    if-ne v1, v2, :cond_2d

    .line 75
    return-void

    .line 77
    :cond_2d
    new-instance v1, Lcom/vk/music/updater/UpdateChecker$3$1;

    iget-object v2, p0, Lcom/vk/music/updater/UpdateChecker$3;->val$activity:Landroid/app/Activity;

    invoke-direct {v1, p0, v2, v0}, Lcom/vk/music/updater/UpdateChecker$3$1;-><init>(Lcom/vk/music/updater/UpdateChecker$3;Landroid/app/Activity;Lcom/vk/music/updater/Release;)V

    # invokes: Lcom/vk/music/updater/UpdateChecker;->onMain(Ljava/lang/Runnable;)V
    invoke-static {v1}, Lcom/vk/music/updater/UpdateChecker;->access$200(Ljava/lang/Runnable;)V
    :try_end_37
    .catchall {:try_start_0 .. :try_end_37} :catchall_39

    .line 84
    goto :goto_3a

    .line 71
    :cond_38
    :goto_38
    return-void

    .line 83
    :catchall_39
    move-exception v0

    .line 85
    :goto_3a
    return-void
.end method
