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
import android.graphics.Shader
import android.graphics.Typeface
import android.graphics.drawable.Icon
import android.os.Build
import android.os.Bundle
import android.util.SizeF
import android.view.View
import android.widget.RemoteViews
import kotlin.math.ceil

/**
 * The home screen widget with today's spending. The launcher lays out its parts and picks the layout for
 * its size, so resizing or moving it never waits for the app.
 */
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
    ) {
        // Launchers call this many times during one drag. Only older Androids need the app for it.
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) SpendingJob.schedule(context, null, 0)
    }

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
            val ids = ids(context)
            if (ids.isEmpty()) return
            val parts = WidgetParts(context, content)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                // The launcher takes the closest one that fits. Sizes are in dp.
                val views = RemoteViews(
                    mapOf(
                        SizeF(110f, 40f) to parts.small(),
                        SizeF(110f, 150f) to parts.tall(),
                        SizeF(250f, 80f) to parts.strip(),
                        SizeF(250f, 150f) to parts.wide(),
                    )
                )
                manager.updateAppWidget(ids, views)
                return
            }
            for (id in ids) {
                val options = manager.getAppWidgetOptions(id)
                // Upright, a widget has its smallest width and its largest height.
                val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
                val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
                val views = when {
                    width >= 250 && height >= 150 -> parts.wide()
                    width >= 250 && height >= 80 -> parts.strip()
                    height >= 150 || height == 0 -> parts.tall()
                    else -> parts.small()
                }
                manager.updateAppWidget(id, views)
            }
        }
    }
}

/**
 * The widget's text and bubbles as pictures, because Android gives widgets neither the app's fonts nor
 * its bubbles. Sizes are in dp.
 */
private class WidgetParts(private val context: Context, private val content: Map<String, Any>) {
    /** The same picture for the light and the dark theme. */
    private class Picture(val light: Bitmap, val dark: Bitmap)

    private val scale = context.resources.displayMetrics.density
    private val bold = font("InterTight-700")
    private val semibold = font("InterTight-600")
    private val icons = font("Phosphor-Fill")
    private val amount = content["amount"] as String
    private val month = content["month"] as String

    private val label = picture { text("Today", semibold, 13f, soft(it)) }
    private val total = picture { text(month, semibold, 12f, soft(it)) }
    private val largeAmount = picture { text(amount, bold, 36f, ink(it)) }
    private val smallAmount = picture { text(amount, bold, 31f, ink(it)) }
    private val square = picture { bubbles(150f, 150f, it) }
    private val strip = picture { bubbles(180f, 92f, it) }

    /** Without the month, which would be too small to read. */
    fun small() = views(R.layout.today_widget_low, smallAmount, square).apply {
        setViewVisibility(R.id.widget_month, View.GONE)
    }

    fun strip() = views(R.layout.today_widget_low, smallAmount, strip)

    fun tall() = views(R.layout.today_widget_tall, largeAmount, square)

    fun wide() = views(R.layout.today_widget_wide, largeAmount, square)

    private fun views(layout: Int, amountPicture: Picture, bubbles: Picture): RemoteViews {
        val views = RemoteViews(context.packageName, layout)
        views.show(R.id.widget_label, label)
        views.show(R.id.widget_amount, amountPicture)
        views.show(R.id.widget_month, total)
        views.show(R.id.widget_bubbles, bubbles)
        views.setContentDescription(android.R.id.background, "$amount spent today, $month")
        views.setOnClickPendingIntent(
            android.R.id.background,
            PendingIntent.getActivity(
                context,
                0,
                Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        )
        return views
    }

    private fun RemoteViews.show(view: Int, picture: Picture) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            setIcon(
                view,
                "setImageIcon",
                Icon.createWithBitmap(picture.light),
                Icon.createWithBitmap(picture.dark)
            )
        } else {
            val isNight = context.resources.configuration.uiMode and
                Configuration.UI_MODE_NIGHT_MASK == Configuration.UI_MODE_NIGHT_YES
            setImageViewBitmap(view, if (isNight) picture.dark else picture.light)
        }
    }

    private fun picture(draw: (isDark: Boolean) -> Bitmap) = Picture(draw(false), draw(true))

    private fun font(name: String) =
        Typeface.createFromAsset(context.assets, "flutter_assets/assets/fonts/$name.ttf")

    private fun ink(isDark: Boolean) = if (isDark) 0xFFF5F5F7.toInt() else 0xFF14151A.toInt()

    private fun soft(isDark: Boolean) = if (isDark) 0xABF5F5F7.toInt() else 0xB814151A.toInt()

    /** The rupee sign of a large amount is paler, as in the app. */
    private fun text(text: String, font: Typeface, size: Float, color: Int): Bitmap {
        val isLarge = size > 20
        val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.SUBPIXEL_TEXT_FLAG)
        paint.typeface = font
        paint.textSize = size * scale
        paint.letterSpacing = if (isLarge) -0.03f else 0f
        paint.color = color
        val signEnd = if (isLarge) text.indexOf('₹') + 1 else 0
        val sign = text.substring(0, signEnd)
        val signWidth = paint.measureText(sign)
        val rest = text.substring(signEnd)
        val bitmap = Bitmap.createBitmap(
            ceil(signWidth + paint.measureText(rest) + scale).toInt(),
            ceil(paint.textSize * 1.12f).toInt(),
            Bitmap.Config.ARGB_8888
        )
        val canvas = Canvas(bitmap)
        val baseline = paint.textSize * 0.88f
        canvas.drawText(rest, signWidth, baseline, paint)
        paint.alpha = 115
        canvas.drawText(sign, 0f, baseline, paint)
        return bitmap
    }

    /** At most [width] by [height], without empty space around the bubbles. */
    private fun bubbles(width: Float, height: Float, isDark: Boolean): Bitmap {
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
            width.toDouble() * scale,
            height.toDouble() * scale,
            largest = 50.0 * scale,
        )
        // Shadows need room, mostly below.
        val left = bubbles.minOf { it.x - it.radius * 1.12 }
        val top = bubbles.minOf { it.y - it.radius } - scale
        val right = bubbles.maxOf { it.x + it.radius * 1.12 }
        val bottom = bubbles.maxOf { it.y + it.radius * 1.36 }
        val bitmap = Bitmap.createBitmap(
            ceil(right - left).toInt(),
            ceil(bottom - top).toInt(),
            Bitmap.Config.ARGB_8888
        )
        val canvas = Canvas(bitmap)
        canvas.translate(-left.toFloat(), -top.toFloat())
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
        return bitmap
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
