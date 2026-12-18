.class Lcom/vk/music/updater/UpdateDialog$6;
.super Ljava/lang/Object;
.source "UpdateDialog.java"

# interfaces
.implements Landroid/content/DialogInterface$OnClickListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/vk/music/updater/UpdateDialog;->showReady(Landroid/app/Activity;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$activity:Landroid/app/Activity;


# direct methods
.method constructor <init>(Landroid/app/Activity;)V
    .registers 2
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 125
    iput-object p1, p0, Lcom/vk/music/updater/UpdateDialog$6;->val$activity:Landroid/app/Activity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onClick(Landroid/content/DialogInterface;I)V
    .registers 3

    .line 128
    iget-object p1, p0, Lcom/vk/music/updater/UpdateDialog$6;->val$activity:Landroid/app/Activity;

    invoke-static {p1}, Lcom/vk/music/updater/UpdateChecker;->install(Landroid/app/Activity;)Z

    move-result p1

    if-eqz p1, :cond_c

    .line 129
    const/4 p1, 0x1

    # setter for: Lcom/vk/music/updater/UpdateDialog;->suppressed:Z
    invoke-static {p1}, Lcom/vk/music/updater/UpdateDialog;->access$002(Z)Z

    .line 131
    :cond_c
    return-void
.end method
