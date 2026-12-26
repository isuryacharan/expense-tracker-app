package com.personal.expensetracker

import android.graphics.Bitmap
import android.graphics.Color
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.min
import kotlin.math.pow
import kotlin.math.sin
import kotlin.math.sqrt

/** A bubble in the widget. [icon] is a code point in Phosphor's filled font, or 0. */
internal class Bubble(val color: Int, val isClear: Boolean, val icon: Int, val weight: Double) {
    var x = 0.0
    var y = 0.0
    var radius = sqrt(weight)
}

private const val LIGHT_X = -0.522
private const val LIGHT_Y = -0.853

/** One bubble with the light of shaders/bubble.frag, which can't run without a screen. */
internal fun drawBubble(bubble: Bubble, others: List<Bubble>, isDark: Boolean): Bitmap {
    val radius = bubble.radius
    val size = (radius * 2).toInt() + 4
    val center = size / 2.0
    val pixels = IntArray(size * size)
    val color = parts(bubble.color)
    val near = others.filter { it !== bubble && !it.isClear }.map {
        val distance = hypot(it.x - bubble.x, it.y - bubble.y)
        val gap = max(0.0, distance - it.radius - radius)
        val strength = max(0.0, 1 - gap / radius).pow(2) * 0.34
        Triple((it.x - bubble.x) / distance to (it.y - bubble.y) / distance, strength, parts(it.color))
    }
    val lightZ = 0.52 / hypot(0.86, 0.52)
    val lightFlat = 0.86 / hypot(0.86, 0.52)
    val rim = max(1.0, radius * 0.03)
    val rgb = DoubleArray(3)
    for (row in 0 until size) for (column in 0 until size) {
        val x = (column + 0.5 - center) / radius
        val y = (row + 0.5 - center) / radius
        val fromEdge = (hypot(x, y) - 1) * radius
        val cover = smooth(0.75, -0.75, fromEdge)
        if (cover <= 0) continue
        val length = min(1.0, hypot(x, y))
        val z = sqrt(max(0.0, 1 - length * length))
        val dirX = x / max(length, 0.001)
        val dirY = y / max(length, 0.001)
        val along = dirX * LIGHT_X + dirY * LIGHT_Y
        val facing = max(along, 0.0)
        val leaving = max(-along, 0.0)
        val lit = (x * LIGHT_X + y * LIGHT_Y) * lightFlat + z * lightZ
        val shade = smooth(0.08, 0.95, lit * 0.5 + 0.5)
        val glow = leaving.pow(2.2) * smooth(0.45, 1.0, length) * 0.5
        var white = (1 - z).pow(4) * (if (isDark) 0.08 else 0.18)
        white += smooth(0.70, 0.83, length) * (1 - smooth(0.88, 0.965, length)) * facing.pow(5) *
            (if (isDark) 0.20 else 0.24)
        white += smooth(-rim * 1.6, -rim * 0.4, fromEdge) *
            (0.05 + 0.36 * facing.pow(1.5) + 0.14 * leaving.pow(3) + if (bubble.isClear) 0.12 else 0.0)
        val alpha: Double
        if (bubble.isClear) {
            val glass = (if (isDark) 0.10 else 0.50) + length.pow(5) * (if (isDark) 0.08 else 0.10)
            rgb.fill(1.0)
            alpha = min(1.0, glass + white)
        } else {
            white += max(lit, 0.0).pow(5) * 0.10
            for (i in 0..2) {
                val c = color[i]
                rgb[i] = (c * c * 0.62 + c * 0.10) * (1 - shade) + (c * 0.9 + 0.1) * shade +
                    (c * 0.82 + 0.18) * glow + white
            }
            alpha = 1.0
        }
        for ((direction, strength, tint) in near) {
            val toward = max(0.0, dirX * direction.first + dirY * direction.second)
            val amount = toward.pow(5) * length.pow(4) * strength
            for (i in 0..2) rgb[i] += tint[i] * amount
        }
        pixels[row * size + column] = Color.argb(
            (alpha * cover * 255).toInt(),
            (min(1.0, rgb[0]) * 255).toInt(),
            (min(1.0, rgb[1]) * 255).toInt(),
            (min(1.0, rgb[2]) * 255).toInt(),
        )
    }
    return Bitmap.createBitmap(pixels, size, size, Bitmap.Config.ARGB_8888)
}

private fun parts(color: Int) =
    doubleArrayOf(Color.red(color) / 255.0, Color.green(color) / 255.0, Color.blue(color) / 255.0)

private fun smooth(from: Double, to: Double, value: Double): Double {
    val t = ((value - from) / (to - from)).coerceIn(0.0, 1.0)
    return t * t * (3 - 2 * t)
}

/** Puts the bubbles against each other, the largest in the middle, as large as [width] by [height] allows. */
internal fun packBubbles(bubbles: List<Bubble>, width: Double, height: Double, largest: Double) {
    val sorted = bubbles.sortedByDescending { it.weight }
    val first = sorted.firstOrNull() ?: return
    // The small ones still need to show their icon.
    for (bubble in sorted) bubble.radius = max(sqrt(bubble.weight), sqrt(first.weight) * 0.42)
    val gap = first.radius * 0.05
    val placed = mutableListOf(first)
    for (bubble in sorted.drop(1)) {
        var best = Double.MAX_VALUE
        var bestX = 0.0
        var bestY = 0.0
        for (other in placed) for (step in 0 until 72) {
            val angle = step * PI / 36 + 0.3
            val distance = other.radius + bubble.radius + gap
            val x = other.x + cos(angle) * distance
            val y = other.y + sin(angle) * distance
            if (placed.any { hypot(it.x - x, it.y - y) < it.radius + bubble.radius + gap * 0.9 }) continue
            // The size that everything would need, in the shape of the space.
            val all = placed + bubble.also { it.x = x; it.y = y }
            val (w, h) = extent(all)
            val cost = max(w / width, h / height) + hypot(x / width, y / height) * 0.5
            if (cost < best) {
                best = cost
                bestX = x
                bestY = y
            }
        }
        bubble.x = bestX
        bubble.y = bestY
        placed += bubble
    }
    val (w, h) = extent(placed)
    val scale = min(min(width / w, height / h), largest / first.radius)
    val middleX = (placed.minOf { it.x - it.radius } + placed.maxOf { it.x + it.radius }) / 2
    val middleY = (placed.minOf { it.y - it.radius } + placed.maxOf { it.y + it.radius }) / 2
    for (bubble in placed) {
        bubble.x = (bubble.x - middleX) * scale + width / 2
        bubble.y = (bubble.y - middleY) * scale + height / 2
        bubble.radius *= scale
    }
}

private fun extent(bubbles: List<Bubble>) =
    bubbles.maxOf { it.x + it.radius } - bubbles.minOf { it.x - it.radius } to
        bubbles.maxOf { it.y + it.radius } - bubbles.minOf { it.y - it.radius }
