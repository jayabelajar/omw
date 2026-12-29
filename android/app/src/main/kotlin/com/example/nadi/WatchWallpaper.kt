package com.example.nadi

import android.app.Application
import android.graphics.BitmapFactory
import android.net.Uri
import com.topstep.fitcloud.sdk.v2.FcConnector
import com.topstep.fitcloud.sdk.v2.dfu.FcDfuManager
import com.topstep.fitcloud.sdk.v2.model.config.FcDeviceInfo
import com.topstep.fitcloud.sdk.v2.model.settings.dial.FcDialPushInfo
import com.topstep.fitcloud.sdk.v2.model.settings.dial.FcDialSpace
import com.topstep.fitcloud.sdk.v2.utils.dial.DialDrawer
import com.topstep.fitcloud.sdk.v2.utils.dial.DialWriter
import com.topstep.wearkit.base.connector.ConnectorState
import io.reactivex.rxjava3.core.Single
import io.reactivex.rxjava3.schedulers.Schedulers
import org.json.JSONObject
import java.io.File
import java.net.HttpURLConnection
import java.net.URL
import java.net.URLEncoder
import java.util.concurrent.TimeUnit

class WatchWallpaper(private val app: Application, private val connector: FcConnector) {
    @Volatile var progress = "Menyiapkan wallpaper"
        private set

    private fun previewFile(): File {
        val id = requireNotNull(connector.getDevice()).address.replace(":", "")
        return File(app.filesDir, "wallpaper-$id.jpg")
    }

    fun lastPreview(): ByteArray? = previewFile().takeIf { it.isFile }?.readBytes()

    fun options() = connector.settingsFeature().requestDialPushInfo().map { info ->
        val shape = requireNotNull(info.shape) { "Ukuran layar jam tidak dikenali." }
        val spaces = info.dialSpaces.orEmpty()
        val slots = spaces.mapIndexedNotNull { index, space ->
            if (space.dialType == FcDialSpace.DIAL_TYPE_NONE) null else index
        }
        check(spaces.isEmpty() || slots.isNotEmpty()) { "Jam tidak memiliki slot yang dapat diisi." }
        mapOf("width" to shape.width, "height" to shape.height,
            "slots" to slots.ifEmpty { listOf(0) }, "lcd" to info.lcd,
            "toolVersion" to info.toolVersion, "current" to info.currentDialNum,
            "currentVersion" to info.currentBinVersion, "position" to info.currentPosition,
            "gui" to connector.configFeature().getDeviceInfo().isSupportFeature(FcDeviceInfo.Feature.GUI))
    }

    private fun fetch(url: String, body: String? = null, limit: Int): ByteArray {
        val secure = URL(url.replaceFirst(Regex("^http://"), "https://"))
        require(secure.protocol == "https")
        val connection = secure.openConnection() as HttpURLConnection
        try {
            connection.connectTimeout = 15000
            connection.readTimeout = 30000
            if (body != null) {
                connection.requestMethod = "POST"
                connection.doOutput = true
                connection.setRequestProperty("Content-Type", "application/x-www-form-urlencoded")
                connection.outputStream.use { it.write(body.toByteArray()) }
            }
            check(connection.responseCode in 200..299) { "Server template mengembalikan HTTP ${connection.responseCode}." }
            return connection.inputStream.use { input ->
                val out = java.io.ByteArrayOutputStream()
                val buffer = ByteArray(16384)
                while (true) {
                    val n = input.read(buffer)
                    if (n < 0) break
                    check(out.size() + n <= limit) { "Template terlalu besar." }
                    out.write(buffer, 0, n)
                }
                out.toByteArray()
            }
        } finally {
            connection.disconnect()
        }
    }

    private fun prepare(info: FcDialPushInfo, photo: ByteArray, gui: Boolean, platform: String, folder: File, positionName: String?): File {
        val shape = requireNotNull(info.shape)
        val version = URLEncoder.encode(info.toolVersion, "UTF-8")
        val endpoint = if (gui) "customgui" else "custom"
        val params = "lcd=${info.lcd}&toolVersion=$version" + if (gui) "&platform=$platform" else ""
        val json = JSONObject(String(fetch("https://fitcloud.hetangsmart.com/public/dial/$endpoint", params, 2_000_000)))
        val templates = json.optJSONArray("data")
        check(json.optInt("errorCode") == 0 && templates != null && templates.length() > 0) {
            "Template vendor belum tersedia untuk layar ${info.lcd} dan tool ${info.toolVersion}."
        }
        val template = if (gui) templates.getJSONObject(0) else
            (0 until templates.length()).map { templates.getJSONObject(it) }.firstOrNull { it.optString("styleName").equals("White", true) }
                ?: error("Template dial putih untuk jam ini belum tersedia.")
        val bytes = fetch(template.getString("binUrl"), limit = 32 * 1024 * 1024)
        val expected = template.optLong("binSize")
        check(bytes.isNotEmpty() && (expected <= 0 || bytes.size.toLong() == expected)) { "Unduhan template tidak lengkap." }
        val input = File(folder, "template.bin").apply { writeBytes(bytes) }
        val style = if (gui) {
            val url = template.getJSONArray("components").getJSONObject(0).getJSONArray("urls").getString(0)
            val overlay = fetch(url, limit = 4_000_000)
            BitmapFactory.decodeByteArray(overlay, 0, overlay.size)
        } else BitmapFactory.decodeResource(app.resources, com.topstep.fitcloud.sdk.R.drawable.fc_dial_custom_style_white)
        checkNotNull(style) { "Gaya jam tidak dapat dibaca." }
        val image = requireNotNull(BitmapFactory.decodeByteArray(photo, 0, photo.size)) { "Gambar tidak terbaca." }
        val scale = DialDrawer.ScaleType.CENTER_CROP
        val position = if (positionName.equals("top", ignoreCase = true)) {
            DialDrawer.Position.TOP
        } else {
            DialDrawer.Position.BOTTOM
        }
        val background = requireNotNull(DialDrawer.createDialBackground(image, shape, scale))
        val preview = DialDrawer.createDialPreview(image, style, shape, scale, position,
            if (gui) shape.width * 2 else DialDrawer.STYLE_BASE_ON_WIDTH, shape.width, shape.height)
        return DialWriter(input, background, preview, position, gui).apply {
            setCopyFile(File(folder, "wallpaper.bin"))
            setAutoScaleBackground(true)
            setAutoScalePreview(true)
        }.execute()
    }

    fun install(photo: ByteArray, index: Int, positionName: String? = null): Single<Boolean> {
        require(photo.isNotEmpty() && photo.size <= 16 * 1024 * 1024)
        progress = "Membaca konfigurasi jam"
        val device = connector.configFeature().getDeviceInfo()
        val gui = device.isSupportFeature(FcDeviceInfo.Feature.GUI)
        val platform = when (device.getIcType()) {
            FcDeviceInfo.IcType.IC_568X -> "gui-5681"
            FcDeviceInfo.IcType.IC_8773 -> "gui-8773"
            else -> "gui"
        }
        return connector.settingsFeature().requestDialPushInfo().flatMap { info ->
            val spaces = info.dialSpaces.orEmpty()
            val slot = spaces.getOrNull(index)
            check((spaces.isEmpty() && index == 0) || (slot != null && slot.dialType != FcDialSpace.DIAL_TYPE_NONE)) { "Slot wallpaper berubah. Buka ulang Watch Faces." }
            val folder = File(app.cacheDir, "dial-" + java.util.UUID.randomUUID()).apply { check(mkdir()) }
            val lastPreview = previewFile()
            Single.fromCallable {
                progress = "Menyiapkan template dan gambar"
                prepare(info, photo, gui, platform, folder, positionName)
            }.subscribeOn(Schedulers.io()).flatMap { file ->
                check(slot == null || slot.spaceSize <= 0 || file.length() < slot.spaceSize * 1024L) { "Ukuran wallpaper melebihi kapasitas slot." }
                val manager = connector.newDfuManager(true)
                val listener = manager.observerStateProgress().subscribe({ progress = when(it.state) { FcDfuManager.DfuState.DFU_ING -> "Transfer wallpaper: ${it.progress.coerceIn(0, 100)}%"
                    FcDfuManager.DfuState.DFU_SUCCESS -> "Transfer selesai"
                    else -> "Menyiapkan koneksi transfer" } }, {})
                manager.start(FcDfuManager.DfuType.DIAL, Uri.fromFile(file), slot?.binFlag ?: 0)
                    .toSingleDefault(true).doFinally { listener.dispose(); manager.release() }
            }.flatMap {
                if (!gui) Single.just(true) else {
                    progress = "Mengaktifkan gaya jam"
                    connector.observerConnectorState().startWithItem(connector.getConnectorState())
                        .filter { it == ConnectorState.CONNECTED }.firstOrError().timeout(90, TimeUnit.SECONDS)
                        .delay(2, TimeUnit.SECONDS)
                        .flatMap {
                            Single.defer {
                                connector.settingsFeature().requestDialPushInfo().flatMap { refreshed ->
                                    val position = if (spaces.isEmpty()) refreshed.currentPosition.toInt() else index
                                    connector.settingsFeature().setDialComponent(position, byteArrayOf(0)).toSingleDefault(true)
                                }
                            }.retryWhen { errors -> errors.zipWith(io.reactivex.rxjava3.core.Flowable.range(1, 6)) { error, attempt ->
                                if (attempt == 6 || error.javaClass.simpleName != "FcDeviceBusyException") throw error
                                attempt
                            }.delay(2, TimeUnit.SECONDS) }
                        }
                }
            }.doOnSuccess {
                // The device has acknowledged the transfer; a local preview failure must not undo it.
                runCatching {
                    val temp = File(folder, "preview")
                    temp.writeBytes(photo)
                    temp.renameTo(lastPreview)
                }
            }.doFinally { folder.deleteRecursively() }
        }
    }
}
