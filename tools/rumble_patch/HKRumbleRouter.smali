.class public final Lcom/radit/hkaux/HKRumbleRouter;
.super Ljava/lang/Object;
.source "HKRumbleRouter.java"

.field private final body:Landroid/os/Vibrator;
.field private active:Landroid/os/Vibrator;
.field private activeId:I

.method public constructor <init>(Landroid/os/Vibrator;)V
    .locals 1
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/radit/hkaux/HKRumbleRouter;->body:Landroid/os/Vibrator;
    const/4 v0, -0x2
    iput v0, p0, Lcom/radit/hkaux/HKRumbleRouter;->activeId:I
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

.method public vibrate(Landroid/os/VibrationEffect;)V
    .locals 1
    invoke-direct {p0}, Lcom/radit/hkaux/HKRumbleRouter;->selectTarget()Landroid/os/Vibrator;
    move-result-object v0
    if-eqz v0, :done
    invoke-virtual {v0, p1}, Landroid/os/Vibrator;->vibrate(Landroid/os/VibrationEffect;)V
    :done
    return-void
.end method

.method public vibrate(J)V
    .locals 2
    const/4 v0, -0x1
    invoke-static {p1, p2, v0}, Landroid/os/VibrationEffect;->createOneShot(JI)Landroid/os/VibrationEffect;
    move-result-object v1
    invoke-virtual {p0, v1}, Lcom/radit/hkaux/HKRumbleRouter;->vibrate(Landroid/os/VibrationEffect;)V
    return-void
.end method

.method public cancel()V
    .locals 1
    iget-object v0, p0, Lcom/radit/hkaux/HKRumbleRouter;->active:Landroid/os/Vibrator;
    if-eqz v0, :done
    invoke-virtual {v0}, Landroid/os/Vibrator;->cancel()V
    :done
    return-void
.end method
