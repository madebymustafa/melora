package com.example.audiobook

import android.app.Application
import com.example.audiobook.core.AppServices

class AudiobookApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        AppServices.init(this)
    }
}
