package com.personal.expensetracker

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RadialGradient
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.Typeface
import android.graphics.drawable.Icon
import android.os.Build
import android.os.Bundle
import android.widget.RemoteViews
import kotlin.math.hypot
import kotlin.math.min

/** The home screen widget with today's spending. */
internal class TodayWidget : AppWidgetProvider() {
    // Also runs after a restart. The amounts aren't kept anywhere, so an update works them out.
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        SpendingNotifications(context).setAlarms()
        SpendingJob.schedule(context, null, 0)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        options: Bundle
    ) = SpendingJob.schedule(context, null, 0)

    override fun onDisabled(context: Context) = SpendingNotifications(context).setAlarms()

    companion object {
        private fun ids(context: Context) = AppWidgetManager.getInstance(context)
            ?.getAppWidgetIds(ComponentName(context, TodayWidget::class.java)) ?: IntArray(0)

        fun isPlaced(context: Context) = ids(context).isNotEmpty()

        fun canBeAdded(context: Context) = Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            AppWidgetManager.getInstance(context)?.isRequestPinAppWidgetSupported == true

        /** The launcher asks the owner. */
        fun add(context: Context) {
            if (!canBeAdded(context) || Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
            AppWidgetManager.getInstance(context)
                .requestPinAppWidget(ComponentName(context, TodayWidget::class.java), null, null)
        }

        /** Takes a moment, so call it off the main thread. */
        fun show(context: Context, content: Map<String, Any>) {
            val manager = AppWidgetManager.getInstance(context) ?: return
            for (id in ids(context)) {
                val options = manager.getAppWidgetOptions(id)
                // Upright, a widget has its smallest width and its largest height.
                val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
                val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
                val drawing = WidgetDrawing(
                    context,
                    content,
                    if (width > 0) width.coerceIn(100, 460) else 160,
                    if (height > 0) height.coerceIn(48, 460) else 160,
                )
                val views = RemoteViews(context.packageName, R.layout.today_widget)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    views.setIcon(
                        android.R.id.background,
                        "setImageIcon",
                        Icon.createWithBitmap(drawing.draw(false)),
                        Icon.createWithBitmap(drawing.draw(true)),
                    )
                } else {
                    val night = context.resources.configuration.uiMode and
                        Configuration.UI_MODE_NIGHT_MASK == Configuration.UI_MODE_NIGHT_YES
                    views.setImageViewBitmap(android.R.id.background, drawing.draw(night))
                }
                views.setContentDescription(
                    android.R.id.background,
                    "${content["amount"]} spent today, ${content["month"]}"
                )
                views.setOnClickPendingIntent(
                    android.R.id.background,
                    PendingIntent.getActivity(
                        context,
                        0,
                        Intent(context, MainActivity::class.java)
                            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                    )
                )
                manager.updateAppWidget(id, views)
            }
        }
    }
}

/**
 * Draws the whole widget as a picture, because Android gives widgets neither the app's fonts nor its
 * bubbles. Sizes are in dp.
 */
private class WidgetDrawing(
    context: Context,
    private val content: Map<String, Any>,
    private val width: Int,
    private val height: Int,
) {
    private val scale = context.resources.displayMetrics.density
    private val corner = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
        context.resources.getDimension(android.R.dimen.system_app_widget_background_radius) / scale
    } else {
        24f
    }
    private val bold = font(context, "InterTight-700")
    private val semibold = font(context, "InterTight-600")
    private val icons = font(context, "Phosphor-Fill")

    private fun font(context: Context, name: String) =
        Typeface.createFromAsset(context.assets, "flutter_assets/assets/fonts/$name.ttf")

    fun draw(isDark: Boolean): Bitmap {
        val bitmap = Bitmap.createBitmap(
            (width * scale).toInt(),
            (height * scale).toInt(),
            Bitmap.Config.ARGB_8888
        )
        val canvas = Canvas(bitmap)
        canvas.scale(scale, scale)
        drawGround(canvas, isDark)

        val ink = if (isDark) 0xFFF5F5F7.toInt() else 0xFF14151A.toInt()
        val soft = if (isDark) 0xABF5F5F7.toInt() else 0xB814151A.toInt()
        val isWide = width >= height * 1.45
        // The month doesn't fit next to the bubbles in readable letters.
        val isLow = height < 100 || (isWide && width < 230)
        val side = if (isLow) 14f else 16f
        val textWidth = if (isWide) width * 0.5f - side else width - side * 2
        val amount = content["amount"] as String
        val month = content["month"] as String

        if (isLow) {
            // One line of small print and the amount, in the middle of the height.
            val amountPaint = fitted(bold, amount, min(32f, height * 0.42f), textWidth, ink)
            val label = fitted(semibold, "Today", 12f, textWidth, soft)
            val block = 12f + amountPaint.textSize * 0.98f
            val top = (height - block) / 2
            canvas.drawText("Today", side, top + 10f, label)
            drawAmount(canvas, amount, side, top + block - amountPaint.textSize * 0.08f, amountPaint)
        } else {
            canvas.drawText("Today", side, 27f, fitted(semibold, "Today", 13f, textWidth, soft))
            val paint = fitted(bold, amount, if (isWide) 38f else 34f, textWidth, ink)
            val baseline = 34f + paint.textSize * 0.86f
            drawAmount(canvas, amount, side, baseline, paint)
            val small = fitted(semibold, month, 12f, textWidth, soft)
            val monthLine = if (isWide) height - 17f else baseline + 18f
            canvas.drawText(month, side, monthLine, small)
        }

        val area = when {
            isWide -> RectF(width * 0.5f + 4, 8f, width - 10f, height - 8f)
            isLow -> null
            else -> RectF(12f, 92f, width - 12f, height - 10f)
        }
        if (area != null && area.width() > 40 && area.height() > 28) drawBubbles(canvas, area, isDark)
        return bitmap
    }

    private fun drawGround(canvas: Canvas, isDark: Boolean) {
        val shape = RectF(0f, 0f, width.toFloat(), height.toFloat())
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)
        fun fill() = canvas.drawRoundRect(shape, corner, corner, paint)
        paint.color = if (isDark) 0xFF090A0E.toInt() else 0xFFECEEF3.toInt()
        fill()
        // The two lights behind Overview.
        fun light(color: Int, x: Float, y: Float) {
            val clear = color and 0xFFFFFF
            paint.shader = RadialGradient(
                x,
                y,
                hypot(width.toFloat(), height.toFloat()) * 0.85f,
                intArrayOf(color, clear or (0x8C shl 24), clear),
                floatArrayOf(0f, 0.45f, 1f),
                Shader.TileMode.CLAMP
            )
            fill()
        }
        light(if (isDark) 0xFF2B1720.toInt() else 0xFFFFE3D6.toInt(), width * 0.1f, 0f)
        light(if (isDark) 0xFF0F2140.toInt() else 0xFFD6E2FF.toInt(), width.toFloat(), height * 0.7f)
        paint.shader = null
        paint.style = Paint.Style.STROKE
        paint.strokeWidth = 1f
        paint.color = if (isDark) 0x24FFFFFF else 0x8CFFFFFF.toInt()
        shape.inset(0.5f, 0.5f)
        fill()
    }

    /** The rupee sign is paler, as in the app. */
    private fun drawAmount(canvas: Canvas, amount: String, x: Float, y: Float, paint: Paint) {
        val sign = amount.substringBefore('₹', "") + if ('₹' in amount) "₹" else ""
        val pale = Paint(paint).apply { alpha = 115 }
        canvas.drawText(sign, x, y, pale)
        canvas.drawText(amount.removePrefix(sign), x + paint.measureText(sign), y, paint)
    }

    /** Smaller when [text] would not fit. */
    private fun fitted(font: Typeface, text: String, size: Float, room: Float, color: Int) =
        Paint(Paint.ANTI_ALIAS_FLAG or Paint.SUBPIXEL_TEXT_FLAG).apply {
            typeface = font
            textSize = size
            letterSpacing = if (size > 20) -0.03f else 0f
            this.color = color
            val needed = measureText(text)
            if (needed > room) textSize = size * room / needed
        }

    private fun drawBubbles(canvas: Canvas, area: RectF, isDark: Boolean) {
        val bubbles = (content["bubbles"] as List<*>).map {
            val bubble = it as Map<*, *>
            Bubble(
                (bubble["color"] as Number).toInt(),
                bubble["isClear"] as Boolean,
                (bubble["icon"] as Number).toInt(),
                (bubble["weight"] as Number).toDouble(),
            )
        }
        // Worked out in pixels, because the light is.
        packBubbles(
            bubbles,
            area.width().toDouble() * scale,
            area.height().toDouble() * scale,
            largest = 50.0 * scale,
        )
        canvas.save()
        canvas.scale(1 / scale, 1 / scale)
        canvas.translate(area.left * scale, area.top * scale)
        val image = Paint(Paint.FILTER_BITMAP_FLAG)
        for (bubble in bubbles) {
            val x = bubble.x.toFloat()
            val y = bubble.y.toFloat()
            val radius = bubble.radius.toFloat()
            drawShadow(canvas, x, y + radius * 0.24f, radius, isDark, bubble.isClear)
            val picture = drawBubble(bubble, bubbles, isDark)
            canvas.drawBitmap(picture, x - picture.width / 2f, y - picture.height / 2f, image)
            if (bubble.icon == 0) continue
            val icon = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                typeface = icons
                textSize = radius * 0.86f
                textAlign = Paint.Align.CENTER
                color = if (bubble.isClear && !isDark) 0xFF14151A.toInt() else Color.WHITE
            }
            // The icons fill their square, so its middle is half the size above the lower edge.
            val metrics = icon.fontMetrics
            val glyph = String(Character.toChars(bubble.icon))
            canvas.drawText(glyph, x, y - (metrics.ascent + metrics.descent) / 2, icon)
        }
        canvas.restore()
    }

    private fun drawShadow(canvas: Canvas, x: Float, y: Float, radius: Float, isDark: Boolean, isClear: Boolean) {
        val strength = (if (isDark) 0x66 else 0x2E) / if (isClear) 3 else 1
        val color = if (isDark) 0 else 0x141E46
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)
        paint.shader = RadialGradient(
            x,
            y,
            radius * 1.12f,
            intArrayOf(color or (strength shl 24), color or (strength shl 24), color),
            floatArrayOf(0f, 0.6f, 1f),
            Shader.TileMode.CLAMP
        )
        canvas.drawCircle(x, y, radius * 1.12f, paint)
    }
}
