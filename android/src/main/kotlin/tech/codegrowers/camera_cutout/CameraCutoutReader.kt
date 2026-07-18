package tech.codegrowers.camera_cutout

import android.annotation.TargetApi
import android.graphics.Path
import android.graphics.Rect
import android.os.Build
import android.view.DisplayCutout
import android.view.View
import kotlin.math.abs

internal class CameraCutoutReader {
    fun read(view: View): Map<String, Any?> {
        val density = view.resources.displayMetrics.density
        val width = view.width.takeIf { it > 0 } ?: view.resources.displayMetrics.widthPixels
        val height = view.height.takeIf { it > 0 } ?: view.resources.displayMetrics.heightPixels
        val cutout = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            view.rootWindowInsets?.displayCutout
        } else {
            null
        }
        val safeInsets = cutout?.safeInsets(density) ?: zeroInsets()
        val cutouts = cutout?.geometries(width, height, density).orEmpty()

        return mapOf(
            "platform" to "android",
            "deviceIdentifier" to Build.DEVICE,
            "deviceModel" to listOf(Build.MANUFACTURER, Build.MODEL).joinToString(" ").trim(),
            "screen" to mapOf(
                "width" to width / density,
                "height" to height / density,
            ),
            "devicePixelRatio" to density,
            "safeInsets" to safeInsets,
            "isSupported" to (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P),
            "cutouts" to cutouts,
        )
    }

    @TargetApi(Build.VERSION_CODES.P)
    private fun DisplayCutout.safeInsets(density: Float): Map<String, Float> {
        return mapOf(
            "top" to safeInsetTop / density,
            "left" to safeInsetLeft / density,
            "right" to safeInsetRight / density,
            "bottom" to safeInsetBottom / density,
        )
    }

    @TargetApi(Build.VERSION_CODES.P)
    private fun DisplayCutout.geometries(
        screenWidth: Int,
        screenHeight: Int,
        density: Float,
    ): List<Map<String, Any?>> {
        val path = if (
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && boundingRects.size == 1
        ) {
            cutoutPath?.toCommands(density)
        } else {
            null
        }

        return boundingRects.mapIndexed { index, bounds ->
            mapOf(
                "bounds" to bounds.toBounds(density),
                "kind" to bounds.kind(screenWidth, screenHeight),
                "accuracy" to if (path != null && index == 0) "exact" else "boundsOnly",
                "path" to if (index == 0) path else null,
            )
        }
    }

    private fun Rect.toBounds(density: Float): Map<String, Float> {
        return mapOf(
            "left" to left / density,
            "top" to top / density,
            "width" to width() / density,
            "height" to height() / density,
        )
    }

    private fun Rect.kind(
        screenWidth: Int,
        screenHeight: Int,
    ): String {
        if (left <= 0 || top <= 0 || right >= screenWidth || bottom >= screenHeight) {
            return "notch"
        }
        val ratio = width().toFloat() / height().coerceAtLeast(1)
        return if (ratio in 0.7f..1.3f) "holePunch" else "unknown"
    }

    @TargetApi(Build.VERSION_CODES.O)
    private fun Path.toCommands(density: Float): List<Map<String, Any>>? {
        if (isEmpty) return null
        val approximation = approximate(0.25f * density)
        if (approximation.size < 6) return null

        val commands = mutableListOf<Map<String, Any>>()
        var previousFraction: Float? = null
        var firstPoint: Pair<Float, Float>? = null
        var lastPoint: Pair<Float, Float>? = null

        approximation.asList().chunked(3).forEach { values ->
            val fraction = values[0]
            val x = values[1] / density
            val y = values[2] / density
            val isMove = previousFraction == null || abs(fraction - previousFraction!!) < 0.000001f
            commands += command(if (isMove) "moveTo" else "lineTo", x, y)
            firstPoint = firstPoint ?: Pair(x, y)
            lastPoint = Pair(x, y)
            previousFraction = fraction
        }

        val first = firstPoint
        val last = lastPoint
        if (
            first != null &&
            last != null &&
            abs(first.first - last.first) < 0.25f &&
            abs(first.second - last.second) < 0.25f
        ) {
            commands += mapOf("operation" to "close", "points" to emptyList<Float>())
        }
        return commands
    }

    private fun command(
        operation: String,
        x: Float,
        y: Float,
    ): Map<String, Any> {
        return mapOf(
            "operation" to operation,
            "points" to listOf(x, y),
        )
    }

    private fun zeroInsets(): Map<String, Float> {
        return mapOf(
            "top" to 0f,
            "left" to 0f,
            "right" to 0f,
            "bottom" to 0f,
        )
    }
}
