.class Lcom/vk/music/updater/UpdateService$1;
.super Ljava/lang/Object;
.source "UpdateService.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/vk/music/updater/UpdateService;->onStartCommand(Landroid/content/Intent;II)I
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/vk/music/updater/UpdateService;

.field final synthetic val$sha:Ljava/lang/String;

.field final synthetic val$size:J

.field final synthetic val$url:Ljava/lang/String;


# direct methods
.method constructor <init>(Lcom/vk/music/updater/UpdateService;Ljava/lang/String;Ljava/lang/String;J)V
    .registers 6
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010,
            0x1010,
            0x1010,
            0x1010
        }
        names = {
            null,
            null,
            null,
            null
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 101
    iput-object p2, p0, Lcom/vk/music/updater/UpdateService$1;->val$url:Ljava/lang/String;

    iput-object p3, p0, Lcom/vk/music/updater/UpdateService$1;->val$sha:Ljava/lang/String;

    iput-wide p4, p0, Lcom/vk/music/updater/UpdateService$1;->val$size:J

    iput-object p1, p0, Lcom/vk/music/updater/UpdateService$1;->this$0:Lcom/vk/music/updater/UpdateService;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .registers 6

    .line 104
    iget-object v0, p0, Lcom/vk/music/updater/UpdateService$1;->this$0:Lcom/vk/music/updater/UpdateService;

    iget-object v1, p0, Lcom/vk/music/updater/UpdateService$1;->val$url:Ljava/lang/String;

    iget-object v2, p0, Lcom/vk/music/updater/UpdateService$1;->val$sha:Ljava/lang/String;

    iget-wide v3, p0, Lcom/vk/music/updater/UpdateService$1;->val$size:J

    # invokes: Lcom/vk/music/updater/UpdateService;->download(Ljava/lang/String;Ljava/lang/String;J)V
    invoke-static {v0, v1, v2, v3, v4}, Lcom/vk/music/updater/UpdateService;->access$000(Lcom/vk/music/updater/UpdateService;Ljava/lang/String;Ljava/lang/String;J)V

    .line 105
    return-void
.end method
