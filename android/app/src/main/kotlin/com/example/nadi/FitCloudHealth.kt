package com.example.nadi

import android.app.Activity
import android.content.pm.PackageManager
import android.health.connect.AggregateRecordsRequest
import android.health.connect.AggregateRecordsResponse
import android.health.connect.HealthConnectException
import android.health.connect.HealthConnectManager
import android.health.connect.TimeInstantRangeFilter
import android.health.connect.datatypes.DataOrigin
import android.health.connect.datatypes.HeartRateRecord
import android.health.connect.datatypes.SleepSessionRecord
import android.health.connect.datatypes.StepsRecord
import android.os.OutcomeReceiver
import io.flutter.plugin.common.MethodChannel
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId

/** Reads today's local-day totals exported by FitCloudPro on Android 14+. */
class FitCloudHealth(private val activity: Activity) {
    val permissions = mapOf(
        "steps" to "android.permission.health.READ_STEPS",
        "sleep" to "android.permission.health.READ_SLEEP",
        "heart" to "android.permission.health.READ_HEART_RATE"
    )

    fun read(result: MethodChannel.Result) {
        val types = mapOf(
            "steps" to StepsRecord.STEPS_COUNT_TOTAL,
            "sleep" to SleepSessionRecord.SLEEP_DURATION_TOTAL,
            "heart" to HeartRateRecord.BPM_AVG
        ).filterKeys { activity.checkSelfPermission(permissions.getValue(it)) == PackageManager.PERMISSION_GRANTED }
        val granted = types.keys.toList()
        if (types.isEmpty()) {
            result.success(mapOf("granted" to granted))
            return
        }
        val end = Instant.now()
        val start = LocalDate.now().atStartOfDay(ZoneId.systemDefault()).toInstant()
        val range = TimeInstantRangeFilter.Builder().setStartTime(start).setEndTime(end).build()
        val request = AggregateRecordsRequest.Builder<Long>(range)
            .addDataOriginsFilter(DataOrigin.Builder().setPackageName("com.topstep.fitcloudpro").build())
        types.values.forEach { request.addAggregationType(it) }
        activity.getSystemService(HealthConnectManager::class.java).aggregate(
            request.build(), activity.mainExecutor,
            object : OutcomeReceiver<AggregateRecordsResponse<Long>, HealthConnectException> {
                override fun onResult(response: AggregateRecordsResponse<Long>) {
                    val data = mutableMapOf<String, Any>("granted" to granted)
                    for ((key, type) in types) {
                        if (response.getDataOrigins(type).orEmpty().any { it.packageName == "com.topstep.fitcloudpro" }) {
                            response.get(type)?.let { data[key] = it }
                        }
                    }
                    result.success(data)
                }
                override fun onError(error: HealthConnectException) {
                    result.error("read", error.localizedMessage, null)
                }
            }
        )
    }
}
