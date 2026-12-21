.class public final Lcom/radit/hkaux/HKRumbleFX;
.super Ljava/lang/Object;
.source "HKRumbleFX.java"

.field private static pattern:Ljava/util/regex/Pattern;
.field private static logged:Z
.field public final duration:J
.field public final large:I
.field public final small:I

.method private constructor <init>(JII)V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-wide p1, p0, Lcom/radit/hkaux/HKRumbleFX;->duration:J
    iput p3, p0, Lcom/radit/hkaux/HKRumbleFX;->large:I
    iput p4, p0, Lcom/radit/hkaux/HKRumbleFX;->small:I
    return-void
.end method

.method public static createPacket(JI)Lcom/radit/hkaux/HKRumbleFX;
    .locals 3
    const-wide/16 v0, 0x1
    invoke-static {p0, p1, v0, v1}, Ljava/lang/Math;->max(JJ)J
    move-result-wide p0
    const-wide/16 v0, 0xfa
    invoke-static {p0, p1, v0, v1}, Ljava/lang/Math;->min(JJ)J
    move-result-wide p0
    const v0, 0x10000
    and-int/2addr v0, p2
    if-eqz v0, :legacy
    and-int/lit16 v1, p2, 0xff
    ushr-int/lit8 v2, p2, 0x8
    and-int/lit16 v2, v2, 0xff
    goto :create
    :legacy
    const/16 v0, 0xff
    invoke-static {v0, p2}, Ljava/lang/Math;->min(II)I
    move-result v1
    const/4 v0, 0x0
    invoke-static {v0, v1}, Ljava/lang/Math;->max(II)I
    move-result v1
    move v2, v1
    :create
    new-instance v0, Lcom/radit/hkaux/HKRumbleFX;
    invoke-direct {v0,p0,p1,v1,v2}, Lcom/radit/hkaux/HKRumbleFX;-><init>(JII)V
    return-object v0
.end method


.method public static decode(Landroid/os/VibrationEffect;)Lcom/radit/hkaux/HKRumbleFX;
    .locals 8
    :start
    invoke-virtual {p0}, Ljava/lang/Object;->toString()Ljava/lang/String;
    move-result-object v0
    sget-boolean v1, Lcom/radit/hkaux/HKRumbleFX;->logged:Z
    if-nez v1, :parse
    const/4 v1, 0x1
    sput-boolean v1, Lcom/radit/hkaux/HKRumbleFX;->logged:Z
    const-string v1, "HKRumbleEffect"
    invoke-static {v1,v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :parse
    sget-object v1, Lcom/radit/hkaux/HKRumbleFX;->pattern:Ljava/util/regex/Pattern;
    if-nez v1, :match
    const-string v1, "amplitude=([-+0-9.Ee]+)[^}]*duration=([0-9]+)"
    invoke-static {v1}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;
    move-result-object v1
    sput-object v1, Lcom/radit/hkaux/HKRumbleFX;->pattern:Ljava/util/regex/Pattern;
    :match
    invoke-virtual {v1,v0}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;
    move-result-object v1
    invoke-virtual {v1}, Ljava/util/regex/Matcher;->find()Z
    move-result v2
    if-eqz v2, :none
    const/4 v2, 0x1
    invoke-virtual {v1,v2}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;
    move-result-object v2
    invoke-static {v2}, Ljava/lang/Float;->parseFloat(Ljava/lang/String;)F
    move-result v2
    const v3, 0x437f0000
    # 255.0f
    mul-float v2,v2,v3
    invoke-static {v2}, Ljava/lang/Math;->round(F)I
    move-result v3
    const/4 v2, 0x2
    invoke-virtual {v1,v2}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;
    move-result-object v2
    invoke-static {v2}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I
    move-result v5
    add-int/lit16 v5,v5,-0x12c
    if-ltz v5, :none
    const/16 v2, 0x1ff
    if-gt v5,v2,:none
    if-ltz v3,:none
    const/16 v2, 0xff
    if-gt v3,v2,:none
    ushr-int/lit8 v6,v5,0x1
    if-gt v6,v3,:none
    and-int/lit8 v5,v5,0x1
    if-eqz v5,:create
    move v7,v3
    move v3,v6
    move v6,v7
    :create
    new-instance v0, Lcom/radit/hkaux/HKRumbleFX;
    const-wide/16 v1, 0xb4
    invoke-direct {v0,v1,v2,v3,v6}, Lcom/radit/hkaux/HKRumbleFX;-><init>(JII)V
    :end
    .catch Ljava/lang/RuntimeException; {:start .. :end} :fail
    return-object v0
    :fail
    move-exception v0
    const-string v1,"HKRumbleEffect"
    const-string v2,"Cannot decode effect; using original"
    invoke-static {v1,v2,v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I
    :none
    const/4 v0,0x0
    return-object v0
.end method
