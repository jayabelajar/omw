package com.example.nadi

import com.topstep.fitcloud.sdk.v2.model.config.FcDeviceInfo
import android.app.Application
import android.bluetooth.BluetoothAdapter
import com.topstep.fitcloud.sdk.v2.model.config.toBuilder
import com.topstep.fitcloud.sdk.v2.model.settings.FcAlarm
import com.topstep.fitcloud.sdk.v2.FcSDK
import com.topstep.fitcloud.sdk.v2.model.data.FcHealthDataType
import com.topstep.fitcloud.sdk.v2.model.data.FcSyncDataType
import com.topstep.wearkit.base.ProcessLifecycleManager
import com.topstep.wearkit.base.connector.ConnectorState
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.reactivex.rxjava3.android.schedulers.AndroidSchedulers
import io.reactivex.rxjava3.core.Single
import java.util.UUID
import java.util.concurrent.TimeUnit

class WatchControls(app: Application) {
    private val prefs = app.getSharedPreferences("omw_watch", 0)
    private val lifecycle = object : ProcessLifecycleManager() {}
    private val sdk = lazy { FcSDK.Builder(app, lifecycle).build() }
    private val connector get() = sdk.value.connector
    private val wallpaper by lazy { WatchWallpaper(app, connector) }
    private var scanning: io.reactivex.rxjava3.disposables.Disposable? = null
    private var scanReply: MethodChannel.Result? = null
    private var busy = false

    fun foreground(active: Boolean) = lifecycle.setForeground(active)

    fun close() {
        stopScan()
        if (sdk.isInitialized()) connector.close()
        lifecycle.release()
    }

    private fun stopScan() {
        scanning?.dispose()
        scanning = null
        scanReply?.success(emptyList<Any>())
        scanReply = null
    }

    private fun scan(reply: MethodChannel.Result) {
        stopScan()
        scanReply = reply
        val nearby = linkedMapOf<String, Map<String, Any>>()
        scanning = sdk.value.scanner.scan(10, TimeUnit.SECONDS, checkLocationServiceFirst = false, acceptEmptyDeviceName = true)
            .take(8, TimeUnit.SECONDS)
            .observeOn(AndroidSchedulers.mainThread())
            .subscribe({ device ->
                nearby[device.address] = mapOf("id" to device.address,
                    "name" to (device.name?.takeIf { it.isNotBlank() } ?: "Jam FitCloud"),
                    "rssi" to device.rssi)
            }, { error ->
                scanReply = null
                reply.error("scan", error.localizedMessage ?: "Pemindaian gagal.", null)
            }, {
                scanReply = null
                reply.success(nearby.values.sortedByDescending { it["rssi"] as Int })
            })
    }

    fun handle(call: MethodCall, reply: MethodChannel.Result) {
        if (call.method == "wallpaperProgress") { reply.success(wallpaper.progress); return }
        if (busy) { reply.error("busy", "Tunggu perintah sebelumnya.", null); return }
        try {
            when (call.method) {
                "scan" -> scan(reply)
                "stopScan" -> { stopScan(); reply.success(null) }
                "saved" -> reply.success(prefs.getString("address", null))
                "state" -> reply.success(connector.getConnectorState().name)
                "close" -> { connector.close(); reply.success(null) }
                "connect" -> connect(call, reply)
                else -> {
                    check(connector.getConnectorState() == ConnectorState.CONNECTED) { "Jam terputus. Sambungkan kembali." }
                    when (call.method) {
                        "wallpaperLast" -> reply.success(wallpaper.lastPreview())
                        "wallpaperOptions" -> run(wallpaper.options(), reply)
                        "wallpaperInstall" -> run(wallpaper.install(requireNotNull(call.argument<ByteArray>("image")),
                            requireNotNull(call.argument<Int>("slot")),
                            call.argument<String>("position")), reply, timeoutSeconds = 600)
                        "battery" -> run(connector.settingsFeature().requestBattery().map { it.percentage }, reply)
                        "activity" -> run(connector.dataFeature().syncItem(FcSyncDataType.TODAY_TOTAL_DATA).map {
                            val data = it.toTodayTotal() ?: error("Ringkasan belum tersedia di jam.")
                            mapOf("steps" to data.step, "meters" to data.distance, "kcal" to data.calorie / 1000.0)
                        }, reply)
                        "measure" -> {
                            val oxygen = when (call.argument<String>("sensor")) {
                                "heart" -> false
                                "oxygen" -> true
                                else -> error("Sensor tidak dikenal.")
                            }
                            val type = if (oxygen) FcHealthDataType.OXYGEN else FcHealthDataType.HEART_RATE
                            val measurement = connector.dataFeature().openHealthRealTimeData(type, 1)
                                .map { if (oxygen) it.oxygen else it.heartRate }
                                .filter { if (oxygen) it in 1..100 else it > 0 }
                                .firstOrError()
                            run(measurement, reply, timeoutSeconds = 65)
                        }
                        "find" -> run(connector.messageFeature().findDevice().toSingleDefault(true), reply)
                        "stopFind" -> run(connector.messageFeature().stopFindDevice().toSingleDefault(true), reply)
                        "alarms" -> run(connector.settingsFeature().requestAlarms().map { alarms ->
                            alarms.map { mapOf("id" to it.id, "hour" to it.hour, "minute" to it.minute, "enabled" to it.isEnabled) }
                        }, reply)
                        "reminders" -> {
                            val config = connector.configFeature()
                            val settings = mutableMapOf("water" to config.getDrinkWaterConfig().isEnabled(),
                                "movement" to config.getSedentaryConfig().isEnabled())
                            if (config.getDeviceInfo().isSupportFeature(FcDeviceInfo.Feature.DND)) {
                                settings["dnd"] = config.getDNDConfig().isEnabledAllDay()
                            }
                            reply.success(settings)
                        }
                        "setReminder" -> {
                            val config = connector.configFeature()
                            val enabled = requireNotNull(call.argument<Boolean>("enabled"))
                            val change = when (call.argument<String>("kind")) {
                                "dnd" -> {
                                    check(config.getDeviceInfo().isSupportFeature(FcDeviceInfo.Feature.DND)) { "Jam tidak mendukung Jangan Ganggu." }
                                    config.setDNDConfig(config.getDNDConfig().toBuilder().setEnableAllDay(enabled).create())
                                }
                                "water" -> config.setDrinkWaterConfig(config.getDrinkWaterConfig().toBuilder().setEnabled(enabled).create())
                                "movement" -> config.setSedentaryConfig(config.getSedentaryConfig().toBuilder().setEnabled(enabled).create())
                                else -> error("Pengingat tidak dikenal.")
                            }
                            run(change.toSingleDefault(true), reply)
                        }
                        "addAlarm" -> {
                            val hour = requireNotNull(call.argument<Int>("hour"))
                            val minute = requireNotNull(call.argument<Int>("minute"))
                            require(hour in 0..23 && minute in 0..59)
                            val settings = connector.settingsFeature()
                            run(settings.requestAlarms().flatMapCompletable { alarms ->
                                val id = FcAlarm.findNewAlarmId(alarms)
                                require(id in FcAlarm.ALARM_ID_MIN..FcAlarm.ALARM_ID_MAX && alarms.none { it.id == id }) { "Daftar alarm penuh." }
                                val alarm = FcAlarm(id).apply {
                                    this.hour = hour
                                    this.minute = minute
                                    repeat = 127
                                    isEnabled = true
                                    adjust()
                                }
                                settings.setAlarms(alarms + alarm)
                            }.toSingleDefault(true), reply)
                        }
                        "removeAlarm" -> {
                            val id = requireNotNull(call.argument<Int>("id"))
                            val settings = connector.settingsFeature()
                            run(settings.requestAlarms().flatMapCompletable { alarms ->
                                settings.setAlarms(alarms.filter { it.id != id })
                            }.toSingleDefault(true), reply)
                        }
                        "toggleAlarm" -> {
                            val id = requireNotNull(call.argument<Int>("id"))
                            val enabled = requireNotNull(call.argument<Boolean>("enabled"))
                            val settings = connector.settingsFeature()
                            run(settings.requestAlarms().flatMapCompletable { alarms ->
                                alarms.first { it.id == id }.isEnabled = enabled
                                settings.setAlarms(alarms)
                            }.toSingleDefault(true), reply)
                        }
                        else -> reply.notImplemented()
                    }
                }
            }
        } catch (e: Exception) {
            reply.error("watch", e.localizedMessage, null)
        }
    }

    private fun connect(call: MethodCall, reply: MethodChannel.Result) {
        val address = requireNotNull(call.argument<String>("address"))
        require(BluetoothAdapter.checkBluetoothAddress(address))
        val bind = address != prefs.getString("address", null)
        val age = if (bind) requireNotNull(call.argument<Int>("age")) else prefs.getInt("age", 0)
        val height = if (bind) requireNotNull(call.argument<Int>("height")) else prefs.getInt("height", 0)
        val weight = if (bind) requireNotNull(call.argument<Int>("weight")) else prefs.getInt("weight", 0)
        val male = if (bind) requireNotNull(call.argument<Boolean>("male")) else prefs.getBoolean("male", false)
        require(age in 1..120 && height in 50..250 && weight in 10..300)
        val id = prefs.getString("identity", null) ?: UUID.randomUUID().toString().take(16).also {
            check(prefs.edit().putString("identity", it).commit())
        }
        connector.close()
        connector.connect(address, id, bind, male, age, height.toFloat(), weight.toFloat())
        val ready = connector.observerConnectorState().startWithItem(connector.getConnectorState())
            .filter { it == ConnectorState.CONNECTED }.firstOrError()
            .map {
                prefs.edit().putString("address", address).putInt("age", age).putInt("height", height)
                    .putInt("weight", weight).putBoolean("male", male).apply()
                true
            }
        run(ready, reply, connecting = true)
    }

    private fun <T : Any> run(task: Single<T>, reply: MethodChannel.Result, connecting: Boolean = false, timeoutSeconds: Long = 15) {
        busy = true
        task.timeout(if (connecting) 35L else timeoutSeconds, TimeUnit.SECONDS)
            .observeOn(AndroidSchedulers.mainThread())
            .subscribe({ value ->
                busy = false
                reply.success(value)
            }, { error ->
                busy = false
                if (connecting) connector.close()
                val description = if (connecting && error is java.util.concurrent.TimeoutException) {
                    "Binding belum selesai. Gunakan alamat BLE data, bangunkan jam, lalu terima konfirmasi pada jam bila muncul."
                } else if (error is com.topstep.fitcloud.sdk.exception.FcDfuException) {
                    "Transfer dial gagal (jenis ${error.errorType}, kode ${error.errorCode})."
                } else error.localizedMessage ?: "Jam tidak merespons (${error.javaClass.simpleName})."
                reply.error("watch", description, null)
            })
    }
}
