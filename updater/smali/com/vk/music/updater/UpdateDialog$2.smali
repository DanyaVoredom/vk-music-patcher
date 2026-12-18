.class Lcom/vk/music/updater/UpdateDialog$2;
.super Ljava/lang/Object;
.source "UpdateDialog.java"

# interfaces
.implements Landroid/content/DialogInterface$OnClickListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/vk/music/updater/UpdateDialog;->showAvailable(Landroid/app/Activity;Lcom/vk/music/updater/Release;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$activity:Landroid/app/Activity;

.field final synthetic val$release:Lcom/vk/music/updater/Release;


# direct methods
.method constructor <init>(Landroid/app/Activity;Lcom/vk/music/updater/Release;)V
    .registers 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 54
    iput-object p1, p0, Lcom/vk/music/updater/UpdateDialog$2;->val$activity:Landroid/app/Activity;

    iput-object p2, p0, Lcom/vk/music/updater/UpdateDialog$2;->val$release:Lcom/vk/music/updater/Release;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onClick(Landroid/content/DialogInterface;I)V
    .registers 3

    .line 57
    iget-object p1, p0, Lcom/vk/music/updater/UpdateDialog$2;->val$activity:Landroid/app/Activity;

    iget-object p2, p0, Lcom/vk/music/updater/UpdateDialog$2;->val$release:Lcom/vk/music/updater/Release;

    invoke-static {p1, p2}, Lcom/vk/music/updater/UpdateChecker;->startDownload(Landroid/app/Activity;Lcom/vk/music/updater/Release;)V

    .line 58
    return-void
.end method
