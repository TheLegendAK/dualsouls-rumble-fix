.class public final Lcom/radit/hkaux/HKRumbleRouter;
.super Ljava/lang/Object;
.source "HKRumbleRouter.java"

.field private final body:Landroid/os/Vibrator;
.field private active:Landroid/os/Vibrator;
.field private activeId:I
.field private manager:Landroid/os/VibratorManager;
.field private ids:[I
.field private checkedId:I
.field private lastLarge:I
.field private lastSmall:I
.field private lastAt:J
.field private debugCount:I

.method public constructor <init>(Landroid/os/Vibrator;)V
    .locals 1
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/radit/hkaux/HKRumbleRouter;->body:Landroid/os/Vibrator;
    const/4 v0, -0x2
    iput v0, p0, Lcom/radit/hkaux/HKRumbleRouter;->activeId:I
    iput v0, p0, Lcom/radit/hkaux/HKRumbleRouter;->checkedId:I
    const/4 v0, -0x1
    iput v0, p0, Lcom/radit/hkaux/HKRumbleRouter;->lastLarge:I
    iput v0, p0, Lcom/radit/hkaux/HKRumbleRouter;->lastSmall:I
    invoke-direct {p0}, Lcom/radit/hkaux/HKRumbleRouter;->selectTarget()Landroid/os/Vibrator;
    invoke-direct {p0}, Lcom/radit/hkaux/HKRumbleRouter;->ensureDual()Z
    return-void
.end method

.method public hasAmplitudeControl()Z
    .locals 1
    const/4 v0, 0x1
    return v0
.end method

# Choose a real controller with a vibrator; fall back to the original body motor.
.method private selectTarget()Landroid/os/Vibrator;
    .locals 8
    invoke-static {}, Landroid/view/InputDevice;->getDeviceIds()[I
    move-result-object v0
    array-length v1, v0
    const/4 v2, 0x0
    :loop
    if-ge v2, v1, :body
    aget v3, v0, v2
    invoke-static {v3}, Landroid/view/InputDevice;->getDevice(I)Landroid/view/InputDevice;
    move-result-object v4
    if-eqz v4, :next
    invoke-virtual {v4}, Landroid/view/InputDevice;->isVirtual()Z
    move-result v5
    if-nez v5, :next
    invoke-virtual {v4}, Landroid/view/InputDevice;->getSources()I
    move-result v5
    and-int/lit16 v6, v5, 0x401
    const/16 v7, 0x401
    if-eq v6, v7, :check_vib
    const v6, 0x1000010
    and-int/2addr v5, v6
    if-ne v5, v6, :next
    :check_vib
    invoke-virtual {v4}, Landroid/view/InputDevice;->getVibrator()Landroid/os/Vibrator;
    move-result-object v5
    if-eqz v5, :next
    invoke-virtual {v5}, Landroid/os/Vibrator;->hasVibrator()Z
    move-result v6
    if-eqz v6, :next
    goto :route
    :next
    add-int/lit8 v2, v2, 0x1
    goto :loop
    :body
    const/4 v3, -0x1
    iget-object v5, p0, Lcom/radit/hkaux/HKRumbleRouter;->body:Landroid/os/Vibrator;
    :route
    iget v6, p0, Lcom/radit/hkaux/HKRumbleRouter;->activeId:I
    if-ne v3, v6, :changed
    iget-object v5, p0, Lcom/radit/hkaux/HKRumbleRouter;->active:Landroid/os/Vibrator;
    return-object v5
    :changed
    invoke-virtual {p0}, Lcom/radit/hkaux/HKRumbleRouter;->cancel()V
    iput v3, p0, Lcom/radit/hkaux/HKRumbleRouter;->activeId:I
    const/4 v6, 0x0
    iput-object v6, p0, Lcom/radit/hkaux/HKRumbleRouter;->manager:Landroid/os/VibratorManager;
    iput-object v6, p0, Lcom/radit/hkaux/HKRumbleRouter;->ids:[I
    const/4 v6, -0x2
    iput v6, p0, Lcom/radit/hkaux/HKRumbleRouter;->checkedId:I
    iput-object v5, p0, Lcom/radit/hkaux/HKRumbleRouter;->active:Landroid/os/Vibrator;
    const-string v6, "HKRumbleRouter"
    if-ltz v3, :log_body
    const-string v7, "Routing effects to controller vibrator"
    goto :log
    :log_body
    const-string v7, "Routing effects to phone vibrator (no compatible controller)"
    :log
    invoke-static {v6, v7}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    return-object v5
.end method


# Query the actual native motor IDs for this physical input device, not the phone.
.method private ensureDual()Z
    .locals 6
    iget v0, p0, Lcom/radit/hkaux/HKRumbleRouter;->activeId:I
    if-ltz v0, :no
    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v2, 0x1f
    if-lt v1, v2, :no
    iget v1, p0, Lcom/radit/hkaux/HKRumbleRouter;->checkedId:I
    if-eq v0, v1, :checked
    iput v0, p0, Lcom/radit/hkaux/HKRumbleRouter;->checkedId:I
    :try_start
    invoke-static {v0}, Landroid/view/InputDevice;->getDevice(I)Landroid/view/InputDevice;
    move-result-object v1
    if-eqz v1, :no
    invoke-virtual {v1}, Landroid/view/InputDevice;->getVibratorManager()Landroid/os/VibratorManager;
    move-result-object v2
    if-eqz v2, :no
    invoke-virtual {v2}, Landroid/os/VibratorManager;->getVibratorIds()[I
    move-result-object v3
    invoke-static {v3}, Ljava/util/Arrays;->toString([I)Ljava/lang/String;
    move-result-object v4
    const-string v5, "HKRumbleMotorIds"
    invoke-static {v5,v4}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    array-length v4, v3
    const/4 v5, 0x2
    if-lt v4, v5, :no
    iput-object v2, p0, Lcom/radit/hkaux/HKRumbleRouter;->manager:Landroid/os/VibratorManager;
    iput-object v3, p0, Lcom/radit/hkaux/HKRumbleRouter;->ids:[I
    const-string v4, "HKRumbleRouter"
    const-string v5, "Dual motor routing enabled"
    invoke-static {v4,v5}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end
    .catch Ljava/lang/RuntimeException; {:try_start .. :try_end} :failure
    :checked
    iget-object v1, p0, Lcom/radit/hkaux/HKRumbleRouter;->manager:Landroid/os/VibratorManager;
    if-eqz v1, :no
    const/4 v0, 0x1
    return v0
    :failure
    move-exception v1
    const-string v2, "HKRumbleRouter"
    const-string v3, "Dual manager unavailable; using single vibrator"
    invoke-static {v2,v3,v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I
    :no
    const/4 v0, 0x0
    return v0
.end method

# Allow an explicit zero-amplitude waveform for a motor that must stay off.
.method private static effect(JI)Landroid/os/VibrationEffect;
    .locals 4
    if-lez p2, :silent
    invoke-static {p0,p1,p2}, Landroid/os/VibrationEffect;->createOneShot(JI)Landroid/os/VibrationEffect;
    move-result-object v0
    return-object v0
    :silent
    const/4 v0, 0x1
    new-array v1, v0, [J
    new-array v2, v0, [I
    const/4 v3, 0x0
    aput-wide p0, v1, v3
    const/4 v0, -0x1
    invoke-static {v1,v2,v0}, Landroid/os/VibrationEffect;->createWaveform([J[II)Landroid/os/VibrationEffect;
    move-result-object v0
    return-object v0
.end method

.method private logPair(II)V
    .locals 3
    iget v0, p0, Lcom/radit/hkaux/HKRumbleRouter;->debugCount:I
    const/16 v1, 0x10
    if-ge v0, v1, :done
    add-int/lit8 v0, v0, 0x1
    iput v0, p0, Lcom/radit/hkaux/HKRumbleRouter;->debugCount:I
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    const-string v1, "large="
    invoke-virtual {v0,v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0,p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    const-string v1, " small="
    invoke-virtual {v0,v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0,p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v1
    const-string v2, "HKRumblePair"
    invoke-static {v2,v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :done
    return-void
.end method

.method public vibrate(Lcom/radit/hkaux/HKRumbleFX;)V
    .locals 10
    invoke-direct {p0}, Lcom/radit/hkaux/HKRumbleRouter;->selectTarget()Landroid/os/Vibrator;
    move-result-object v0
    if-eqz v0, :done
    iget v1, p1, Lcom/radit/hkaux/HKRumbleFX;->large:I
    iget v2, p1, Lcom/radit/hkaux/HKRumbleFX;->small:I
    or-int v3, v1, v2
    if-nez v3, :nonzero
    invoke-virtual {p0}, Lcom/radit/hkaux/HKRumbleRouter;->cancel()V
    return-void
    :nonzero
    invoke-static {}, Landroid/os/SystemClock;->uptimeMillis()J
    move-result-wide v3
    iget v5, p0, Lcom/radit/hkaux/HKRumbleRouter;->lastLarge:I
    if-ne v1,v5,:send
    iget v5, p0, Lcom/radit/hkaux/HKRumbleRouter;->lastSmall:I
    if-ne v2,v5,:send
    iget-wide v5, p0, Lcom/radit/hkaux/HKRumbleRouter;->lastAt:J
    sub-long v5,v3,v5
    const-wide/16 v7, 0x78
    cmp-long v9,v5,v7
    if-ltz v9, :done
    :send
    iput v1, p0, Lcom/radit/hkaux/HKRumbleRouter;->lastLarge:I
    iput v2, p0, Lcom/radit/hkaux/HKRumbleRouter;->lastSmall:I
    iput-wide v3, p0, Lcom/radit/hkaux/HKRumbleRouter;->lastAt:J
    invoke-direct {p0,v1,v2}, Lcom/radit/hkaux/HKRumbleRouter;->logPair(II)V
    invoke-direct {p0}, Lcom/radit/hkaux/HKRumbleRouter;->ensureDual()Z
    move-result v5
    if-eqz v5, :fallback
    :dual_start
    iget-object v5, p0, Lcom/radit/hkaux/HKRumbleRouter;->manager:Landroid/os/VibratorManager;
    iget-object v6, p0, Lcom/radit/hkaux/HKRumbleRouter;->ids:[I
    iget-wide v7, p1, Lcom/radit/hkaux/HKRumbleFX;->duration:J
    invoke-static {v7,v8,v1}, Lcom/radit/hkaux/HKRumbleRouter;->effect(JI)Landroid/os/VibrationEffect;
    move-result-object v1
    invoke-static {v7,v8,v2}, Lcom/radit/hkaux/HKRumbleRouter;->effect(JI)Landroid/os/VibrationEffect;
    move-result-object v2
    invoke-static {}, Landroid/os/CombinedVibration;->startParallel()Landroid/os/CombinedVibration$ParallelCombination;
    move-result-object v7
    const/4 v8, 0x0
    aget v9,v6,v8
    invoke-virtual {v7,v9,v1}, Landroid/os/CombinedVibration$ParallelCombination;->addVibrator(ILandroid/os/VibrationEffect;)Landroid/os/CombinedVibration$ParallelCombination;
    const/4 v8, 0x1
    aget v9,v6,v8
    invoke-virtual {v7,v9,v2}, Landroid/os/CombinedVibration$ParallelCombination;->addVibrator(ILandroid/os/VibrationEffect;)Landroid/os/CombinedVibration$ParallelCombination;
    invoke-virtual {v7}, Landroid/os/CombinedVibration$ParallelCombination;->combine()Landroid/os/CombinedVibration;
    move-result-object v7
    invoke-virtual {v5,v7}, Landroid/os/VibratorManager;->vibrate(Landroid/os/CombinedVibration;)V
    :dual_end
    .catch Ljava/lang/RuntimeException; {:dual_start .. :dual_end} :dual_fail
    return-void
    :dual_fail
    move-exception v5
    const-string v6, "HKRumbleRouter"
    const-string v7, "Dual vibration failed; using compatible V1 route"
    invoke-static {v6,v7,v5}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I
    const/4 v5, 0x0
    iput-object v5, p0, Lcom/radit/hkaux/HKRumbleRouter;->manager:Landroid/os/VibratorManager;
    :fallback
    iget v1, p1, Lcom/radit/hkaux/HKRumbleFX;->large:I
    iget v2, p1, Lcom/radit/hkaux/HKRumbleFX;->small:I
    invoke-static {v1,v2}, Ljava/lang/Math;->max(II)I
    move-result v1
    iget-wide v3, p1, Lcom/radit/hkaux/HKRumbleFX;->duration:J
    invoke-static {v3,v4,v1}, Landroid/os/VibrationEffect;->createOneShot(JI)Landroid/os/VibrationEffect;
    move-result-object v1
    invoke-virtual {v0,v1}, Landroid/os/Vibrator;->vibrate(Landroid/os/VibrationEffect;)V
    :done
    return-void
.end method

.method public vibrate(J)V
    .locals 2
    const/16 v0, 0xff
    invoke-static {p1,p2,v0}, Lcom/radit/hkaux/HKRumbleFX;->createPacket(JI)Lcom/radit/hkaux/HKRumbleFX;
    move-result-object v1
    invoke-virtual {p0,v1}, Lcom/radit/hkaux/HKRumbleRouter;->vibrate(Lcom/radit/hkaux/HKRumbleFX;)V
    return-void
.end method

.method public cancel()V
    .locals 1
    const/4 v0, -0x1
    iput v0, p0, Lcom/radit/hkaux/HKRumbleRouter;->lastLarge:I
    iput v0, p0, Lcom/radit/hkaux/HKRumbleRouter;->lastSmall:I
    iget-object v0, p0, Lcom/radit/hkaux/HKRumbleRouter;->manager:Landroid/os/VibratorManager;
    if-eqz v0, :single
    invoke-virtual {v0}, Landroid/os/VibratorManager;->cancel()V
    return-void
    :single
    iget-object v0, p0, Lcom/radit/hkaux/HKRumbleRouter;->active:Landroid/os/Vibrator;
    if-eqz v0, :done
    invoke-virtual {v0}, Landroid/os/Vibrator;->cancel()V
    :done
    return-void
.end method

.method public vibrate(Landroid/os/VibrationEffect;)V
    .locals 2
    invoke-static {p1}, Lcom/radit/hkaux/HKRumbleFX;->decode(Landroid/os/VibrationEffect;)Lcom/radit/hkaux/HKRumbleFX;
    move-result-object v0
    if-eqz v0,:original
    invoke-virtual {p0,v0}, Lcom/radit/hkaux/HKRumbleRouter;->vibrate(Lcom/radit/hkaux/HKRumbleFX;)V
    return-void
    :original
    invoke-direct {p0}, Lcom/radit/hkaux/HKRumbleRouter;->selectTarget()Landroid/os/Vibrator;
    move-result-object v0
    if-eqz v0, :done
    invoke-virtual {v0,p1}, Landroid/os/Vibrator;->vibrate(Landroid/os/VibrationEffect;)V
    :done
    return-void
.end method
