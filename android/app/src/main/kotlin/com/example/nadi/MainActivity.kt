package com.example.nadi

import android.app.Activity
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private val watchControls by lazy { WatchControls(application) }

    override fun onStart() {
        super.onStart()
        watchControls.foreground(true)
    }

    override fun onStop() {
        watchControls.foreground(false)
        super.onStop()
    }

    override fun onDestroy() {
        watchControls.close()
        super.onDestroy()
    }

    private var bluetoothReply: MethodChannel.Result? = null
    private var healthPermissionReply: MethodChannel.Result? = null
    private var png: ByteArray? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "omw/watch")
            .setMethodCallHandler { call, reply ->
                if (call.method == "bluetoothAccess") requestBluetoothAccess(reply)
                else watchControls.handle(call, reply)
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "omw/health").setMethodCallHandler { call, result ->
            if (android.os.Build.VERSION.SDK_INT < 34) {
                result.error("unsupported", "Sinkronisasi ini membutuhkan Android 14 atau lebih baru.", null)
            } else try {
                val health = FitCloudHealth(this)
                when (call.method) {
                    "read" -> health.read(result)
                    "permissions" -> {
                        val missing = health.permissions.values.filter { checkSelfPermission(it) != android.content.pm.PackageManager.PERMISSION_GRANTED }
                        if (healthPermissionReply != null) result.error("busy", "Permintaan izin sedang berjalan.", null)
                        else if (missing.isEmpty()) result.success(null)
                        else {
                            healthPermissionReply = result
                            requestPermissions(missing.toTypedArray(), 421)
                        }
                    }
                    else -> result.notImplemented()
                }
            } catch (error: Exception) {
                if (call.method == "permissions") healthPermissionReply = null
                result.error("health", error.localizedMessage, null)
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "omw/companion").setMethodCallHandler { call, result ->
            if (call.method == "open") {
                val intent = packageManager.getLaunchIntentForPackage("com.topstep.fitcloudpro")
                if (intent == null) result.success(false)
                else try {
                    startActivity(intent)
                    result.success(true)
                } catch (error: Exception) {
                    result.error("launch", error.message, null)
                }
            } else result.notImplemented()
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "nadi/wallpaper").setMethodCallHandler { call, result ->
            if (call.method != "export") {
                result.notImplemented()
            } else if (pending != null) {
                result.error("busy", "Ekspor sedang berlangsung", null)
            } else {
                png = call.arguments as ByteArray
                pending = result
                try {
                    startActivityForResult(Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "image/png"
                        putExtra(Intent.EXTRA_TITLE, "OMW-Meta-S1-Lite.png")
                    }, 765)
                } catch (error: Exception) {
                    pending = null
                    png = null
                    result.error("export", error.message, null)
                }
            }
        }
    }

    private fun requestBluetoothAccess(reply: MethodChannel.Result) {
        val required = if (android.os.Build.VERSION.SDK_INT >= 31) {
            arrayOf(android.Manifest.permission.BLUETOOTH_SCAN, android.Manifest.permission.BLUETOOTH_CONNECT)
        } else arrayOf(android.Manifest.permission.ACCESS_FINE_LOCATION)
        val missing = required.filter { checkSelfPermission(it) != android.content.pm.PackageManager.PERMISSION_GRANTED }
        when {
            missing.isEmpty() -> reply.success(true)
            bluetoothReply != null -> reply.error("busy", "Permintaan Bluetooth masih berjalan.", null)
            else -> {
                bluetoothReply = reply
                requestPermissions(missing.toTypedArray(), 422)
            }
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 422) {
            bluetoothReply?.success(grantResults.isNotEmpty() && grantResults.all { it == android.content.pm.PackageManager.PERMISSION_GRANTED })
            bluetoothReply = null
        }
        if (requestCode == 421) {
            healthPermissionReply?.success(null)
            healthPermissionReply = null
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != 765) return
        val reply = pending ?: return
        try {
            val uri = data?.data
            if (resultCode == Activity.RESULT_OK && uri != null) {
                requireNotNull(contentResolver.openOutputStream(uri)).use { it.write(requireNotNull(png)) }
                reply.success(true)
            } else reply.success(false)
        } catch (error: Exception) {
            reply.error("export", error.message, null)
        } finally {
            pending = null
            png = null
        }
    }
}
