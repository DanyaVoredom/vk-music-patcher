.class final Lcom/vk/music/updater/UpdateDialog;
.super Ljava/lang/Object;
.source "UpdateDialog.java"


# static fields
.field private static final MODE_AVAILABLE:I = 0x1

.field private static final MODE_ERROR:I = 0x4

.field private static final MODE_PROGRESS:I = 0x2

.field private static final MODE_READY:I = 0x3

.field private static final TITLE:Ljava/lang/String; = "\u041e\u0431\u043d\u043e\u0432\u043b\u0435\u043d\u0438\u0435 VK \u041c\u0443\u0437\u044b\u043a\u0438"

.field private static dialog:Landroid/app/AlertDialog;

.field private static handler:Landroid/os/Handler;

.field private static host:Landroid/app/Activity;

.field private static mode:I

.field private static suppressed:Z

.field private static ticker:Ljava/lang/Runnable;


# direct methods
.method private constructor <init>()V
    .registers 1

    .line 31
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 32
    return-void
.end method

.method static synthetic access$002(Z)Z
    .registers 1

    .line 17
    sput-boolean p0, Lcom/vk/music/updater/UpdateDialog;->suppressed:Z

    return p0
.end method

.method static synthetic access$100()Landroid/app/AlertDialog;
    .registers 1

    .line 17
    sget-object v0, Lcom/vk/music/updater/UpdateDialog;->dialog:Landroid/app/AlertDialog;

    return-object v0
.end method

.method static synthetic access$102(Landroid/app/AlertDialog;)Landroid/app/AlertDialog;
    .registers 1

    .line 17
    sput-object p0, Lcom/vk/music/updater/UpdateDialog;->dialog:Landroid/app/AlertDialog;

    return-object p0
.end method

.method static synthetic access$200(Landroid/app/Activity;)Z
    .registers 1

    .line 17
    invoke-static {p0}, Lcom/vk/music/updater/UpdateDialog;->usable(Landroid/app/Activity;)Z

    move-result p0

    return p0
.end method

.method static synthetic access$300()V
    .registers 0

    .line 17
    invoke-static {}, Lcom/vk/music/updater/UpdateDialog;->stopTicker()V

    return-void
.end method

.method static synthetic access$400()V
    .registers 0

    .line 17
    invoke-static {}, Lcom/vk/music/updater/UpdateDialog;->dismiss()V

    return-void
.end method

.method static synthetic access$500(Landroid/widget/TextView;Landroid/widget/ProgressBar;Landroid/widget/TextView;)V
    .registers 3

    .line 17
    invoke-static {p0, p1, p2}, Lcom/vk/music/updater/UpdateDialog;->render(Landroid/widget/TextView;Landroid/widget/ProgressBar;Landroid/widget/TextView;)V

    return-void
.end method

.method static synthetic access$600()Landroid/os/Handler;
    .registers 1

    .line 17
    sget-object v0, Lcom/vk/music/updater/UpdateDialog;->handler:Landroid/os/Handler;

    return-object v0
.end method

.method static synthetic access$702(Landroid/app/Activity;)Landroid/app/Activity;
    .registers 1

    .line 17
    sput-object p0, Lcom/vk/music/updater/UpdateDialog;->host:Landroid/app/Activity;

    return-object p0
.end method

.method static synthetic access$802(I)I
    .registers 1

    .line 17
    sput p0, Lcom/vk/music/updater/UpdateDialog;->mode:I

    return p0
.end method

.method static allow()V
    .registers 1

    .line 35
    const/4 v0, 0x0

    sput-boolean v0, Lcom/vk/music/updater/UpdateDialog;->suppressed:Z

    .line 36
    return-void
.end method

.method private static attach(Landroid/app/AlertDialog;)V
    .registers 2

    .line 325
    sput-object p0, Lcom/vk/music/updater/UpdateDialog;->dialog:Landroid/app/AlertDialog;

    .line 326
    new-instance v0, Lcom/vk/music/updater/UpdateDialog$10;

    invoke-direct {v0}, Lcom/vk/music/updater/UpdateDialog$10;-><init>()V

    invoke-virtual {p0, v0}, Landroid/app/AlertDialog;->setOnDismissListener(Landroid/content/DialogInterface$OnDismissListener;)V

    .line 337
    return-void
.end method

.method private static detail(Landroid/content/Context;Landroid/widget/LinearLayout;Ljava/lang/String;)Landroid/widget/TextView;
    .registers 6

    .line 311
    new-instance v0, Landroid/widget/TextView;

    invoke-direct {v0, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    .line 312
    invoke-virtual {v0, p2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 313
    const/4 p2, 0x2

    const/high16 v1, 0x41500000    # 13.0f

    invoke-virtual {v0, p2, v1}, Landroid/widget/TextView;->setTextSize(IF)V

    .line 314
    const p2, 0x3f333333    # 0.7f

    invoke-virtual {v0, p2}, Landroid/widget/TextView;->setAlpha(F)V

    .line 315
    new-instance p2, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v1, -0x1

    const/4 v2, -0x2

    invoke-direct {p2, v1, v2}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 317
    nop

    .line 318
    invoke-virtual {p0}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;

    move-result-object p0

    invoke-virtual {p0}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object p0

    .line 317
    const/4 v1, 0x1

    const/high16 v2, 0x41000000    # 8.0f

    invoke-static {v1, v2, p0}, Landroid/util/TypedValue;->applyDimension(IFLandroid/util/DisplayMetrics;)F

    move-result p0

    float-to-int p0, p0

    .line 319
    iput p0, p2, Landroid/widget/LinearLayout$LayoutParams;->topMargin:I

    .line 320
    invoke-virtual {p1, v0, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 321
    return-object v0
.end method

.method private static dismiss()V
    .registers 2

    .line 340
    sget-object v0, Lcom/vk/music/updater/UpdateDialog;->dialog:Landroid/app/AlertDialog;

    .line 341
    const/4 v1, 0x0

    sput-object v1, Lcom/vk/music/updater/UpdateDialog;->dialog:Landroid/app/AlertDialog;

    .line 342
    sput-object v1, Lcom/vk/music/updater/UpdateDialog;->host:Landroid/app/Activity;

    .line 343
    const/4 v1, 0x0

    sput v1, Lcom/vk/music/updater/UpdateDialog;->mode:I

    .line 344
    invoke-static {}, Lcom/vk/music/updater/UpdateDialog;->stopTicker()V

    .line 345
    if-eqz v0, :cond_14

    .line 347
    :try_start_f
    invoke-virtual {v0}, Landroid/app/AlertDialog;->dismiss()V
    :try_end_12
    .catchall {:try_start_f .. :try_end_12} :catchall_13

    .line 349
    goto :goto_14

    .line 348
    :catchall_13
    move-exception v0

    .line 351
    :cond_14
    :goto_14
    return-void
.end method

.method private static downloadDetails(JJJ)Ljava/lang/String;
    .registers 11

    .line 244
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    .line 245
    const-wide/16 v1, 0x0

    cmp-long v3, p2, v1

    if-lez v3, :cond_21

    .line 246
    invoke-static {p0, p1}, Lcom/vk/music/updater/UpdateDialog;->formatBytes(J)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " \u0438\u0437 "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-static {p2, p3}, Lcom/vk/music/updater/UpdateDialog;->formatBytes(J)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    goto :goto_28

    .line 248
    :cond_21
    invoke-static {p0, p1}, Lcom/vk/music/updater/UpdateDialog;->formatBytes(J)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 250
    :goto_28
    cmp-long v1, p4, v1

    if-lez v1, :cond_52

    .line 251
    const-string v1, " \u00b7 "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-static {p4, p5}, Lcom/vk/music/updater/UpdateDialog;->formatBytes(J)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, "/\u0441"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 252
    cmp-long v1, p2, p0

    if-lez v1, :cond_52

    .line 253
    const-string v1, " \u00b7 \u043e\u0441\u0442\u0430\u043b\u043e\u0441\u044c "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    sub-long/2addr p2, p0

    div-long/2addr p2, p4

    invoke-static {p2, p3}, Lcom/vk/music/updater/UpdateDialog;->formatDuration(J)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 256
    :cond_52
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static formatBytes(J)Ljava/lang/String;
    .registers 5

    .line 272
    const-wide/16 v0, 0x0

    cmp-long v0, p0, v0

    if-gtz v0, :cond_9

    .line 273
    const-string p0, "0 \u041c\u0411"

    return-object p0

    .line 275
    :cond_9
    const-wide/32 v0, 0x100000

    cmp-long v0, p0, v0

    if-gez v0, :cond_25

    .line 276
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

    .line 278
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

.method private static formatDuration(J)Ljava/lang/String;
    .registers 8

    .line 260
    const-wide/16 v0, 0x1

    cmp-long v0, p0, v0

    if-gez v0, :cond_9

    .line 261
    const-string p0, "\u043c\u0435\u043d\u044c\u0448\u0435 \u0441\u0435\u043a\u0443\u043d\u0434\u044b"

    return-object p0

    .line 263
    :cond_9
    const-wide/16 v0, 0x3c

    cmp-long v2, p0, v0

    const-string v3, " \u0441"

    if-gez v2, :cond_23

    .line 264
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p0, p1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 266
    :cond_23
    div-long v4, p0, v0

    .line 267
    rem-long/2addr p0, v0

    .line 268
    const-wide/16 v0, 0x0

    cmp-long v0, p0, v0

    if-lez v0, :cond_44

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, v4, v5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " \u043c\u0438\u043d "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p0, p1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    goto :goto_53

    :cond_44
    new-instance p0, Ljava/lang/StringBuilder;

    invoke-direct {p0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p0, v4, v5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string p1, " \u043c\u0438\u043d"

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    :goto_53
    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static progress(Landroid/content/Context;Landroid/widget/LinearLayout;)Landroid/widget/ProgressBar;
    .registers 6

    .line 299
    new-instance v0, Landroid/widget/ProgressBar;

    const/4 v1, 0x0

    const v2, 0x1010078

    invoke-direct {v0, p0, v1, v2}, Landroid/widget/ProgressBar;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;I)V

    .line 300
    const/16 v1, 0x3e8

    invoke-virtual {v0, v1}, Landroid/widget/ProgressBar;->setMax(I)V

    .line 301
    new-instance v1, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v2, -0x1

    const/4 v3, -0x2

    invoke-direct {v1, v2, v3}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 303
    nop

    .line 304
    invoke-virtual {p0}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;

    move-result-object p0

    invoke-virtual {p0}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object p0

    .line 303
    const/4 v2, 0x1

    const/high16 v3, 0x41800000    # 16.0f

    invoke-static {v2, v3, p0}, Landroid/util/TypedValue;->applyDimension(IFLandroid/util/DisplayMetrics;)F

    move-result p0

    float-to-int p0, p0

    .line 305
    iput p0, v1, Landroid/widget/LinearLayout$LayoutParams;->topMargin:I

    .line 306
    invoke-virtual {p1, v0, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 307
    return-object v0
.end method

.method private static render(Landroid/widget/TextView;Landroid/widget/ProgressBar;Landroid/widget/TextView;)V
    .registers 15

    .line 209
    sget-wide v0, Lcom/vk/music/updater/DownloadState;->downloaded:J

    .line 210
    sget-wide v2, Lcom/vk/music/updater/DownloadState;->total:J

    .line 211
    sget-wide v4, Lcom/vk/music/updater/DownloadState;->speed:J

    .line 212
    sget v6, Lcom/vk/music/updater/DownloadState;->phase:I

    .line 213
    const-string v7, ""

    const-wide/16 v8, 0x0

    const/4 v10, 0x1

    if-ne v6, v10, :cond_36

    .line 214
    const-string v0, "\u041f\u043e\u0434\u043a\u043b\u044e\u0447\u0435\u043d\u0438\u0435 \u043a \u0441\u0435\u0440\u0432\u0435\u0440\u0443\u2026"

    invoke-virtual {p0, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 215
    invoke-virtual {p1, v10}, Landroid/widget/ProgressBar;->setIndeterminate(Z)V

    .line 216
    cmp-long p0, v2, v8

    if-lez p0, :cond_32

    new-instance p0, Ljava/lang/StringBuilder;

    invoke-direct {p0}, Ljava/lang/StringBuilder;-><init>()V

    const-string p1, "\u0420\u0430\u0437\u043c\u0435\u0440 "

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-static {v2, v3}, Lcom/vk/music/updater/UpdateDialog;->formatBytes(J)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    :cond_32
    invoke-virtual {p2, v7}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 217
    return-void

    .line 219
    :cond_36
    const/4 v11, 0x2

    if-ne v6, v11, :cond_78

    .line 220
    cmp-long v6, v2, v8

    if-lez v6, :cond_68

    .line 221
    const-wide/16 v6, 0x64

    mul-long/2addr v6, v0

    div-long/2addr v6, v2

    long-to-int v6, v6

    .line 222
    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    const-string v8, "\u0417\u0430\u0433\u0440\u0443\u0437\u043a\u0430 "

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v7

    const-string v8, "%"

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    invoke-virtual {p0, v7}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 223
    const/4 p0, 0x0

    invoke-virtual {p1, p0}, Landroid/widget/ProgressBar;->setIndeterminate(Z)V

    .line 224
    mul-int/lit8 v6, v6, 0xa

    invoke-virtual {p1, v6}, Landroid/widget/ProgressBar;->setProgress(I)V

    .line 225
    goto :goto_70

    .line 226
    :cond_68
    const-string v6, "\u0417\u0430\u0433\u0440\u0443\u0437\u043a\u0430\u2026"

    invoke-virtual {p0, v6}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 227
    invoke-virtual {p1, v10}, Landroid/widget/ProgressBar;->setIndeterminate(Z)V

    .line 229
    :goto_70
    invoke-static/range {v0 .. v5}, Lcom/vk/music/updater/UpdateDialog;->downloadDetails(JJJ)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p2, p0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 230
    return-void

    .line 232
    :cond_78
    const/4 v0, 0x3

    if-ne v6, v0, :cond_89

    .line 233
    const-string v0, "\u041f\u0440\u043e\u0432\u0435\u0440\u043a\u0430 \u0444\u0430\u0439\u043b\u0430\u2026"

    invoke-virtual {p0, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 234
    invoke-virtual {p1, v10}, Landroid/widget/ProgressBar;->setIndeterminate(Z)V

    .line 235
    const-string p0, "\u041a\u043e\u043d\u0442\u0440\u043e\u043b\u044c\u043d\u0430\u044f \u0441\u0443\u043c\u043c\u0430 SHA-256"

    invoke-virtual {p2, p0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 236
    return-void

    .line 238
    :cond_89
    const-string v0, "\u041f\u043e\u0434\u0433\u043e\u0442\u043e\u0432\u043a\u0430\u2026"

    invoke-virtual {p0, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 239
    invoke-virtual {p1, v10}, Landroid/widget/ProgressBar;->setIndeterminate(Z)V

    .line 240
    invoke-virtual {p2, v7}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 241
    return-void
.end method

.method private static root(Landroid/content/Context;)Landroid/widget/LinearLayout;
    .registers 4

    .line 282
    new-instance v0, Landroid/widget/LinearLayout;

    invoke-direct {v0, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 283
    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 284
    nop

    .line 285
    invoke-virtual {p0}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;

    move-result-object p0

    invoke-virtual {p0}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object p0

    .line 284
    const/high16 v2, 0x41a00000    # 20.0f

    invoke-static {v1, v2, p0}, Landroid/util/TypedValue;->applyDimension(IFLandroid/util/DisplayMetrics;)F

    move-result p0

    float-to-int p0, p0

    .line 286
    const/4 v1, 0x0

    invoke-virtual {v0, p0, p0, p0, v1}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 287
    return-object v0
.end method

.method static showAvailable(Landroid/app/Activity;Lcom/vk/music/updater/Release;)V
    .registers 6

    .line 39
    invoke-static {p0}, Lcom/vk/music/updater/UpdateDialog;->usable(Landroid/app/Activity;)Z

    move-result v0

    if-nez v0, :cond_7

    .line 40
    return-void

    .line 42
    :cond_7
    sget-object v0, Lcom/vk/music/updater/UpdateDialog;->dialog:Landroid/app/AlertDialog;

    const/4 v1, 0x1

    if-eqz v0, :cond_15

    sget-object v0, Lcom/vk/music/updater/UpdateDialog;->host:Landroid/app/Activity;

    if-ne v0, p0, :cond_15

    sget v0, Lcom/vk/music/updater/UpdateDialog;->mode:I

    if-ne v0, v1, :cond_15

    .line 43
    return-void

    .line 45
    :cond_15
    invoke-static {}, Lcom/vk/music/updater/UpdateDialog;->dismiss()V

    .line 46
    sput-object p0, Lcom/vk/music/updater/UpdateDialog;->host:Landroid/app/Activity;

    .line 47
    sput v1, Lcom/vk/music/updater/UpdateDialog;->mode:I

    .line 48
    invoke-static {p0}, Lcom/vk/music/updater/UpdateDialog;->root(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    .line 49
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "\u0414\u043e\u0441\u0442\u0443\u043f\u043d\u0430 \u0432\u0435\u0440\u0441\u0438\u044f "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v2, p1, Lcom/vk/music/updater/Release;->versionName:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, ", \u0441\u0431\u043e\u0440\u043a\u0430 "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget v2, p1, Lcom/vk/music/updater/Release;->modRevision:I

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, "."

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {p0, v0, v1}, Lcom/vk/music/updater/UpdateDialog;->status(Landroid/content/Context;Landroid/widget/LinearLayout;Ljava/lang/String;)Landroid/widget/TextView;

    .line 50
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "\u0420\u0430\u0437\u043c\u0435\u0440 "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-wide v2, p1, Lcom/vk/music/updater/Release;->size:J

    invoke-static {v2, v3}, Lcom/vk/music/updater/UpdateDialog;->formatBytes(J)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, ". \u0417\u0430\u0433\u0440\u0443\u0437\u043a\u0430 \u043f\u0440\u043e\u0434\u043e\u043b\u0436\u0438\u0442\u0441\u044f \u0432 \u0444\u043e\u043d\u0435."

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {p0, v0, v1}, Lcom/vk/music/updater/UpdateDialog;->detail(Landroid/content/Context;Landroid/widget/LinearLayout;Ljava/lang/String;)Landroid/widget/TextView;

    .line 51
    new-instance v1, Landroid/app/AlertDialog$Builder;

    invoke-direct {v1, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    .line 52
    const-string v2, "\u041e\u0431\u043d\u043e\u0432\u043b\u0435\u043d\u0438\u0435 VK \u041c\u0443\u0437\u044b\u043a\u0438"

    invoke-virtual {v1, v2}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v1

    .line 53
    invoke-virtual {v1, v0}, Landroid/app/AlertDialog$Builder;->setView(Landroid/view/View;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    new-instance v1, Lcom/vk/music/updater/UpdateDialog$2;

    invoke-direct {v1, p0, p1}, Lcom/vk/music/updater/UpdateDialog$2;-><init>(Landroid/app/Activity;Lcom/vk/music/updater/Release;)V

    .line 54
    const-string v2, "\u041e\u0431\u043d\u043e\u0432\u0438\u0442\u044c"

    invoke-virtual {v0, v2, v1}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    new-instance v1, Lcom/vk/music/updater/UpdateDialog$1;

    invoke-direct {v1, p0, p1}, Lcom/vk/music/updater/UpdateDialog$1;-><init>(Landroid/app/Activity;Lcom/vk/music/updater/Release;)V

    .line 60
    const-string p0, "\u041f\u043e\u0437\u0436\u0435"

    invoke-virtual {v0, p0, v1}, Landroid/app/AlertDialog$Builder;->setNegativeButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p0

    .line 69
    invoke-virtual {p0}, Landroid/app/AlertDialog$Builder;->create()Landroid/app/AlertDialog;

    move-result-object p0

    .line 70
    const/4 p1, 0x0

    invoke-virtual {p0, p1}, Landroid/app/AlertDialog;->setCanceledOnTouchOutside(Z)V

    .line 71
    invoke-static {p0}, Lcom/vk/music/updater/UpdateDialog;->attach(Landroid/app/AlertDialog;)V

    .line 72
    invoke-virtual {p0}, Landroid/app/AlertDialog;->show()V

    .line 73
    return-void
.end method

.method static showError(Landroid/app/Activity;Ljava/lang/String;)V
    .registers 4

    .line 146
    invoke-static {p0}, Lcom/vk/music/updater/UpdateDialog;->usable(Landroid/app/Activity;)Z

    move-result v0

    if-nez v0, :cond_7

    .line 147
    return-void

    .line 149
    :cond_7
    invoke-static {}, Lcom/vk/music/updater/UpdateDialog;->dismiss()V

    .line 150
    sput-object p0, Lcom/vk/music/updater/UpdateDialog;->host:Landroid/app/Activity;

    .line 151
    const/4 v0, 0x4

    sput v0, Lcom/vk/music/updater/UpdateDialog;->mode:I

    .line 152
    new-instance v0, Landroid/app/AlertDialog$Builder;

    invoke-direct {v0, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    .line 153
    const-string v1, "\u041e\u0431\u043d\u043e\u0432\u043b\u0435\u043d\u0438\u0435 VK \u041c\u0443\u0437\u044b\u043a\u0438"

    invoke-virtual {v0, v1}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    .line 154
    invoke-virtual {v0, p1}, Landroid/app/AlertDialog$Builder;->setMessage(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    new-instance v0, Lcom/vk/music/updater/UpdateDialog$8;

    invoke-direct {v0, p0}, Lcom/vk/music/updater/UpdateDialog$8;-><init>(Landroid/app/Activity;)V

    .line 155
    const-string p0, "\u041f\u043e\u0432\u0442\u043e\u0440\u0438\u0442\u044c"

    invoke-virtual {p1, p0, v0}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p0

    new-instance p1, Lcom/vk/music/updater/UpdateDialog$7;

    invoke-direct {p1}, Lcom/vk/music/updater/UpdateDialog$7;-><init>()V

    .line 161
    const-string v0, "\u0417\u0430\u043a\u0440\u044b\u0442\u044c"

    invoke-virtual {p0, v0, p1}, Landroid/app/AlertDialog$Builder;->setNegativeButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p0

    .line 166
    invoke-virtual {p0}, Landroid/app/AlertDialog$Builder;->create()Landroid/app/AlertDialog;

    move-result-object p0

    .line 167
    invoke-static {p0}, Lcom/vk/music/updater/UpdateDialog;->attach(Landroid/app/AlertDialog;)V

    .line 168
    invoke-virtual {p0}, Landroid/app/AlertDialog;->show()V

    .line 169
    return-void
.end method

.method static showProgress(Landroid/app/Activity;)V
    .registers 7

    .line 76
    invoke-static {p0}, Lcom/vk/music/updater/UpdateDialog;->usable(Landroid/app/Activity;)Z

    move-result v0

    if-nez v0, :cond_7

    .line 77
    return-void

    .line 79
    :cond_7
    sget-object v0, Lcom/vk/music/updater/UpdateDialog;->dialog:Landroid/app/AlertDialog;

    const/4 v1, 0x2

    if-eqz v0, :cond_15

    sget-object v0, Lcom/vk/music/updater/UpdateDialog;->host:Landroid/app/Activity;

    if-ne v0, p0, :cond_15

    sget v0, Lcom/vk/music/updater/UpdateDialog;->mode:I

    if-ne v0, v1, :cond_15

    .line 80
    return-void

    .line 82
    :cond_15
    invoke-static {}, Lcom/vk/music/updater/UpdateDialog;->dismiss()V

    .line 83
    sput-object p0, Lcom/vk/music/updater/UpdateDialog;->host:Landroid/app/Activity;

    .line 84
    sput v1, Lcom/vk/music/updater/UpdateDialog;->mode:I

    .line 85
    invoke-static {p0}, Lcom/vk/music/updater/UpdateDialog;->root(Landroid/content/Context;)Landroid/widget/LinearLayout;

    move-result-object v0

    .line 86
    const-string v1, "\u041f\u043e\u0434\u0433\u043e\u0442\u043e\u0432\u043a\u0430\u2026"

    invoke-static {p0, v0, v1}, Lcom/vk/music/updater/UpdateDialog;->status(Landroid/content/Context;Landroid/widget/LinearLayout;Ljava/lang/String;)Landroid/widget/TextView;

    move-result-object v1

    .line 87
    invoke-static {p0, v0}, Lcom/vk/music/updater/UpdateDialog;->progress(Landroid/content/Context;Landroid/widget/LinearLayout;)Landroid/widget/ProgressBar;

    move-result-object v2

    .line 88
    const-string v3, ""

    invoke-static {p0, v0, v3}, Lcom/vk/music/updater/UpdateDialog;->detail(Landroid/content/Context;Landroid/widget/LinearLayout;Ljava/lang/String;)Landroid/widget/TextView;

    move-result-object v3

    .line 89
    new-instance v4, Landroid/app/AlertDialog$Builder;

    invoke-direct {v4, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    .line 90
    const-string v5, "\u041e\u0431\u043d\u043e\u0432\u043b\u0435\u043d\u0438\u0435 VK \u041c\u0443\u0437\u044b\u043a\u0438"

    invoke-virtual {v4, v5}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v4

    .line 91
    invoke-virtual {v4, v0}, Landroid/app/AlertDialog$Builder;->setView(Landroid/view/View;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    new-instance v4, Lcom/vk/music/updater/UpdateDialog$4;

    invoke-direct {v4}, Lcom/vk/music/updater/UpdateDialog$4;-><init>()V

    .line 92
    const-string v5, "\u0421\u0432\u0435\u0440\u043d\u0443\u0442\u044c"

    invoke-virtual {v0, v5, v4}, Landroid/app/AlertDialog$Builder;->setNeutralButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    new-instance v4, Lcom/vk/music/updater/UpdateDialog$3;

    invoke-direct {v4, p0}, Lcom/vk/music/updater/UpdateDialog$3;-><init>(Landroid/app/Activity;)V

    .line 97
    const-string v5, "\u041e\u0442\u043c\u0435\u043d\u0430"

    invoke-virtual {v0, v5, v4}, Landroid/app/AlertDialog$Builder;->setNegativeButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    .line 103
    invoke-virtual {v0}, Landroid/app/AlertDialog$Builder;->create()Landroid/app/AlertDialog;

    move-result-object v0

    .line 104
    const/4 v4, 0x0

    invoke-virtual {v0, v4}, Landroid/app/AlertDialog;->setCanceledOnTouchOutside(Z)V

    .line 105
    invoke-static {v0}, Lcom/vk/music/updater/UpdateDialog;->attach(Landroid/app/AlertDialog;)V

    .line 106
    invoke-virtual {v0}, Landroid/app/AlertDialog;->show()V

    .line 107
    invoke-static {v1, v2, v3}, Lcom/vk/music/updater/UpdateDialog;->render(Landroid/widget/TextView;Landroid/widget/ProgressBar;Landroid/widget/TextView;)V

    .line 108
    invoke-static {p0, v1, v2, v3}, Lcom/vk/music/updater/UpdateDialog;->startTicker(Landroid/app/Activity;Landroid/widget/TextView;Landroid/widget/ProgressBar;Landroid/widget/TextView;)V

    .line 109
    return-void
.end method

.method static showReady(Landroid/app/Activity;)V
    .registers 5

    .line 112
    sget-boolean v0, Lcom/vk/music/updater/UpdateDialog;->suppressed:Z

    if-nez v0, :cond_8e

    invoke-static {p0}, Lcom/vk/music/updater/UpdateDialog;->usable(Landroid/app/Activity;)Z

    move-result v0

    if-nez v0, :cond_c

    goto/16 :goto_8e

    .line 115
    :cond_c
    sget-object v0, Lcom/vk/music/updater/UpdateDialog;->dialog:Landroid/app/AlertDialog;

    const/4 v1, 0x3

    if-eqz v0, :cond_1a

    sget-object v0, Lcom/vk/music/updater/UpdateDialog;->host:Landroid/app/Activity;

    if-ne v0, p0, :cond_1a

    sget v0, Lcom/vk/music/updater/UpdateDialog;->mode:I

    if-ne v0, v1, :cond_1a

    .line 116
    return-void

    .line 118
    :cond_1a
    invoke-static {}, Lcom/vk/music/updater/UpdateDialog;->dismiss()V

    .line 119
    sput-object p0, Lcom/vk/music/updater/UpdateDialog;->host:Landroid/app/Activity;

    .line 120
    sput v1, Lcom/vk/music/updater/UpdateDialog;->mode:I

    .line 121
    sget-object v0, Lcom/vk/music/updater/DownloadState;->versionName:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v0

    if-lez v0, :cond_3f

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, " "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    sget-object v1, Lcom/vk/music/updater/DownloadState;->versionName:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    goto :goto_41

    :cond_3f
    const-string v0, ""

    .line 122
    :goto_41
    new-instance v1, Landroid/app/AlertDialog$Builder;

    invoke-direct {v1, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    .line 123
    const-string v2, "\u041e\u0431\u043d\u043e\u0432\u043b\u0435\u043d\u0438\u0435 VK \u041c\u0443\u0437\u044b\u043a\u0438"

    invoke-virtual {v1, v2}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v1

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "\u041e\u0431\u043d\u043e\u0432\u043b\u0435\u043d\u0438\u0435"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v2, " \u0441\u043a\u0430\u0447\u0430\u043d\u043e. \u0423\u0441\u0442\u0430\u043d\u043e\u0432\u0438\u0442\u044c \u0441\u0435\u0439\u0447\u0430\u0441?"

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 124
    invoke-virtual {v1, v0}, Landroid/app/AlertDialog$Builder;->setMessage(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    new-instance v1, Lcom/vk/music/updater/UpdateDialog$6;

    invoke-direct {v1, p0}, Lcom/vk/music/updater/UpdateDialog$6;-><init>(Landroid/app/Activity;)V

    .line 125
    const-string p0, "\u0423\u0441\u0442\u0430\u043d\u043e\u0432\u0438\u0442\u044c"

    invoke-virtual {v0, p0, v1}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p0

    new-instance v0, Lcom/vk/music/updater/UpdateDialog$5;

    invoke-direct {v0}, Lcom/vk/music/updater/UpdateDialog$5;-><init>()V

    .line 133
    const-string v1, "\u041f\u043e\u0437\u0436\u0435"

    invoke-virtual {p0, v1, v0}, Landroid/app/AlertDialog$Builder;->setNegativeButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p0

    .line 139
    invoke-virtual {p0}, Landroid/app/AlertDialog$Builder;->create()Landroid/app/AlertDialog;

    move-result-object p0

    .line 140
    const/4 v0, 0x0

    invoke-virtual {p0, v0}, Landroid/app/AlertDialog;->setCanceledOnTouchOutside(Z)V

    .line 141
    invoke-static {p0}, Lcom/vk/music/updater/UpdateDialog;->attach(Landroid/app/AlertDialog;)V

    .line 142
    invoke-virtual {p0}, Landroid/app/AlertDialog;->show()V

    .line 143
    return-void

    .line 113
    :cond_8e
    :goto_8e
    return-void
.end method

.method private static startTicker(Landroid/app/Activity;Landroid/widget/TextView;Landroid/widget/ProgressBar;Landroid/widget/TextView;)V
    .registers 6

    .line 173
    invoke-static {}, Lcom/vk/music/updater/UpdateDialog;->stopTicker()V

    .line 174
    new-instance v0, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    sput-object v0, Lcom/vk/music/updater/UpdateDialog;->handler:Landroid/os/Handler;

    .line 175
    new-instance v0, Lcom/vk/music/updater/UpdateDialog$9;

    invoke-direct {v0, p0, p1, p2, p3}, Lcom/vk/music/updater/UpdateDialog$9;-><init>(Landroid/app/Activity;Landroid/widget/TextView;Landroid/widget/ProgressBar;Landroid/widget/TextView;)V

    sput-object v0, Lcom/vk/music/updater/UpdateDialog;->ticker:Ljava/lang/Runnable;

    .line 205
    sget-object p0, Lcom/vk/music/updater/UpdateDialog;->handler:Landroid/os/Handler;

    sget-object p1, Lcom/vk/music/updater/UpdateDialog;->ticker:Ljava/lang/Runnable;

    invoke-virtual {p0, p1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 206
    return-void
.end method

.method private static status(Landroid/content/Context;Landroid/widget/LinearLayout;Ljava/lang/String;)Landroid/widget/TextView;
    .registers 4

    .line 291
    new-instance v0, Landroid/widget/TextView;

    invoke-direct {v0, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    .line 292
    invoke-virtual {v0, p2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 293
    const/4 p0, 0x2

    const/high16 p2, 0x41800000    # 16.0f

    invoke-virtual {v0, p0, p2}, Landroid/widget/TextView;->setTextSize(IF)V

    .line 294
    invoke-virtual {p1, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 295
    return-object v0
.end method

.method private static stopTicker()V
    .registers 2

    .line 354
    sget-object v0, Lcom/vk/music/updater/UpdateDialog;->handler:Landroid/os/Handler;

    if-eqz v0, :cond_f

    sget-object v0, Lcom/vk/music/updater/UpdateDialog;->ticker:Ljava/lang/Runnable;

    if-eqz v0, :cond_f

    .line 355
    sget-object v0, Lcom/vk/music/updater/UpdateDialog;->handler:Landroid/os/Handler;

    sget-object v1, Lcom/vk/music/updater/UpdateDialog;->ticker:Ljava/lang/Runnable;

    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    .line 357
    :cond_f
    const/4 v0, 0x0

    sput-object v0, Lcom/vk/music/updater/UpdateDialog;->ticker:Ljava/lang/Runnable;

    .line 358
    return-void
.end method

.method private static usable(Landroid/app/Activity;)Z
    .registers 2

    .line 361
    if-eqz p0, :cond_10

    invoke-virtual {p0}, Landroid/app/Activity;->isFinishing()Z

    move-result v0

    if-nez v0, :cond_10

    invoke-virtual {p0}, Landroid/app/Activity;->isDestroyed()Z

    move-result p0

    if-nez p0, :cond_10

    const/4 p0, 0x1

    goto :goto_11

    :cond_10
    const/4 p0, 0x0

    :goto_11
    return p0
.end method
