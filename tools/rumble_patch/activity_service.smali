# Dedicated service alias for the port's own HKInputDebug rumble bridge.
.method public getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    .locals 2

    const-string v0, "hkrumble"
    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v0
    if-eqz v0, :normal_service

    const-string v0, "vibrator"
    invoke-super {p0, v0}, Landroid/app/Activity;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Landroid/os/Vibrator;
    new-instance v1, Lcom/radit/hkaux/HKRumbleRouter;
    invoke-direct {v1, v0}, Lcom/radit/hkaux/HKRumbleRouter;-><init>(Landroid/os/Vibrator;)V
    return-object v1

    :normal_service
    invoke-super {p0, p1}, Landroid/app/Activity;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v0
    return-object v0
.end method
