package com.example.team3

// ИВАЗИ ПУШТИ САР (фон) дар видеозанг — мисли Instagram.
// Ҳар кадри камера пеш аз фиристодан (flutter_webrtc LocalVideoTrack processor):
//   1) ML Kit Selfie Segmentation одамро аз фон ҷудо мекунад (дар риштаи алоҳида,
//      ниқоби охирин истифода мешавад — видео суст намешавад);
//   2) фон бо blur ё градиент иваз мешавад (дар YUV, канораҳо мулоим).
// Ҳамсуҳбат ҳам фони навро мебинад, чунки он аллакай дар худи видео аст.

import com.cloudwebrtc.webrtc.FlutterWebRTCPlugin
import com.cloudwebrtc.webrtc.video.LocalVideoTrack
import com.google.android.gms.tasks.Tasks
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.segmentation.Segmentation
import com.google.mlkit.vision.segmentation.selfie.SelfieSegmenterOptions
import org.webrtc.JavaI420Buffer
import org.webrtc.VideoFrame
import java.nio.ByteBuffer
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean
import kotlin.math.max
import kotlin.math.min

object BackgroundEffects {
    private val active = HashMap<String, BackgroundProcessor>()

    /** mode: none | blur | dark | sunset | ocean | purple | forest. true — татбиқ шуд. */
    @Synchronized
    fun set(trackId: String, mode: String): Boolean {
        val plugin = FlutterWebRTCPlugin.sharedSingleton ?: return false
        val track = plugin.getLocalTrack(trackId) as? LocalVideoTrack
        active.remove(trackId)?.let { old ->
            track?.removeProcessor(old)
            old.close()
        }
        if (mode == "none") return true
        if (track == null) return false
        val p = BackgroundProcessor(mode)
        track.addProcessor(p)
        active[trackId] = p
        return true
    }
}

private class MaskData(
    val values: FloatArray,
    val width: Int,
    val height: Int,
    val srcW: Int,
    val srcH: Int,
    val rotation: Int,
)

class BackgroundProcessor(private val mode: String) :
    LocalVideoTrack.ExternalVideoFrameProcessing {

    private val segmenter = Segmentation.getClient(
        SelfieSegmenterOptions.Builder()
            .setDetectorMode(SelfieSegmenterOptions.STREAM_MODE)
            .enableRawSizeMask()
            .build()
    )
    private val exec = Executors.newSingleThreadExecutor()
    private val busy = AtomicBoolean(false)

    @Volatile private var mask: MaskData? = null
    @Volatile private var closed = false

    // Кэш: харитаи пиксел → ниқоб ва фони тайёр (барои андозаи ҳозира).
    private var mapKey = ""
    private var mapY = IntArray(0)
    private var mapC = IntArray(0)
    private var bgKey = ""
    private var bgY = ByteArray(0)
    private var bgU = ByteArray(0)
    private var bgV = ByteArray(0)

    fun close() {
        closed = true
        exec.execute {
            try {
                segmenter.close()
            } catch (_: Exception) {
            }
        }
        exec.shutdown()
    }

    override fun onFrame(frame: VideoFrame): VideoFrame {
        if (closed) return frame
        val i420 = frame.buffer.toI420() ?: return frame
        try {
            val w = i420.width
            val h = i420.height
            val cw = (w + 1) / 2
            val ch = (h + 1) / 2
            val y = readPlane(i420.dataY, i420.strideY, w, h)
            val u = readPlane(i420.dataU, i420.strideU, cw, ch)
            val v = readPlane(i420.dataV, i420.strideV, cw, ch)
            val rot = frame.rotation

            // Ниқоби нав дар пасзамина (агар ришта холӣ бошад).
            if (busy.compareAndSet(false, true)) {
                val nv21 = toNv21(y, u, v, w, h, cw, ch)
                exec.execute { segment(nv21, w, h, rot) }
            }

            val m = mask
            if (m == null || m.srcW != w || m.srcH != h || m.rotation != rot) return frame

            buildMaps(m, w, h, cw, ch, rot)
            val (by, bu, bv) = background(y, u, v, w, h, cw, ch, rot)

            val oy = ByteArray(w * h)
            val ou = ByteArray(cw * ch)
            val ov = ByteArray(cw * ch)
            val mv = m.values
            for (i in 0 until w * h) {
                oy[i] = mix(y[i], by[i], alpha(mv[mapY[i]]))
            }
            for (i in 0 until cw * ch) {
                val a = alpha(mv[mapC[i]])
                ou[i] = mix(u[i], bu[i], a)
                ov[i] = mix(v[i], bv[i], a)
            }
            val out = JavaI420Buffer.allocate(w, h)
            writePlane(out.dataY, out.strideY, oy, w, h)
            writePlane(out.dataU, out.strideU, ou, cw, ch)
            writePlane(out.dataV, out.strideV, ov, cw, ch)
            return VideoFrame(out, rot, frame.timestampNs)
        } catch (_: Exception) {
            return frame
        } finally {
            i420.release()
        }
    }

    // ---------------- Ниқоб (ML Kit) ----------------

    private fun segment(nv21: ByteArray, w: Int, h: Int, rot: Int) {
        try {
            if (closed) return
            val img = InputImage.fromByteArray(nv21, w, h, rot, InputImage.IMAGE_FORMAT_NV21)
            val res = Tasks.await(segmenter.process(img))
            val buf = res.buffer
            buf.rewind()
            val values = FloatArray(res.width * res.height)
            buf.asFloatBuffer().get(values)
            mask = MaskData(values, res.width, res.height, w, h, rot)
        } catch (_: Exception) {
        } finally {
            busy.set(false)
        }
    }

    // Нуқтаи (x,y)-и кадр → нуқта дар тасвири рост (ML Kit бо rotation рост мекунад).
    private fun upright(x: Int, y: Int, w: Int, h: Int, rot: Int): Pair<Int, Int> = when (rot) {
        90 -> Pair(h - 1 - y, x)
        180 -> Pair(w - 1 - x, h - 1 - y)
        270 -> Pair(y, w - 1 - x)
        else -> Pair(x, y)
    }

    private fun buildMaps(m: MaskData, w: Int, h: Int, cw: Int, ch: Int, rot: Int) {
        val key = "$w:$h:$rot:${m.width}:${m.height}"
        if (key == mapKey) return
        val uw = if (rot == 90 || rot == 270) h else w
        val uh = if (rot == 90 || rot == 270) w else h
        fun idx(x: Int, yy: Int): Int {
            val (ux, uy) = upright(x, yy, w, h, rot)
            val mx = min(m.width - 1, ux * m.width / uw)
            val my = min(m.height - 1, uy * m.height / uh)
            return my * m.width + mx
        }
        mapY = IntArray(w * h)
        for (yy in 0 until h) for (x in 0 until w) mapY[yy * w + x] = idx(x, yy)
        mapC = IntArray(cw * ch)
        for (yy in 0 until ch) for (x in 0 until cw) {
            mapC[yy * cw + x] = idx(min(w - 1, x * 2), min(h - 1, yy * 2))
        }
        mapKey = key
    }

    // Эътимод (0..1) → шаффофӣ бо канораи мулоим.
    private fun alpha(c: Float): Float = min(1f, max(0f, (c - 0.35f) / 0.3f))

    private fun mix(fg: Byte, bg: Byte, a: Float): Byte {
        val f = fg.toInt() and 0xFF
        val b = bg.toInt() and 0xFF
        return (b + (f - b) * a).toInt().toByte()
    }

    // ---------------- Фон ----------------

    private fun background(
        y: ByteArray, u: ByteArray, v: ByteArray,
        w: Int, h: Int, cw: Int, ch: Int, rot: Int,
    ): Triple<ByteArray, ByteArray, ByteArray> {
        if (mode == "blur") {
            return Triple(blur(y, w, h, 24), blur(u, cw, ch, 12), blur(v, cw, ch, 12))
        }
        val key = "$mode:$w:$h:$rot"
        if (key != bgKey) {
            val (top, bottom) = when (mode) {
                "dark" -> Pair(intArrayOf(20, 20, 24), intArrayOf(45, 45, 55))
                "sunset" -> Pair(intArrayOf(255, 120, 80), intArrayOf(120, 40, 140))
                "ocean" -> Pair(intArrayOf(40, 170, 230), intArrayOf(10, 40, 110))
                "purple" -> Pair(intArrayOf(160, 60, 255), intArrayOf(255, 70, 160))
                "forest" -> Pair(intArrayOf(90, 190, 110), intArrayOf(20, 70, 45))
                else -> Pair(intArrayOf(30, 30, 30), intArrayOf(30, 30, 30))
            }
            val uh = if (rot == 90 || rot == 270) w else h
            bgY = ByteArray(w * h)
            bgU = ByteArray(cw * ch)
            bgV = ByteArray(cw * ch)
            fun color(t: Float, i: Int) = top[i] + ((bottom[i] - top[i]) * t)
            for (yy in 0 until h) for (x in 0 until w) {
                val t = upright(x, yy, w, h, rot).second.toFloat() / max(1, uh - 1)
                val r = color(t, 0); val g = color(t, 1); val b = color(t, 2)
                bgY[yy * w + x] = clamp(0.299f * r + 0.587f * g + 0.114f * b)
                if (yy % 2 == 0 && x % 2 == 0) {
                    val ci = (yy / 2) * cw + x / 2
                    bgU[ci] = clamp(-0.169f * r - 0.331f * g + 0.5f * b + 128)
                    bgV[ci] = clamp(0.5f * r - 0.419f * g - 0.081f * b + 128)
                }
            }
            bgKey = key
        }
        return Triple(bgY, bgU, bgV)
    }

    private fun clamp(f: Float): Byte = min(255, max(0, f.toInt())).toByte()

    // Blur-и тез: миёнаи блокҳо + васеъкунии билинеарӣ.
    private fun blur(src: ByteArray, w: Int, h: Int, block: Int): ByteArray {
        val sw = (w + block - 1) / block
        val sh = (h + block - 1) / block
        val sum = IntArray(sw * sh)
        val cnt = IntArray(sw * sh)
        for (yy in 0 until h) {
            val row = (yy / block) * sw
            for (x in 0 until w) {
                val i = row + x / block
                sum[i] += src[yy * w + x].toInt() and 0xFF
                cnt[i]++
            }
        }
        val small = FloatArray(sw * sh) { sum[it].toFloat() / max(1, cnt[it]) }
        val out = ByteArray(w * h)
        for (yy in 0 until h) {
            val fy = max(0f, (yy + 0.5f) / block - 0.5f)
            val y0 = min(sh - 1, fy.toInt()); val y1 = min(sh - 1, y0 + 1); val ty = fy - y0
            for (x in 0 until w) {
                val fx = max(0f, (x + 0.5f) / block - 0.5f)
                val x0 = min(sw - 1, fx.toInt()); val x1 = min(sw - 1, x0 + 1); val tx = fx - x0
                val top = small[y0 * sw + x0] * (1 - tx) + small[y0 * sw + x1] * tx
                val bot = small[y1 * sw + x0] * (1 - tx) + small[y1 * sw + x1] * tx
                out[yy * w + x] = (top * (1 - ty) + bot * ty).toInt().toByte()
            }
        }
        return out
    }

    // ---------------- Ёрирасонҳо ----------------

    private fun readPlane(buf: ByteBuffer, stride: Int, w: Int, h: Int): ByteArray {
        val out = ByteArray(w * h)
        val b = buf.duplicate()
        for (r in 0 until h) {
            b.position(r * stride)
            b.get(out, r * w, w)
        }
        return out
    }

    private fun writePlane(buf: ByteBuffer, stride: Int, src: ByteArray, w: Int, h: Int) {
        val b = buf.duplicate()
        for (r in 0 until h) {
            b.position(r * stride)
            b.put(src, r * w, w)
        }
    }

    private fun toNv21(
        y: ByteArray, u: ByteArray, v: ByteArray,
        w: Int, h: Int, cw: Int, ch: Int,
    ): ByteArray {
        val out = ByteArray(w * h + 2 * cw * ch)
        System.arraycopy(y, 0, out, 0, w * h)
        var o = w * h
        for (i in 0 until cw * ch) {
            out[o++] = v[i]
            out[o++] = u[i]
        }
        return out
    }
}
