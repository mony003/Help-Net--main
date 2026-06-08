package com.example.help_net

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        // This ensures the new intent (containing the deep link URI) 
        // is passed to the Flutter engine correctly when the app is in memory.
        setIntent(intent)
    }
}
