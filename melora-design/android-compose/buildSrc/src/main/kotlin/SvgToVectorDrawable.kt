import org.w3c.dom.Element
import org.w3c.dom.Node
import java.io.File
import javax.xml.parsers.DocumentBuilderFactory

/**
 * Minimal SVG → Android VectorDrawable converter for the kit's icon and art files.
 *
 * Supports what the Figma exports use: `<g>`, `<path>`, `<circle>`, `<rect>`,
 * `<line>`, `<polyline>` and `<polygon>` with fill / stroke / opacity attributes.
 * Gradients, masks and filters are not supported (the kit does not use them).
 */
object SvgToVectorDrawable {

    fun convert(svgFile: File): String {
        val factory = DocumentBuilderFactory.newInstance().apply { isNamespaceAware = false }
        val doc = factory.newDocumentBuilder().parse(svgFile)
        val svg = doc.documentElement
        val viewBox = svg.getAttribute("viewBox").split(Regex("[ ,]+")).filter { it.isNotBlank() }.map { it.toFloat() }
        val vbW = viewBox.getOrNull(2) ?: svg.getAttribute("width").toFloat()
        val vbH = viewBox.getOrNull(3) ?: svg.getAttribute("height").toFloat()
        val width = svg.getAttribute("width").ifBlank { vbW.toString() }.removeSuffix("px").toFloat()
        val height = svg.getAttribute("height").ifBlank { vbH.toString() }.removeSuffix("px").toFloat()

        val out = StringBuilder()
        out.append("<?xml version=\"1.0\" encoding=\"utf-8\"?>\n")
        out.append("<!-- Generated from shared/ by syncSharedAssets. Do not edit. -->\n")
        out.append("<vector xmlns:android=\"http://schemas.android.com/apk/res/android\"\n")
        out.append("    android:width=\"${fmt(width)}dp\"\n    android:height=\"${fmt(height)}dp\"\n")
        out.append("    android:viewportWidth=\"${fmt(vbW)}\"\n    android:viewportHeight=\"${fmt(vbH)}\">\n")
        val rootStyle = Style().inherit(svg)
        children(svg).forEach { walk(it, rootStyle, out) }
        out.append("</vector>\n")
        return out.toString()
    }

    private data class Style(
        val fill: String? = "#000000",
        val stroke: String? = null,
        val strokeWidth: Float = 1f,
        val lineCap: String? = null,
        val lineJoin: String? = null,
        val opacity: Float = 1f,
        val fillOpacity: Float = 1f,
        val strokeOpacity: Float = 1f,
        val fillRule: String? = null,
    ) {
        fun inherit(e: Element): Style {
            fun a(name: String) = e.getAttribute(name).takeIf { it.isNotBlank() }
            return copy(
                fill = a("fill") ?: fill,
                stroke = a("stroke") ?: stroke,
                strokeWidth = a("stroke-width")?.toFloat() ?: strokeWidth,
                lineCap = a("stroke-linecap") ?: lineCap,
                lineJoin = a("stroke-linejoin") ?: lineJoin,
                opacity = opacity * (a("opacity")?.toFloat() ?: 1f),
                fillOpacity = a("fill-opacity")?.toFloat() ?: fillOpacity,
                strokeOpacity = a("stroke-opacity")?.toFloat() ?: strokeOpacity,
                fillRule = a("fill-rule") ?: fillRule,
            )
        }
    }

    private fun children(e: Element): List<Element> {
        val list = mutableListOf<Element>()
        val nodes = e.childNodes
        for (i in 0 until nodes.length) {
            val n = nodes.item(i)
            if (n.nodeType == Node.ELEMENT_NODE) list += n as Element
        }
        return list
    }

    private fun walk(e: Element, parent: Style, out: StringBuilder) {
        val style = parent.inherit(e)
        when (e.tagName) {
            "g" -> children(e).forEach { walk(it, style, out) }
            "path" -> emit(e.getAttribute("d"), style, out)
            "circle" -> {
                val cx = e.f("cx"); val cy = e.f("cy"); val r = e.f("r")
                emit(ellipse(cx, cy, r, r), style, out)
            }
            "ellipse" -> emit(ellipse(e.f("cx"), e.f("cy"), e.f("rx"), e.f("ry")), style, out)
            "rect" -> emit(rect(e.f("x"), e.f("y"), e.f("width"), e.f("height"), e.f("rx", e.f("ry"))), style, out)
            "line" -> emit("M${fmt(e.f("x1"))},${fmt(e.f("y1"))} L${fmt(e.f("x2"))},${fmt(e.f("y2"))}", style, out)
            "polyline", "polygon" -> {
                val pts = e.getAttribute("points").trim().split(Regex("[ ,]+")).map { it.toFloat() }.chunked(2)
                val d = pts.mapIndexed { i, p -> (if (i == 0) "M" else "L") + "${fmt(p[0])},${fmt(p[1])}" }.joinToString(" ")
                emit(if (e.tagName == "polygon") "$d Z" else d, style, out)
            }
            else -> Unit // defs, title, etc.
        }
    }

    private fun Element.f(name: String, default: Float = 0f): Float =
        getAttribute(name).takeIf { it.isNotBlank() }?.removeSuffix("px")?.toFloat() ?: default

    private fun ellipse(cx: Float, cy: Float, rx: Float, ry: Float): String =
        "M${fmt(cx - rx)},${fmt(cy)} A${fmt(rx)},${fmt(ry)} 0 1,0 ${fmt(cx + rx)},${fmt(cy)} " +
            "A${fmt(rx)},${fmt(ry)} 0 1,0 ${fmt(cx - rx)},${fmt(cy)} Z"

    private fun rect(x: Float, y: Float, w: Float, h: Float, r: Float): String {
        if (r <= 0f) return "M${fmt(x)},${fmt(y)} H${fmt(x + w)} V${fmt(y + h)} H${fmt(x)} Z"
        val rr = minOf(r, w / 2, h / 2)
        return "M${fmt(x + rr)},${fmt(y)} H${fmt(x + w - rr)} A${fmt(rr)},${fmt(rr)} 0 0,1 ${fmt(x + w)},${fmt(y + rr)} " +
            "V${fmt(y + h - rr)} A${fmt(rr)},${fmt(rr)} 0 0,1 ${fmt(x + w - rr)},${fmt(y + h)} " +
            "H${fmt(x + rr)} A${fmt(rr)},${fmt(rr)} 0 0,1 ${fmt(x)},${fmt(y + h - rr)} " +
            "V${fmt(y + rr)} A${fmt(rr)},${fmt(rr)} 0 0,1 ${fmt(x + rr)},${fmt(y)} Z"
    }

    private fun emit(d: String, s: Style, out: StringBuilder) {
        if (d.isBlank()) return
        out.append("    <path\n        android:pathData=\"${d.replace("\n", " ").trim()}\"")
        color(s.fill)?.let {
            out.append("\n        android:fillColor=\"$it\"")
            val a = s.opacity * s.fillOpacity
            if (a < 1f) out.append("\n        android:fillAlpha=\"${fmt(a)}\"")
            if (s.fillRule == "evenodd") out.append("\n        android:fillType=\"evenOdd\"")
        }
        color(s.stroke)?.let {
            out.append("\n        android:strokeColor=\"$it\"")
            out.append("\n        android:strokeWidth=\"${fmt(s.strokeWidth)}\"")
            val a = s.opacity * s.strokeOpacity
            if (a < 1f) out.append("\n        android:strokeAlpha=\"${fmt(a)}\"")
            s.lineCap?.let { cap -> out.append("\n        android:strokeLineCap=\"$cap\"") }
            s.lineJoin?.let { join -> out.append("\n        android:strokeLineJoin=\"$join\"") }
        }
        out.append(" />\n")
    }

    private fun color(value: String?): String? {
        val v = value?.trim()?.lowercase() ?: return null
        if (v == "none" || v.startsWith("url(")) return null
        if (v == "black" || v == "currentcolor") return "#FF000000"
        if (v == "white") return "#FFFFFFFF"
        val hex = v.removePrefix("#")
        return when (hex.length) {
            3 -> "#FF" + hex.map { "$it$it" }.joinToString("").uppercase()
            6 -> "#FF" + hex.uppercase()
            8 -> "#" + (hex.substring(6) + hex.substring(0, 6)).uppercase()
            else -> null
        }
    }

    private fun fmt(v: Float): String {
        val s = "%.4f".format(java.util.Locale.US, v).trimEnd('0').trimEnd('.')
        return if (s == "-0") "0" else s
    }
}
