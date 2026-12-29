package com.example.nadi

import android.app.Activity
import android.os.Bundle
import android.widget.TextView

class HealthUsageActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        title = "OhMyWatch"
        setContentView(TextView(this).apply {
            setPadding(32, 48, 32, 32)
            text = "OhMyWatch membaca ringkasan langkah, tidur, dan detak jantung hari ini yang dibagikan FitCloudPro melalui Health Connect. Ringkasan ditampilkan di ponsel tanpa dikirim ke server OMW. Izin dapat diubah di pengaturan Health Connect."
        })
    }
}
