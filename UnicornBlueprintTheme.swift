// @ninebot-theme
// id: unicorn_blueprint
// name: 独角兽蓝图
// shortTag: RX-0
// subtitle: 高达蓝图 HUD · 档位联动 · NT-D 叠加氮气
// author: super653142-beep
// entry: drawUnicornBlueprintTheme
// nitroEntry: drawUnicornBlueprintNitro
// nitroOpaqueTakeover: false
// tags: scifi, mechanical, navigation
// reactive: true
// navigation: true
// mapBackdrop: true
// continuousDynamic: true
// usesGear: true

import Foundation

private let unicornPalette = DashThemePalette(
    isDark: true,
    bgPrimary: rgba(6.0, 16.0, 29.0),
    surfaceFill: rgba(12.0, 24.0, 42.0),
    surfaceStroke: rgba(56.0, 217.0, 255.0, 0.36),
    trackFill: rgba(34.0, 52.0, 74.0),
    textPrimary: rgba(244.0, 250.0, 255.0),
    textSecondary: rgba(196.0, 224.0, 246.0),
    textMuted: rgba(138.0, 174.0, 206.0),
    accentPrimary: rgba(56.0, 217.0, 255.0),
    accentSecondary: rgba(255.0, 42.0, 75.0),
    accentWarn: rgba(255.0, 176.0, 32.0),
    accentDanger: rgba(255.0, 58.0, 74.0),
    accentRegen: rgba(46.0, 230.0, 166.0)
)

private func unicornGearColor(_ label: String) -> DashColor {
    if label == "A" { return rgba(91.0, 192.0, 255.0) }
    if label == "E" || label == "1" { return rgba(46.0, 230.0, 166.0) }
    if label == "D" || label == "2" { return rgba(56.0, 217.0, 255.0) }
    if label == "S" { return rgba(255.0, 176.0, 32.0) }
    if label == "X1" { return rgba(255.0, 90.0, 31.0) }
    if label == "X2" || label == "3" { return rgba(255.0, 42.0, 75.0) }
    return rgba(56.0, 217.0, 255.0)
}

private func unicornGearCode(_ label: String) -> String {
    if label == "A" { return "ASSIST" }
    if label == "E" || label == "1" { return "ECO" }
    if label == "D" || label == "2" { return "DRIVE" }
    if label == "S" { return "SPORT" }
    if label == "X1" { return "OVERDRIVE" }
    if label == "X2" { return "NT-D LIMIT" }
    if label == "3" { return "SPORT NT-D" }
    return "DRIVE"
}

private func drawUnicornBackdrop(
    canvas: DashCanvas,
    w: Double,
    h: Double,
    accent: DashColor,
    psycho: DashColor,
    ntdMix: Double,
    phase: Double,
    metrics: DashScaleMetrics
) {
    let bg = DashRect(x: 0.0, y: 0.0, width: w, height: h)
    let cTop = mixColor(rgba(6.0, 16.0, 29.0), rgba(22.0, 6.0, 14.0), ntdMix * 0.78)
    let cMid = mixColor(rgba(10.0, 26.0, 46.0), rgba(32.0, 9.0, 18.0), ntdMix * 0.74)
    let cBot = mixColor(rgba(5.0, 13.0, 24.0), rgba(14.0, 4.0, 10.0), ntdMix * 0.78)

    canvas.fillLinearGradient(
        rect: bg,
        x1: 0.0,
        y1: 0.0,
        x2: w,
        y2: h,
        colors: [cTop, cMid, cBot]
    )

    let glow = mixColor(accent, psycho, ntdMix)
    canvas.drawRadialGlow(
        cx: w * 0.42,
        cy: h * 0.48,
        radius: dMax(w, h) * 0.45,
        innerColor: withAlpha(glow, 0.11 + 0.09 * ntdMix),
        outerColor: withAlpha(glow, 0.0)
    )

    let gridStep = mWx(metrics, 40.0)
    let gridColor = withAlpha(glow, 0.07 + 0.05 * ntdMix)
    let gridW = mLine(metrics, 1.0)
    var gx = mWx(metrics, 24.0)
    while gx < w {
        canvas.drawLine(x1: gx, y1: 0.0, x2: gx, y2: h, color: gridColor, width: gridW, cap: DashLineCap.butt)
        gx = gx + gridStep
    }
    var gy = mHy(metrics, 24.0)
    while gy < h {
        canvas.drawLine(x1: 0.0, y1: gy, x2: w, y2: gy, color: gridColor, width: gridW, cap: DashLineCap.butt)
        gy = gy + gridStep
    }

    let scanSpan = h + mHy(metrics, 100.0)
    let rawScan = (phase * mHy(metrics, 42.0)).truncatingRemainder(dividingBy: scanSpan)
    let scanY = rawScan - mHy(metrics, 50.0)
    let bandH = mHy(metrics, 40.0)
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: scanY - bandH * 0.5, width: w, height: bandH),
        x1: 0.0,
        y1: scanY - bandH * 0.5,
        x2: 0.0,
        y2: scanY + bandH * 0.5,
        colors: [withAlpha(glow, 0.0), withAlpha(glow, 0.07 + 0.06 * ntdMix), withAlpha(glow, 0.0)]
    )
}

private func drawUnicornHologramSprites(
    canvas: DashCanvas,
    cx: Double,
    cy: Double,
    size: Double,
    ntdMix: Double,
    nitroMix: Double,
    phase: Double,
    isSplit: Bool,
    psycho: DashColor,
    metrics: DashScaleMetrics
) {
    let breathe = 1.0 + 0.008 * sin(phase * 2.2)
    let morphZoom = 1.0 + ntdMix * 0.028
    let drawSize = size * breathe * morphZoom
    let half = drawSize * 0.5

    let haloEnergy = dMax(ntdMix * 0.72, nitroMix)
    if haloEnergy > 0.02 {
        let haloSize = drawSize * (1.12 + nitroMix * 0.08)
        let rotDeg = (phase * (16.0 + nitroMix * 26.0)).truncatingRemainder(dividingBy: 360.0)
        let haloAlpha = dClamp(haloEnergy * (0.70 + 0.16 * sin(phase * 5.6)), 0.0, 0.92)
        canvas.drawImage(
            name: "psycho_halo",
            cx: cx,
            cy: cy,
            width: haloSize,
            height: haloSize,
            anchorX: 0.5,
            anchorY: 0.5,
            rotationDeg: rotDeg,
            scaleX: 1.0,
            scaleY: 1.0,
            alpha: haloAlpha,
            additive: true
        )
    }

    let baseAlpha = isSplit ? 0.92 : 0.66
    let isScanning = ntdMix > 0.015 && ntdMix < 0.985

    if isScanning {
        let scanY = cy - half * 0.92 + drawSize * 0.92 * ntdMix

        canvas.save()
        canvas.clipRect(rect: DashRect(x: cx - half, y: scanY, width: drawSize, height: (cy + half) - scanY))
        canvas.drawImage(
            name: "unicorn_closed",
            cx: cx,
            cy: cy,
            width: drawSize,
            height: drawSize,
            anchorX: 0.5,
            anchorY: 0.5,
            rotationDeg: 0.0,
            scaleX: 1.0,
            scaleY: 1.0,
            alpha: baseAlpha * (1.0 - ntdMix * 0.25),
            additive: true
        )
        canvas.restore()

        canvas.save()
        canvas.clipRect(rect: DashRect(x: cx - half, y: cy - half, width: drawSize, height: scanY - (cy - half)))
        canvas.drawImage(
            name: "unicorn_ntd",
            cx: cx,
            cy: cy,
            width: drawSize,
            height: drawSize,
            anchorX: 0.5,
            anchorY: 0.5,
            rotationDeg: 0.0,
            scaleX: 1.0,
            scaleY: 1.0,
            alpha: dMin(1.0, baseAlpha * 1.05),
            additive: true
        )
        canvas.restore()

        let beamFade = sin(ntdMix * 3.14159265)
        let beamW = drawSize * 0.82
        let bx = cx - beamW * 0.5
        canvas.fillLinearGradient(
            rect: DashRect(x: bx, y: scanY - mHy(metrics, 2.0), width: beamW, height: mHy(metrics, 4.0)),
            x1: bx,
            y1: scanY,
            x2: bx + beamW,
            y2: scanY,
            colors: [
                withAlpha(psycho, 0.0),
                withAlpha(psycho, 0.85 * beamFade),
                rgba(255.0, 255.0, 255.0, 0.96 * beamFade),
                withAlpha(psycho, 0.85 * beamFade),
                withAlpha(psycho, 0.0)
            ]
        )
    } else if ntdMix <= 0.015 {
        canvas.drawImage(
            name: "unicorn_closed",
            cx: cx,
            cy: cy,
            width: drawSize,
            height: drawSize,
            anchorX: 0.5,
            anchorY: 0.5,
            rotationDeg: 0.0,
            scaleX: 1.0,
            scaleY: 1.0,
            alpha: baseAlpha,
            additive: true
        )
    } else {
        let pulse = 0.88 + 0.12 * sin(phase * 5.0)
        canvas.drawImage(
            name: "unicorn_ntd",
            cx: cx,
            cy: cy,
            width: drawSize,
            height: drawSize,
            anchorX: 0.5,
            anchorY: 0.5,
            rotationDeg: 0.0,
            scaleX: 1.0,
            scaleY: 1.0,
            alpha: dMin(1.0, baseAlpha * 1.05 * pulse),
            additive: true
        )
    }

    if !isSplit {
        canvas.drawRadialGlow(
            cx: cx,
            cy: cy - mHy(metrics, 8.0),
            radius: size * 0.34,
            innerColor: rgba(5.0, 12.0, 22.0, 0.54),
            outerColor: rgba(5.0, 12.0, 22.0, 0.0)
        )
    }
}

public func drawUnicornBlueprintTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    snapshot: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(
        themeKey: "unicorn_blueprint",
        canvas: canvas,
        state: reactiveFX,
        powerFX: powerFX,
        s: snapshot
    )
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let m = ctx.metrics
    let w = ctx.screen.width
    let h = ctx.screen.height

    let hasRealGear = reactiveFX.gearMix > 0.02 && !reactiveFX.activeGearLabel.isEmpty
    let derivedGear: String
    if snapshot.speedKmh >= 48.0 || (snapshot.vehiclePowerWatts ?? 0.0) >= 2200.0 {
        derivedGear = "3"
    } else if snapshot.speedKmh >= 22.0 || (snapshot.vehiclePowerWatts ?? 0.0) >= 750.0 {
        derivedGear = "2"
    } else {
        derivedGear = "1"
    }
    let activeGear = hasRealGear ? reactiveFX.activeGearLabel : derivedGear
    let isDestroyGear = activeGear == "X2" || activeGear == "3"

    let nitroMix = dClamp(reactiveFX.nitroMix, 0.0, 1.0)
    let ntdMix = dClamp(dMax(nitroMix, isDestroyGear ? 1.0 : 0.0), 0.0, 1.0)

    let gearCol = unicornGearColor(activeGear)
    let psychoCol = unicornPalette.accentSecondary
    let accent = mixColor(gearCol, psychoCol, ntdMix)

    let work = stage.workRect
    let heroSlot = stage.upperHeroSlot.rect
    let hasWideRight = (w - heroSlot.maxX) < mWx(m, 60.0) && reactiveFX.navMix < 0.05
    let splitMix = hasWideRight ? (1.0 - reactiveFX.navMix) : 0.0

    drawUnicornBackdrop(
        canvas: canvas,
        w: w,
        h: h,
        accent: accent,
        psycho: psychoCol,
        ntdMix: ntdMix,
        phase: reactiveFX.ambientPhase,
        metrics: m
    )

    let headCx = heroSlot.midX * (1.0 - splitMix) + (w * 0.785) * splitMix
    let headCy = heroSlot.midY + mHy(m, 8.0) * (1.0 - splitMix)
    let headSize = dMin(heroSlot.width, heroSlot.height) * (1.16 * (1.0 - splitMix) + 0.96 * splitMix)

    drawUnicornHologramSprites(
        canvas: canvas,
        cx: headCx,
        cy: headCy,
        size: headSize,
        ntdMix: ntdMix,
        nitroMix: nitroMix,
        phase: reactiveFX.ambientPhase,
        isSplit: splitMix > 0.5,
        psycho: psychoCol,
        metrics: m
    )

    canvas.save()
    canvas.clipOutKeepouts()

    let lineW = mLine(m, 1.5)

    let topY = work.y + mHy(m, 22.0)
    let topLineY = topY + mHy(m, 8.0)
    let topMaxX = hasWideRight ? (work.maxX - mWx(m, 16.0)) : (heroSlot.maxX - mWx(m, 12.0))
    canvas.drawLine(
        x1: work.x + mWx(m, 16.0),
        y1: topLineY,
        x2: topMaxX,
        y2: topLineY,
        color: withAlpha(accent, 0.36),
        width: lineW,
        cap: DashLineCap.butt
    )

    let sysLabel = ntdMix > 0.45 ? "SYS // RX-0 [NT-D]" : "SYS // RX-0 UNICORN"
    canvas.drawText(
        text: sysLabel,
        x: work.x + mWx(m, 18.0),
        y: topY,
        size: mSp(m, 12.5),
        weight: DashFontWeight.heavy,
        color: withAlpha(accent, 0.95),
        align: DashTextAlign.left
    )

    if let pct = snapshot.vehicleBatteryPercent {
        let batColor = pct <= 20 ? unicornPalette.accentDanger : unicornPalette.accentRegen
        canvas.drawText(
            text: "BAT " + fmt0(toDouble(pct)) + "%",
            x: topMaxX,
            y: topY,
            size: mSp(m, 16.0),
            weight: DashFontWeight.heavy,
            color: batColor,
            align: DashTextAlign.right
        )
    }

    let gx = heroSlot.x + mWx(m, 28.0)
    let gearList: [String] = hasRealGear ? ["A", "E", "D", "S", "X1", "X2"] : ["1", "2", "3"]
    let gStep = hasRealGear ? mHy(m, 32.0) : mHy(m, 54.0)
    let gStartY = heroSlot.midY - gStep * toDouble(gearList.count - 1) * 0.5

    canvas.drawLine(
        x1: gx - mWx(m, 14.0),
        y1: gStartY - mHy(m, 16.0),
        x2: gx - mWx(m, 14.0),
        y2: gStartY + gStep * toDouble(gearList.count - 1) + mHy(m, 16.0),
        color: withAlpha(accent, 0.28),
        width: lineW,
        cap: DashLineCap.butt
    )

    var gi = 0
    while gi < gearList.count {
        let g = gearList[gi]
        let gy = gStartY + toDouble(gi) * gStep
        let isSel = g == activeGear
        let displayLabel = hasRealGear ? g : ("G" + g)
        if isSel {
            let gc = unicornGearColor(g)
            let pExp = reactiveFX.gearShiftPulse * mHy(m, 4.0)
            let bx = gx - mWx(m, 14.0)
            canvas.drawLine(x1: bx, y1: gy - mHy(m, 11.0) - pExp, x2: bx + mWx(m, 8.0), y2: gy - mHy(m, 11.0) - pExp, color: gc, width: mLine(m, 1.8), cap: DashLineCap.butt)
            canvas.drawLine(x1: bx, y1: gy + mHy(m, 11.0) + pExp, x2: bx + mWx(m, 8.0), y2: gy + mHy(m, 11.0) + pExp, color: gc, width: mLine(m, 1.8), cap: DashLineCap.butt)
            canvas.drawLine(x1: bx, y1: gy - mHy(m, 11.0) - pExp, x2: bx, y2: gy + mHy(m, 11.0) + pExp, color: gc, width: mLine(m, 1.8), cap: DashLineCap.butt)

            canvas.drawText(
                text: displayLabel,
                x: gx - mWx(m, 4.0),
                y: gy + mHy(m, 7.0),
                size: mSp(m, hasRealGear ? 19.0 : 23.0),
                weight: DashFontWeight.heavy,
                color: gc,
                align: DashTextAlign.left
            )
            if !hasRealGear {
                canvas.drawText(
                    text: unicornGearCode(g),
                    x: gx - mWx(m, 4.0),
                    y: gy + mHy(m, 21.0),
                    size: mSp(m, 10.5),
                    weight: DashFontWeight.bold,
                    color: withAlpha(gc, 0.85),
                    align: DashTextAlign.left
                )
            }
        } else {
            canvas.drawText(
                text: displayLabel,
                x: gx - mWx(m, 4.0),
                y: gy + mHy(m, 5.0),
                size: mSp(m, 13.5),
                weight: DashFontWeight.bold,
                color: withAlpha(unicornPalette.textMuted, 0.55),
                align: DashTextAlign.left
            )
        }
        gi = gi + 1
    }

    let heroX = heroSlot.midX * (1.0 - splitMix) + (work.x + work.width * 0.34) * splitMix
    let heroY = heroSlot.midY - mHy(m, 8.0)
    let bHalfW = mWx(m, 148.0 - 20.0 * reactiveFX.navMix - 6.0 * ntdMix)
    let bHalfH = mHy(m, 78.0 - 8.0 * reactiveFX.navMix)

    let brkCol = withAlpha(accent, 0.42 + 0.30 * ntdMix)
    canvas.drawLine(x1: heroX - bHalfW, y1: heroY - bHalfH, x2: heroX - bHalfW, y2: heroY + bHalfH, color: brkCol, width: lineW, cap: DashLineCap.butt)
    canvas.drawLine(x1: heroX - bHalfW, y1: heroY - bHalfH, x2: heroX - bHalfW + mWx(m, 16.0), y2: heroY - bHalfH, color: brkCol, width: lineW, cap: DashLineCap.butt)
    canvas.drawLine(x1: heroX - bHalfW, y1: heroY + bHalfH, x2: heroX - bHalfW + mWx(m, 16.0), y2: heroY + bHalfH, color: brkCol, width: lineW, cap: DashLineCap.butt)

    canvas.drawLine(x1: heroX + bHalfW, y1: heroY - bHalfH, x2: heroX + bHalfW, y2: heroY + bHalfH, color: brkCol, width: lineW, cap: DashLineCap.butt)
    canvas.drawLine(x1: heroX + bHalfW, y1: heroY - bHalfH, x2: heroX + bHalfW - mWx(m, 16.0), y2: heroY - bHalfH, color: brkCol, width: lineW, cap: DashLineCap.butt)
    canvas.drawLine(x1: heroX + bHalfW, y1: heroY + bHalfH, x2: heroX + bHalfW - mWx(m, 16.0), y2: heroY + bHalfH, color: brkCol, width: lineW, cap: DashLineCap.butt)

    let speedSize = mSp(m, 128.0 - 18.0 * reactiveFX.navMix)
    canvas.drawText(
        text: dashboardSpeedText(snapshot),
        x: heroX,
        y: heroY + speedSize * 0.34,
        size: speedSize,
        weight: DashFontWeight.heavy,
        color: unicornPalette.textPrimary,
        align: DashTextAlign.center,
        monoDigits: true,
        glowColor: withAlpha(accent, 0.32 + 0.35 * ntdMix),
        skew: 0.0,
        kern: 0.0,
        strokeColor: nil,
        strokeWidthPercent: 0.0
    )
    canvas.drawText(
        text: "KM/H",
        x: heroX,
        y: heroY + bHalfH - mHy(m, 10.0),
        size: mSp(m, 14.0),
        weight: DashFontWeight.bold,
        color: withAlpha(accent, 0.94),
        align: DashTextAlign.center
    )

    let barW = mWx(m, 344.0 - 52.0 * reactiveFX.navMix)
    let barX = heroX - barW * 0.5
    let barY = heroY + bHalfH + mHy(m, 16.0)
    let barH = mHy(m, 15.0)
    let totalSegs = 28
    let regenSegs = 8
    let outSegs = totalSegs - regenSegs
    let gap = mWx(m, 3.0)
    let segW = (barW - gap * toDouble(totalSegs - 1)) / toDouble(totalSegs)

    let outFrac = dClamp(reactiveFX.loadOutFrac, 0.0, 1.0)
    let regenFrac = dClamp(reactiveFX.loadRegenFrac, 0.0, 1.0)
    let holdFrac = dClamp(reactiveFX.loadHoldFrac, 0.0, 1.0)

    var si = 0
    while si < totalSegs {
        let sx = barX + toDouble(si) * (segW + gap)
        var segColor = rgba(120.0, 165.0, 205.0, 0.16)
        if si < regenSegs {
            let fromZero = regenSegs - 1 - si
            if regenFrac * toDouble(regenSegs) > toDouble(fromZero) + 0.15 {
                segColor = unicornPalette.accentRegen
            }
        } else {
            let fromZero = si - regenSegs
            if outFrac * toDouble(outSegs) > toDouble(fromZero) + 0.15 {
                let ratio = toDouble(fromZero) / toDouble(outSegs)
                if ratio > 0.78 {
                    segColor = unicornPalette.accentDanger
                } else if ratio > 0.52 {
                    segColor = unicornPalette.accentWarn
                } else {
                    segColor = accent
                }
            }
        }
        canvas.fillRect(rect: DashRect(x: sx, y: barY, width: segW, height: barH), color: segColor)
        si = si + 1
    }

    if holdFrac > 0.04 {
        let holdIdx = dMin(toDouble(outSegs - 1), floor(holdFrac * toDouble(outSegs)))
        let hx = barX + (toDouble(regenSegs) + holdIdx) * (segW + gap) + segW
        canvas.fillRect(
            rect: DashRect(x: hx - mWx(m, 2.5), y: barY - mHy(m, 3.0), width: mWx(m, 2.5), height: barH + mHy(m, 6.0)),
            color: holdFrac > 0.78 ? unicornPalette.accentDanger : unicornPalette.textPrimary
        )
    }

    let zeroX = barX + toDouble(regenSegs) * (segW + gap) - gap * 0.5
    canvas.drawLine(x1: zeroX, y1: barY - mHy(m, 4.0), x2: zeroX, y2: barY + barH + mHy(m, 4.0), color: rgba(255.0, 255.0, 255.0, 0.88), width: mLine(m, 1.8), cap: DashLineCap.butt)

    let thrustLabel = reactiveFX.powerMix > 0.5 ? (regenFrac > 0.05 ? "REGEN RECOVERY" : "REACTOR OUTPUT") : "INERTIA VECTOR"
    let thrustValue = reactiveFX.powerMix > 0.5 ? formatPowerCompact(snapshot.vehiclePowerWatts) : (fmt1(outFrac - regenFrac) + " G")
    canvas.drawText(
        text: thrustLabel,
        x: barX,
        y: barY + barH + mHy(m, 19.0),
        size: mSp(m, 12.0),
        weight: DashFontWeight.bold,
        color: unicornPalette.textSecondary,
        align: DashTextAlign.left
    )
    canvas.drawText(
        text: thrustValue,
        x: barX + barW,
        y: barY + barH + mHy(m, 20.0),
        size: mSp(m, 19.0),
        weight: DashFontWeight.heavy,
        color: regenFrac > 0.05 ? unicornPalette.accentRegen : unicornPalette.textPrimary,
        align: DashTextAlign.right
    )

    if splitMix > 0.25 {
        let divX = work.x + work.width * 0.59
        canvas.drawLine(
            x1: divX,
            y1: topLineY + mHy(m, 16.0),
            x2: divX,
            y2: work.maxY - mHy(m, 78.0),
            color: withAlpha(accent, 0.24 * splitMix),
            width: lineW,
            cap: DashLineCap.butt
        )
        canvas.drawText(
            text: ntdMix > 0.45 ? "FRAME // PSYCHO-RESONANCE" : "UNIT // RX-0 UNICORN",
            x: work.maxX - mWx(m, 18.0),
            y: topLineY + mHy(m, 24.0),
            size: mSp(m, 11.5),
            weight: DashFontWeight.heavy,
            color: withAlpha(accent, 0.90 * splitMix),
            align: DashTextAlign.right
        )
    }

    let botLineY = work.maxY - mHy(m, 68.0)
    canvas.drawLine(
        x1: work.x + mWx(m, 16.0),
        y1: botLineY,
        x2: work.maxX - mWx(m, 16.0),
        y2: botLineY,
        color: withAlpha(accent, 0.34),
        width: lineW,
        cap: DashLineCap.butt
    )

    canvas.drawText(
        text: "TRIP " + fmt1(snapshot.tripDistanceKm) + " km",
        x: work.x + mWx(m, 20.0),
        y: botLineY + mHy(m, 34.0),
        size: mSp(m, 18.0),
        weight: DashFontWeight.heavy,
        color: unicornPalette.textPrimary,
        align: DashTextAlign.left
    )
    canvas.drawText(
        text: "ANAHEIM ELECTRONICS // SPEC v3.5",
        x: work.maxX - mWx(m, 18.0),
        y: botLineY - mHy(m, 8.0),
        size: mSp(m, 10.5),
        weight: DashFontWeight.bold,
        color: withAlpha(accent, 0.62),
        align: DashTextAlign.right
    )

    drawNavViewportWidget(
        canvas: canvas,
        slot: stage.navSlot,
        slideOffsetX: stage.navSlideOffsetX,
        ctx: ctx,
        pal: unicornPalette,
        frameStyle: NavFrameStyle.seamlessVignette
    )

    canvas.restore()
}

public func drawUnicornBlueprintNitro(
    canvas: DashCanvas,
    ctx: NitroEffectContext
) {
    let mix = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    let flash = dClamp(ctx.fx.ignitionFlash, 0.0, 1.0)
    if mix < 0.008 && flash < 0.008 {
        return
    }

    let m = ctx.metrics
    let w = ctx.screen.width
    let h = ctx.screen.height
    let phase = ctx.fx.shuttlePhase
    let pri = unicornPalette.accentSecondary
    let sec = rgba(255.0, 150.0, 130.0)

    let edgeAlpha = mix * (0.28 + 0.08 * sin(phase * 6.5))
    let gBand = mHy(m, 82.0)
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: 0.0, width: w, height: gBand),
        x1: 0.0, y1: 0.0, x2: 0.0, y2: gBand,
        colors: [withAlpha(pri, edgeAlpha), withAlpha(pri, 0.0)]
    )
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: h - gBand, width: w, height: gBand),
        x1: 0.0, y1: h, x2: 0.0, y2: h - gBand,
        colors: [withAlpha(pri, edgeAlpha), withAlpha(pri, 0.0)]
    )

    let cx = w * 0.44
    let cy = h * 0.48
    var ri = 0
    while ri < 24 {
        let ang = (toDouble(ri) / 24.0) * 6.2831853
        let cyc = (phase * 2.2 + toDouble(ri) * 0.29).truncatingRemainder(dividingBy: 1.0)
        let r0 = mWx(m, 185.0) + cyc * mWx(m, 145.0)
        let rLen = mWx(m, 34.0) + cyc * mWx(m, 86.0) * mix
        let x1 = cx + cos(ang) * r0
        let y1 = cy + sin(ang) * r0 * 0.72
        let x2 = cx + cos(ang) * (r0 + rLen)
        let y2 = cy + sin(ang) * (r0 + rLen) * 0.72
        let rayAlpha = sin(cyc * 3.14159265) * mix * 0.54
        canvas.drawLine(
            x1: x1, y1: y1, x2: x2, y2: y2,
            color: withAlpha(ri % 3 == 0 ? sec : pri, rayAlpha),
            width: mLine(m, ri % 3 == 0 ? 2.1 : 1.4),
            cap: DashLineCap.round
        )
        ri = ri + 1
    }

    let seamAlpha = dClamp(mix * 0.68 + flash * 0.50, 0.0, 1.0)
    let seamW = mLine(m, 2.0 + flash * 1.8)
    let pad = mWx(m, 14.0)
    let arm = mWx(m, 56.0)
    let seamCol = withAlpha(sec, seamAlpha)
    canvas.drawLine(x1: pad, y1: pad + arm, x2: pad, y2: pad, color: seamCol, width: seamW, cap: DashLineCap.butt)
    canvas.drawLine(x1: pad, y1: pad, x2: pad + arm, y2: pad, color: seamCol, width: seamW, cap: DashLineCap.butt)
    canvas.drawLine(x1: w - pad - arm, y1: pad, x2: w - pad, y2: pad, color: seamCol, width: seamW, cap: DashLineCap.butt)
    canvas.drawLine(x1: w - pad, y1: pad, x2: w - pad, y2: pad + arm, color: seamCol, width: seamW, cap: DashLineCap.butt)
    canvas.drawLine(x1: pad, y1: h - pad - arm, x2: pad, y2: h - pad, color: seamCol, width: seamW, cap: DashLineCap.butt)
    canvas.drawLine(x1: pad, y1: h - pad, x2: pad + arm, y2: h - pad, color: seamCol, width: seamW, cap: DashLineCap.butt)
    canvas.drawLine(x1: w - pad - arm, y1: h - pad, x2: w - pad, y2: h - pad, color: seamCol, width: seamW, cap: DashLineCap.butt)
    canvas.drawLine(x1: w - pad, y1: h - pad, x2: w - pad, y2: h - pad - arm, color: seamCol, width: seamW, cap: DashLineCap.butt)

    canvas.save()
    canvas.clipOutKeepouts()
    let pulse = 0.72 + 0.28 * sin(phase * 9.0)
    canvas.drawText(
        text: "NT-D ACTIVE // PSYCHO-FRAME RESONANCE",
        x: w * 0.36,
        y: mHy(m, 88.0),
        size: mSp(m, 12.0),
        weight: DashFontWeight.heavy,
        color: withAlpha(sec, mix * pulse),
        align: DashTextAlign.center
    )
    canvas.restore()
}
