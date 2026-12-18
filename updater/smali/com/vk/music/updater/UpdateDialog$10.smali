.class Lcom/vk/music/updater/UpdateDialog$10;
.super Ljava/lang/Object;
.source "UpdateDialog.java"

# interfaces
.implements Landroid/content/DialogInterface$OnDismissListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/vk/music/updater/UpdateDialog;->attach(Landroid/app/AlertDialog;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# direct methods
.method constructor <init>()V
    .registers 1

    .line 326
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onDismiss(Landroid/content/DialogInterface;)V
    .registers 3

    .line 329
    # getter for: Lcom/vk/music/updater/UpdateDialog;->dialog:Landroid/app/AlertDialog;
    invoke-static {}, Lcom/vk/music/updater/UpdateDialog;->access$100()Landroid/app/AlertDialog;

    move-result-object v0

    if-ne v0, p1, :cond_14

    .line 330
    const/4 p1, 0x0

    # setter for: Lcom/vk/music/updater/UpdateDialog;->dialog:Landroid/app/AlertDialog;
    invoke-static {p1}, Lcom/vk/music/updater/UpdateDialog;->access$102(Landroid/app/AlertDialog;)Landroid/app/AlertDialog;

    .line 331
    # setter for: Lcom/vk/music/updater/UpdateDialog;->host:Landroid/app/Activity;
    invoke-static {p1}, Lcom/vk/music/updater/UpdateDialog;->access$702(Landroid/app/Activity;)Landroid/app/Activity;

    .line 332
    const/4 p1, 0x0

    # setter for: Lcom/vk/music/updater/UpdateDialog;->mode:I
    invoke-static {p1}, Lcom/vk/music/updater/UpdateDialog;->access$802(I)I

    .line 333
    # invokes: Lcom/vk/music/updater/UpdateDialog;->stopTicker()V
    invoke-static {}, Lcom/vk/music/updater/UpdateDialog;->access$300()V

    .line 335
    :cond_14
    return-void
.end method
