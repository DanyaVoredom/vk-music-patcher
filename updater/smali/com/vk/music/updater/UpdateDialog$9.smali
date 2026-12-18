.class Lcom/vk/music/updater/UpdateDialog$9;
.super Ljava/lang/Object;
.source "UpdateDialog.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/vk/music/updater/UpdateDialog;->startTicker(Landroid/app/Activity;Landroid/widget/TextView;Landroid/widget/ProgressBar;Landroid/widget/TextView;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$activity:Landroid/app/Activity;

.field final synthetic val$bar:Landroid/widget/ProgressBar;

.field final synthetic val$details:Landroid/widget/TextView;

.field final synthetic val$status:Landroid/widget/TextView;


# direct methods
.method constructor <init>(Landroid/app/Activity;Landroid/widget/TextView;Landroid/widget/ProgressBar;Landroid/widget/TextView;)V
    .registers 5
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 175
    iput-object p1, p0, Lcom/vk/music/updater/UpdateDialog$9;->val$activity:Landroid/app/Activity;

    iput-object p2, p0, Lcom/vk/music/updater/UpdateDialog$9;->val$status:Landroid/widget/TextView;

    iput-object p3, p0, Lcom/vk/music/updater/UpdateDialog$9;->val$bar:Landroid/widget/ProgressBar;

    iput-object p4, p0, Lcom/vk/music/updater/UpdateDialog$9;->val$details:Landroid/widget/TextView;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .registers 4

    .line 178
    # getter for: Lcom/vk/music/updater/UpdateDialog;->dialog:Landroid/app/AlertDialog;
    invoke-static {}, Lcom/vk/music/updater/UpdateDialog;->access$100()Landroid/app/AlertDialog;

    move-result-object v0

    if-eqz v0, :cond_58

    iget-object v0, p0, Lcom/vk/music/updater/UpdateDialog$9;->val$activity:Landroid/app/Activity;

    # invokes: Lcom/vk/music/updater/UpdateDialog;->usable(Landroid/app/Activity;)Z
    invoke-static {v0}, Lcom/vk/music/updater/UpdateDialog;->access$200(Landroid/app/Activity;)Z

    move-result v0

    if-nez v0, :cond_f

    goto :goto_58

    .line 182
    :cond_f
    sget v0, Lcom/vk/music/updater/DownloadState;->phase:I

    .line 183
    const/4 v1, 0x6

    if-ne v0, v1, :cond_24

    .line 184
    # invokes: Lcom/vk/music/updater/UpdateDialog;->dismiss()V
    invoke-static {}, Lcom/vk/music/updater/UpdateDialog;->access$400()V

    .line 185
    iget-object v0, p0, Lcom/vk/music/updater/UpdateDialog$9;->val$activity:Landroid/app/Activity;

    const-string v1, "\u0417\u0430\u0433\u0440\u0443\u0437\u043a\u0430 \u043e\u0442\u043c\u0435\u043d\u0435\u043d\u0430"

    const/4 v2, 0x0

    invoke-static {v0, v1, v2}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v0

    invoke-virtual {v0}, Landroid/widget/Toast;->show()V

    .line 186
    return-void

    .line 188
    :cond_24
    const/4 v1, 0x5

    if-ne v0, v1, :cond_32

    .line 189
    sget-object v0, Lcom/vk/music/updater/DownloadState;->error:Ljava/lang/String;

    .line 190
    # invokes: Lcom/vk/music/updater/UpdateDialog;->dismiss()V
    invoke-static {}, Lcom/vk/music/updater/UpdateDialog;->access$400()V

    .line 191
    iget-object v1, p0, Lcom/vk/music/updater/UpdateDialog$9;->val$activity:Landroid/app/Activity;

    invoke-static {v1, v0}, Lcom/vk/music/updater/UpdateDialog;->showError(Landroid/app/Activity;Ljava/lang/String;)V

    .line 192
    return-void

    .line 194
    :cond_32
    const/4 v1, 0x4

    if-ne v0, v1, :cond_45

    .line 195
    # invokes: Lcom/vk/music/updater/UpdateDialog;->dismiss()V
    invoke-static {}, Lcom/vk/music/updater/UpdateDialog;->access$400()V

    .line 196
    iget-object v0, p0, Lcom/vk/music/updater/UpdateDialog$9;->val$activity:Landroid/app/Activity;

    invoke-static {v0}, Lcom/vk/music/updater/UpdateChecker;->install(Landroid/app/Activity;)Z

    move-result v0

    if-eqz v0, :cond_44

    .line 197
    const/4 v0, 0x1

    # setter for: Lcom/vk/music/updater/UpdateDialog;->suppressed:Z
    invoke-static {v0}, Lcom/vk/music/updater/UpdateDialog;->access$002(Z)Z

    .line 199
    :cond_44
    return-void

    .line 201
    :cond_45
    iget-object v0, p0, Lcom/vk/music/updater/UpdateDialog$9;->val$status:Landroid/widget/TextView;

    iget-object v1, p0, Lcom/vk/music/updater/UpdateDialog$9;->val$bar:Landroid/widget/ProgressBar;

    iget-object v2, p0, Lcom/vk/music/updater/UpdateDialog$9;->val$details:Landroid/widget/TextView;

    # invokes: Lcom/vk/music/updater/UpdateDialog;->render(Landroid/widget/TextView;Landroid/widget/ProgressBar;Landroid/widget/TextView;)V
    invoke-static {v0, v1, v2}, Lcom/vk/music/updater/UpdateDialog;->access$500(Landroid/widget/TextView;Landroid/widget/ProgressBar;Landroid/widget/TextView;)V

    .line 202
    # getter for: Lcom/vk/music/updater/UpdateDialog;->handler:Landroid/os/Handler;
    invoke-static {}, Lcom/vk/music/updater/UpdateDialog;->access$600()Landroid/os/Handler;

    move-result-object v0

    const-wide/16 v1, 0x190

    invoke-virtual {v0, p0, v1, v2}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 203
    return-void

    .line 179
    :cond_58
    :goto_58
    # invokes: Lcom/vk/music/updater/UpdateDialog;->stopTicker()V
    invoke-static {}, Lcom/vk/music/updater/UpdateDialog;->access$300()V

    .line 180
    return-void
.end method
